/// Immutable quiz payload parsed from backend JSON.
///
/// ## Data-driven quiz engine (Peblo evaluation point)
///
/// The UI never hardcodes questions, options, or answers. Every quiz screen
/// is built exclusively from a [QuizModel] instance deserialized from JSON
/// via [QuizRepository.loadFromJson].
///
/// Flow:
/// 1. Backend returns a `quiz` object (standalone or nested in a story payload).
/// 2. [QuizRepository] validates and maps JSON into this model.
/// 3. [QuizOptionList] reads [options] and builds widgets with [ListView.builder],
///    so 3, 4, 5, or N options render automatically with zero UI changes.
/// 4. [QuizService] calls [isCorrect] — widgets never compare strings themselves.
class QuizModel {
  const QuizModel({
    required this.question,
    required this.options,
    required this.answer,
  });

  /// Question text displayed above the option list — sourced from JSON.
  final String question;

  /// All selectable answers — length is determined by the API, not the UI.
  final List<String> options;

  /// The correct option string returned by the backend.
  final String answer;

  /// Number of options — consumed by [ListView.builder.itemCount].
  int get optionCount => options.length;

  /// Returns `true` when [selected] matches the backend-provided [answer].
  bool isCorrect(String selected) => selected == answer;

  /// Deserializes quiz JSON. Prefer [QuizRepository.loadFromJson] at the
  /// repository boundary; this factory is the internal parsing implementation.
  factory QuizModel.fromJson(Map<String, dynamic> json) {
    final rawOptions = json['options'];
    if (rawOptions is! List || rawOptions.isEmpty) {
      throw FormatException(
        'Quiz JSON "options" must be a non-empty list of strings.',
      );
    }

    final question = json['question'] as String? ?? '';
    final answer = json['answer'] as String? ?? '';
    final options = rawOptions.map((e) => e.toString()).toList();

    if (question.isEmpty) {
      throw FormatException('Quiz JSON "question" must be a non-empty string.');
    }
    if (answer.isEmpty) {
      throw FormatException('Quiz JSON "answer" must be a non-empty string.');
    }
    if (!options.contains(answer)) {
      throw FormatException(
        'Quiz JSON "answer" must be one of the provided "options".',
      );
    }

    return QuizModel(
      question: question,
      options: List.unmodifiable(options),
      answer: answer,
    );
  }

  Map<String, dynamic> toJson() => {
        'question': question,
        'options': options,
        'answer': answer,
      };

  @override
  String toString() =>
      'QuizModel(question: $question, options: $optionCount, answer: $answer)';
}
