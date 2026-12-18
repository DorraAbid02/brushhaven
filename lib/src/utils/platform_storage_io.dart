import 'dart:io';
import 'package:flutter/services.dart';

const MethodChannel _storageChannel = MethodChannel('com.coloring.app/storage');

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

Future<Uint8List?> readSavedArtworkFileBytes(String path) async {
  if (path.isEmpty) return null;
  try {
    final f = File(path);
    if (await f.exists()) return await f.readAsBytes();
  } catch (_) {}
  return null;
}

Future<bool> saveImageToPhoneGallery({
  required Uint8List pngBytes,
  required String fileName,
}) async {
  try {
    final ok = await _storageChannel.invokeMethod<bool>(
      'saveToPhoneGallery',
      {'bytes': pngBytes, 'fileName': fileName},
    );
    return ok ?? false;
  } catch (_) {
    return false;
  }
}

Future<bool> shareArtworkImage({
  required Uint8List pngBytes,
  required String fileName,
  required String title,
}) async {
  try {
    final ok = await _storageChannel.invokeMethod<bool>(
      'shareArtwork',
      {'bytes': pngBytes, 'fileName': fileName, 'title': title},
    );
    return ok ?? false;
  } catch (_) {
    return false;
  }
}
