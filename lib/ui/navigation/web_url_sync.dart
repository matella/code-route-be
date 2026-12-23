import 'package:flutter/foundation.dart';

import 'web_url_sync_stub.dart'
    if (dart.library.js_interop) 'web_url_sync_web.dart'
    as impl;

/// Wasm-safe hash-based URL synchronization for the 5 top-level tabs.
///
/// Uses hash fragments (`#/`, `#/flashcards`, `#/exam`, `#/guide`, `#/progress`)
/// so GitHub Pages subpath hosting works without 404s and supports browser
/// Back/Forward navigation.
class WebUrlSync {
  WebUrlSync._();

  static const List<String> tabHashes = <String>[
    '#/',
    '#/flashcards',
    '#/exam',
    '#/guide',
    '#/progress',
  ];

  /// Maps a raw URL hash fragment (e.g. `#/guide`, `""`, `#`) to a tab index
  /// in `[0, tabHashes.length - 1]`, falling back to `0` for unknown values.
  static int indexFromHash(String? hash) {
    final normalized = _normalizeHash(hash);
    final index = tabHashes.indexOf(normalized);
    return index >= 0 ? index : 0;
  }

  /// Returns the canonical hash fragment for [index], or `#/` if out of bounds.
  static String hashForIndex(int index) {
    if (index < 0 || index >= tabHashes.length) {
      return tabHashes.first;
    }
    return tabHashes[index];
  }

  /// Returns the canonical route path (e.g. `/`, `/guide`) without leading `#`.
  static String routePathForIndex(int index) {
    final hash = hashForIndex(index);
    return hash.startsWith('#') ? hash.substring(1) : hash;
  }

  /// Reads the initial tab index from the current browser URL hash.
  ///
  /// Always returns `0` on non-web platforms.
  static int readInitialTabIndex() {
    return indexFromHash(impl.readCurrentHash());
  }

  /// Updates `window.location.hash` to match [tabIndex] when the normalized
  /// current hash differs.
  ///
  /// No-op on non-web platforms.
  static void pushTabHash(int tabIndex) {
    final targetHash = hashForIndex(tabIndex);
    final currentHash = _normalizeHash(impl.readCurrentHash());
    if (currentHash == targetHash) {
      return;
    }
    impl.writeCurrentHash(targetHash);
  }

  /// Subscribes to browser `hashchange` events and invokes [onTabChanged] with
  /// the resolved tab index.
  ///
  /// Returns an unsubscribe closure (a no-op on non-web platforms).
  static VoidCallback listenToHashChanges(ValueChanged<int> onTabChanged) {
    return impl.listenToRawHashChanges((String? hash) {
      onTabChanged(indexFromHash(hash));
    });
  }

  static String _normalizeHash(String? hash) {
    if (hash == null) {
      return tabHashes.first;
    }
    var normalized = hash.trim().toLowerCase();
    if (normalized.isEmpty || normalized == '#') {
      return tabHashes.first;
    }
    if (!normalized.startsWith('#')) {
      normalized = '#$normalized';
    }
    if (!normalized.startsWith('#/')) {
      normalized = '#/${normalized.substring(1)}';
    }
    final queryIndex = normalized.indexOf('?');
    if (queryIndex != -1) {
      normalized = normalized.substring(0, queryIndex);
    }
    while (normalized.length > 2 && normalized.endsWith('/')) {
      normalized = normalized.substring(0, normalized.length - 1);
    }
    return normalized;
  }
}
