import 'package:flutter/foundation.dart';

import '../models/story_model.dart';
import '../repositories/story_repository.dart';

/// Loading lifecycle for the backend story payload.
enum StoryLoadState {
  loading,
  loaded,
  error,
}

/// Loads and exposes [StoryModel] from the repository.
///
/// Separation of concerns: this provider owns *data fetching* only.
/// TTS, quiz interaction, and success celebration live in their own providers.
class StoryDataProvider extends ChangeNotifier {
  StoryDataProvider(this._repository);

  final StoryRepository _repository;

  StoryLoadState _loadState = StoryLoadState.loading;
  StoryModel? _story;
  String? _loadError;

  StoryLoadState get loadState => _loadState;
  StoryModel? get story => _story;
  String? get loadError => _loadError;

  bool get isLoaded => _loadState == StoryLoadState.loaded && _story != null;

  /// Fetches story + embedded quiz JSON from the simulated backend.
  Future<void> loadStory() async {
    _loadState = StoryLoadState.loading;
    _loadError = null;
    notifyListeners();

    try {
      _story = await _repository.fetchStory();
      _loadState = StoryLoadState.loaded;
    } catch (e) {
      debugPrint('StoryDataProvider.loadStory error: $e');
      _loadState = StoryLoadState.error;
      _loadError = 'Could not load the story. Please try again.';
    }

    notifyListeners();
  }
}
