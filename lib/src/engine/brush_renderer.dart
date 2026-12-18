import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:material_ui/material_ui.dart';
import '../models/coloring_models.dart';
import 'texture_generator.dart';

/// Deterministic renderer for all 48 tools including tip shapes, angle orientation,
/// dedicated markers, textures, effects, and real pixel-aware blending tools.
class BrushRenderer {
  BrushRenderer._();

  static void paintStroke(
    Canvas canvas,
    StrokeData stroke,
    TextureCache textures,
  ) {
    final pts = stroke.points;
    if (pts.isEmpty) return;

    final baseColor = stroke.swatch.representativeColor;
    final w = stroke.size;
    final op = stroke.opacity.clamp(0.05, 1.0);
    final angleRad = stroke.angleDeg * (math.pi / 180.0);
    final bounds = _computeBounds(pts, w * 1.5);

    switch (stroke.tool) {
      case BrushTool.fillBucket:
      case BrushTool.eyedropper:
        return;

      case BrushTool.eraser:
        final paint = Paint()
          ..blendMode = BlendMode.clear
          ..style = PaintingStyle.stroke
          ..strokeWidth = w
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;
        if (stroke.tipShape == BrushTipShape.round) {
          _drawSmoothPathOrDot(canvas, pts, paint, w * 0.5);
        } else {
          final fillErase = Paint()..blendMode = BlendMode.clear;
          _stampTipAlongPath(canvas, pts, stroke.tipShape, angleRad, w, fillErase);
        }
        return;

      case BrushTool.pen:
        if (stroke.tipShape == BrushTipShape.round) {
          final paint = _baseStrokePaint(stroke, bounds, textures, op, w);
          _drawSmoothPathOrDot(canvas, pts, paint, w * 0.5);
        } else {
          _paintTippedRibbon(canvas, pts, stroke, bounds, textures, w, op, angleRad);
        }
        return;

      case BrushTool.calligraphyPen:
        final nib = stroke.tipShape == BrushTipShape.round
            ? BrushTipShape.calligraphy
            : stroke.tipShape;
        _paintTippedRibbon(
          canvas,
          pts,
          stroke,
          bounds,
          textures,
          w,
          op,
          angleRad,
          overrideTip: nib,
        );
        return;

      // ---------------- MARKERS ----------------
      case BrushTool.chiselMarker:
        final chisel = stroke.tipShape == BrushTipShape.round
            ? BrushTipShape.chisel
            : stroke.tipShape;
        _paintTippedRibbon(
          canvas,
          pts,
          stroke,
          bounds,
          textures,
          w,
          op * 0.55,
          angleRad,
          overrideTip: chisel,
        );
        return;

      case BrushTool.alcoholMarker:
        _paintTippedRibbon(
          canvas,
          pts,
          stroke,
          bounds,
          textures,
          w * 1.08,
          op * 0.42,
          angleRad,
          blurSigma: math.max(0.8, w * 0.07),
        );
        return;

      case BrushTool.brushPen:
        _paintBrushPen(canvas, pts, stroke, bounds, textures, w, op, angleRad);
        return;

      case BrushTool.fineLiner:
        final fineW = math.max(1.8, w * 0.28);
        final paint = _baseStrokePaint(stroke, bounds, textures, op, fineW);
        _drawSmoothPathOrDot(canvas, pts, paint, fineW * 0.5);
        return;

      case BrushTool.highlighter:
        final hlTip = stroke.tipShape == BrushTipShape.round
            ? BrushTipShape.chisel
            : stroke.tipShape;
        _paintTippedRibbon(
          canvas,
          pts,
          stroke,
          bounds,
          textures,
          w * 1.35,
          op * 0.34,
          angleRad,
          overrideTip: hlTip,
        );
        return;

      case BrushTool.paintMarker:
        _paintTippedRibbon(
          canvas,
          pts,
          stroke,
          bounds,
          textures,
          w,
          op,
          angleRad,
        );
        return;

      // ---------------- CRAYONS ----------------
      case BrushTool.waxCrayon:
        _paintCrayonStroke(
          canvas,
          pts,
          stroke,
          w,
          op,
          angleRad,
          coreOpacity: 0.16,
          toothThreshold: 0.42,
          grainDensity: 12,
          spreadFactor: 0.92,
        );
        return;

      case BrushTool.jumboCrayon:
        _paintCrayonStroke(
          canvas,
          pts,
          stroke,
          w * 1.38,
          op,
          angleRad,
          coreOpacity: 0.28,
          toothThreshold: 0.32,
          grainDensity: 16,
          spreadFactor: 1.0,
          chunkyWax: true,
        );
        return;

      case BrushTool.twistCrayon:
        _paintCrayonStroke(
          canvas,
          pts,
          stroke,
          w * 0.94,
          op,
          angleRad,
          coreOpacity: 0.52,
          toothThreshold: 0.28,
          grainDensity: 10,
          spreadFactor: 0.82,
        );
        return;

      case BrushTool.waterCrayon:
        _paintWaterCrayon(canvas, pts, stroke, w, op, angleRad);
        return;

      // ---------------- PASTELS ----------------
      case BrushTool.softPastel:
        _paintChalkPastel(
          canvas,
          pts,
          stroke,
          w,
          op,
          blurFactor: 0.24,
          cloudOpacity: 0.28,
          dustDensity: 15,
          spreadFactor: 1.05,
        );
        return;

      case BrushTool.oilPastel:
        _paintOilPastel(canvas, pts, stroke, w, op, angleRad);
        return;

      case BrushTool.chalkStick:
        _paintChalkStick(canvas, pts, stroke, w, op, angleRad);
        return;

      case BrushTool.pastelScumble:
        _paintChalkPastel(
          canvas,
          pts,
          stroke,
          w * 1.15,
          op,
          blurFactor: 0.12,
          cloudOpacity: 0.12,
          dustDensity: 18,
          spreadFactor: 1.25,
        );
        return;

      case BrushTool.velvetPastel:
        _paintChalkPastel(
          canvas,
          pts,
          stroke,
          w * 1.05,
          op,
          blurFactor: 0.36,
          cloudOpacity: 0.42,
          dustDensity: 10,
          spreadFactor: 0.95,
        );
        return;

      // ---------------- BRUSHES ----------------
      case BrushTool.softRound:
        _paintTippedRibbon(
          canvas,
          pts,
          stroke,
          bounds,
          textures,
          w,
          op * 0.85,
          angleRad,
          blurSigma: math.max(1.5, w * 0.35),
        );
        return;

      case BrushTool.hardRound:
        if (stroke.tipShape == BrushTipShape.round) {
          final paint = _baseStrokePaint(stroke, bounds, textures, op, w);
          _drawSmoothPathOrDot(canvas, pts, paint, w * 0.5);
        } else {
          _paintTippedRibbon(canvas, pts, stroke, bounds, textures, w, op, angleRad);
        }
        return;

      case BrushTool.flatShader:
        final flatTip = stroke.tipShape == BrushTipShape.round
            ? BrushTipShape.square
            : stroke.tipShape;
        _paintTippedRibbon(
          canvas,
          pts,
          stroke,
          bounds,
          textures,
          w * 1.1,
          op * 0.78,
          angleRad,
          overrideTip: flatTip,
        );
        return;

      case BrushTool.airbrush:
        _paintAirbrush(canvas, pts, stroke, w, op);
        return;

      case BrushTool.dryBrush:
        _paintDryBrush(canvas, pts, stroke, w, op, angleRad);
        return;

      case BrushTool.inkWash:
        _paintWetWash(canvas, pts, stroke, bounds, textures, w * 0.9, op * 0.8);
        return;

      // ---------------- OIL ----------------
      case BrushTool.thickOil:
        _paintThickOil(canvas, pts, stroke, w, op, angleRad);
        return;

      case BrushTool.paletteKnife:
        _paintPaletteKnife(canvas, pts, stroke, w, op, angleRad);
        return;

      case BrushTool.impasto:
        _paintImpasto(canvas, pts, stroke, w, op, angleRad);
        return;

      case BrushTool.bristleFan:
        _paintBristleFan(canvas, pts, stroke, w, op, angleRad);
        return;

      case BrushTool.oilGlaze:
        _paintTippedRibbon(
          canvas,
          pts,
          stroke,
          bounds,
          textures,
          w * 1.2,
          op * 0.36,
          angleRad,
          blurSigma: math.max(1.2, w * 0.14),
        );
        return;

      // ---------------- WATERCOLOR ----------------
      case BrushTool.wetWash:
        _paintWetWash(canvas, pts, stroke, bounds, textures, w, op);
        return;

      case BrushTool.softBloom:
        _paintSoftBloom(canvas, pts, stroke, w, op);
        return;

      case BrushTool.splatter:
        _paintSplatter(canvas, pts, stroke, w, op);
        return;

      case BrushTool.watercolorEdge:
        _paintWatercolorEdge(canvas, pts, stroke, w, op);
        return;

      case BrushTool.saltTexture:
        _paintSaltTexture(canvas, pts, stroke, w, op);
        return;

      // ---------------- SKETCH ----------------
      case BrushTool.graphitePencil:
        _paintGraphitePencil(canvas, pts, stroke, w, op);
        return;

      case BrushTool.charcoal:
        _paintCharcoal(canvas, pts, stroke, w, op);
        return;

      case BrushTool.hatching:
        _paintHatching(canvas, pts, stroke, w, op, angleRad);
        return;

      case BrushTool.coloredPencil:
        _paintColoredPencil(canvas, pts, stroke, w, op);
        return;

      case BrushTool.conteCrayon:
        _paintConteCrayon(canvas, pts, stroke, w, op, angleRad);
        return;

      // ---------------- BLENDING ----------------
      case BrushTool.softBlender:
        _paintSoftBlender(canvas, pts, stroke, w, op);
        return;

      case BrushTool.smudgeFinger:
        _paintSmudgeFinger(canvas, pts, stroke, w, op);
        return;

      case BrushTool.waterBlender:
        _paintWaterBlender(canvas, pts, stroke, w, op);
        return;

      case BrushTool.colorMixer:
        _paintColorMixer(canvas, pts, stroke, w, op);
        return;

      case BrushTool.glowSoftener:
        _paintGlowSoftener(canvas, pts, stroke, w, op);
        return;

      // ---------------- EFFECTS ----------------
      case BrushTool.neonGlow:
        _paintNeonGlow(canvas, pts, baseColor, w, op);
        return;

      case BrushTool.glitter:
        _paintGlitter(canvas, pts, stroke, w, op);
        return;

      case BrushTool.rainbow:
        _paintRainbow(canvas, pts, w, op, stroke.tipShape, angleRad);
        return;

      case BrushTool.sparkleStars:
        _paintSparkleStars(canvas, pts, stroke, w, op, angleRad);
        return;

      case BrushTool.confetti:
        _paintConfetti(canvas, pts, stroke, w, op, angleRad);
        return;

      case BrushTool.prismShimmer:
        _paintPrismRibbon(canvas, pts, w, op, angleRad);
        return;

      // ---------------- TEXTURES ----------------
      case BrushTool.canvasWeave:
        _paintPatternStroke(
          canvas,
          pts,
          stroke,
          textures,
          TexturePatternKind.canvasWeave,
          w,
          op,
        );
        return;

      case BrushTool.stipple:
        _paintStipple(canvas, pts, stroke, w, op);
        return;

      case BrushTool.stripes:
        _paintPatternStroke(
          canvas,
          pts,
          stroke,
          textures,
          TexturePatternKind.diagonalStripes,
          w,
          op,
        );
        return;

      case BrushTool.polkaBrush:
        _paintPatternStroke(
          canvas,
          pts,
          stroke,
          textures,
          TexturePatternKind.polkaDots,
          w,
          op,
        );
        return;

      case BrushTool.crosshatchBrush:
        _paintPatternStroke(
          canvas,
          pts,
          stroke,
          textures,
          TexturePatternKind.crosshatch,
          w,
          op,
        );
        return;
    }
  }

  // ---------------------------------------------------------------------------
  // TIP SHAPE STAMPING & BASE PAINTS
  // ---------------------------------------------------------------------------

  static ui.Shader? _buildStrokeGradientShader(StrokeData stroke, double w) {
    if (stroke.swatch.kind != SwatchKind.gradient ||
        stroke.swatch.colors.length < 2) {
      return null;
    }
    final pts = stroke.points;
    final colors = stroke.swatch.colors;
    final stops = stroke.swatch.stops ??
        List<double>.generate(
          colors.length,
          (i) => i / (colors.length - 1),
        );
    if (pts.length >= 2) {
      final start = pts.first;
      final end = pts.last;
      if ((end - start).distance >= 8.0) {
        return ui.Gradient.linear(start, end, colors, stops);
      }
    }
    final center = pts.isEmpty ? Offset.zero : pts.first;
    final span = math.max(36.0, w * 1.8);
    return ui.Gradient.linear(
      center - Offset(span * 0.5, span * 0.5),
      center + Offset(span * 0.5, span * 0.5),
      colors,
      stops,
    );
  }

  static Paint _baseStrokePaint(
    StrokeData stroke,
    Rect bounds,
    TextureCache textures,
    double opacity,
    double strokeWidth, {
    PaintingStyle style = PaintingStyle.stroke,
  }) {
    final paint = Paint()
      ..style = style
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = stroke.swatch.representativeColor.withValues(alpha: opacity);

    if (stroke.swatch.kind == SwatchKind.gradient) {
      final shader = _buildStrokeGradientShader(stroke, strokeWidth);
      if (shader != null) {
        paint.shader = shader;
        paint.color = Colors.white.withValues(alpha: opacity);
      }
    } else if (stroke.swatch.kind == SwatchKind.texture &&
        stroke.swatch.textureKind != null) {
      final shader = textures.getCachedShader(
            stroke.swatch.textureKind!,
            stroke.swatch.primaryColor,
            stroke.swatch.secondaryColor,
            tileSize: 64,
          ) ??
          textures.getCachedShader(
            stroke.swatch.textureKind!,
            stroke.swatch.primaryColor,
            stroke.swatch.secondaryColor,
            tileSize: 48,
          );
      if (shader != null) {
        paint.shader = shader;
        paint.color = Colors.white.withValues(alpha: opacity);
      }
    }
    return paint;
  }

  static void _paintTippedRibbon(
    Canvas canvas,
    List<Offset> pts,
    StrokeData stroke,
    Rect bounds,
    TextureCache textures,
    double w,
    double op,
    double angleRad, {
    BrushTipShape? overrideTip,
    double? blurSigma,
  }) {
    final tip = overrideTip ?? stroke.tipShape;
    if (tip == BrushTipShape.round && blurSigma == null) {
      final p = _baseStrokePaint(stroke, bounds, textures, op, w);
      _drawSmoothPathOrDot(canvas, pts, p, w * 0.5);
      return;
    }

    if (tip == BrushTipShape.round && blurSigma != null) {
      final p = _baseStrokePaint(stroke, bounds, textures, op, w)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, blurSigma);
      _drawSmoothPathOrDot(canvas, pts, p, w * 0.5);
      return;
    }

    final fillPaint = _baseStrokePaint(
      stroke,
      bounds,
      textures,
      op,
      w,
      style: PaintingStyle.fill,
    );
    if (blurSigma != null) {
      fillPaint.maskFilter = MaskFilter.blur(BlurStyle.normal, blurSigma);
    }
    _stampTipAlongPath(canvas, pts, tip, angleRad, w, fillPaint);
  }

  static void _stampTipAlongPath(
    Canvas canvas,
    List<Offset> pts,
    BrushTipShape tip,
    double angleRad,
    double w,
    Paint paint,
  ) {
    final spacing = math.max(1.5, w * 0.14);
    final samples = _resample(pts, spacing);
    for (final p in samples) {
      _drawSingleTip(canvas, p, tip, angleRad, w, paint);
    }
  }

  static void _drawSingleTip(
    Canvas canvas,
    Offset center,
    BrushTipShape tip,
    double angleRad,
    double w,
    Paint paint,
  ) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angleRad);

    switch (tip) {
      case BrushTipShape.round:
        canvas.drawCircle(Offset.zero, w * 0.5, paint);
        break;
      case BrushTipShape.chisel:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: w * 1.15, height: w * 0.34),
            Radius.circular(w * 0.08),
          ),
          paint,
        );
        break;
      case BrushTipShape.oval:
        canvas.drawOval(
          Rect.fromCenter(center: Offset.zero, width: w * 1.2, height: w * 0.55),
          paint,
        );
        break;
      case BrushTipShape.square:
        canvas.drawRect(
          Rect.fromCenter(center: Offset.zero, width: w * 0.92, height: w * 0.92),
          paint,
        );
        break;
      case BrushTipShape.calligraphy:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: w * 1.28, height: math.max(2.0, w * 0.2)),
            Radius.circular(w * 0.05),
          ),
          paint,
        );
        break;
      case BrushTipShape.star:
        final path = _starPath(w * 0.55, w * 0.24, 5);
        canvas.drawPath(path, paint);
        break;
    }

    canvas.restore();
  }

  static Path _starPath(double outerR, double innerR, int points) {
    final p = Path();
    for (int i = 0; i < points * 2; i++) {
      final r = i.isEven ? outerR : innerR;
      final a = -math.pi / 2 + i * (math.pi / points);
      final pt = Offset(math.cos(a) * r, math.sin(a) * r);
      if (i == 0) {
        p.moveTo(pt.dx, pt.dy);
      } else {
        p.lineTo(pt.dx, pt.dy);
      }
    }
    p.close();
    return p;
  }

  static Rect _computeBounds(List<Offset> pts, double pad) {
    double minX = pts.first.dx;
    double maxX = pts.first.dx;
    double minY = pts.first.dy;
    double maxY = pts.first.dy;
    for (final p in pts) {
      if (p.dx < minX) minX = p.dx;
      if (p.dx > maxX) maxX = p.dx;
      if (p.dy < minY) minY = p.dy;
      if (p.dy > maxY) maxY = p.dy;
    }
    return Rect.fromLTRB(minX - pad, minY - pad, maxX + pad, maxY + pad);
  }

  static void _drawSmoothPathOrDot(
    Canvas canvas,
    List<Offset> pts,
    Paint paint,
    double dotRadius,
  ) {
    if (pts.length == 1) {
      final dotPaint = Paint()
        ..color = paint.color
        ..shader = paint.shader
        ..blendMode = paint.blendMode
        ..maskFilter = paint.maskFilter
        ..style = PaintingStyle.fill;
      canvas.drawCircle(pts.first, dotRadius, dotPaint);
      return;
    }
    canvas.drawPath(_buildSmoothPath(pts), paint);
  }

  static Path _buildSmoothPath(List<Offset> pts) {
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    if (pts.length == 2) {
      path.lineTo(pts[1].dx, pts[1].dy);
      return path;
    }
    for (int i = 1; i < pts.length - 1; i++) {
      final mid = Offset(
        (pts[i].dx + pts[i + 1].dx) * 0.5,
        (pts[i].dy + pts[i + 1].dy) * 0.5,
      );
      path.quadraticBezierTo(pts[i].dx, pts[i].dy, mid.dx, mid.dy);
    }
    path.lineTo(pts.last.dx, pts.last.dy);
    return path;
  }

  static List<Offset> _resample(List<Offset> pts, double spacing) {
    if (pts.length <= 1) return pts;
    final out = <Offset>[pts.first];
    double carry = 0;
    for (int i = 1; i < pts.length; i++) {
      final a = pts[i - 1];
      final b = pts[i];
      final dist = (b - a).distance;
      if (dist < 0.001) continue;
      double d = spacing - carry;
      while (d <= dist) {
        final t = d / dist;
        out.add(Offset.lerp(a, b, t)!);
        d += spacing;
      }
      carry = dist - (d - spacing);
    }
    return out;
  }

  // ---------------------------------------------------------------------------
  // MARKERS & BRUSHES
  // ---------------------------------------------------------------------------

  static void _paintBrushPen(
    Canvas canvas,
    List<Offset> pts,
    StrokeData stroke,
    Rect bounds,
    TextureCache textures,
    double w,
    double op,
    double angleRad,
  ) {
    final samples = _resample(pts, math.max(1.8, w * 0.14));
    final paint = _baseStrokePaint(
      stroke,
      bounds,
      textures,
      op * 0.9,
      w,
      style: PaintingStyle.fill,
    );
    for (int i = 0; i < samples.length; i++) {
      final t = samples.length <= 1 ? 0.5 : i / (samples.length - 1);
      final taper = 0.55 + 0.55 * math.sin(t * math.pi);
      _drawSingleTip(
        canvas,
        samples[i],
        stroke.tipShape == BrushTipShape.round
            ? BrushTipShape.oval
            : stroke.tipShape,
        angleRad,
        w * taper,
        paint,
      );
    }
  }

  static void _paintAirbrush(
    Canvas canvas,
    List<Offset> pts,
    StrokeData stroke,
    double w,
    double op,
  ) {
    final rng = math.Random(stroke.seed);
    final samples = _resample(pts, math.max(3.0, w * 0.25));
    final countPerStep = (w * 0.9).round().clamp(10, 42);
    final radius = w * 0.85;
    final paint = Paint()..style = PaintingStyle.fill;

    final isGrad = stroke.swatch.kind == SwatchKind.gradient;
    for (int s = 0; s < samples.length; s++) {
      final p = samples[s];
      final stepT = samples.length == 1
          ? 0.0
          : s / math.max(1, samples.length - 1);
      for (int i = 0; i < countPerStep; i++) {
        final angle = rng.nextDouble() * 2 * math.pi;
        final r = math.pow(rng.nextDouble(), 1.35).toDouble() * radius;
        final dotR = 0.7 + rng.nextDouble() * math.max(1.2, w * 0.06);
        final color = isGrad && samples.length == 1
            ? stroke.swatch.sampleAt(rng.nextDouble())
            : stroke.swatch.sampleAt(stepT);
        paint.color = color.withValues(alpha: op * (0.20 + rng.nextDouble() * 0.28));
        canvas.drawCircle(
          Offset(p.dx + math.cos(angle) * r, p.dy + math.sin(angle) * r),
          dotR,
          paint,
        );
      }
    }
  }

  static void _paintDryBrush(
    Canvas canvas,
    List<Offset> pts,
    StrokeData stroke,
    double w,
    double op,
    double angleRad,
  ) {
    final rng = math.Random(stroke.seed);
    final samples = _resample(pts, math.max(2.0, w * 0.18));
    final paint = Paint()..style = PaintingStyle.fill;
    final cosA = math.cos(angleRad);
    final sinA = math.sin(angleRad);

    for (int s = 0; s < samples.length; s++) {
      final p = samples[s];
      final col = stroke.swatch.sampleAt(s / math.max(1, samples.length - 1));
      for (int b = -3; b <= 3; b++) {
        if (rng.nextDouble() < 0.28) continue;
        final offset = b * (w * 0.13);
        final px = p.dx + (-sinA) * offset + (rng.nextDouble() - 0.5) * 2.0;
        final py = p.dy + cosA * offset + (rng.nextDouble() - 0.5) * 2.0;
        paint.color = col.withValues(alpha: op * (0.35 + rng.nextDouble() * 0.45));
        canvas.drawCircle(Offset(px, py), math.max(1.0, w * 0.09), paint);
      }
    }
  }

  // ---------------------------------------------------------------------------
  // OIL BRUSHES
  // ---------------------------------------------------------------------------

  static void _paintThickOil(
    Canvas canvas,
    List<Offset> pts,
    StrokeData stroke,
    double w,
    double op,
    double angleRad,
  ) {
    final rng = math.Random(stroke.seed);
    const bristles = 7;
    final path = _buildSmoothPath(pts);
    final base = stroke.swatch.representativeColor;
    final gradShader = _buildStrokeGradientShader(stroke, w);

    final bodyPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    if (gradShader != null) {
      bodyPaint.shader = gradShader;
      bodyPaint.color = Colors.white.withValues(alpha: op * 0.75);
    } else {
      bodyPaint.color = base.withValues(alpha: op * 0.75);
    }
    canvas.drawPath(path, bodyPaint);

    final perpX = -math.sin(angleRad);
    final perpY = math.cos(angleRad);
    for (int b = 0; b < bristles; b++) {
      final offsetFrac = (b / (bristles - 1)) - 0.5;
      final shift = Offset(perpX * offsetFrac * w * 0.65, perpY * offsetFrac * w * 0.65);
      final shade = b.isEven
          ? Color.lerp(base, Colors.white, 0.22 * rng.nextDouble())!
          : Color.lerp(base, Colors.black, 0.22 * rng.nextDouble())!;
      final bristlePaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.5, w * 0.16)
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      if (gradShader != null) {
        bristlePaint.shader = gradShader;
        bristlePaint.color = Colors.white.withValues(alpha: op * 0.45);
      } else {
        bristlePaint.color = shade.withValues(alpha: op * 0.58);
      }
      canvas.save();
      canvas.translate(shift.dx, shift.dy);
      canvas.drawPath(path, bristlePaint);
      canvas.restore();
    }
  }


  static void _paintPaletteKnife(
    Canvas canvas,
    List<Offset> pts,
    StrokeData stroke,
    double w,
    double op,
    double angleRad,
  ) {
    final samples = _resample(pts, math.max(2.5, w * 0.16));
    final base = stroke.swatch.representativeColor;
    final darkEdge = Color.lerp(base, Colors.black, 0.25)!;
    final lightEdge = Color.lerp(base, Colors.white, 0.25)!;

    for (int i = 0; i < samples.length; i++) {
      final p = samples[i];
      double angle = angleRad;
      if (i > 0) {
        final d = p - samples[i - 1];
        if (d.distanceSquared > 0.1) angle = math.atan2(d.dy, d.dx) + angleRad * 0.35;
      }
      final col = stroke.swatch.sampleAt(i / math.max(1, samples.length - 1));
      canvas.save();
      canvas.translate(p.dx, p.dy);
      canvas.rotate(angle);
      final rect = Rect.fromCenter(center: Offset.zero, width: w * 0.45, height: w * 1.35);
      canvas.drawRect(rect, Paint()..color = col.withValues(alpha: op * 0.85));
      canvas.drawLine(
        rect.topLeft,
        rect.topRight,
        Paint()
          ..color = lightEdge.withValues(alpha: op * 0.7)
          ..strokeWidth = 1.6,
      );
      canvas.drawLine(
        rect.bottomLeft,
        rect.bottomRight,
        Paint()
          ..color = darkEdge.withValues(alpha: op * 0.5)
          ..strokeWidth = 1.6,
      );
      canvas.restore();
    }
  }


  static void _paintImpasto(
    Canvas canvas,
    List<Offset> pts,
    StrokeData stroke,
    double w,
    double op,
    double angleRad,
  ) {
    final rng = math.Random(stroke.seed);
    final samples = _resample(pts, math.max(3.0, w * 0.28));
    final base = stroke.swatch.representativeColor;
    final shadow = Color.lerp(base, Colors.black, 0.32)!;
    final highlight = Color.lerp(base, Colors.white, 0.35)!;

    for (int i = 0; i < samples.length; i++) {
      final p = samples[i];
      final dabW = w * (0.9 + rng.nextDouble() * 0.35);
      final dabH = w * (0.65 + rng.nextDouble() * 0.3);
      final angle = angleRad + (rng.nextDouble() - 0.5) * 0.4;
      final col = stroke.swatch.sampleAt(i / math.max(1, samples.length - 1));

      canvas.save();
      canvas.translate(p.dx, p.dy);
      canvas.rotate(angle);
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(2.0, 2.5), width: dabW, height: dabH),
        Paint()..color = shadow.withValues(alpha: op * 0.45),
      );
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: dabW, height: dabH),
        Paint()..color = col.withValues(alpha: op * 0.9),
      );
      canvas.drawArc(
        Rect.fromCenter(
          center: const Offset(-1.2, -1.5),
          width: dabW * 0.72,
          height: dabH * 0.72,
        ),
        math.pi * 1.1,
        math.pi * 0.75,
        false,
        Paint()
          ..color = highlight.withValues(alpha: op * 0.65)
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(1.5, w * 0.12)
          ..strokeCap = StrokeCap.round,
      );
      canvas.restore();
    }
  }


  static void _paintBristleFan(
    Canvas canvas,
    List<Offset> pts,
    StrokeData stroke,
    double w,
    double op,
    double angleRad,
  ) {
    final samples = _resample(pts, math.max(2.5, w * 0.2));
    final paint = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = math.max(1.2, w * 0.08);
    final perpX = -math.sin(angleRad);
    final perpY = math.cos(angleRad);

    for (int s = 0; s < samples.length; s++) {
      final p = samples[s];
      final col = stroke.swatch.sampleAt(s / math.max(1, samples.length - 1));
      paint.color = col.withValues(alpha: op * 0.55);
      for (int i = -4; i <= 4; i++) {
        final offset = i * (w * 0.14);
        final c = Offset(p.dx + perpX * offset, p.dy + perpY * offset);
        canvas.drawLine(
          c,
          Offset(c.dx + math.cos(angleRad) * w * 0.25, c.dy + math.sin(angleRad) * w * 0.25),
          paint,
        );
      }
    }
  }

  // ---------------------------------------------------------------------------
  // WATERCOLOR BRUSHES
  // ---------------------------------------------------------------------------

  static void _paintWetWash(
    Canvas canvas,
    List<Offset> pts,
    StrokeData stroke,
    Rect bounds,
    TextureCache textures,
    double w,
    double op,
  ) {
    final path = _buildSmoothPath(pts);
    final base = stroke.swatch.representativeColor;
    final wash = _baseStrokePaint(stroke, bounds, textures, op * 0.32, w * 1.25)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, math.max(2.0, w * 0.4));
    _drawSmoothPathOrDot(canvas, pts, wash, w * 0.62);

    if (pts.length > 1) {
      final edgeGrad = _buildStrokeGradientShader(stroke, w);
      final edgePaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 1.12
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 2.5);
      if (edgeGrad != null) {
        edgePaint.shader = edgeGrad;
        edgePaint.color = Colors.white.withValues(alpha: op * 0.22);
      } else {
        edgePaint.color =
            Color.lerp(base, Colors.black, 0.15)!.withValues(alpha: op * 0.18);
      }
      canvas.drawPath(path, edgePaint);
    }
  }

  static void _paintSoftBloom(
    Canvas canvas,
    List<Offset> pts,
    StrokeData stroke,
    double w,
    double op,
  ) {
    final rng = math.Random(stroke.seed);
    final samples = _resample(pts, math.max(4.0, w * 0.38));
    for (int i = 0; i < samples.length; i++) {
      final p = samples[i];
      final col = stroke.swatch.sampleAt(i / math.max(1, samples.length - 1));
      final r = w * (0.55 + rng.nextDouble() * 0.45);
      canvas.drawCircle(
        p,
        r,
        Paint()
          ..color = col.withValues(alpha: op * 0.24)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.45),
      );
      canvas.drawCircle(
        p,
        r * 0.88,
        Paint()
          ..color = col.withValues(alpha: op * 0.16)
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(1.2, r * 0.14)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5),
      );
    }
  }

  static void _paintSplatter(
    Canvas canvas,
    List<Offset> pts,
    StrokeData stroke,
    double w,
    double op,
  ) {
    final rng = math.Random(stroke.seed);
    final samples = _resample(pts, math.max(6.0, w * 0.6));
    final paint = Paint()..style = PaintingStyle.fill;

    for (int s = 0; s < samples.length; s++) {
      final p = samples[s];
      final col = stroke.swatch.sampleAt(s / math.max(1, samples.length - 1));
      paint.color = col.withValues(alpha: op * 0.72);
      canvas.drawCircle(p, w * (0.28 + rng.nextDouble() * 0.22), paint);

      final droplets = 5 + rng.nextInt(5);
      for (int i = 0; i < droplets; i++) {
        final a = rng.nextDouble() * 2 * math.pi;
        final dist = w * (0.4 + rng.nextDouble() * 1.45);
        final r = math.max(1.2, w * (0.06 + rng.nextDouble() * 0.22));
        paint.color = col.withValues(alpha: op * (0.35 + rng.nextDouble() * 0.5));
        canvas.drawCircle(
          Offset(p.dx + math.cos(a) * dist, p.dy + math.sin(a) * dist),
          r,
          paint,
        );
      }
    }
  }

  static void _paintWatercolorEdge(
    Canvas canvas,
    List<Offset> pts,
    StrokeData stroke,
    double w,
    double op,
  ) {
    final samples = _resample(pts, math.max(3.5, w * 0.3));
    for (int i = 0; i < samples.length; i++) {
      final p = samples[i];
      final col = stroke.swatch.sampleAt(i / math.max(1, samples.length - 1));
      canvas.drawCircle(
        p,
        w * 0.52,
        Paint()..color = col.withValues(alpha: op * 0.14),
      );
      canvas.drawCircle(
        p,
        w * 0.52,
        Paint()
          ..color = Color.lerp(col, Colors.black, 0.22)!.withValues(alpha: op * 0.34)
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(1.4, w * 0.1),
      );
    }
  }

  static void _paintSaltTexture(
    Canvas canvas,
    List<Offset> pts,
    StrokeData stroke,
    double w,
    double op,
  ) {
    final rng = math.Random(stroke.seed);
    final samples = _resample(pts, math.max(4.0, w * 0.35));
    for (int s = 0; s < samples.length; s++) {
      final p = samples[s];
      final col = stroke.swatch.sampleAt(s / math.max(1, samples.length - 1));
      canvas.drawCircle(
        p,
        w * 0.55,
        Paint()
          ..color = col.withValues(alpha: op * 0.25)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      );
      for (int i = 0; i < 4; i++) {
        final a = rng.nextDouble() * 2 * math.pi;
        final d = rng.nextDouble() * w * 0.48;
        canvas.drawCircle(
          Offset(p.dx + math.cos(a) * d, p.dy + math.sin(a) * d),
          math.max(1.2, w * 0.12),
          Paint()..color = Colors.white.withValues(alpha: op * 0.45),
        );
      }
    }
  }

  // ---------------------------------------------------------------------------
  // SKETCH BRUSHES
  // ---------------------------------------------------------------------------

  static void _paintGraphitePencil(
    Canvas canvas,
    List<Offset> pts,
    StrokeData stroke,
    double w,
    double op,
  ) {
    final rng = math.Random(stroke.seed);
    final base = stroke.swatch.representativeColor;
    final coreW = math.max(1.5, w * 0.35);

    _drawSmoothPathOrDot(
      canvas,
      pts,
      Paint()
        ..color = base.withValues(alpha: op * 0.65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = coreW
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
      coreW * 0.5,
    );

    final samples = _resample(pts, math.max(2.0, coreW * 0.6));
    final grainPaint = Paint()..style = PaintingStyle.fill;
    for (final p in samples) {
      for (int i = 0; i < 4; i++) {
        final ox = (rng.nextDouble() - 0.5) * w * 0.65;
        final oy = (rng.nextDouble() - 0.5) * w * 0.65;
        grainPaint.color = base.withValues(alpha: op * (0.18 + rng.nextDouble() * 0.32));
        canvas.drawCircle(
          Offset(p.dx + ox, p.dy + oy),
          0.9 + rng.nextDouble() * 1.2,
          grainPaint,
        );
      }
    }
  }

  static void _paintCharcoal(
    Canvas canvas,
    List<Offset> pts,
    StrokeData stroke,
    double w,
    double op,
  ) {
    final rng = math.Random(stroke.seed);
    final samples = _resample(pts, math.max(2.5, w * 0.22));
    final base = stroke.swatch.representativeColor;
    final paint = Paint()..style = PaintingStyle.fill;

    for (final p in samples) {
      for (int i = 0; i < 9; i++) {
        final a = rng.nextDouble() * 2 * math.pi;
        final d = rng.nextDouble() * w * 0.52;
        final r = math.max(1.4, w * (0.12 + rng.nextDouble() * 0.22));
        paint.color = base.withValues(alpha: op * (0.15 + rng.nextDouble() * 0.35));
        canvas.drawCircle(
          Offset(p.dx + math.cos(a) * d, p.dy + math.sin(a) * d),
          r,
          paint,
        );
      }
    }
  }

  static void _paintHatching(
    Canvas canvas,
    List<Offset> pts,
    StrokeData stroke,
    double w,
    double op,
    double angleRad,
  ) {
    final samples = _resample(pts, math.max(4.0, w * 0.32));
    final paint = Paint()
      ..strokeWidth = math.max(1.3, w * 0.09)
      ..strokeCap = StrokeCap.round;

    final halfLen = w * 0.65;
    final dx = math.cos(angleRad) * halfLen;
    final dy = math.sin(angleRad) * halfLen;
    for (int i = 0; i < samples.length; i++) {
      final p = samples[i];
      final col = stroke.swatch.sampleAt(i / math.max(1, samples.length - 1));
      paint.color = col.withValues(alpha: op * 0.78);
      canvas.drawLine(Offset(p.dx - dx, p.dy - dy), Offset(p.dx + dx, p.dy + dy), paint);
      if (i.isOdd) {
        canvas.drawLine(
          Offset(p.dx - dy * 0.75, p.dy + dx * 0.75),
          Offset(p.dx + dy * 0.75, p.dy - dx * 0.75),
          paint..color = col.withValues(alpha: op * 0.42),
        );
      }
    }
  }

  static void _paintColoredPencil(
    Canvas canvas,
    List<Offset> pts,
    StrokeData stroke,
    double w,
    double op,
  ) {
    final rng = math.Random(stroke.seed);
    final samples = _resample(pts, math.max(2.0, w * 0.18));
    final paint = Paint()..style = PaintingStyle.fill;
    for (int s = 0; s < samples.length; s++) {
      final p = samples[s];
      final col = stroke.swatch.sampleAt(s / math.max(1, samples.length - 1));
      for (int i = 0; i < 6; i++) {
        final ox = (rng.nextDouble() - 0.5) * w * 0.65;
        final oy = (rng.nextDouble() - 0.5) * w * 0.65;
        paint.color = col.withValues(alpha: op * (0.28 + rng.nextDouble() * 0.42));
        canvas.drawCircle(
          Offset(p.dx + ox, p.dy + oy),
          math.max(1.0, w * 0.11),
          paint,
        );
      }
    }
  }

  static void _paintConteCrayon(
    Canvas canvas,
    List<Offset> pts,
    StrokeData stroke,
    double w,
    double op,
    double angleRad,
  ) {
    final rng = math.Random(stroke.seed);
    final samples = _resample(pts, math.max(2.2, w * 0.18));
    final paint = Paint()..style = PaintingStyle.fill;
    for (int s = 0; s < samples.length; s++) {
      final p = samples[s];
      final col = stroke.swatch.sampleAt(s / math.max(1, samples.length - 1));
      canvas.save();
      canvas.translate(p.dx, p.dy);
      canvas.rotate(angleRad);
      for (int i = 0; i < 5; i++) {
        final rx = (rng.nextDouble() - 0.5) * w * 0.85;
        final ry = (rng.nextDouble() - 0.5) * w * 0.35;
        paint.color = col.withValues(alpha: op * (0.35 + rng.nextDouble() * 0.4));
        canvas.drawRect(
          Rect.fromCenter(center: Offset(rx, ry), width: w * 0.32, height: w * 0.18),
          paint,
        );
      }
      canvas.restore();
    }
  }


  // ---------------------------------------------------------------------------
  // BLENDING TOOLS (real pixel-aware canvas sampling!)
  // ---------------------------------------------------------------------------

  static Color _samplePixel(
    Uint8List? pixels,
    int w,
    int h,
    double x,
    double y,
    Color paperColor,
  ) {
    if (pixels == null || pixels.length < w * h * 4) return paperColor;
    final ix = x.round().clamp(0, w - 1);
    final iy = y.round().clamp(0, h - 1);
    final idx = (iy * w + ix) * 4;
    final r = pixels[idx];
    final g = pixels[idx + 1];
    final b = pixels[idx + 2];
    final a = pixels[idx + 3];
    if (a == 0) return paperColor;
    if (a == 255) return Color.fromARGB(255, r, g, b);
    final t = a / 255.0;
    return Color.lerp(paperColor, Color.fromARGB(255, r, g, b), t) ?? paperColor;
  }

  static Color _sampleNeighborhoodAverage(
    StrokeData stroke,
    Offset pt,
    double radius,
  ) {
    final pixels = stroke.blendSourcePixels;
    final bw = stroke.blendWidth;
    final bh = stroke.blendHeight;
    final offsets = [
      Offset.zero,
      Offset(radius, 0),
      Offset(-radius, 0),
      Offset(0, radius),
      Offset(0, -radius),
    ];
    int sumR = 0;
    int sumG = 0;
    int sumB = 0;
    for (final o in offsets) {
      final c = _samplePixel(
        pixels,
        bw,
        bh,
        pt.dx + o.dx,
        pt.dy + o.dy,
        stroke.paperColor,
      );
      sumR += (c.r * 255).round();
      sumG += (c.g * 255).round();
      sumB += (c.b * 255).round();
    }
    return Color.fromARGB(255, sumR ~/ 5, sumG ~/ 5, sumB ~/ 5);
  }

  static void _paintSoftBlender(
    Canvas canvas,
    List<Offset> pts,
    StrokeData stroke,
    double w,
    double op,
  ) {
    final samples = _resample(pts, math.max(3.0, w * 0.25));
    final paint = Paint()
      ..style = PaintingStyle.fill
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, math.max(2.0, w * 0.35));

    for (final p in samples) {
      final avg = _sampleNeighborhoodAverage(stroke, p, w * 0.45);
      paint.color = avg.withValues(alpha: op * 0.48);
      canvas.drawCircle(p, w * 0.55, paint);
    }
  }

  static void _paintSmudgeFinger(
    Canvas canvas,
    List<Offset> pts,
    StrokeData stroke,
    double w,
    double op,
  ) {
    final samples = _resample(pts, math.max(2.5, w * 0.2));
    if (samples.isEmpty) return;

    Color carried = _samplePixel(
      stroke.blendSourcePixels,
      stroke.blendWidth,
      stroke.blendHeight,
      samples.first.dx,
      samples.first.dy,
      stroke.paperColor,
    );

    final paint = Paint()
      ..style = PaintingStyle.fill
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, math.max(1.4, w * 0.22));

    for (final p in samples) {
      final under = _samplePixel(
        stroke.blendSourcePixels,
        stroke.blendWidth,
        stroke.blendHeight,
        p.dx,
        p.dy,
        stroke.paperColor,
      );
      carried = Color.lerp(carried, under, 0.24) ?? carried;
      paint.color = carried.withValues(alpha: op * 0.72);
      canvas.drawCircle(p, w * 0.48, paint);
    }
  }

  static void _paintWaterBlender(
    Canvas canvas,
    List<Offset> pts,
    StrokeData stroke,
    double w,
    double op,
  ) {
    final samples = _resample(pts, math.max(3.5, w * 0.28));
    final paint = Paint()
      ..style = PaintingStyle.fill
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, math.max(2.5, w * 0.48));

    for (final p in samples) {
      final avg = _sampleNeighborhoodAverage(stroke, p, w * 0.65);
      final diluted = Color.lerp(avg, stroke.paperColor, 0.16) ?? avg;
      paint.color = diluted.withValues(alpha: op * 0.36);
      canvas.drawCircle(p, w * 0.66, paint);
    }
  }

  static void _paintColorMixer(
    Canvas canvas,
    List<Offset> pts,
    StrokeData stroke,
    double w,
    double op,
  ) {
    final samples = _resample(pts, math.max(2.5, w * 0.22));
    final activeColor = stroke.swatch.representativeColor;
    final paint = Paint()
      ..style = PaintingStyle.fill
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, math.max(1.2, w * 0.2));

    for (int i = 0; i < samples.length; i++) {
      final p = samples[i];
      final under = _sampleNeighborhoodAverage(stroke, p, w * 0.35);
      final mixed = Color.lerp(under, activeColor, 0.45) ?? activeColor;
      paint.color = mixed.withValues(alpha: op * 0.56);
      canvas.drawCircle(p, w * 0.5, paint);
    }
  }

  static void _paintGlowSoftener(
    Canvas canvas,
    List<Offset> pts,
    StrokeData stroke,
    double w,
    double op,
  ) {
    final samples = _resample(pts, math.max(4.0, w * 0.32));
    final paint = Paint()
      ..style = PaintingStyle.fill
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, math.max(3.5, w * 0.65));

    for (final p in samples) {
      final avg = _sampleNeighborhoodAverage(stroke, p, w * 0.7);
      paint.color = avg.withValues(alpha: op * 0.32);
      canvas.drawCircle(p, w * 0.72, paint);
    }
  }

  // ---------------------------------------------------------------------------
  // EFFECTS & TEXTURES
  // ---------------------------------------------------------------------------

  static void _paintNeonGlow(
    Canvas canvas,
    List<Offset> pts,
    Color baseColor,
    double w,
    double op,
  ) {
    _drawSmoothPathOrDot(
      canvas,
      pts,
      Paint()
        ..color = baseColor.withValues(alpha: op * 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 1.75
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, math.max(4.0, w * 0.6)),
      w * 0.88,
    );

    _drawSmoothPathOrDot(
      canvas,
      pts,
      Paint()
        ..color = baseColor.withValues(alpha: op * 0.9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.95
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5),
      w * 0.48,
    );

    _drawSmoothPathOrDot(
      canvas,
      pts,
      Paint()
        ..color = Color.lerp(baseColor, Colors.white, 0.82)!.withValues(alpha: op)
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(2.0, w * 0.36)
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
      w * 0.18,
    );
  }

  static void _paintGlitter(
    Canvas canvas,
    List<Offset> pts,
    StrokeData stroke,
    double w,
    double op,
  ) {
    final rng = math.Random(stroke.seed);
    final samples = _resample(pts, math.max(6.0, w * 0.45));
    final base = stroke.swatch.representativeColor;
    final palette = [
      base,
      Color.lerp(base, Colors.white, 0.65)!,
      const Color(0xFFFFF3B0),
      Colors.white,
    ];

    for (final p in samples) {
      final count = 3 + rng.nextInt(3);
      for (int i = 0; i < count; i++) {
        final a = rng.nextDouble() * 2 * math.pi;
        final dist = rng.nextDouble() * w * 0.85;
        final cx = p.dx + math.cos(a) * dist;
        final cy = p.dy + math.sin(a) * dist;
        final size = math.max(2.2, w * (0.12 + rng.nextDouble() * 0.22));
        final c = palette[rng.nextInt(palette.length)]
            .withValues(alpha: op * (0.6 + rng.nextDouble() * 0.4));

        if (i == 0) {
          final star = Path()
            ..moveTo(cx, cy - size * 1.4)
            ..lineTo(cx + size * 0.38, cy - size * 0.38)
            ..lineTo(cx + size * 1.4, cy)
            ..lineTo(cx + size * 0.38, cy + size * 0.38)
            ..lineTo(cx, cy + size * 1.4)
            ..lineTo(cx - size * 0.38, cy + size * 0.38)
            ..lineTo(cx - size * 1.4, cy)
            ..lineTo(cx - size * 0.38, cy - size * 0.38)
            ..close();
          canvas.drawPath(star, Paint()..color = c);
        } else {
          canvas.drawCircle(Offset(cx, cy), size * 0.6, Paint()..color = c);
        }
      }
    }
  }

  static void _paintRainbow(
    Canvas canvas,
    List<Offset> pts,
    double w,
    double op,
    BrushTipShape tip,
    double angleRad,
  ) {
    if (pts.length == 1) {
      _drawSingleTip(
        canvas,
        pts.first,
        tip,
        angleRad,
        w,
        Paint()..color = Colors.redAccent.withValues(alpha: op),
      );
      return;
    }
    final samples = _resample(pts, math.max(2.0, w * 0.16));
    double distance = 0;
    final paint = Paint()..style = PaintingStyle.fill;
    for (int i = 0; i < samples.length; i++) {
      if (i > 0) distance += (samples[i] - samples[i - 1]).distance;
      final hue = (distance * 0.9) % 360.0;
      paint.color = HSVColor.fromAHSV(op, hue, 0.92, 0.98).toColor();
      _drawSingleTip(canvas, samples[i], tip, angleRad, w, paint);
    }
  }

  static void _paintSparkleStars(
    Canvas canvas,
    List<Offset> pts,
    StrokeData stroke,
    double w,
    double op,
    double angleRad,
  ) {
    final rng = math.Random(stroke.seed);
    final samples = _resample(pts, math.max(8.0, w * 0.65));
    for (int s = 0; s < samples.length; s++) {
      final p = samples[s];
      final col = stroke.swatch.sampleAt(s / math.max(1, samples.length - 1));
      final r = w * (0.35 + rng.nextDouble() * 0.35);
      canvas.save();
      canvas.translate(
        p.dx + (rng.nextDouble() - 0.5) * w * 0.6,
        p.dy + (rng.nextDouble() - 0.5) * w * 0.6,
      );
      canvas.rotate(angleRad + rng.nextDouble() * 0.6);
      canvas.drawPath(
        _starPath(r, r * 0.4, 5),
        Paint()..color = col.withValues(alpha: op * 0.88),
      );
      canvas.restore();
    }
  }

  // ---------------------------------------------------------------------------
  // CRAYONS (authentic paper-tooth wax buildup)
  // ---------------------------------------------------------------------------

  static double _paperToothFactor(double x, double y, {double scale = 4.2}) {
    final gx = (x / scale).floor();
    final gy = (y / scale).floor();
    var h = (gx * 73856093) ^ (gy * 19349663);
    h = ((h >> 13) ^ h) * 1274126177;
    return ((h >> 16) & 0xFF) / 255.0;
  }

  static void _paintCrayonStroke(
    Canvas canvas,
    List<Offset> pts,
    StrokeData stroke,
    double w,
    double op,
    double angleRad, {
    required double coreOpacity,
    required double toothThreshold,
    required int grainDensity,
    required double spreadFactor,
    bool chunkyWax = false,
  }) {
    final rng = math.Random(stroke.seed);
    final samples = _resample(pts, math.max(2.0, w * 0.17));
    final paint = Paint()..style = PaintingStyle.fill;

    if (coreOpacity > 0.05) {
      final coreGrad = _buildStrokeGradientShader(stroke, w);
      final corePaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.72
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      if (coreGrad != null) {
        corePaint.shader = coreGrad;
        corePaint.color = Colors.white.withValues(alpha: op * coreOpacity);
      } else {
        corePaint.color =
            stroke.swatch.representativeColor.withValues(alpha: op * coreOpacity);
      }
      _drawSmoothPathOrDot(canvas, pts, corePaint, w * 0.36);
    }

    for (int s = 0; s < samples.length; s++) {
      final p = samples[s];
      final col = stroke.swatch.sampleAt(s / math.max(1, samples.length - 1));
      final highlightCol = Color.lerp(col, Colors.white, 0.16) ?? col;

      for (int i = 0; i < grainDensity; i++) {
        final a = rng.nextDouble() * 2 * math.pi;
        final dist = math.pow(rng.nextDouble(), 0.72).toDouble() *
            (w * 0.52 * spreadFactor);
        final px = p.dx + math.cos(a) * dist;
        final py = p.dy + math.sin(a) * dist;
        final tooth = _paperToothFactor(px, py, scale: chunkyWax ? 4.8 : 3.6);
        if (tooth < toothThreshold) continue;

        final strength =
            ((tooth - toothThreshold) / (1.0 - toothThreshold)).clamp(0.25, 1.0);
        paint.color = (i == 0 ? highlightCol : col).withValues(
          alpha: (op * (0.42 + 0.52 * strength)).clamp(0.05, 1.0),
        );

        if (chunkyWax) {
          canvas.save();
          canvas.translate(px, py);
          canvas.rotate(angleRad);
          final rw = math.max(2.2, w * (0.14 + rng.nextDouble() * 0.14));
          final rh = math.max(1.5, rw * 0.62);
          canvas.drawOval(
            Rect.fromCenter(center: Offset.zero, width: rw, height: rh),
            paint,
          );
          canvas.restore();
        } else {
          final r = math.max(1.2, w * (0.07 + rng.nextDouble() * 0.1));
          canvas.drawCircle(Offset(px, py), r, paint);
        }
      }
    }
  }

  static void _paintWaterCrayon(
    Canvas canvas,
    List<Offset> pts,
    StrokeData stroke,
    double w,
    double op,
    double angleRad,
  ) {
    final base = stroke.swatch.representativeColor;
    _drawSmoothPathOrDot(
      canvas,
      pts,
      Paint()
        ..color = base.withValues(alpha: op * 0.34)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 1.08
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..maskFilter = MaskFilter.blur(
          BlurStyle.normal,
          math.max(1.8, w * 0.15),
        ),
      w * 0.52,
    );
    _paintCrayonStroke(
      canvas,
      pts,
      stroke,
      w * 0.92,
      op * 0.88,
      angleRad,
      coreOpacity: 0.14,
      toothThreshold: 0.45,
      grainDensity: 11,
      spreadFactor: 0.88,
    );
  }

  // ---------------------------------------------------------------------------
  // PASTELS (powdery soft chalk pastels & creamy impasto oil pastels)
  // ---------------------------------------------------------------------------

  static void _paintChalkPastel(
    Canvas canvas,
    List<Offset> pts,
    StrokeData stroke,
    double w,
    double op, {
    required double blurFactor,
    required double cloudOpacity,
    required int dustDensity,
    required double spreadFactor,
  }) {
    final rng = math.Random(stroke.seed);
    final base = stroke.swatch.representativeColor;
    final cloudGrad = _buildStrokeGradientShader(stroke, w);
    final cloudPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.95
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..maskFilter = MaskFilter.blur(
        BlurStyle.normal,
        math.max(2.2, w * blurFactor),
      );
    if (cloudGrad != null) {
      cloudPaint.shader = cloudGrad;
      cloudPaint.color = Colors.white.withValues(alpha: op * cloudOpacity);
    } else {
      cloudPaint.color = base.withValues(alpha: op * cloudOpacity);
    }
    _drawSmoothPathOrDot(canvas, pts, cloudPaint, w * 0.48);

    final samples = _resample(pts, math.max(2.2, w * 0.2));
    final dustPaint = Paint()..style = PaintingStyle.fill;
    for (int s = 0; s < samples.length; s++) {
      final p = samples[s];
      final col = stroke.swatch.sampleAt(s / math.max(1, samples.length - 1));
      final chalkLight = Color.lerp(col, Colors.white, 0.24) ?? col;
      for (int i = 0; i < dustDensity; i++) {
        final a = rng.nextDouble() * 2 * math.pi;
        final d = math.pow(rng.nextDouble(), 0.95).toDouble() *
            (w * 0.62 * spreadFactor);
        final px = p.dx + math.cos(a) * d;
        final py = p.dy + math.sin(a) * d;
        final tooth = _paperToothFactor(px, py, scale: 3.2);
        if (tooth < 0.3) continue;
        dustPaint.color = (i % 4 == 0 ? chalkLight : col).withValues(
          alpha: op * (0.24 + 0.44 * tooth),
        );
        canvas.drawCircle(
          Offset(px, py),
          0.9 + rng.nextDouble() * math.max(1.4, w * 0.095),
          dustPaint,
        );
      }
    }
  }

  static void _paintOilPastel(
    Canvas canvas,
    List<Offset> pts,
    StrokeData stroke,
    double w,
    double op,
    double angleRad,
  ) {
    final rng = math.Random(stroke.seed);
    final base = stroke.swatch.representativeColor;
    final path = _buildSmoothPath(pts);

    // Rich creamy pigment body
    final bodyGrad = _buildStrokeGradientShader(stroke, w);
    final bodyPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.88
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    if (bodyGrad != null) {
      bodyPaint.shader = bodyGrad;
      bodyPaint.color = Colors.white.withValues(alpha: op * 0.84);
    } else {
      bodyPaint.color = base.withValues(alpha: op * 0.84);
    }
    _drawSmoothPathOrDot(canvas, pts, bodyPaint, w * 0.44);

    // Directional buttery oil-pastel ridges
    final perpX = -math.sin(angleRad);
    final perpY = math.cos(angleRad);
    for (int ridge = -2; ridge <= 2; ridge++) {
      final frac = ridge / 2.0;
      final shift = Offset(perpX * frac * w * 0.34, perpY * frac * w * 0.34);
      final tint = ridge.isEven
          ? Color.lerp(base, Colors.white, 0.18)!
          : Color.lerp(base, Colors.black, 0.14)!;
      canvas.save();
      canvas.translate(shift.dx, shift.dy);
      canvas.drawPath(
        path,
        Paint()
          ..color = tint.withValues(alpha: op * (0.45 + 0.18 * (1 - frac.abs())))
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(1.6, w * 0.16)
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
      canvas.restore();
    }

    // Creamy toothy flecks along stroke edges
    final samples = _resample(pts, math.max(2.4, w * 0.22));
    final fleckPaint = Paint()..style = PaintingStyle.fill;
    for (int s = 0; s < samples.length; s++) {
      final p = samples[s];
      final col = stroke.swatch.sampleAt(s / math.max(1, samples.length - 1));
      for (int i = 0; i < 6; i++) {
        final px = p.dx + (rng.nextDouble() - 0.5) * w * 1.05;
        final py = p.dy + (rng.nextDouble() - 0.5) * w * 1.05;
        if (_paperToothFactor(px, py, scale: 4.5) < 0.48) continue;
        fleckPaint.color = col.withValues(alpha: op * 0.72);
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(px, py),
            width: math.max(2.0, w * 0.18),
            height: math.max(1.4, w * 0.11),
          ),
          fleckPaint,
        );
      }
    }
  }

  static void _paintChalkStick(
    Canvas canvas,
    List<Offset> pts,
    StrokeData stroke,
    double w,
    double op,
    double angleRad,
  ) {
    final rng = math.Random(stroke.seed);
    final samples = _resample(pts, math.max(2.4, w * 0.18));
    final paint = Paint()..style = PaintingStyle.fill;

    for (int s = 0; s < samples.length; s++) {
      final p = samples[s];
      final col = stroke.swatch.sampleAt(s / math.max(1, samples.length - 1));
      canvas.save();
      canvas.translate(p.dx, p.dy);
      canvas.rotate(angleRad);

      // Broad flat chalk stamp broken into chalky sub-blocks
      for (int band = -2; band <= 2; band++) {
        final tooth = _paperToothFactor(
          p.dx + band * 3.5,
          p.dy - band * 2.5,
          scale: 3.4,
        );
        if (tooth < 0.25 && rng.nextBool()) continue;
        paint.color = col.withValues(alpha: op * (0.28 + 0.42 * tooth));
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(band * w * 0.16, (rng.nextDouble() - 0.5) * 2.4),
              width: w * 0.22,
              height: w * 0.52,
            ),
            const Radius.circular(2),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  static void _paintConfetti(
    Canvas canvas,
    List<Offset> pts,
    StrokeData stroke,
    double w,
    double op,
    double angleRad,
  ) {
    final rng = math.Random(stroke.seed);
    final samples = _resample(pts, math.max(8.0, w * 0.55));
    final colors = [
      const Color(0xFFFF595E),
      const Color(0xFFFFCA3A),
      const Color(0xFF8AC926),
      const Color(0xFF1982C4),
      const Color(0xFF6A4C93),
    ];

    for (final p in samples) {
      for (int i = 0; i < 3; i++) {
        final a = rng.nextDouble() * 2 * math.pi;
        final d = rng.nextDouble() * w * 0.85;
        final c = colors[rng.nextInt(colors.length)].withValues(alpha: op * 0.9);
        canvas.save();
        canvas.translate(p.dx + math.cos(a) * d, p.dy + math.sin(a) * d);
        canvas.rotate(angleRad + rng.nextDouble() * math.pi);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: w * 0.35, height: w * 0.18),
            const Radius.circular(2),
          ),
          Paint()..color = c,
        );
        canvas.restore();
      }
    }
  }

  static void _paintPrismRibbon(
    Canvas canvas,
    List<Offset> pts,
    double w,
    double op,
    double angleRad,
  ) {
    final samples = _resample(pts, math.max(2.0, w * 0.16));
    final perpX = -math.sin(angleRad);
    final perpY = math.cos(angleRad);
    const bandColors = [
      Color(0xFFFF4D6D),
      Color(0xFFFFBE0B),
      Color(0xFF06D6A0),
      Color(0xFF3A86FF),
    ];

    for (final p in samples) {
      for (int b = 0; b < bandColors.length; b++) {
        final frac = (b / (bandColors.length - 1)) - 0.5;
        final c = Offset(p.dx + perpX * frac * w * 0.78, p.dy + perpY * frac * w * 0.78);
        canvas.drawCircle(
          c,
          math.max(1.5, w * 0.16),
          Paint()..color = bandColors[b].withValues(alpha: op * 0.85),
        );
      }
    }
  }

  static void _paintPatternStroke(
    Canvas canvas,
    List<Offset> pts,
    StrokeData stroke,
    TextureCache textures,
    TexturePatternKind fallbackKind,
    double w,
    double op,
  ) {
    final kind = stroke.swatch.textureKind ?? fallbackKind;
    final fg = stroke.swatch.kind == SwatchKind.texture
        ? stroke.swatch.primaryColor
        : Color.lerp(stroke.swatch.representativeColor, Colors.black, 0.28)!;
    final bg = stroke.swatch.kind == SwatchKind.texture
        ? stroke.swatch.secondaryColor
        : Color.lerp(stroke.swatch.representativeColor, Colors.white, 0.35)!;

    final shader = textures.getCachedShader(kind, fg, bg, tileSize: 48);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    if (shader != null) {
      paint.shader = shader;
      paint.color = Colors.white.withValues(alpha: op);
    } else {
      paint.color = stroke.swatch.representativeColor.withValues(alpha: op);
    }
    _drawSmoothPathOrDot(canvas, pts, paint, w * 0.5);
  }

  static void _paintStipple(
    Canvas canvas,
    List<Offset> pts,
    StrokeData stroke,
    double w,
    double op,
  ) {
    final rng = math.Random(stroke.seed);
    final samples = _resample(pts, math.max(4.0, w * 0.4));
    final paint = Paint()..style = PaintingStyle.fill;

    for (int s = 0; s < samples.length; s++) {
      final p = samples[s];
      final col = stroke.swatch.sampleAt(s / math.max(1, samples.length - 1));
      final dots = (w * 0.45).round().clamp(4, 16);
      for (int i = 0; i < dots; i++) {
        final a = rng.nextDouble() * 2 * math.pi;
        final d = math.sqrt(rng.nextDouble()) * w * 0.55;
        final r = math.max(1.1, w * (0.06 + rng.nextDouble() * 0.08));
        paint.color = col.withValues(alpha: op * (0.65 + rng.nextDouble() * 0.35));
        canvas.drawCircle(
          Offset(p.dx + math.cos(a) * d, p.dy + math.sin(a) * d),
          r,
          paint,
        );
      }
    }
  }
}
