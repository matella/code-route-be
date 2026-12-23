import 'dart:js_interop';

import 'package:flutter/foundation.dart';

@JS('window')
external _JSWindow get _window;

extension type _JSWindow(JSObject _) implements JSObject {
  external _JSLocation get location;
  external void addEventListener(String type, JSFunction listener);
  external void removeEventListener(String type, JSFunction listener);
}

extension type _JSLocation(JSObject _) implements JSObject {
  external String get hash;
  external set hash(String value);
}

/// Reads `window.location.hash` via `dart:js_interop`.
String? readCurrentHash() => _window.location.hash;

/// Updates `window.location.hash` via `dart:js_interop`.
void writeCurrentHash(String hash) {
  _window.location.hash = hash;
}

/// Attaches a `hashchange` listener to `window` and returns an unsubscribe
/// closure that removes the exact JS listener reference.
VoidCallback listenToRawHashChanges(ValueChanged<String?> onHashChanged) {
  void handleHashChange(JSAny? event) {
    onHashChanged(_window.location.hash);
  }

  final JSFunction jsListener = handleHashChange.toJS;
  _window.addEventListener('hashchange', jsListener);

  var disposed = false;
  return () {
    if (disposed) {
      return;
    }
    disposed = true;
    _window.removeEventListener('hashchange', jsListener);
  };
}
