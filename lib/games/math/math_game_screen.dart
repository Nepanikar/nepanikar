import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nepanikar/app/generated/assets.gen.dart';
import 'package:nepanikar/app/l10n/ext.dart';
import 'package:nepanikar/app/theme/colors.dart';
import 'package:nepanikar/app/theme/fonts.dart';
import 'package:nepanikar/games/math/math_answer_result_state.dart';
import 'package:nepanikar/games/math/math_equation_model.dart';
import 'package:nepanikar/helpers/color_helpers.dart';
import 'package:nepanikar/helpers/screen_resolution_helpers.dart';
import 'package:nepanikar/helpers/semantics_helpers.dart';
import 'package:nepanikar/utils/lottie_cache_manager.dart';
import 'package:nepanikar/utils/registry.dart';
import 'package:nepanikar/widgets/nepanikar_button.dart';

part 'math_game_screen.g.dart';

@TypedGoRoute<MathGameRoute>(path: '/games/math/')
class MathGameRoute extends GoRouteData with $MathGameRoute {
  const MathGameRoute();

  @override
  Widget build(BuildContext context, _) => const MathGameScreen();
}

class MathGameScreen extends StatefulWidget {
  const MathGameScreen({super.key});

  @override
  State<MathGameScreen> createState() => _MathGameScreenState();
}

class _MathGameScreenState extends State<MathGameScreen> {
  MathAnswerResultState _answerResultState = MathAnswerResultState.notAnsweredYet;
  bool _showTryAgainPopup = false;
  bool _showWinPopup = false;
  Timer? _tryAgainPopupTimer;
  Timer? _winPopupTimer;
  final analytics = registry.get<FirebaseAnalytics>();

  late MathEquation _equation;

  final TextEditingController _textEditingController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  final _lottieCacheManager = registry.get<LottieCacheManager>();

  int _wrongAttempts = 0;

  static const _winAnimDuration = Duration(milliseconds: 1500);
  static const _answerEvaluationDuration = Duration(milliseconds: 200);

  void _setAnswerResultState(MathAnswerResultState state) {
    if (state != _answerResultState) {
      setState(() => _answerResultState = state);
    }
  }

  Future<void> _evaluateEquation(String textInput, {bool isInputActionFromButton = false}) async {
    if (textInput.isEmpty) return;
    if (isInputActionFromButton) await Future.delayed(_answerEvaluationDuration);
    if (_equation.isValid(textInput)) {
      if (mounted) {
        _setAnswerResultState(MathAnswerResultState.correct);
        context.semanticsAnnounce(context.l10n.math_annouce_correct_answer);

        setState(() {
          _showWinPopup = true;
          _showTryAgainPopup = false;
        });
        _tryAgainPopupTimer?.cancel();
        _winPopupTimer?.cancel();
        _winPopupTimer = Timer(const Duration(milliseconds: 1500), () {
          if (mounted) setState(() => _showWinPopup = false);
        });
      }
      await Future.delayed(_winAnimDuration);

      if (mounted) _generateNewEquation();
      unawaited(analytics.logEvent(name: 'math_game_correct_answer'));
    } else {
      if (mounted) {
        context.semanticsAnnounce(context.l10n.math_annouce_incorrect_answer);
        context.semanticsAnnounce(_equation.getSemanticsText());
        _textEditingController.clear();
        // Keep the answer state in sync, nothing reads it yet.
        _setAnswerResultState(MathAnswerResultState.wrong);

        setState(() {
          _showTryAgainPopup = true;
          _showWinPopup = false;
        });
        _winPopupTimer?.cancel();
        _tryAgainPopupTimer?.cancel();
        _tryAgainPopupTimer = Timer(const Duration(seconds: 2), () {
          if (mounted) setState(() => _showTryAgainPopup = false);
        });

        setState(() => _wrongAttempts++);
        if (!isInputActionFromButton) _focusNode.requestFocus();
        unawaited(analytics.logEvent(name: 'math_game_wrong_answer'));
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _equation = MathEquation.generate();
  }

  @override
  void dispose() {
    _tryAgainPopupTimer?.cancel();
    _winPopupTimer?.cancel();
    _textEditingController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _generateNewEquation() {
    _tryAgainPopupTimer?.cancel();
    _winPopupTimer?.cancel();
    final newEquation = MathEquation.generate();
    context.semanticsAnnounce(newEquation.getSemanticsText());
    _textEditingController.clear();
    setState(() {
      _answerResultState = MathAnswerResultState.notAnsweredYet;
      _equation = newEquation;
      _wrongAttempts = 0;
      _showTryAgainPopup = false;
      _showWinPopup = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final backgroundColor = backgroundColorsBasedOnDarkMode(context);

    final textColor = customColorsBasedOnDarkMode(
      context,
      NepanikarColors.white,
      NepanikarColors.primary(context),
    );

    final cardColor = longTileColorBasedOnDarkMode(context);

    final textStyle = TextStyle(fontSize: 56, fontWeight: FontWeight.w900, color: textColor);

    return GestureDetector(
      onTapDown: (_) => _focusNode.unfocus(),
      excludeFromSemantics: true,
      child: Scaffold(
        backgroundColor: backgroundColor,
        appBar: AppBar(title: Text(context.l10n.math)),
        body: SafeArea(
          child: SingleChildScrollView(
            child: Stack(
              alignment: Alignment.topCenter,
              children: [
                Column(
                  children: [
                    const SizedBox(height: 90),
                    Card(
                      color: cardColor,
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const SizedBox(height: 20),
                            Align(
                              child: Text(
                                _equation.getDisplayText(),
                                semanticsLabel: _equation.getSemanticsText(),
                                style: textStyle,
                              ),
                            ),
                            const SizedBox(height: 30),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('=', style: textStyle),
                                const SizedBox(width: 19),
                                Expanded(
                                  child: TextField(
                                    textInputAction: TextInputAction.done,
                                    focusNode: _focusNode,
                                    enabled: !_answerResultState.isCorrect,
                                    keyboardType: TextInputType.number,
                                    controller: _textEditingController,
                                    onSubmitted: _evaluateEquation,
                                    decoration: InputDecoration(
                                      hintText: context.l10n.math_game_answer_button,
                                      contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 16,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            ValueListenableBuilder<TextEditingValue>(
                              valueListenable: _textEditingController,
                              builder: (_, textEditingValue, _) {
                                final textInput = textEditingValue.text;
                                return Column(
                                  children: [
                                    NepanikarButton.async(
                                      onTapAsync: () async => await _evaluateEquation(
                                        textInput,
                                        isInputActionFromButton: true,
                                      ),
                                      trailingIcon: Assets.icons.navigation.chevronRight,
                                      enabled: textInput.isNotEmpty,
                                      text: context.l10n.submit,
                                    ),
                                    const SizedBox(height: 12),
                                    Opacity(
                                      opacity: _wrongAttempts >= 1 ? 1.0 : 0.0,
                                      child: IgnorePointer(
                                        ignoring: _wrongAttempts < 1,
                                        child: TextButton(
                                          onPressed: _generateNewEquation,
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                context.l10n.math_game_skip_button,
                                                style: TextStyle(
                                                  color:
                                                      Theme.of(context).brightness ==
                                                          Brightness.dark
                                                      ? NepanikarColors.primarySwatch(
                                                          Theme.of(context).primaryColor,
                                                        ).shade700
                                                      : NepanikarColors.primary(context),
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                              Padding(
                                                padding: const EdgeInsets.all(12.0),
                                                child: ExcludeSemantics(
                                                  child: Assets.icons.navigation.chevronRight.svg(
                                                    width: 20 / 3,
                                                    colorFilter: ColorFilter.mode(
                                                      Theme.of(context).brightness ==
                                                              Brightness.dark
                                                          ? NepanikarColors.primarySwatch(
                                                              Theme.of(context).primaryColor,
                                                            ).shade700
                                                          : NepanikarColors.primary(context),
                                                      BlendMode.srcIn,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                if (_showTryAgainPopup)
                  Positioned(
                    top: 20,
                    child: Container(
                      decoration: BoxDecoration(
                        color: NepanikarColors.primary(context),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: NepanikarColors.white, width: 3),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Assets.icons.checkmarks.error.svg(
                            width: 48,
                            height: 48,
                            colorFilter: const ColorFilter.mode(
                              NepanikarColors.white,
                              BlendMode.srcIn,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Text(
                            context.l10n.math_try_again,
                            style: NepanikarFonts.bodyHeavy.copyWith(
                              color: NepanikarColors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (_showWinPopup)
                  Positioned(
                    top: 20,
                    child: Container(
                      decoration: BoxDecoration(
                        color: NepanikarColors.success,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: NepanikarColors.white, width: 3),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Assets.icons.heart.svg(
                            width: 48,
                            height: 48,
                            colorFilter: const ColorFilter.mode(
                              NepanikarColors.white,
                              BlendMode.srcIn,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Text(
                            context.l10n.math_correct,
                            style: NepanikarFonts.bodyHeavy.copyWith(
                              color: NepanikarColors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (_answerResultState.isCorrect)
                  Positioned(
                    top: -(context.screenHeight * 0.15),
                    child: IgnorePointer(
                      child: _lottieCacheManager.loadFromCache(
                        Assets.animatedIllustrations.confetti,
                        repeat: false,
                        width: context.screenWidth + 100,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
