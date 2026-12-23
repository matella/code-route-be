import 'package:flutter/services.dart';

import 'feedback_audio_stub.dart'
    if (dart.library.js_interop) 'feedback_audio_web.dart'
    as audio;

/// Delivers optional tactile and subtle Web Audio feedback while safely
/// swallowing web or headless platform errors.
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
    try {
      await audio.playCorrectTone();
    } catch (_) {
      // Ignore audio synthesis errors.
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
    try {
      await audio.playWrongTone();
    } catch (_) {
      // Ignore audio synthesis errors.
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
    try {
      await audio.playTickTone();
    } catch (_) {
      // Ignore audio synthesis errors.
    }
  }
}
