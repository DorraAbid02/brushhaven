import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:material_ui/material_ui.dart';
import '../../theme/art_desk_theme.dart';

/// Shared helper to paint subtle paper grain and 1-tap finishing overlays
/// both live in the coloring canvas stack and during high-res PNG export.
class PaperAndEffectsHelper {
  const PaperAndEffectsHelper._();

  static void paintPaperTexture(
    Canvas canvas,
    Size size,
    PaperTextureKind kind, {
    bool isDarkBackdrop = false,
  }) {
    if (kind == PaperTextureKind.smooth) return;
    final rng = math.Random(kind == PaperTextureKind.coldPress ? 421 : 733);
    final isGrain = kind == PaperTextureKind.canvasGrain;
    final dotCount = isGrain ? 1600 : 1100;
    final darkInk = isDarkBackdrop
        ? const Color(0xFF000000).withValues(alpha: isGrain ? 0.045 : 0.03)
        : const Color(0xFF8A7A68).withValues(alpha: isGrain ? 0.055 : 0.042);
    final lightInk = const Color(0xFFFFFFFF)
        .withValues(alpha: isGrain ? 0.16 : 0.22);

    final darkPaint = Paint()..color = darkInk;
    final lightPaint = Paint()..color = lightInk;

    for (var i = 0; i < dotCount; i++) {
      final x = rng.nextDouble() * size.width;
      final y = rng.nextDouble() * size.height;
      final r = (rng.nextDouble() * (isGrain ? 1.8 : 2.6)) + 0.6;
      canvas.drawCircle(
        Offset(x, y),
        r,
        i.isEven ? darkPaint : lightPaint,
      );
    }

    if (isGrain) {
      final weavePaint = Paint()
        ..color = const Color(0xFF7A6A58).withValues(alpha: 0.032)
        ..strokeWidth = 1.0;
      const step = 12.0;
      for (double x = 0; x < size.width; x += step) {
        canvas.drawLine(Offset(x, 0), Offset(x, size.height), weavePaint);
      }
      for (double y = 0; y < size.height; y += step) {
        canvas.drawLine(Offset(0, y), Offset(size.width, y), weavePaint);
      }
    }
  }

  static void paintFinishingEffect(
    Canvas canvas,
    Size size,
    FinishingEffectKind effect,
    double intensity,
  ) {
    if (effect == FinishingEffectKind.none || intensity <= 0.01) return;
    final t = intensity.clamp(0.0, 1.0);
    final rect = Offset.zero & size;

    switch (effect) {
      case FinishingEffectKind.none:
        break;
      case FinishingEffectKind.goldenHourGlow:
        final glowPaint = Paint()
          ..shader = RadialGradient(
            center: const Alignment(0.55, -0.65),
            radius: 1.35,
            colors: [
              const Color(0xFFFFD166).withValues(alpha: 0.28 * t),
              const Color(0xFFF48C42).withValues(alpha: 0.15 * t),
              const Color(0xFF5A3E2B).withValues(alpha: 0.08 * t),
            ],
            stops: const [0.0, 0.55, 1.0],
          ).createShader(rect);
        canvas.drawRect(rect, glowPaint);
        break;
      case FinishingEffectKind.softPaperGrain:
        final rng = math.Random(909);
        final darkPaint = Paint()
          ..color = const Color(0xFF3E352B).withValues(alpha: 0.075 * t);
        final warmPaint = Paint()
          ..color = const Color(0xFFFFF8EC).withValues(alpha: 0.14 * t);
        for (var i = 0; i < 1800; i++) {
          final x = rng.nextDouble() * size.width;
          final y = rng.nextDouble() * size.height;
          final r = 0.7 + rng.nextDouble() * 1.4;
          canvas.drawCircle(Offset(x, y), r, i.isEven ? darkPaint : warmPaint);
        }
        break;
      case FinishingEffectKind.sparkleGlitter:
        final rng = math.Random(515);
        for (var i = 0; i < 95; i++) {
          final cx = rng.nextDouble() * size.width;
          final cy = rng.nextDouble() * size.height;
          final arm = (4.0 + rng.nextDouble() * 8.0) * (0.55 + 0.45 * t);
          final color = i % 3 == 0
              ? const Color(0xFFFFF5B8)
              : (i % 3 == 1
                  ? const Color(0xFFFFFFFF)
                  : const Color(0xFFFFC8E2));
          final p = Paint()
            ..color = color.withValues(alpha: (0.45 + 0.45 * rng.nextDouble()) * t)
            ..strokeWidth = 1.4
            ..strokeCap = StrokeCap.round;
          canvas.drawLine(Offset(cx - arm, cy), Offset(cx + arm, cy), p);
          canvas.drawLine(Offset(cx, cy - arm), Offset(cx, cy + arm), p);
          canvas.drawCircle(Offset(cx, cy), arm * 0.28, p);
        }
        break;
      case FinishingEffectKind.vintageVignette:
        final vignettePaint = Paint()
          ..shader = RadialGradient(
            center: Alignment.center,
            radius: 0.92,
            colors: [
              const Color(0xFFF3E5C8).withValues(alpha: 0.07 * t),
              const Color(0xFF9C7A4C).withValues(alpha: 0.14 * t),
              const Color(0xFF2B1E14).withValues(alpha: 0.36 * t),
            ],
            stops: const [0.35, 0.78, 1.0],
          ).createShader(rect);
        canvas.drawRect(rect, vignettePaint);
        break;
    }
  }
}

class PaperTexturePainter extends CustomPainter {
  const PaperTexturePainter({required this.kind});
  final PaperTextureKind kind;

  @override
  void paint(Canvas canvas, Size size) {
    PaperAndEffectsHelper.paintPaperTexture(canvas, size, kind);
  }

  @override
  bool shouldRepaint(covariant PaperTexturePainter oldDelegate) =>
      oldDelegate.kind != kind;
}

class FinishingEffectPainter extends CustomPainter {
  const FinishingEffectPainter({
    required this.effect,
    required this.intensity,
  });

  final FinishingEffectKind effect;
  final double intensity;

  @override
  void paint(Canvas canvas, Size size) {
    PaperAndEffectsHelper.paintFinishingEffect(canvas, size, effect, intensity);
  }

  @override
  bool shouldRepaint(covariant FinishingEffectPainter oldDelegate) =>
      oldDelegate.effect != effect || oldDelegate.intensity != intensity;
}

/// Renders a soft transparency checkerboard behind die-cut sticker art
/// so users clearly see the transparent edges while coloring or exporting.
class TransparencyCheckerboardPainter extends CustomPainter {
  const TransparencyCheckerboardPainter({
    this.cellSize = 14.0,
    this.lightColor = const Color(0xFFF3F5F8),
    this.darkColor = const Color(0xFFE3E7EE),
  });

  final double cellSize;
  final Color lightColor;
  final Color darkColor;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = lightColor);
    final darkPaint = Paint()..color = darkColor;
    final cols = (size.width / cellSize).ceil();
    final rows = (size.height / cellSize).ceil();
    for (int r = 0; r < rows; r++) {
      for (int c = (r.isEven ? 1 : 0); c < cols; c += 2) {
        canvas.drawRect(
          Rect.fromLTWH(c * cellSize, r * cellSize, cellSize, cellSize),
          darkPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant TransparencyCheckerboardPainter oldDelegate) =>
      oldDelegate.cellSize != cellSize ||
      oldDelegate.lightColor != lightColor ||
      oldDelegate.darkColor != darkColor;
}

/// Paints the die-cut vinyl sticker paper shape tinted by the active paper color
/// and optional paper grain, leaving outside pixels completely transparent.
class StickerVinylBasePainter extends CustomPainter {
  const StickerVinylBasePainter({
    required this.stickerBaseImage,
    required this.paperColor,
    required this.paperTexture,
  });

  final ui.Image? stickerBaseImage;
  final Color paperColor;
  final PaperTextureKind paperTexture;

  @override
  void paint(Canvas canvas, Size size) {
    final mask = stickerBaseImage;
    if (mask == null) return;
    final rect = Offset.zero & size;
    canvas.saveLayer(rect, Paint());
    canvas.drawRect(rect, Paint()..color = paperColor);
    if (paperTexture != PaperTextureKind.smooth) {
      PaperAndEffectsHelper.paintPaperTexture(canvas, size, paperTexture);
    }
    canvas.drawImageRect(
      mask,
      Rect.fromLTWH(0, 0, mask.width.toDouble(), mask.height.toDouble()),
      rect,
      Paint()
        ..blendMode = BlendMode.dstIn
        ..filterQuality = FilterQuality.high,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant StickerVinylBasePainter oldDelegate) =>
      oldDelegate.stickerBaseImage != stickerBaseImage ||
      oldDelegate.paperColor != paperColor ||
      oldDelegate.paperTexture != paperTexture;
}
