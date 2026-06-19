/// Outcome of evaluating a user's quiz selection.
enum QuizAnswerOutcome {
  correct,
  wrong,
  alreadyAnswered,
  noQuizLoaded,
}

/// Domain result returned by [QuizService] — no Flutter dependencies.
class QuizAnswerResult {
  const QuizAnswerResult({
    required this.outcome,
    this.selectedOption,
  });

  final QuizAnswerOutcome outcome;
  final String? selectedOption;

  bool get isCorrect => outcome == QuizAnswerOutcome.correct;
  bool get isWrong => outcome == QuizAnswerOutcome.wrong;
}
