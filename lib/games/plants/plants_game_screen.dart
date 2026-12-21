import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:collection/collection.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nepanikar/app/generated/assets.gen.dart';
import 'package:nepanikar/app/theme/colors.dart';
import 'package:nepanikar/helpers/color_helpers.dart';
import 'package:nepanikar/utils/lottie_cache_manager.dart';
import 'package:nepanikar/utils/registry.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

part 'plants_game_screen.g.dart';

@TypedGoRoute<PlantsGameRoute>(path: '/games/plants/')
class PlantsGameRoute extends GoRouteData with $PlantsGameRoute {
  const PlantsGameRoute();

  @override
  Widget build(BuildContext context, _) {
    return OrientationBuilder(
      builder: (context, orientation) {
        return PlantsGameScreen(key: ValueKey(orientation));
      },
    );
  }
}

class PlantsGameScreen extends StatefulWidget {
  const PlantsGameScreen({super.key});

  @override
  State<PlantsGameScreen> createState() => _PlantsGameScreenState();
}

const topOffset = 50;

class _PlantsGameScreenState extends State<PlantsGameScreen> with TickerProviderStateMixin {
  late final Timer gameLoop;
  static const numberOfPlants = 6;
  static const plantVariants = 5;
  late final AnimationController _controller;
  late final double maxSpeed;
  late final double fpsMultiplier;
  final double fps = 90;
  List<Plant> plants = [];
  int elapsed = 0;
  final List<Plant> spawningPlants = [];
  math.Point<double> explosionCoord = const math.Point<double>(0.0, 0.0);
  late math.Point<double> handCoord;
  Slash slash = Slash();
  final List<SlashFlash> cutFlashes = [];

  late final double sceneWidth;
  late final double sceneHeight;
  late final math.Point<double> sceneCenter;

  final _lottieCacheManager = registry.get<LottieCacheManager>();

  double randomHalfToOne() {
    return math.Random().nextDouble() * 0.5 + 0.5;
  }

  int orientation(math.Point p, math.Point q, math.Point r) {
    final val = (q.y - p.y) * (r.x - q.x) - (q.x - p.x) * (r.y - q.y);
    if (val == 0) return 0;
    return (val > 0) ? 1 : 2;
  }

  bool segmentsIntersect(math.Point p1, math.Point q1, math.Point p2, math.Point q2) {
    final o1 = orientation(p1, q1, p2);
    final o2 = orientation(p1, q1, q2);
    final o3 = orientation(p2, q2, p1);
    final o4 = orientation(p2, q2, q1);

    if (o1 != o2 && o3 != o4) return true;
    return false;
  }

  // Closest point to p on line segment ab.
  math.Point<double> _closestPointOnSegment(
    math.Point<double> p,
    math.Point<double> a,
    math.Point<double> b,
  ) {
    final ab = b - a;
    final lengthSquared = ab.magnitude * ab.magnitude;
    if (lengthSquared == 0) return a;
    var t = ((p.x - a.x) * ab.x + (p.y - a.y) * ab.y) / lengthSquared;
    if (t < 0) t = 0;
    if (t > 1) t = 1;
    return a + ab * t;
  }

  // Distance from point p to line segment ab.
  double _pointSegmentDistance(math.Point<double> p, math.Point<double> a, math.Point<double> b) {
    return p.distanceTo(_closestPointOnSegment(p, a, b));
  }

  // Distance between two line segments.
  double _segmentDistance(
    math.Point<double> p1,
    math.Point<double> q1,
    math.Point<double> p2,
    math.Point<double> q2,
  ) {
    if (segmentsIntersect(p1, q1, p2, q2)) return 0;
    return math.min(
      math.min(_pointSegmentDistance(p1, p2, q2), _pointSegmentDistance(q1, p2, q2)),
      math.min(_pointSegmentDistance(p2, p1, q1), _pointSegmentDistance(q2, p1, q1)),
    );
  }

  // The finger is the blade - a plant is cut when the finger trail passes within the
  // plant's reach, be it a swipe across its lane or a resting touch on its body.
  bool _fingerHitsPlant(Plant testedPlant) {
    final touchRadius = math.max(testedPlant.width() * 0.5, sceneWidth * 0.05);
    final tip = math.Point<double>(testedPlant.x, testedPlant.y);
    return _segmentDistance(slash.start, slash.end, testedPlant.initialPosition, tip) <=
        touchRadius;
  }

  math.Point<double> randomEdgePoint(math.Random random) {
    final perimeter = 2 * (sceneWidth + sceneHeight);
    var offset = random.nextDouble() * perimeter;
    if (offset < sceneWidth) return math.Point(offset, 0.0);
    offset -= sceneWidth;
    if (offset < sceneHeight) return math.Point(sceneWidth, offset);
    offset -= sceneHeight;
    if (offset < sceneWidth) return math.Point(sceneWidth - offset, sceneHeight);
    offset -= sceneWidth;
    return math.Point(0.0, sceneHeight - offset);
  }

  Plant generatePlant([math.Point<double>? coord, bool? grown]) {
    var position = const math.Point<double>(0.0, 0.0);
    if (coord == null) {
      final random = math.Random();
      const spawnAttempts = 24; // random spots tried per spawn
      const overflowFactor = 1.12; // distance beyond the screen edge
      const freeRadiusFactor = 2.0; // share of both plant widths kept free
      final occupied = [...plants.where((e) => e.variant != -1), ...spawningPlants];
      var bestGap = -double.infinity;
      var bestPosition = position;

      for (var i = 0; i < spawnAttempts; i++) {
        final direction = randomEdgePoint(random) - sceneCenter;
        final candidate = sceneCenter + direction * overflowFactor;
        final candidateHalfWidth = direction.magnitude * 1.2 * Plant.plantWidthRatio * 0.5;
        var minFreeGap = double.infinity;
        for (final other in occupied) {
          final freeGap =
              other.initialPosition.distanceTo(candidate) -
              freeRadiusFactor * (candidateHalfWidth + other.size * Plant.plantWidthRatio * 0.5);
          if (freeGap < minFreeGap) minFreeGap = freeGap;
        }
        if (minFreeGap >= 0) {
          bestPosition = candidate;
          break;
        }
        if (minFreeGap > bestGap) {
          bestGap = minFreeGap;
          bestPosition = candidate;
        }
      }

      position = bestPosition;
    } else {
      position = coord;
    }

    final orientation = sceneCenter - position;
    var currentPosition = position;
    if (grown == true) {
      currentPosition = sceneCenter;
    }
    final plant = Plant(
      initialPosition: position,
      x: currentPosition.x,
      y: currentPosition.y,
      variant: math.Random().nextInt(plantVariants),
      flipped: math.Random().nextDouble() > 0.5,
      size: orientation.magnitude * 1.2,
      speed: maxSpeed * randomHalfToOne(),
      angle: math.atan2(orientation.y, orientation.x) + math.pi / 2,
    );
    if (coord == null) {
      spawningPlants.add(plant);
    }
    return plant;
  }

  void runFrame() {
    if (elapsed < 2.5 * fps) {
      handCoord += const math.Point(1.0, -1.0);
    } else {
      handCoord = math.Point(sceneWidth * 2, sceneHeight * 2);
    }
    final newPlants = plants.mapIndexed((i, e) {
      if (e.variant == -1) {
        return generatePlant();
      } else if (e.isDying) {
        // A cut plant stops growing and fades away before its slot can respawn.
        if (e.fadeFramesLeft > 1) {
          return e.copyWith(fadeFramesLeft: e.fadeFramesLeft - 1);
        }
        return Plant();
      } else {
        if (slash.active && _fingerHitsPlant(e)) {
          _spawnCutEffects(e);
          return e.copyWith(fadeFramesLeft: Plant.fadeDurationFrames);
        }
        final trajectory = sceneCenter - math.Point(e.x, e.y);
        final step = trajectory * e.speed;
        return e.copyWith(x: e.x + step.x, y: e.y + step.y);
      }
    }).toList();
    // Age out the cut flashes.
    for (final flash in cutFlashes) {
      flash.framesLeft--;
    }
    cutFlashes.removeWhere((flash) => flash.framesLeft <= 0);
    // The finger trail covers the path walked since the previous frame.
    slash.start = slash.end;
    setState(() {
      elapsed++;
      plants = newPlants;
      spawningPlants.clear();
    });
  }

  // Action-reaction feedback - an animated cut mark across the plant, plus confetti.
  void _spawnCutEffects(Plant plant) {
    final tip = math.Point<double>(plant.x, plant.y);
    final cutPoint = _closestPointOnSegment(slash.end, plant.initialPosition, tip);
    final laneDirection = tip - plant.initialPosition;
    final perpendicular = math.Point<double>(-laneDirection.y, laneDirection.x);
    // The slash SVG points down, so rotate it to lie across the stem.
    final acrossStemAngle = math.atan2(perpendicular.y, perpendicular.x) - math.pi / 2;
    cutFlashes.add(
      SlashFlash(
        position: cutPoint,
        angle: acrossStemAngle,
        size: math.max(plant.width() * 1.3, sceneWidth * 0.06),
      ),
    );
    explosionCoord = cutPoint;
    _controller
      ..reset()
      ..duration = const Duration(milliseconds: 800)
      ..forward();
  }

  @override
  void initState() {
    super.initState();
    final view = WidgetsBinding.instance.platformDispatcher.views.first;
    final size = view.physicalSize / view.devicePixelRatio;
    _controller = AnimationController(vsync: this);
    WakelockPlus.enable();

    setState(() {
      fpsMultiplier = fps / 30;
      maxSpeed = (0.000008 * size.height) / fpsMultiplier;
      sceneWidth = size.width;
      sceneHeight = size.height;
      sceneCenter = math.Point(sceneWidth / 2.0, sceneHeight / 2.0);
      handCoord = math.Point<double>(sceneWidth * 0.2, sceneHeight * 0.4);
      plants = List.generate(numberOfPlants, (index) => Plant());
      plants.first = generatePlant(const math.Point<double>(0.0, 0.0), true);
    });

    gameLoop = Timer.periodic(Duration(milliseconds: (1000 / fps).round()), (timer) => runFrame());
  }

  @override
  void dispose() {
    gameLoop.cancel();
    _controller.dispose();
    WakelockPlus.disable();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final backgroundColor = customColorsBasedOnDarkMode(
      context,
      NepanikarColors.primary(context),
      NepanikarColors.white,
    );
    final uiColor = customColorsBasedOnDarkMode(
      context,
      NepanikarColors.white,
      NepanikarColors.primary(context),
    );
    final heartColor = customColorsBasedOnDarkMode(
      context,
      NepanikarColors.primaryColorShade(context, 0.8),
      NepanikarColors.primaryColorShade(context, 0.3),
    );

    final colorFilter = ColorFilter.matrix(svgColorMatrixBasedOnDarkMode(context));
    final heartSize = sceneWidth * 0.2;

    return Scaffold(
      backgroundColor: backgroundColor,
      // Listener instead of GestureDetector - a finger merely resting on the screen
      // also plays, no swipe needed.
      body: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (event) => slash.startSlash(event.localPosition),
        onPointerMove: (event) =>
            slash.end = math.Point<double>(event.localPosition.dx, event.localPosition.dy),
        onPointerUp: (event) => slash.active = false,
        onPointerCancel: (event) => slash.active = false,
        child: SafeArea(
          child: Stack(
            children: [
              ...plants.mapIndexed(
                (i, e) => Positioned(
                  top: e.y - topOffset,
                  left: e.x - e.width() * 0.5,
                  width: e.width(),
                  height: e.size,
                  child: Transform.rotate(
                    alignment: Alignment.topCenter,
                    angle: e.angle,
                    child: Transform.flip(
                      flipX: e.flipped,
                      child: Opacity(
                        // Cut plants stop growing and fade out in place.
                        opacity: e.isDying ? e.fadeFramesLeft / Plant.fadeDurationFrames : 1.0,
                        child: switch (e.variant) {
                          0 => Assets.illustrations.games.plants.plant1.svg(
                            fit: BoxFit.fill,
                            colorFilter: colorFilter,
                          ),
                          1 => Assets.illustrations.games.plants.plant2.svg(
                            fit: BoxFit.fill,
                            colorFilter: colorFilter,
                          ),
                          2 => Assets.illustrations.games.plants.plant3.svg(
                            fit: BoxFit.fill,
                            colorFilter: colorFilter,
                          ),
                          3 => Assets.illustrations.games.plants.plant4.svg(
                            fit: BoxFit.fill,
                            colorFilter: colorFilter,
                          ),
                          _ => Assets.illustrations.games.plants.plant5.svg(
                            fit: BoxFit.fill,
                            colorFilter: colorFilter,
                          ),
                        },
                      ),
                    ),
                  ),
                ),
              ),
              ...cutFlashes.map((flash) {
                final length = flash.size * flash.sweepProgress;
                return Positioned(
                  top: flash.position.y - topOffset - length / 2,
                  left: flash.position.x - length * 0.177 / 2,
                  child: Opacity(
                    opacity: flash.opacity,
                    child: Transform.rotate(
                      angle: flash.angle,
                      child: Assets.illustrations.games.plants.slash.svg(
                        width: length * 0.177,
                        height: length,
                        colorFilter: ColorFilter.mode(uiColor!, BlendMode.srcIn),
                      ),
                    ),
                  ),
                );
              }),
              if (explosionCoord.x != -1)
                Positioned(
                  top: explosionCoord.y - topOffset - (sceneWidth / 2),
                  left: explosionCoord.x - (sceneWidth / 2),
                  child: IgnorePointer(
                    child: _lottieCacheManager.loadFromCache(
                      controller: _controller,
                      Assets.animatedIllustrations.confetti,
                      repeat: false,
                      width: sceneWidth + 100,
                      height: sceneWidth,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              Positioned(
                top: sceneCenter.y - heartSize / 2 - topOffset,
                left: sceneCenter.x - heartSize / 2,
                child: Assets.icons.heart.svg(
                  width: heartSize,
                  colorFilter: ColorFilter.mode(heartColor!, BlendMode.srcIn),
                ),
              ),
              Positioned(
                top: handCoord.y,
                left: handCoord.x,
                child: Assets.illustrations.games.balloons.touchGesture.svg(
                  width: heartSize,
                  colorFilter: colorFilter,
                ),
              ),
              Align(
                alignment: Alignment.topLeft,
                child: GestureDetector(
                  onTap: () => GoRouter.of(context).pop(),
                  child: Padding(
                    padding: const EdgeInsets.all(15),
                    child: Icon(
                      Platform.isAndroid ? Icons.arrow_back : Icons.arrow_back_ios,
                      color: uiColor,
                      size: 25,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const nullPoint = math.Point<double>(0.0, 0.0);

class Slash {
  Slash({this.start = nullPoint, this.end = nullPoint, this.active = false});

  void startSlash(Offset offset) {
    active = true;
    start = math.Point<double>(offset.dx, offset.dy);
    end = math.Point<double>(offset.dx, offset.dy);
  }

  /// Finger position in the previous frame.
  math.Point<double> start;

  /// Latest finger position.
  math.Point<double> end;
  bool active;
}

class SlashFlash {
  SlashFlash({required this.position, required this.angle, required this.size});

  /// Total lifetime in frames at 90 fps (~0.27 s).
  static const flashDurationFrames = 24;

  /// Frames of the opening sweep where the cut grows across the plant (~0.07 s).
  static const sweepFrames = 6;

  final math.Point<double> position;
  final double angle;
  final double size;
  int framesLeft = flashDurationFrames;

  /// 0..1 progress of the opening sweep.
  double get sweepProgress =>
      ((flashDurationFrames - framesLeft) / sweepFrames).clamp(0.0, 1.0);

  double get opacity => (framesLeft / (flashDurationFrames - sweepFrames)).clamp(0.0, 1.0);
}

class Plant {
  Plant({
    this.x = 0,
    this.y = 0,
    this.size = 0,
    this.speed = 0,
    this.variant = -1,
    this.flipped = false,
    this.initialPosition = const math.Point<double>(0.0, 0.0),
    this.angle = 0,
    this.fadeFramesLeft = 0,
  });

  /// Frames a cut plant keeps fading for before its slot can respawn (~0.33 s at 90 fps).
  static const fadeDurationFrames = 30;

  double width() {
    return size * plantWidthRatio;
  }

  /// True while a cut plant is frozen in place and fading out.
  bool get isDying => fadeFramesLeft > 0;

  Plant copyWith({
    double? x,
    double? y,
    double? angle,
    math.Point<double>? initialPosition,
    double? size,
    double? speed,
    int? variant,
    bool? flipped,
    int? fadeFramesLeft,
  }) {
    return Plant(
      x: x ?? this.x,
      y: y ?? this.y,
      angle: angle ?? this.angle,
      flipped: flipped ?? this.flipped,
      size: size ?? this.size,
      variant: variant ?? this.variant,
      speed: speed ?? this.speed,
      initialPosition: initialPosition ?? this.initialPosition,
      fadeFramesLeft: fadeFramesLeft ?? this.fadeFramesLeft,
    );
  }

  final double x;
  final double y;
  final double angle;
  final math.Point<double> initialPosition;
  final double size;
  final double speed;
  final int variant;
  final bool flipped;
  final int fadeFramesLeft;
  static const plantWidthRatio = 0.2; // matches plant SVGs' viewBox 300x1500
}
