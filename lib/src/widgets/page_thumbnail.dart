import 'dart:ui' as ui;
import 'package:material_ui/material_ui.dart';
import '../data/coloring_pages.dart';
import '../engine/canvas_controller.dart';
import '../theme/art_desk_theme.dart';
import 'workspace/paper_and_effects_painter.dart';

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

/// Renders a live composite preview of an in-progress coloring page
/// (paper tone + paper grain + colored paint layer + finishing effect + outlines)
/// so "My Works" cards show the user's actual coloring rather than blank outlines.
class InProgressArtworkPreview extends StatelessWidget {
  const InProgressArtworkPreview({
    super.key,
    required this.page,
    required this.pageIndex,
    required this.canvasController,
  });

  final ColoringPageDef page;
  final int pageIndex;
  final ColoringCanvasController canvasController;

  @override
  Widget build(BuildContext context) {
    final layer = canvasController.layerForPage(pageIndex);
    if (layer == null) {
      return ColoringPageThumbnail(page: page);
    }
    final art = canvasController.preparedArtForPage(pageIndex);
    final outlineOverlay = art?.outlineOverlay;

    return Center(
      child: AspectRatio(
        aspectRatio: kCanvasLogicalSize.width / kCanvasLogicalSize.height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(
              painter: _InProgressCompositePainter(
                paperColor: canvasController.paperColor,
                paperTexture: canvasController.paperTexture,
                finishingEffect: canvasController.finishingEffect,
                effectIntensity: canvasController.effectIntensity,
                layer: layer,
                outlineOverlay: outlineOverlay,
                vectorFallbackPage: outlineOverlay == null ? page : null,
              ),
            ),
            if (outlineOverlay == null && page.assetPath != null)
              ColorFiltered(
                colorFilter: const ColorFilter.matrix([
                  0, 0, 0, 0, 18,
                  0, 0, 0, 0, 18,
                  0, 0, 0, 0, 22,
                  -0.48, -0.48, -0.48, 0, 360,
                ]),
                child: Image.asset(
                  page.assetPath!,
                  fit: BoxFit.fill,
                  filterQuality: FilterQuality.medium,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _InProgressCompositePainter extends CustomPainter {
  const _InProgressCompositePainter({
    required this.paperColor,
    required this.paperTexture,
    required this.finishingEffect,
    required this.effectIntensity,
    required this.layer,
    required this.outlineOverlay,
    required this.vectorFallbackPage,
  });

  final Color paperColor;
  final PaperTextureKind paperTexture;
  final FinishingEffectKind finishingEffect;
  final double effectIntensity;
  final ui.Image layer;
  final ui.Image? outlineOverlay;
  final ColoringPageDef? vectorFallbackPage;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = paperColor);
    PaperAndEffectsHelper.paintPaperTexture(canvas, size, paperTexture);

    canvas.drawImageRect(
      layer,
      Rect.fromLTWH(0, 0, layer.width.toDouble(), layer.height.toDouble()),
      rect,
      Paint()..filterQuality = FilterQuality.medium,
    );

    PaperAndEffectsHelper.paintFinishingEffect(
      canvas,
      size,
      finishingEffect,
      effectIntensity,
    );

    if (outlineOverlay != null) {
      canvas.drawImageRect(
        outlineOverlay!,
        Rect.fromLTWH(
          0,
          0,
          outlineOverlay!.width.toDouble(),
          outlineOverlay!.height.toDouble(),
        ),
        rect,
        Paint()..filterQuality = FilterQuality.medium,
      );
    } else if (vectorFallbackPage?.drawLineArt != null) {
      vectorFallbackPage!.drawLineArt!(canvas, size);
    }
  }

  @override
  bool shouldRepaint(covariant _InProgressCompositePainter oldDelegate) =>
      oldDelegate.layer != layer ||
      oldDelegate.outlineOverlay != outlineOverlay ||
      oldDelegate.paperColor != paperColor ||
      oldDelegate.paperTexture != paperTexture ||
      oldDelegate.finishingEffect != finishingEffect ||
      oldDelegate.effectIntensity != effectIntensity ||
      oldDelegate.vectorFallbackPage?.id != vectorFallbackPage?.id;
}
