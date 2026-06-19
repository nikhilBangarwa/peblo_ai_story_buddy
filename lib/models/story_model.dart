import 'quiz_model.dart';

/// Complete story session payload from the backend API.
///
/// Bundles narrative content with its companion quiz so the UI layer
/// consumes a single [StoryModel] instead of scattered string constants.
class StoryModel {
  const StoryModel({
    required this.id,
    required this.title,
    required this.content,
    required this.quiz,
    this.successMessage,
    this.successSubtitle,
  });

  final String id;
  final String title;
  final String content;

  /// Data-driven quiz — parsed from backend JSON by [QuizRepository].
  final QuizModel quiz;

  final String? successMessage;
  final String? successSubtitle;

  /// Builds a [StoryModel] from API fields with a pre-parsed [quiz].
  ///
  /// The quiz is parsed separately via [QuizRepository] to keep JSON
  /// deserialization in the repository layer (clean architecture).
  factory StoryModel.fromPayload(
    Map<String, dynamic> json, {
    required QuizModel quiz,
  }) {
    return StoryModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      content: json['content'] as String? ?? '',
      quiz: quiz,
      successMessage: json['successMessage'] as String?,
      successSubtitle: json['successSubtitle'] as String?,
    );
  }

  /// Convenience factory when quiz is nested and parsed in one step.
  factory StoryModel.fromJson(Map<String, dynamic> json) {
    final quizJson = json['quiz'];
    if (quizJson is! Map<String, dynamic>) {
      throw FormatException('Story JSON must contain a "quiz" object.');
    }
    return StoryModel.fromPayload(
      json,
      quiz: QuizModel.fromJson(quizJson),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'content': content,
        'quiz': quiz.toJson(),
        if (successMessage != null) 'successMessage': successMessage,
        if (successSubtitle != null) 'successSubtitle': successSubtitle,
      };
}
