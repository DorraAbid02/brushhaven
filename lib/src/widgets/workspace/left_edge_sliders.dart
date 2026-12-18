import 'dart:math' as math;
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import '../../engine/canvas_controller.dart';
import '../../theme/art_desk_theme.dart';

/// Collapsible edge vertical Brush Size & Opacity sliders for Studio mode,
/// with + above and - below each slider and instant zero-lag vertical touch tracking.
class LeftEdgeSliders extends StatefulWidget {
  const LeftEdgeSliders({
    super.key,
    required this.controller,
    required this.deskColors,
    this.isRightEdge = false,
    this.onFlipEdge,
  });

  final ColoringCanvasController controller;
  final ArtDeskColors deskColors;
  final bool isRightEdge;
  final VoidCallback? onFlipEdge;

  @override
  State<LeftEdgeSliders> createState() => _LeftEdgeSlidersState();
}

class _LeftEdgeSlidersState extends State<LeftEdgeSliders> {
  bool _collapsed = false;

  void _stepSize(int delta) {
    final next = (widget.controller.brushSize.round() + delta).clamp(1, 64);
    widget.controller.setBrushSize(next.toDouble());
  }

  void _stepOpacity(int deltaPct) {
    final curPct = (widget.controller.brushOpacity * 100).round();
    final nextPct = (curPct + deltaPct).clamp(10, 100);
    widget.controller.setBrushOpacity(nextPct / 100.0);
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final colors = widget.deskColors;
    final previewColor = ctrl.selectedSwatch.representativeColor;
    final sizePx = ctrl.brushSize.round().clamp(1, 64);
    final opacityPct = (ctrl.brushOpacity * 100).round().clamp(10, 100);

    return LayoutBuilder(
      builder: (context, constraints) {
        final availH = constraints.maxHeight.isFinite
            ? constraints.maxHeight
            : 400.0;
        final sliderH = ((availH - 224) * 0.48).clamp(44.0, 104.0);

        return AnimatedSize(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          alignment: widget.isRightEdge
              ? Alignment.centerRight
              : Alignment.centerLeft,
          child: _collapsed
              ? _CollapsedTab(
                  colors: colors,
                  previewColor: previewColor,
                  opacity: ctrl.brushOpacity,
                  isRightEdge: widget.isRightEdge,
                  onTap: () => setState(() => _collapsed = false),
                )
              : Container(
                  width: 56,
                  constraints: BoxConstraints(maxHeight: math.max(140, availH)),
                  padding: const EdgeInsets.symmetric(
                    vertical: 8,
                    horizontal: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surface.withValues(alpha: 0.94),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: colors.border),
                    boxShadow: [
                      BoxShadow(
                        color: colors.shadow,
                        blurRadius: 16,
                        offset: const Offset(2, 4),
                      ),
                    ],
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: SizedBox(
                      width: 48,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Live circular tip preview (tap to collapse)
                          GestureDetector(
                            onTap: () => setState(() => _collapsed = true),
                            child: Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: colors.surfaceMuted,
                                shape: BoxShape.circle,
                                border: Border.all(color: colors.border),
                              ),
                              child: Center(
                                child: Container(
                                  width: (ctrl.brushSize / 64.0 * 24.0)
                                      .clamp(2.5, 26.0),
                                  height: (ctrl.brushSize / 64.0 * 24.0)
                                      .clamp(2.5, 26.0),
                                  decoration: BoxDecoration(
                                    color: previewColor.withValues(
                                      alpha: ctrl.brushOpacity.clamp(0.12, 1.0),
                                    ),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: previewColor.computeLuminance() > 0.78
                                          ? colors.textPrimary
                                              .withValues(alpha: 0.45)
                                          : colors.surface,
                                      width: 1.5,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: previewColor.withValues(
                                          alpha: 0.25,
                                        ),
                                        blurRadius: 4,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 5),

                          // Size Readout + Vertical (+/-) Slider
                          Text(
                            '${sizePx}px',
                            key: const ValueKey('lbl_brush_size_px'),
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              color: colors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 3),
                          _StepBtn(
                            key: const ValueKey('btn_size_plus'),
                            icon: Icons.add_rounded,
                            enabled: sizePx < 64,
                            colors: colors,
                            onTap: () => _stepSize(1),
                          ),
                          _SmoothVerticalSlider(
                            key: const ValueKey('slider_brush_size'),
                            height: sliderH,
                            value: ctrl.brushSize,
                            min: 1.0,
                            max: 64.0,
                            accent: colors.accent,
                            trackColor: colors.border,
                            thumbRingColor: colors.surface,
                            onChanged: ctrl.setBrushSize,
                          ),
                          _StepBtn(
                            key: const ValueKey('btn_size_minus'),
                            icon: Icons.remove_rounded,
                            enabled: sizePx > 1,
                            colors: colors,
                            onTap: () => _stepSize(-1),
                          ),

                          const SizedBox(height: 6),
                          Container(
                            height: 1,
                            width: 30,
                            color: colors.border,
                          ),
                          const SizedBox(height: 6),

                          // Opacity Readout + Vertical (+/-) Slider
                          Text(
                            '$opacityPct%',
                            key: const ValueKey('lbl_brush_opacity_pct'),
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              color: colors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 3),
                          _StepBtn(
                            key: const ValueKey('btn_opacity_plus'),
                            icon: Icons.add_rounded,
                            enabled: opacityPct < 100,
                            colors: colors,
                            onTap: () => _stepOpacity(1),
                          ),
                          _SmoothVerticalSlider(
                            key: const ValueKey('slider_brush_opacity'),
                            height: sliderH,
                            value: ctrl.brushOpacity,
                            min: 0.1,
                            max: 1.0,
                            accent: colors.accent,
                            trackColor: colors.border,
                            thumbRingColor: colors.surface,
                            onChanged: ctrl.setBrushOpacity,
                          ),
                          _StepBtn(
                            key: const ValueKey('btn_opacity_minus'),
                            icon: Icons.remove_rounded,
                            enabled: opacityPct > 10,
                            colors: colors,
                            onTap: () => _stepOpacity(-1),
                          ),

                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (widget.onFlipEdge != null)
                                InkWell(
                                  onTap: widget.onFlipEdge,
                                  borderRadius: BorderRadius.circular(10),
                                  child: Padding(
                                    padding: const EdgeInsets.all(3),
                                    child: Icon(
                                      Icons.swap_horiz_rounded,
                                      size: 16,
                                      color: colors.textSecondary,
                                    ),
                                  ),
                                ),
                              InkWell(
                                onTap: () => setState(() => _collapsed = true),
                                borderRadius: BorderRadius.circular(12),
                                child: Padding(
                                  padding: const EdgeInsets.all(3),
                                  child: Icon(
                                    widget.isRightEdge
                                        ? Icons.chevron_right_rounded
                                        : Icons.chevron_left_rounded,
                                    size: 17,
                                    color: colors.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
        );
      },
    );
  }
}

/// Smooth zero-slop vertical slider:
/// - Dragging anywhere tracks 1:1 from the current value (never freezes on slop then jumps).
/// - Tapping sets the tapped position directly.
class _SmoothVerticalSlider extends StatefulWidget {
  const _SmoothVerticalSlider({
    super.key,
    required this.height,
    required this.value,
    required this.min,
    required this.max,
    required this.accent,
    required this.trackColor,
    required this.thumbRingColor,
    required this.onChanged,
  });

  final double height;
  final double value;
  final double min;
  final double max;
  final Color accent;
  final Color trackColor;
  final Color thumbRingColor;
  final ValueChanged<double> onChanged;

  @override
  State<_SmoothVerticalSlider> createState() => _SmoothVerticalSliderState();
}

class _SmoothVerticalSliderState extends State<_SmoothVerticalSlider> {
  static const double _thumbRadius = 7.0;
  double _dragStartValue = 0.0;
  double _dragStartY = 0.0;
  bool _isDragging = false;

  double get _usableTrack => math.max(16.0, widget.height - _thumbRadius * 2);

  double _valueFromLocalY(double localY) {
    final norm =
        (1.0 - ((localY - _thumbRadius) / _usableTrack)).clamp(0.0, 1.0);
    return widget.min + norm * (widget.max - widget.min);
  }

  void _onDragDown(DragDownDetails details) {
    _isDragging = true;
    _dragStartY = details.localPosition.dy;
    _dragStartValue = widget.value.clamp(widget.min, widget.max);
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (!_isDragging) {
      _isDragging = true;
      _dragStartY = details.localPosition.dy;
      _dragStartValue = widget.value.clamp(widget.min, widget.max);
    }
    final deltaY = details.localPosition.dy - _dragStartY;
    final normDelta = -deltaY / _usableTrack;
    final next = (_dragStartValue + normDelta * (widget.max - widget.min))
        .clamp(widget.min, widget.max);
    widget.onChanged(next);
  }

  void _onDragEnd([DragEndDetails? _]) {
    _isDragging = false;
  }

  @override
  Widget build(BuildContext context) {
    final norm = ((widget.value.clamp(widget.min, widget.max) - widget.min) /
            (widget.max - widget.min))
        .clamp(0.0, 1.0);
    final thumbY = _thumbRadius + (1.0 - norm) * _usableTrack;

    return RawGestureDetector(
      behavior: HitTestBehavior.opaque,
      gestures: {
        VerticalDragGestureRecognizer:
            GestureRecognizerFactoryWithHandlers<VerticalDragGestureRecognizer>(
          () => VerticalDragGestureRecognizer(),
          (instance) {
            instance
              ..onDown = _onDragDown
              ..onUpdate = _onDragUpdate
              ..onEnd = _onDragEnd
              ..onCancel = _onDragEnd;
          },
        ),
        TapGestureRecognizer:
            GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
          () => TapGestureRecognizer(),
          (instance) {
            instance.onTapUp = (d) {
              widget.onChanged(_valueFromLocalY(d.localPosition.dy));
            };
          },
        ),
      },
      child: SizedBox(
        width: 40,
        height: widget.height,
        child: CustomPaint(
          painter: _VerticalSliderPainter(
            thumbY: thumbY,
            thumbRadius: _thumbRadius,
            accent: widget.accent,
            trackColor: widget.trackColor,
            thumbRingColor: widget.thumbRingColor,
          ),
        ),
      ),
    );
  }
}

class _VerticalSliderPainter extends CustomPainter {
  const _VerticalSliderPainter({
    required this.thumbY,
    required this.thumbRadius,
    required this.accent,
    required this.trackColor,
    required this.thumbRingColor,
  });

  final double thumbY;
  final double thumbRadius;
  final Color accent;
  final Color trackColor;
  final Color thumbRingColor;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * 0.5;
    final topY = thumbRadius;
    final bottomY = size.height - thumbRadius;

    // Inactive background track
    canvas.drawLine(
      Offset(cx, topY),
      Offset(cx, bottomY),
      Paint()
        ..color = trackColor
        ..strokeWidth = 4.5
        ..strokeCap = StrokeCap.round,
    );

    // Active filled track (from bottom up to thumb)
    canvas.drawLine(
      Offset(cx, bottomY),
      Offset(cx, thumbY),
      Paint()
        ..color = accent
        ..strokeWidth = 4.5
        ..strokeCap = StrokeCap.round,
    );

    // Thumb shadow + outer ring + accent core
    canvas.drawCircle(
      Offset(cx, thumbY + 1),
      thumbRadius + 0.5,
      Paint()..color = Colors.black.withValues(alpha: 0.18),
    );
    canvas.drawCircle(
      Offset(cx, thumbY),
      thumbRadius,
      Paint()..color = thumbRingColor,
    );
    canvas.drawCircle(
      Offset(cx, thumbY),
      thumbRadius - 2.0,
      Paint()..color = accent,
    );
  }

  @override
  bool shouldRepaint(covariant _VerticalSliderPainter oldDelegate) =>
      oldDelegate.thumbY != thumbY ||
      oldDelegate.accent != accent ||
      oldDelegate.trackColor != trackColor;
}

class _StepBtn extends StatelessWidget {
  const _StepBtn({
    super.key,
    required this.icon,
    required this.enabled,
    required this.colors,
    required this.onTap,
  });

  final IconData icon;
  final bool enabled;
  final ArtDeskColors colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: enabled
          ? colors.surfaceMuted
          : colors.surfaceMuted.withValues(alpha: 0.4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: enabled ? colors.border : colors.border.withValues(alpha: 0.4),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: enabled ? onTap : null,
        child: SizedBox(
          width: 28,
          height: 19,
          child: Icon(
            icon,
            size: 13.5,
            color: enabled
                ? colors.textPrimary
                : colors.textSecondary.withValues(alpha: 0.35),
          ),
        ),
      ),
    );
  }
}

class _CollapsedTab extends StatelessWidget {
  const _CollapsedTab({
    required this.colors,
    required this.previewColor,
    required this.opacity,
    required this.isRightEdge,
    required this.onTap,
  });

  final ArtDeskColors colors;
  final Color previewColor;
  final double opacity;
  final bool isRightEdge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = isRightEdge
        ? const BorderRadius.horizontal(left: Radius.circular(16))
        : const BorderRadius.horizontal(right: Radius.circular(16));
    return Material(
      color: colors.surface.withValues(alpha: 0.94),
      elevation: 4,
      shadowColor: colors.shadow,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: colors.border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: previewColor.withValues(alpha: opacity.clamp(0.2, 1.0)),
                  shape: BoxShape.circle,
                  border: Border.all(color: colors.border),
                ),
              ),
              const SizedBox(height: 6),
              Icon(
                Icons.tune_rounded,
                size: 16,
                color: colors.textSecondary,
              ),
              Icon(
                isRightEdge
                    ? Icons.chevron_left_rounded
                    : Icons.chevron_right_rounded,
                size: 16,
                color: colors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
