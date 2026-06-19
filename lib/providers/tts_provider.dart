import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

import 'error_provider.dart';

/// Text-to-speech lifecycle states.
enum TtsState {
  idle,
  loading,
  speaking,
  completed,
  error,
}

/// Manages TTS narration only — no quiz or success logic here.
class TtsProvider extends ChangeNotifier {
  TtsProvider({required ErrorProvider errorProvider})
      : _errorProvider = errorProvider {
    _initTts();
  }

  final FlutterTts _tts = FlutterTts();
  final ErrorProvider _errorProvider;

  TtsState _state = TtsState.idle;
  VoidCallback? onCompleted;

  TtsState get state => _state;

  bool get isButtonDisabled =>
      _state == TtsState.loading || _state == TtsState.speaking;

  Future<void> _initTts() async {
    try {
      await _tts.setLanguage('en-US');
      await _tts.setSpeechRate(0.45);
      await _tts.setPitch(1.1);
      await _tts.setVolume(1.0);

      _tts.setStartHandler(() {
        _state = TtsState.speaking;
        notifyListeners();
      });

      _tts.setCompletionHandler(() {
        _state = TtsState.completed;
        notifyListeners();
        onCompleted?.call();
      });

      _tts.setCancelHandler(() {
        if (_state == TtsState.speaking) {
          _state = TtsState.idle;
          notifyListeners();
        }
      });

      _tts.setErrorHandler((message) {
        _state = TtsState.error;
        _errorProvider.setError(
          message ?? 'Unable to play the story right now.',
          source: ErrorSource.tts,
        );
        notifyListeners();
      });
    } catch (e) {
      debugPrint('TtsProvider init error: $e');
      _state = TtsState.error;
      _errorProvider.setError(
        'Unable to prepare the storyteller.',
        source: ErrorSource.tts,
      );
      notifyListeners();
    }
  }

  /// Narrates [text]. Shows loading while the engine prepares audio.
  Future<void> readStory(String text) async {
    if (isButtonDisabled) return;

    _errorProvider.clearError(source: ErrorSource.tts);
    _state = TtsState.loading;
    notifyListeners();

    try {
      await _tts.stop();
      final result = await _tts.speak(text);

      if (result == 0 && _state == TtsState.loading) {
        _state = TtsState.speaking;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('TtsProvider speak error: $e');
      _state = TtsState.error;
      _errorProvider.setError(
        'Oops! The story could not be read aloud. Please try again.',
        source: ErrorSource.tts,
      );
      notifyListeners();
    }
  }

  Future<void> stop() => _tts.stop();

  Future<void> reset() async {
    await _tts.stop();
    _state = TtsState.idle;
    _errorProvider.clearError(source: ErrorSource.tts);
    notifyListeners();
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }
}
