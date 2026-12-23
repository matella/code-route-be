import 'dart:js_interop';
import 'dart:js_interop_unsafe';

JSObject? _getSpeechSynthesis() {
  final synth = globalContext.getProperty<JSAny?>('speechSynthesis'.toJS);
  if (synth == null || !synth.isA<JSObject>()) {
    return null;
  }
  return synth as JSObject;
}

Future<void> speakText(String text, String langTag) async {
  try {
    final synth = _getSpeechSynthesis();
    if (synth == null) {
      return;
    }
    final utteranceCtor = globalContext.getProperty<JSAny?>(
      'SpeechSynthesisUtterance'.toJS,
    );
    if (utteranceCtor == null || !utteranceCtor.isA<JSFunction>()) {
      return;
    }
    synth.callMethod<JSAny?>('cancel'.toJS);
    final utterance = (utteranceCtor as JSFunction).callAsConstructor<JSObject>(
      text.toJS,
    );
    utterance.setProperty('lang'.toJS, langTag.toJS);
    synth.callMethod<JSAny?>('speak'.toJS, utterance);
  } catch (_) {
    // Safely ignore Web Speech API errors.
  }
}

Future<void> stopSpeaking() async {
  try {
    final synth = _getSpeechSynthesis();
    if (synth == null) {
      return;
    }
    synth.callMethod<JSAny?>('cancel'.toJS);
  } catch (_) {
    // Safely ignore Web Speech API errors.
  }
}
