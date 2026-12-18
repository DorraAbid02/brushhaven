import 'package:material_ui/material_ui.dart';

/// Rounded-square BrushHaven app icon badge rendered from [assets/icon/app_icon.png].
class BrushHavenBadge extends StatelessWidget {
  const BrushHavenBadge({
    super.key,
    this.size = 36,
    this.borderColor,
  });

  final double size;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final radius = (size * 0.27).clamp(6.0, 22.0);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFFFAF7F2),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: borderColor ?? Colors.black.withValues(alpha: 0.08),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: size * 0.25,
            offset: Offset(0, size * 0.08),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius - 1),
        child: Image.asset(
          'assets/icon/app_icon.png',
          fit: BoxFit.cover,
          cacheWidth: (size * 3).round().clamp(120, 384),
          gaplessPlayback: true,
        ),
      ),
    );
  }
}
