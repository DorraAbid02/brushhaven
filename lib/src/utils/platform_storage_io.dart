import 'dart:io';
import 'dart:typed_data';

Future<String?> readWebStorageString(String key) async => null;

Future<void> writeWebStorageString(String key, String value) async {}

Future<void> removeWebStorageKey(String key) async {}

Future<String> saveGalleryImageFile({
  required String filesDirPath,
  required String id,
  required Uint8List pngBytes,
}) async {
  if (filesDirPath.isEmpty) return '';
  try {
    final galleryDir = Directory('$filesDirPath/gallery');
    if (!await galleryDir.exists()) {
      await galleryDir.create(recursive: true);
    }
    final file = File('${galleryDir.path}/$id.png');
    await file.writeAsBytes(pngBytes, flush: true);
    return file.path;
  } catch (_) {
    return '';
  }
}

Future<void> deleteGalleryImageFile(String path) async {
  if (path.isEmpty) return;
  try {
    final f = File(path);
    if (await f.exists()) await f.delete();
  } catch (_) {}
}
