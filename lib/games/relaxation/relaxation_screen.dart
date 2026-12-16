import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nepanikar/app/generated/assets.gen.dart';
import 'package:nepanikar/app/l10n/ext.dart';
import 'package:nepanikar/app/theme/colors.dart';
import 'package:nepanikar/app/theme/fonts.dart';
import 'package:nepanikar/helpers/color_helpers.dart';
import 'package:url_launcher/url_launcher.dart';

part 'relaxation_screen.g.dart';

enum RelaxationType { general, morning, evening }

@TypedGoRoute<RelaxationRoute>(path: '/games/relaxation/:relaxationType')
class RelaxationRoute extends GoRouteData with $RelaxationRoute {
  const RelaxationRoute({required this.relaxationType});

  final RelaxationType relaxationType;

  @override
  Widget build(BuildContext context, _) => RelaxationScreen(relaxationType: relaxationType);
}

class RelaxationScreen extends StatefulWidget {
  const RelaxationScreen({super.key, required this.relaxationType});

  final RelaxationType relaxationType;

  @override
  State<RelaxationScreen> createState() => _RelaxationScreenState();
}

class _RelaxationScreenState extends State<RelaxationScreen> {
  final player = AudioPlayer();

  Duration songDuration = Duration.zero;
  Duration sliderPosition = Duration.zero;

  late String title;
  late String asset;
  String? description;
  late String? url;

  String labelFromMilliseconds(int time) {
    final int sHours = Duration(milliseconds: time).inHours;
    final int sMinutes = Duration(milliseconds: time).inMinutes;
    final int sSeconds = Duration(milliseconds: time).inSeconds;

    final int rMinutes = sMinutes - (sHours * 60);
    final int rSeconds = sSeconds - (sMinutes * 60 + sHours * 60 * 60);

    return '${rMinutes < 10 ? '0' : ''}$rMinutes:${rSeconds < 10 ? '0' : ''}$rSeconds';
  }

  Future<void> _launchUrl(String url) async {
    if (!await launchUrl(Uri.parse(url))) {
      throw 'Could not launch $url';
    }
  }

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    super.initState();

    switch (widget.relaxationType) {
      case RelaxationType.general:

        /// Not translated, bcs this module is only used in CS and SK lang
        title = 'Relaxace';
        asset = Assets.audio.relaxCS;
      case RelaxationType.morning:
        title = 'Ranní zastavení';
        asset = Assets.audio.morningCS;
        description = 'Audionahrávku relaxace namluvili Odpověď uvnitř';
        url = 'https://www.odpoveduvnitr.cz/';
      case RelaxationType.evening:
        title = 'Večerní zastavení';
        asset = Assets.audio.eveningCS;
        description = 'Audionahrávku relaxace namluvili Odpověď uvnitř';
        url = 'https://www.odpoveduvnitr.cz/';
    }

    await player.setAsset(asset);
    player.durationStream.listen((duration) {
      if (mounted) {
        setState(() {
          songDuration = duration ?? Duration.zero;
        });
      }
    });
    player.positionStream.listen((position) {
      if (mounted) {
        setState(() {
          sliderPosition = position;
        });
      }
    });
  }

  @override
  void dispose() {
    player.stop();
    player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final backgroundColor = backgroundColorsBasedOnDarkMode(context);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: Stack(
          children: [
            if (description != null)
              Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28.0),
                  child: GestureDetector(
                    onTap: () => _launchUrl(url!),
                    child: Text(
                      description!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: NepanikarColors.primarySwatch(
                          Theme.of(context).primaryColor,
                        ).shade50,
                      ),
                    ),
                  ),
                ),
              ),
            Align(
              child: StreamBuilder(
                stream: player.playingStream,
                builder: (context, asyncSnapshot) {
                  final bool isPlaying = asyncSnapshot.data ?? false;
                  return Semantics(
                    button: true,
                    child: GestureDetector(
                      onTap: () async {
                        final state = player.processingState;
                        if (isPlaying) {
                          await player.pause();
                        } else {
                          if (state == ProcessingState.idle) {
                            await player.setAsset(asset);
                          }
                          if (state == ProcessingState.ready) {
                            await player.play();
                          }
                        }
                      },
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(100),
                        child: Container(
                          color: Colors.white,
                          width: 86,
                          height: 86,
                          child: Icon(
                            isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                            semanticLabel: isPlaying ? context.l10n.stop : context.l10n.start,
                            size: 40,
                            color: NepanikarColors.primary(context),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28.0, vertical: 50),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SliderTheme(
                      data: const SliderThemeData(
                        trackHeight: 6,
                        inactiveTrackColor: Colors.white,
                        activeTrackColor: Colors.white24,
                        thumbColor: Colors.white,
                      ),
                      child: Slider(
                        value: sliderPosition.inMilliseconds
                            .clamp(0, songDuration.inMilliseconds)
                            .toDouble(),
                        max: songDuration.inMilliseconds.toDouble(),
                        divisions: 100,
                        onChanged: (double value) {
                          if (mounted) {
                            setState(() {
                              sliderPosition = Duration(milliseconds: value.toInt());
                            });
                          }
                          player.seek(Duration(milliseconds: value.toInt()));
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 22.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            labelFromMilliseconds(sliderPosition.inMilliseconds),
                            semanticsLabel:
                                '${context.l10n.audio_progress_announce}: ${labelFromMilliseconds(sliderPosition.inMilliseconds)} min',
                            style: NepanikarFonts.bodySmallMedium.copyWith(
                              fontSize: 15,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            labelFromMilliseconds(songDuration.inMilliseconds),
                            semanticsLabel:
                                '${context.l10n.audio_total_announce}: ${labelFromMilliseconds(songDuration.inMilliseconds)} min',
                            style: NepanikarFonts.bodySmallMedium.copyWith(
                              fontSize: 15,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
