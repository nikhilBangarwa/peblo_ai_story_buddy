import 'dart:convert';

/// Simulates a real backend REST API that returns story + quiz JSON.
///
/// In production this would be an HTTP client (`http` / `dio`) calling
/// something like `GET /api/v1/stories/{id}`. The mock payload below
/// mirrors that response contract so swapping in a live API only requires
/// changing this service — models, repository, providers, and UI stay the same.
abstract class StoryApiService {
  Future<Map<String, dynamic>> fetchStoryPayload();
}

class MockStoryApiService implements StoryApiService {
  /// Mock network latency so loading states can be tested realistically.
  MockStoryApiService({this.networkDelay = const Duration(milliseconds: 400)});

  final Duration networkDelay;

  /// Simulated API response body — the single source of truth for story data.
  /// UI layers must never duplicate these values.
  static const String _mockApiResponse = '''
{
  "id": "pip-whispering-woods",
  "title": "Pip's Adventure",
  "content": "Once upon a time, a clever little robot named Pip lost his shiny blue gear in the Whispering Woods. The trees whispered clues, fireflies lit the path, and Pip rolled bravely forward. With a twinkle and a click, he found his gear sparkling beside a mossy stone. Pip cheered, fixed his gear, and rolled home under a sky full of stars. The end.",
  "successMessage": "Great Job! You got it right!",
  "successSubtitle": "Pip is so happy you remembered!",
  "quiz": {
    "question": "What colour was Pip the Robot's lost gear?",
    "options": ["Red", "Green", "Blue", "Yellow"],
    "answer": "Blue"
  }
}
''';

  @override
  Future<Map<String, dynamic>> fetchStoryPayload() async {
    await Future<void>.delayed(networkDelay);
    return jsonDecode(_mockApiResponse) as Map<String, dynamic>;
  }
}
