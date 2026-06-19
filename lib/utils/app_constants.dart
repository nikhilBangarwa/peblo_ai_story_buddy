/// UI-only constants — no story or quiz data lives here.
///
/// All narrative and quiz content is fetched from the backend via
/// [StoryRepository] and mapped to [StoryModel] / [QuizModel].
class AppConstants {
  AppConstants._();

  static const String appTitle = 'Peblo AI Story Buddy';
  static const String appSubtitle = 'Your friendly story companion';

  /// Default success copy when the API omits optional success fields.
  static const String defaultSuccessMessage = 'Great Job! You got it right!';
  static const String defaultSuccessSubtitle = 'Pip is so happy you remembered!';

  /// Quiz interaction feedback — UI chrome, not quiz data.
  static const String wrongAnswerMessage = 'Oops! Try Again';
  static const String quizSectionTitle = 'Story Quiz!';
}
