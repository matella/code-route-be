import '../data/models/question.dart';
import 'tts_service_stub.dart'
    if (dart.library.js_interop) 'tts_service_web.dart'
    as impl;

/// Cross-platform text-to-speech service using Web Speech API on web and a
/// native platform channel on Android/iOS.
class TtsService {
  const TtsService();

  static String langTagFor(AppLocale locale) => switch (locale) {
    AppLocale.fr => 'fr-BE',
    AppLocale.nl => 'nl-BE',
    AppLocale.de => 'de-BE',
  };

  Future<void> speak(String text, AppLocale locale) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      return;
    }
    await impl.speakText(trimmed, langTagFor(locale));
  }

  Future<void> stop() => impl.stopSpeaking();
}
