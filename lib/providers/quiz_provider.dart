import 'package:flutter/foundation.dart';

import '../domain/quiz_answer_result.dart';
import '../models/quiz_model.dart';
import '../services/quiz_service.dart';

/// Quiz visibility and interaction state — presentation state only.
enum QuizState {
  hidden,
  visible,
  wrong,
  correct,
}

/// Manages quiz **UI state**; delegates answer logic to [QuizService].
///
/// ## Data-driven quiz engine (Peblo evaluation point)
///
/// - [QuizModel] is injected via [loadQuiz] after JSON is parsed by [QuizRepository].
/// - [submitAnswer] calls [QuizService.evaluate] — never hardcodes answers.
/// - Side effects (haptics, confetti) are handled by [StoryFlowCoordinator]
///   through [onAnswerEvaluated], keeping this provider UI-framework agnostic.
class QuizProvider extends ChangeNotifier {
  QuizProvider({QuizService? quizService})
      : _quizService = quizService ?? QuizService();

  final QuizService _quizService;

  QuizModel? _quiz;
  QuizState _state = QuizState.hidden;
  String? _selectedOption;
  int _shakeTrigger = 0;

  /// Called after each answer evaluation so the coordinator can trigger
  /// haptics, confetti, etc. without coupling logic into widgets.
  void Function(QuizAnswerResult result)? onAnswerEvaluated;

  QuizModel? get quiz => _quiz;
  QuizState get state => _state;
  String? get selectedOption => _selectedOption;
  int get shakeTrigger => _shakeTrigger;

  bool get isVisible =>
      _state == QuizState.visible ||
      _state == QuizState.wrong ||
      _state == QuizState.correct;

  bool get isAnswered => _state == QuizState.correct;
  bool get isWrong => _state == QuizState.wrong;

  /// Loads a [QuizModel] parsed from backend JSON.
  void loadQuiz(QuizModel quiz) {
    _quiz = quiz;
  }

  /// Reveals the quiz after TTS narration completes.
  void revealQuiz() {
    if (_quiz == null) return;
    _state = QuizState.visible;
    _selectedOption = null;
    notifyListeners();
  }

  /// Submits an option label (from [QuizModel.options]) for evaluation.
  void submitAnswer(String option) {
    final result = _quizService.evaluate(
      quiz: _quiz,
      selected: option,
      alreadyAnswered: _state == QuizState.correct,
    );

    onAnswerEvaluated?.call(result);

    switch (result.outcome) {
      case QuizAnswerOutcome.correct:
        _selectedOption = option;
        _state = QuizState.correct;
      case QuizAnswerOutcome.wrong:
        _selectedOption = option;
        _state = QuizState.wrong;
        _shakeTrigger++;
      case QuizAnswerOutcome.alreadyAnswered:
      case QuizAnswerOutcome.noQuizLoaded:
        return;
    }

    notifyListeners();
  }

  void clearWrongAnswer() {
    if (_state == QuizState.wrong) {
      _state = QuizState.visible;
      _selectedOption = null;
      notifyListeners();
    }
  }

  void reset() {
    _state = QuizState.hidden;
    _selectedOption = null;
    notifyListeners();
  }
}
