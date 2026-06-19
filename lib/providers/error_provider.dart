import 'package:flutter/foundation.dart';

/// Centralized application error state for user-visible error banners.
class ErrorProvider extends ChangeNotifier {
  String? _message;
  ErrorSource? _source;

  String? get message => _message;
  ErrorSource? get source => _source;
  bool get hasError => _message != null;

  void setError(String message, {ErrorSource source = ErrorSource.general}) {
    _message = message;
    _source = source;
    notifyListeners();
  }

  void clearError({ErrorSource? source}) {
    if (source != null && _source != source) return;
    _message = null;
    _source = null;
    notifyListeners();
  }
}

enum ErrorSource {
  general,
  tts,
  storyLoad,
}
