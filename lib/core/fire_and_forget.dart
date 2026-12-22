import 'dart:async';

import 'package:flutter/foundation.dart';

/// Starts a Firestore write without waiting for the server.
///
/// Firestore applies writes to the local cache immediately, but their
/// futures complete only after the server acknowledges them, which never
/// happens offline. The UI therefore must not await them.
void fireAndForget(Future<void> write) {
  unawaited(write.catchError((Object e, StackTrace s) {
    debugPrint('Write failed: $e\n$s');
  }));
}
