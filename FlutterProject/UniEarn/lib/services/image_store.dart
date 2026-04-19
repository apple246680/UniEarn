import 'dart:typed_data';

/// In-memory image bytes keyed by a stable string (e.g. `avatar_{userId}`,
/// `studentId_{userId}`, `message_{messageId}`). URL fields that begin with
/// `local://` look up bytes here; the scheme lets the same string field hold
/// either a future remote URL or a local picker result.
class ImageStore {
  ImageStore._();
  static final Map<String, Uint8List> _store = {};

  static const String scheme = 'local://';

  static String keyFor(String url) {
    return url.startsWith(scheme) ? url.substring(scheme.length) : url;
  }

  static String urlFor(String key) => '$scheme$key';

  static void put(String key, Uint8List bytes) {
    _store[key] = bytes;
  }

  static Uint8List? get(String urlOrKey) {
    final k = keyFor(urlOrKey);
    return _store[k];
  }

  static bool has(String urlOrKey) => get(urlOrKey) != null;

  static void remove(String urlOrKey) {
    _store.remove(keyFor(urlOrKey));
  }
}
