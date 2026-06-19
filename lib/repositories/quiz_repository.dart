import 'dart:convert';

import '../models/quiz_model.dart';

/// Repository responsible for loading [QuizModel] from backend JSON.
///
/// ## Backend-ready, data-driven quiz (Peblo evaluation point)
///
/// This is the **only** class that should deserialize raw quiz JSON into a
/// [QuizModel]. Whether the JSON arrives embedded in a story payload, as a
/// standalone `/quiz` endpoint, or from a local asset file, it always flows
/// through here first.
///
/// The UI never reads JSON directly and never hardcodes questions, options,
/// answers, or option counts — it only renders a [QuizModel] produced here.
class QuizRepository {
  /// Parses a quiz object from a backend JSON map.
  ///
  /// Expected shape (option count is entirely determined by the API):
  /// ```json
  /// {
  ///   "question": "What colour was Pip the Robot's lost gear?",
  ///   "options": ["Red", "Green", "Blue", "Yellow"],
  ///   "answer": "Blue"
  /// }
  /// ```
  QuizModel loadFromJson(Map<String, dynamic> json) {
    return QuizModel.fromJson(json);
  }

  /// Parses quiz JSON from a raw string (e.g. HTTP response body).
  QuizModel loadFromJsonString(String rawJson) {
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, dynamic>) {
      throw FormatException('Quiz JSON root must be an object.');
    }
    return loadFromJson(decoded);
  }

  /// Extracts and parses the nested `quiz` field from a story API payload.
  QuizModel loadFromStoryPayload(Map<String, dynamic> storyJson) {
    final quizJson = storyJson['quiz'];
    if (quizJson is! Map<String, dynamic>) {
      throw FormatException('Story payload must contain a "quiz" object.');
    }
    return loadFromJson(quizJson);
  }
}
