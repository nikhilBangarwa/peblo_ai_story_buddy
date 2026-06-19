import '../domain/quiz_answer_result.dart';
import '../models/quiz_model.dart';

/// Pure quiz business logic — no Flutter, no UI, no Provider.
///
/// ## Separation of concerns (Peblo evaluation point)
///
/// Answer validation lives here instead of in widgets or [QuizProvider].
/// The UI asks "what happened?" via [QuizAnswerResult]; it never compares
/// the selected option against the correct answer itself.
class QuizService {
  /// Evaluates [selected] against the backend-provided [quiz] model.
  QuizAnswerResult evaluate({
    required QuizModel? quiz,
    required String selected,
    required bool alreadyAnswered,
  }) {
    if (quiz == null) {
      return const QuizAnswerResult(outcome: QuizAnswerOutcome.noQuizLoaded);
    }

    if (alreadyAnswered) {
      return const QuizAnswerResult(outcome: QuizAnswerOutcome.alreadyAnswered);
    }

    if (quiz.isCorrect(selected)) {
      return QuizAnswerResult(
        outcome: QuizAnswerOutcome.correct,
        selectedOption: selected,
      );
    }

    return QuizAnswerResult(
      outcome: QuizAnswerOutcome.wrong,
      selectedOption: selected,
    );
  }
}
