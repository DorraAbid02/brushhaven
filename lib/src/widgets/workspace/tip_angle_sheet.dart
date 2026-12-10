import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../engine/brush_renderer.dart';
import '../../engine/canvas_controller.dart';
import '../../models/coloring_models.dart';
import '../../theme/art_desk_theme.dart';

/// Paints a geometric preview of any [BrushTipShape] rotated by [angleDeg].
class RotatedTipGlyph extends StatelessWidget {
  const RotatedTipGlyph({
    super.key,
    required this.tipShape,
    required this.angleDeg,
    required this.color,
    this.size = 24,
  });

  final BrushTipShape tipShape;
  final double angleDeg;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _TipShapeGeometryPainter(
          tipShape: tipShape,
          angleDeg: angleDeg,
          color: color,
        ),
      ),
    );
  }
}

class _TipShapeGeometryPainter extends CustomPainter {
  const _TipShapeGeometryPainter({
    required this.tipShape,
    required this.angleDeg,
    required this.color,
  });

  final BrushTipShape tipShape;
  final double angleDeg;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    final r = size.shortestSide * 0.36;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    canvas.save();
    canvas.translate(cx, cy);
    canvas.rotate(angleDeg * math.pi / 180.0);

    switch (tipShape) {
      case BrushTipShape.round:
        canvas.drawCircle(Offset.zero, r * 0.88, paint);
      case BrushTipShape.chisel:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: r * 2.1, height: r * 0.72),
            Radius.circular(r * 0.2),
          ),
          paint,
        );
      case BrushTipShape.oval:
        canvas.drawOval(
          Rect.fromCenter(center: Offset.zero, width: r * 2.0, height: r * 1.15),
          paint,
        );
      case BrushTipShape.square:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: r * 1.65, height: r * 1.65),
            Radius.circular(r * 0.2),
          ),
          paint,
        );
      case BrushTipShape.calligraphy:
        final nib = Path()
          ..moveTo(r * 1.15, 0)
          ..lineTo(-r * 0.35, -r * 0.7)
          ..lineTo(-r * 1.05, 0)
          ..lineTo(-r * 0.35, r * 0.7)
          ..close();
        canvas.drawPath(nib, paint);
      case BrushTipShape.star:
        final star = Path();
        for (int i = 0; i < 10; i++) {
          final rad = i.isEven ? r * 1.05 : r * 0.45;
          final a = -math.pi / 2 + i * math.pi / 5;
          final pt = Offset(math.cos(a) * rad, math.sin(a) * rad);
          if (i == 0) {
            star.moveTo(pt.dx, pt.dy);
          } else {
            star.lineTo(pt.dx, pt.dy);
          }
        }
        star.close();
        canvas.drawPath(star, paint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _TipShapeGeometryPainter oldDelegate) =>
      oldDelegate.tipShape != tipShape ||
      oldDelegate.angleDeg != angleDeg ||
      oldDelegate.color != color;
}

/// Overlay sheet for selecting Brush Tip Geometry and Angle without squeezing the canvas.
class TipAngleBottomSheet extends StatelessWidget {
  const TipAngleBottomSheet({
    super.key,
    required this.controller,
    required this.deskColors,
  });

  final ColoringCanvasController controller;
  final ArtDeskColors deskColors;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final colors = deskColors;
        final activeColor = controller.selectedSwatch.representativeColor;

        return SafeArea(
          child: Container(
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(26)),
              border: Border(top: BorderSide(color: colors.border)),
              boxShadow: [
                BoxShadow(
                  color: colors.shadow,
                  blurRadius: 24,
                  offset: const Offset(0, -6),
                ),
              ],
            ),
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 18),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: colors.border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Header + Done
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Brush Nib & Angle',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                      Text(
                        '${controller.tipShape.label} • ${controller.brushAngleDeg.round()}°',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: colors.accent,
                        ),
                      ),
                      const SizedBox(width: 6),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed: () => Navigator.pop(context),
                        icon: Icon(
                          Icons.close_rounded,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Live Tip Silhouette + Live Stroke Preview Card
                  Container(
                    height: 68,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: colors.surfaceMuted,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: colors.border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: colors.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: colors.border),
                          ),
                          child: Center(
                            child: RotatedTipGlyph(
                              tipShape: controller.tipShape,
                              angleDeg: controller.brushAngleDeg,
                              color: activeColor,
                              size: 38,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: ColoredBox(
                              color: colors.isDark
                                  ? const Color(0xFF1A1A20)
                                  : const Color(0xFFFFFDF9),
                              child: CustomPaint(
                                size: Size.infinite,
                                painter: _LiveTipCurvePainter(
                                  controller: controller,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 6 Visual Tip Shape Cards
                  Text(
                    'Tip Geometry',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 3,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 1.75,
                    children: [
                      for (final tip in BrushTipShape.values)
                        GestureDetector(
                          onTap: () {
                            controller.triggerHaptic();
                            controller.setTipShape(tip);
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            decoration: BoxDecoration(
                              color: controller.tipShape == tip
                                  ? colors.accent.withValues(alpha: 0.14)
                                  : colors.surfaceMuted,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: controller.tipShape == tip
                                    ? colors.accent
                                    : colors.border,
                                width: controller.tipShape == tip ? 1.8 : 1.0,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                RotatedTipGlyph(
                                  tipShape: tip,
                                  angleDeg: controller.brushAngleDeg,
                                  color: controller.tipShape == tip
                                      ? colors.accent
                                      : colors.textPrimary,
                                  size: 20,
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    tip.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: controller.tipShape == tip
                                          ? FontWeight.w800
                                          : FontWeight.w600,
                                      color: controller.tipShape == tip
                                          ? colors.accent
                                          : colors.textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Quick Angle Presets + Smooth Slider
                  Row(
                    children: [
                      Text(
                        'Angle',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: colors.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (final deg in const [0, 35, 45, 90, 135])
                                Padding(
                                  padding: const EdgeInsets.only(right: 6),
                                  child: ChoiceChip(
                                    label: Text('$deg°'),
                                    selected:
                                        (controller.brushAngleDeg.round() - deg)
                                                .abs() <=
                                            2,
                                    showCheckmark: false,
                                    visualDensity: VisualDensity.compact,
                                    selectedColor:
                                        colors.accent.withValues(alpha: 0.16),
                                    backgroundColor: colors.surfaceMuted,
                                    side: BorderSide(
                                      color: (controller.brushAngleDeg.round() -
                                                      deg)
                                                  .abs() <=
                                              2
                                          ? colors.accent
                                          : colors.border,
                                    ),
                                    labelStyle: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: colors.textPrimary,
                                    ),
                                    onSelected: (_) {
                                      controller.triggerHaptic();
                                      controller.setBrushAngle(deg.toDouble());
                                    },
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: controller.brushAngleDeg,
                    min: 0,
                    max: 180,
                    activeColor: colors.accent,
                    onChanged: controller.setBrushAngle,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _LiveTipCurvePainter extends CustomPainter {
  const _LiveTipCurvePainter({required this.controller});
  final ColoringCanvasController controller;

  @override
  void paint(Canvas canvas, Size size) {
    final pts = <Offset>[];
    const count = 20;
    for (var i = 0; i < count; i++) {
      final t = i / (count - 1);
      final x = 14 + t * (size.width - 28);
      final y =
          size.height * 0.5 + math.sin(t * math.pi * 2.0) * (size.height * 0.25);
      pts.add(Offset(x, y));
    }
    final tool = controller.selectedTool.isPointTool
        ? BrushTool.calligraphyPen
        : controller.selectedTool;
    BrushRenderer.paintStroke(
      canvas,
      StrokeData(
        tool: tool,
        swatch: controller.selectedSwatch,
        size: 13.0,
        opacity: controller.brushOpacity,
        tipShape: controller.tipShape,
        angleDeg: controller.brushAngleDeg,
        points: pts,
        seed: 77,
      ),
      controller.textures,
    );
  }

  @override
  bool shouldRepaint(covariant _LiveTipCurvePainter oldDelegate) => true;
}
