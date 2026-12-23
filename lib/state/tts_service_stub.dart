import 'package:flutter/services.dart';

const MethodChannel _channel = MethodChannel('be.coderoute.quiz/tts');

Future<void> speakText(String text, String langTag) async {
  try {
    await _channel.invokeMethod<void>('speak', <String, String>{
      'text': text,
      'lang': langTag,
    });
  } on MissingPluginException {
    // Ignore when native TTS bridge is unavailable (e.g., tests or desktop).
  } on PlatformException {
    // Ignore platform TTS errors.
  } catch (_) {
    // Ignore unexpected TTS errors.
  }
}

Future<void> stopSpeaking() async {
  try {
    await _channel.invokeMethod<void>('stop');
  } on MissingPluginException {
    // Ignore when native TTS bridge is unavailable.
  } on PlatformException {
    // Ignore platform TTS errors.
  } catch (_) {
    // Ignore unexpected TTS errors.
  }
}
