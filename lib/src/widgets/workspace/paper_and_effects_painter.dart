import 'dart:math' as math;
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
