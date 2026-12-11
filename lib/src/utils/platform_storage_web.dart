import 'dart:js_interop';
import 'dart:typed_data';

@JS('localStorage.getItem')
external JSString? _lsGetItem(String key);

@JS('localStorage.setItem')
external void _lsSetItem(String key, String value);

@JS('localStorage.removeItem')
external void _lsRemoveItem(String key);

Future<String?> readWebStorageString(String key) async {
  try {
    return _lsGetItem(key)?.toDart;
  } catch (_) {
    return null;
  }
}

Future<void> writeWebStorageString(String key, String value) async {
  try {
    _lsSetItem(key, value);
  } catch (_) {}
}

Future<void> removeWebStorageKey(String key) async {
  try {
    _lsRemoveItem(key);
  } catch (_) {}
}

Future<String> saveGalleryImageFile({
  required String filesDirPath,
  required String id,
  required Uint8List pngBytes,
}) async =>
    '';

Future<void> deleteGalleryImageFile(String path) async {}
