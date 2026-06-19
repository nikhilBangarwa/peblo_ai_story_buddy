import 'package:flutter/foundation.dart';

/// Celebration and success-screen state after a correct quiz answer.
class SuccessProvider extends ChangeNotifier {
  bool _isVisible = false;
  bool _isHappyBuddy = false;
  bool _showConfetti = false;

  bool get isVisible => _isVisible;
  bool get isHappyBuddy => _isHappyBuddy;
  bool get showConfetti => _showConfetti;

  /// Triggers success UI: happy buddy, confetti, and success card.
  void celebrate() {
    _isVisible = true;
    _isHappyBuddy = true;
    _showConfetti = true;
    notifyListeners();
  }

  void confettiFinished() {
    if (_showConfetti) {
      _showConfetti = false;
      notifyListeners();
    }
  }

  void reset() {
    _isVisible = false;
    _isHappyBuddy = false;
    _showConfetti = false;
    notifyListeners();
  }
}
