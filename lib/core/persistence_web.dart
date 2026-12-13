import 'dart:js_interop';

import 'package:web/web.dart';

/// Asks the browser not to evict this site's data. It may refuse.
Future<bool> requestPersistentStorage() async {
  try {
    return (await window.navigator.storage.persist().toDart).toDart;
  } catch (_) {
    return false;
  }
}
