import 'package:flutter/services.dart';

/// Delivers optional tactile feedback while safely swallowing web or headless platform errors.
class FeedbackService {
  const FeedbackService();

  Future<void> playCorrect({required bool enabled}) async {
    if (!enabled) {
      return;
    }
    try {
      await HapticFeedback.lightImpact();
    } catch (_) {
      // Ignore platform/web/headless haptic errors.
    }
  }

  Future<void> playWrong({required bool enabled}) async {
    if (!enabled) {
      return;
    }
    try {
      await HapticFeedback.heavyImpact();
    } catch (_) {
      // Ignore platform/web/headless haptic errors.
    }
  }

  Future<void> playTick({required bool enabled}) async {
    if (!enabled) {
      return;
    }
    try {
      await HapticFeedback.selectionClick();
    } catch (_) {
      // Ignore platform/web/headless haptic errors.
    }
  }
}
