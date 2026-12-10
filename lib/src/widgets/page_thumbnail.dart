import 'package:material_ui/material_ui.dart';
import '../data/coloring_pages.dart';

/// Displays either a downloaded PNG asset coloring page or procedural vector line art.
class ColoringPageThumbnail extends StatelessWidget {
  const ColoringPageThumbnail({
    super.key,
    required this.page,
  });

  final ColoringPageDef page;

  @override
  Widget build(BuildContext context) {
    if (page.assetPath != null) {
      return ColoredBox(
        color: Colors.white,
        child: Image.asset(
          page.assetPath!,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.medium,
        ),
      );
    }
    return CustomPaint(
      painter: _VectorThumbPainter(page),
    );
  }
}

class _VectorThumbPainter extends CustomPainter {
  const _VectorThumbPainter(this.page);
  final ColoringPageDef page;

  @override
  void paint(Canvas canvas, Size size) {
    page.drawLineArt?.call(canvas, size);
  }

  @override
  bool shouldRepaint(covariant _VectorThumbPainter oldDelegate) =>
      oldDelegate.page.id != page.id;
}
