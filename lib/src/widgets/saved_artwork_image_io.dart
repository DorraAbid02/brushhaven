import 'dart:io';
import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';

Widget buildSavedArtworkImage({
  required String imagePath,
  required Uint8List? memoryBytes,
  required BoxFit fit,
  required Widget Function(BuildContext context) fallbackBuilder,
  int? cacheWidth = 420,
}) {
  if (memoryBytes != null) {
    return Image.memory(
      memoryBytes,
      fit: fit,
      cacheWidth: cacheWidth,
      errorBuilder: (ctx, _, _) => fallbackBuilder(ctx),
    );
  }
  if (imagePath.isEmpty) {
    return Builder(builder: fallbackBuilder);
  }
  return Image.file(
    File(imagePath),
    fit: fit,
    cacheWidth: cacheWidth,
    errorBuilder: (ctx, _, _) => fallbackBuilder(ctx),
  );
}
