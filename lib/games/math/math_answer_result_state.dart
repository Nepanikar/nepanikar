enum MathAnswerResultState {
  correct,
  wrong,
  notAnsweredYet;

  bool get isCorrect => this == MathAnswerResultState.correct;
}
