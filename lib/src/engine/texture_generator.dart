import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:material_ui/material_ui.dart';
import '../models/coloring_models.dart';

/// Generates and caches tileable procedural texture shaders (`ui.ImageShader`).
class TextureCache {
  final Map<String, ui.Image> _tileImages = {};

  String _key(
    TexturePatternKind kind,
    Color foreground,
    Color background,
    double tileSize,
  ) =>
      '${kind.name}_${foreground.toARGB32()}_${background.toARGB32()}_${tileSize.round()}';

  Future<ui.Image> getTileImage(
    TexturePatternKind kind,
    Color foreground,
    Color background, {
    double tileSize = 64,
  }) async {
    final k = _key(kind, foreground, background, tileSize);
    final existing = _tileImages[k];
    if (existing != null) return existing;

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    paintTextureTile(
      canvas: canvas,
      size: Size(tileSize, tileSize),
      kind: kind,
      foreground: foreground,
      background: background,
    );
    final picture = recorder.endRecording();
    final img = await picture.toImage(tileSize.round(), tileSize.round());
    picture.dispose();
    _tileImages[k] = img;
    return img;
  }

  /// Synchronously returns an [ImageShader] if cached, or `null` while warming up.
  ui.ImageShader? getCachedShader(
    TexturePatternKind kind,
    Color foreground,
    Color background, {
    double tileSize = 64,
  }) {
    final img = _tileImages[_key(kind, foreground, background, tileSize)];
    if (img == null) return null;
    return ui.ImageShader(
      img,
      TileMode.repeated,
      TileMode.repeated,
      Float64List.fromList(<double>[
        1, 0, 0, 0,
        0, 1, 0, 0,
        0, 0, 1, 0,
        0, 0, 0, 1,
      ]),
    );
  }

  Future<ui.ImageShader> getOrBuildShader(
    TexturePatternKind kind,
    Color foreground,
    Color background, {
    double tileSize = 64,
  }) async {
    final img = await getTileImage(
      kind,
      foreground,
      background,
      tileSize: tileSize,
    );
    return ui.ImageShader(
      img,
      TileMode.repeated,
      TileMode.repeated,
      Float64List.fromList(<double>[
        1, 0, 0, 0,
        0, 1, 0, 0,
        0, 0, 1, 0,
        0, 0, 0, 1,
      ]),
    );
  }

  void dispose() {
    for (final img in _tileImages.values) {
      img.dispose();
    }
    _tileImages.clear();
  }

  /// Draws one seamless tile of [kind] inside [size].
  static void paintTextureTile({
    required Canvas canvas,
    required Size size,
    required TexturePatternKind kind,
    required Color foreground,
    required Color background,
  }) {
    final w = size.width;
    final h = size.height;

    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = background,
    );

    switch (kind) {
      case TexturePatternKind.canvasWeave:
        final warp = Paint()
          ..color = foreground.withValues(alpha: 0.72)
          ..strokeWidth = w * 0.09;
        final weft = Paint()
          ..color = Color.lerp(foreground, Colors.black, 0.12)!
              .withValues(alpha: 0.52)
          ..strokeWidth = h * 0.09;
        const step = 4;
        for (int i = 0; i < step; i++) {
          final x = (i + 0.5) * (w / step);
          canvas.drawLine(Offset(x, 0), Offset(x, h), warp);
          final y = (i + 0.5) * (h / step);
          canvas.drawLine(Offset(0, y), Offset(w, y), weft);
        }
        break;

      case TexturePatternKind.linen:
        final p1 = Paint()
          ..color = foreground.withValues(alpha: 0.55)
          ..strokeWidth = math.max(1.2, w * 0.045);
        final p2 = Paint()
          ..color = foreground.withValues(alpha: 0.35)
          ..strokeWidth = math.max(1.0, w * 0.03);
        const lines = 6;
        for (int i = 0; i < lines; i++) {
          final pos = (i + 0.5) * (w / lines);
          canvas.drawLine(Offset(pos, 0), Offset(pos, h), p1);
          canvas.drawLine(Offset(0, pos), Offset(w, pos), p2);
        }
        break;

      case TexturePatternKind.polkaDots:
        final dotPaint = Paint()..color = foreground;
        final r = w * 0.14;
        for (final pt in [
          Offset(w * 0.25, h * 0.25),
          Offset(w * 0.75, h * 0.75),
        ]) {
          canvas.drawCircle(pt, r, dotPaint);
        }
        final smallDot = Paint()..color = foreground.withValues(alpha: 0.55);
        for (final pt in [
          Offset(w * 0.75, h * 0.25),
          Offset(w * 0.25, h * 0.75),
        ]) {
          canvas.drawCircle(pt, r * 0.62, smallDot);
        }
        break;

      case TexturePatternKind.diagonalStripes:
        final stripe = Paint()
          ..color = foreground
          ..strokeWidth = w * 0.19;
        for (double offset = -w; offset <= w * 2; offset += w * 0.5) {
          canvas.drawLine(
            Offset(offset, 0),
            Offset(offset - h, h),
            stripe,
          );
        }
        break;

      case TexturePatternKind.crosshatch:
        final hatch = Paint()
          ..color = foreground.withValues(alpha: 0.72)
          ..strokeWidth = math.max(1.2, w * 0.045);
        final step = w * 0.25;
        for (double o = -w; o <= w * 2; o += step) {
          canvas.drawLine(Offset(o, 0), Offset(o - h, h), hatch);
          canvas.drawLine(Offset(o, 0), Offset(o + h, h), hatch);
        }
        break;

      case TexturePatternKind.terrazzo:
        final chips = [
          (
            [
              Offset(w * 0.12, h * 0.18),
              Offset(w * 0.34, h * 0.10),
              Offset(w * 0.28, h * 0.36),
            ],
            foreground,
          ),
          (
            [
              Offset(w * 0.62, h * 0.16),
              Offset(w * 0.86, h * 0.24),
              Offset(w * 0.74, h * 0.44),
              Offset(w * 0.56, h * 0.34),
            ],
            Color.lerp(foreground, const Color(0xFFE9C46A), 0.55)!,
          ),
          (
            [
              Offset(w * 0.18, h * 0.68),
              Offset(w * 0.44, h * 0.60),
              Offset(w * 0.38, h * 0.88),
            ],
            Color.lerp(foreground, const Color(0xFF2A9D8F), 0.55)!,
          ),
          (
            [
              Offset(w * 0.66, h * 0.66),
              Offset(w * 0.90, h * 0.72),
              Offset(w * 0.78, h * 0.92),
            ],
            Color.lerp(foreground, Colors.black, 0.25)!,
          ),
        ];
        for (final (pts, c) in chips) {
          final p = Path()..moveTo(pts.first.dx, pts.first.dy);
          for (int i = 1; i < pts.length; i++) {
            p.lineTo(pts[i].dx, pts[i].dy);
          }
          p.close();
          canvas.drawPath(p, Paint()..color = c);
        }
        break;
    }
  }
}
