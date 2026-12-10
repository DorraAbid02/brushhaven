import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../engine/canvas_controller.dart';
import '../../theme/art_desk_theme.dart';

/// Collapsible edge vertical Brush Size & Opacity sliders for Studio mode,
/// adapting cleanly to short viewports so it never overflows vertically.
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

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final colors = widget.deskColors;
    final previewColor = ctrl.selectedSwatch.representativeColor;

    return LayoutBuilder(
      builder: (context, constraints) {
        final availH = constraints.maxHeight.isFinite
            ? constraints.maxHeight
            : 360.0;
        // Dynamically scale each slider track height when vertical space is tight
        final sliderH = ((availH - 120) * 0.45).clamp(58.0, 108.0);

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
                  width: 58,
                  constraints: BoxConstraints(maxHeight: math.max(120, availH)),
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
                  child: SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Live circular tip preview (tap to collapse)
                        GestureDetector(
                          onTap: () => setState(() => _collapsed = true),
                          child: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: colors.surfaceMuted,
                              shape: BoxShape.circle,
                              border: Border.all(color: colors.border),
                            ),
                            child: Center(
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 120),
                                width: (ctrl.brushSize / 64.0 * 26.0)
                                    .clamp(5.0, 28.0),
                                height: (ctrl.brushSize / 64.0 * 26.0)
                                    .clamp(5.0, 28.0),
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
                                      color:
                                          previewColor.withValues(alpha: 0.25),
                                      blurRadius: 4,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '${ctrl.brushSize.round()}px',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            color: colors.textSecondary,
                          ),
                        ),
                        _VerticalMiniSlider(
                          height: sliderH,
                          value: ctrl.brushSize,
                          min: 2,
                          max: 64,
                          accent: colors.accent,
                          trackColor: colors.border,
                          onChanged: ctrl.setBrushSize,
                        ),
                        const SizedBox(height: 4),
                        Container(
                          height: 1,
                          width: 30,
                          color: colors.border,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${(ctrl.brushOpacity * 100).round()}%',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            color: colors.textSecondary,
                          ),
                        ),
                        _VerticalMiniSlider(
                          height: sliderH,
                          value: ctrl.brushOpacity,
                          min: 0.1,
                          max: 1.0,
                          accent: colors.accent,
                          trackColor: colors.border,
                          onChanged: ctrl.setBrushOpacity,
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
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

class _VerticalMiniSlider extends StatelessWidget {
  const _VerticalMiniSlider({
    required this.height,
    required this.value,
    required this.min,
    required this.max,
    required this.accent,
    required this.trackColor,
    required this.onChanged,
  });

  final double height;
  final double value;
  final double min;
  final double max;
  final Color accent;
  final Color trackColor;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: 34,
      child: RotatedBox(
        quarterTurns: 3,
        child: SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 4,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7.0),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 13),
            activeTrackColor: accent,
            inactiveTrackColor: trackColor,
            thumbColor: accent,
          ),
          child: Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            onChanged: onChanged,
          ),
        ),
      ),
    );
  }
}
