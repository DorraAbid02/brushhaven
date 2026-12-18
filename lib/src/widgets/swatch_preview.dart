import 'package:material_ui/material_ui.dart';
import '../engine/texture_generator.dart';
import '../models/coloring_models.dart';

/// Renders a visual thumbnail of any [AppSwatch] (solid, gradient, or procedural texture).
class SwatchPreviewTile extends StatelessWidget {
  const SwatchPreviewTile({
    super.key,
    required this.swatch,
    this.size = 42,
    this.isSelected = false,
    this.borderRadius = 12,
  });

  final AppSwatch swatch;
  final double size;
  final bool isSelected;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final isLight = swatch.kind == SwatchKind.solid &&
        swatch.primaryColor.computeLuminance() > 0.88;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 140),
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: isSelected
              ? const Color(0xFF2563EB)
              : isLight
                  ? const Color(0xFFCBD5E1)
                  : Colors.black.withValues(alpha: 0.14),
          width: isSelected ? 3 : 1.2,
        ),
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: const Color(0xFF2563EB).withValues(alpha: 0.28),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular((borderRadius - 2).clamp(2, 50)),
        child: _buildFill(),
      ),
    );
  }

  Widget _buildFill() {
    switch (swatch.kind) {
      case SwatchKind.solid:
        return SizedBox.expand(
          child: ColoredBox(color: swatch.primaryColor),
        );
      case SwatchKind.gradient:
        final grad = swatch.toGradient();
        return SizedBox.expand(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: grad,
              color: grad == null ? swatch.primaryColor : null,
            ),
          ),
        );
      case SwatchKind.texture:
        return SizedBox.expand(
          child: RepaintBoundary(
            child: CustomPaint(
              size: Size.infinite,
              painter: _TextureThumbPainter(
                kind: swatch.textureKind ?? TexturePatternKind.canvasWeave,
                foreground: swatch.primaryColor,
                background: swatch.secondaryColor,
              ),
            ),
          ),
        );
    }
  }
}

class _TextureThumbPainter extends CustomPainter {
  const _TextureThumbPainter({
    required this.kind,
    required this.foreground,
    required this.background,
  });

  final TexturePatternKind kind;
  final Color foreground;
  final Color background;

  @override
  void paint(Canvas canvas, Size size) {
    TextureCache.paintTextureTile(
      canvas: canvas,
      size: size,
      kind: kind,
      foreground: foreground,
      background: background,
    );
  }

  @override
  bool shouldRepaint(covariant _TextureThumbPainter oldDelegate) =>
      oldDelegate.kind != kind ||
      oldDelegate.foreground != foreground ||
      oldDelegate.background != background;
}
