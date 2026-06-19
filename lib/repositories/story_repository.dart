import '../models/story_model.dart';
import '../repositories/quiz_repository.dart';
import '../services/story_api_service.dart';

/// Repository layer — converts raw API JSON into typed domain models.
///
/// Quiz JSON is parsed exclusively through [QuizRepository] so the data-driven
/// pipeline has a single, testable entry point.
class StoryRepository {
  StoryRepository(
    this._apiService, {
    QuizRepository? quizRepository,
  }) : _quizRepository = quizRepository ?? QuizRepository();

  final StoryApiService _apiService;
  final QuizRepository _quizRepository;

  /// Fetches and parses the current story session from the backend.
  Future<StoryModel> fetchStory() async {
    final payload = await _apiService.fetchStoryPayload();
    final quiz = _quizRepository.loadFromStoryPayload(payload);
    return StoryModel.fromPayload(payload, quiz: quiz);
  }
}
