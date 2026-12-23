import 'package:flutter/foundation.dart';

/// Non-web stub returning no hash.
String? readCurrentHash() => null;

/// Non-web stub ignoring hash updates.
void writeCurrentHash(String hash) {}

/// Non-web stub returning a no-op unsubscribe closure.
VoidCallback listenToRawHashChanges(ValueChanged<String?> onHashChanged) {
  return _noOp;
}

void _noOp() {}
