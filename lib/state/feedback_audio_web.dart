import 'dart:js_interop';
import 'dart:js_interop_unsafe';

JSObject? _audioContext;

JSObject? _getAudioContext() {
  if (_audioContext != null) {
    return _audioContext;
  }
  try {
    final ctor =
        globalContext.getProperty<JSAny?>('AudioContext'.toJS) ??
        globalContext.getProperty<JSAny?>('webkitAudioContext'.toJS);
    if (ctor == null || !ctor.isA<JSFunction>()) {
      return null;
    }
    _audioContext = (ctor as JSFunction).callAsConstructor<JSObject>();
    return _audioContext;
  } catch (_) {
    return null;
  }
}

void _playTone({
  required double startFreq,
  required double endFreq,
  required double durationSec,
  required double peakGain,
}) {
  try {
    final ctx = _getAudioContext();
    if (ctx == null) {
      return;
    }
    final state = ctx.getProperty<JSString?>('state'.toJS)?.toDart;
    if (state == 'suspended') {
      ctx.callMethod<JSAny?>('resume'.toJS);
    }

    final now = ctx.getProperty<JSNumber>('currentTime'.toJS).toDartDouble;
    final oscillator = ctx.callMethod<JSObject>('createOscillator'.toJS);
    final gain = ctx.callMethod<JSObject>('createGain'.toJS);
    final destination = ctx.getProperty<JSObject>('destination'.toJS);

    oscillator.setProperty('type'.toJS, 'sine'.toJS);
    final frequency = oscillator.getProperty<JSObject>('frequency'.toJS);
    frequency.callMethod<JSAny?>(
      'setValueAtTime'.toJS,
      startFreq.toJS,
      now.toJS,
    );
    if (endFreq != startFreq) {
      frequency.callMethod<JSAny?>(
        'exponentialRampToValueAtTime'.toJS,
        endFreq.toJS,
        (now + durationSec).toJS,
      );
    }

    final gainParam = gain.getProperty<JSObject>('gain'.toJS);
    gainParam.callMethod<JSAny?>('setValueAtTime'.toJS, 0.0001.toJS, now.toJS);
    gainParam.callMethod<JSAny?>(
      'linearRampToValueAtTime'.toJS,
      peakGain.toJS,
      (now + 0.012).toJS,
    );
    gainParam.callMethod<JSAny?>(
      'exponentialRampToValueAtTime'.toJS,
      0.0001.toJS,
      (now + durationSec).toJS,
    );

    oscillator.callMethod<JSAny?>('connect'.toJS, gain);
    gain.callMethod<JSAny?>('connect'.toJS, destination);
    oscillator.callMethod<JSAny?>('start'.toJS, now.toJS);
    oscillator.callMethod<JSAny?>('stop'.toJS, (now + durationSec + 0.02).toJS);
  } catch (_) {
    // Safely ignore Web Audio errors (autoplay restrictions, missing API).
  }
}

Future<void> playCorrectTone() async {
  _playTone(startFreq: 523.0, endFreq: 659.0, durationSec: 0.16, peakGain: 0.08);
}

Future<void> playWrongTone() async {
  _playTone(startFreq: 190.0, endFreq: 150.0, durationSec: 0.16, peakGain: 0.08);
}

Future<void> playTickTone() async {
  _playTone(startFreq: 880.0, endFreq: 880.0, durationSec: 0.045, peakGain: 0.06);
}
