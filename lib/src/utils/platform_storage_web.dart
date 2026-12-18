import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';

@JS('localStorage.getItem')
external JSString? _lsGetItem(String key);

@JS('localStorage.setItem')
external void _lsSetItem(String key, String value);

@JS('localStorage.removeItem')
external void _lsRemoveItem(String key);

@JS('document.createElement')
external JSObject _createElement(String tag);

@JS('document.body.appendChild')
external void _appendToBody(JSObject node);

extension _AnchorElementExt on JSObject {
  external set href(String value);
  external set download(String value);
  external void click();
  external void remove();
}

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

Future<Uint8List?> readSavedArtworkFileBytes(String path) async => null;

Future<bool> saveImageToPhoneGallery({
  required Uint8List pngBytes,
  required String fileName,
}) async {
  try {
    final b64 = base64Encode(pngBytes);
    final anchor = _createElement('a')
      ..href = 'data:image/png;base64,$b64'
      ..download = fileName;
    _appendToBody(anchor);
    anchor.click();
    anchor.remove();
    return true;
  } catch (_) {
    return false;
  }
}

Future<bool> shareArtworkImage({
  required Uint8List pngBytes,
  required String fileName,
  required String title,
}) async =>
    saveImageToPhoneGallery(pngBytes: pngBytes, fileName: fileName);
