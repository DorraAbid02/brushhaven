import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import '../data/coloring_pages.dart';
import '../engine/canvas_controller.dart';
import '../models/app_models.dart';
import '../models/coloring_models.dart';
import '../theme/art_desk_theme.dart';
import 'saved_artwork_image.dart';
import 'workspace/paper_and_effects_painter.dart';

/// Displays either a downloaded PNG/WebP coloring page or procedural vector line art
/// using the exact Studio paper/sticker framing (`4:5` logical sheet or transparent sticker mat).
class ColoringPageThumbnail extends StatelessWidget {
  const ColoringPageThumbnail({
    super.key,
    required this.page,
  });

  final ColoringPageDef page;

  @override
  Widget build(BuildContext context) {
    final ratio = kCanvasLogicalSize.width / kCanvasLogicalSize.height;
    if (page.assetPath != null) {
      if (page.isSticker) {
        return RepaintBoundary(
          child: Center(
            child: AspectRatio(
              aspectRatio: ratio,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    const CustomPaint(
                      painter: TransparencyCheckerboardPainter(cellSize: 10),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(5),
                      child: Image.asset(
                        page.assetPath!,
                        fit: BoxFit.contain,
                        cacheWidth: 320,
                        gaplessPlayback: true,
                        filterQuality: FilterQuality.low,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }
      return RepaintBoundary(
        child: Center(
          child: AspectRatio(
            aspectRatio: ratio,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: Colors.black.withValues(alpha: 0.08),
                  width: 1,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(9),
                child: Image.asset(
                  page.assetPath!,
                  fit: BoxFit.fill,
                  cacheWidth: 320,
                  gaplessPlayback: true,
                  filterQuality: FilterQuality.low,
                ),
              ),
            ),
          ),
        ),
      );
    }
    return RepaintBoundary(
      child: Center(
        child: AspectRatio(
          aspectRatio: ratio,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: CustomPaint(
              painter: _VectorThumbPainter(page),
            ),
          ),
        ),
      ),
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

/// Renders a saved [GalleryArtwork] framed to match how the canvas appears inside Studio
/// (transparency checkerboard for stickers; paper tone, aspect preset, and crisp border for sheets).
class SavedWorkCanvasPreview extends StatelessWidget {
  const SavedWorkCanvasPreview({
    super.key,
    required this.item,
    required this.memoryBytes,
    this.cacheWidth = 420,
    this.borderRadius = 10,
    required this.fallbackBuilder,
  });

  final GalleryArtwork item;
  final Uint8List? memoryBytes;
  final int? cacheWidth;
  final double borderRadius;
  final Widget Function(BuildContext context) fallbackBuilder;

  @override
  Widget build(BuildContext context) {
    final resolvedIdx = ColoringPages.resolvePageIndex(
      pageId: item.pageId,
      pageTitle: item.pageTitle,
      fallbackIndex: item.pageIndex,
    );
    final page = ColoringPages.all[resolvedIdx];
    final isSticker = page.isSticker;

    var logicalSize = kCanvasLogicalSize;
    if (page.isBlankCanvas && item.canvasPresetIndex != null) {
      final pIdx = item.canvasPresetIndex!
          .clamp(0, CanvasPreset.values.length - 1);
      logicalSize = CanvasPreset.values[pIdx].logicalSize;
    }

    final paperColor = item.paperColorValue != null
        ? Color(item.paperColorValue!)
        : Colors.white;

    return RepaintBoundary(
      child: Center(
        child: AspectRatio(
          aspectRatio: logicalSize.width / logicalSize.height,
          child: Container(
            decoration: BoxDecoration(
              color: isSticker ? Colors.transparent : paperColor,
              borderRadius: BorderRadius.circular(borderRadius),
              border: isSticker
                  ? null
                  : Border.all(
                      color: Colors.black.withValues(alpha: 0.08),
                      width: 1,
                    ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(
                isSticker ? borderRadius : math.max(2, borderRadius - 1),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (isSticker)
                    const CustomPaint(
                      painter: TransparencyCheckerboardPainter(cellSize: 10),
                    ),
                  buildSavedArtworkImage(
                    imagePath: item.imagePath,
                    memoryBytes: memoryBytes,
                    fit: BoxFit.fill,
                    cacheWidth: cacheWidth,
                    fallbackBuilder: fallbackBuilder,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Renders a live composite preview of an in-progress coloring page
/// (paper tone + paper grain + colored paint layer + finishing effect + outlines + placed stickers)
/// matching the exact canvas inside Studio.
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
    final stickers = canvasController.stickersForPage(pageIndex);
    if (layer == null && stickers.isEmpty) {
      return ColoringPageThumbnail(page: page);
    }
    final art = canvasController.preparedArtForPage(pageIndex);
    final outlineOverlay = art?.outlineOverlay;
    final logicalSize = canvasController.logicalSizeForPage(pageIndex);
    final paperColor = canvasController.paperColor;

    return RepaintBoundary(
      child: Center(
        child: AspectRatio(
          aspectRatio: logicalSize.width / logicalSize.height,
          child: Container(
            decoration: BoxDecoration(
              color: page.isSticker ? Colors.transparent : paperColor,
              borderRadius: BorderRadius.circular(10),
              border: page.isSticker
                  ? null
                  : Border.all(
                      color: Colors.black.withValues(alpha: 0.08),
                      width: 1,
                    ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(page.isSticker ? 10 : 9),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CustomPaint(
                    painter: _InProgressCompositePainter(
                      logicalSize: logicalSize,
                      paperColor: paperColor,
                      paperTexture: canvasController.paperTexture,
                      finishingEffect: canvasController.finishingEffect,
                      effectIntensity: canvasController.effectIntensity,
                      layer: layer,
                      outlineOverlay: outlineOverlay,
                      stickerBaseImage: art?.stickerBaseImage,
                      stickers: stickers,
                      isStickerPage: page.isSticker,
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
                        fit: page.isSticker ? BoxFit.contain : BoxFit.fill,
                        cacheWidth: 320,
                        gaplessPlayback: true,
                        filterQuality: FilterQuality.low,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InProgressCompositePainter extends CustomPainter {
  const _InProgressCompositePainter({
    required this.logicalSize,
    required this.paperColor,
    required this.paperTexture,
    required this.finishingEffect,
    required this.effectIntensity,
    required this.layer,
    required this.outlineOverlay,
    required this.stickerBaseImage,
    required this.stickers,
    required this.isStickerPage,
    required this.vectorFallbackPage,
  });

  final Size logicalSize;
  final Color paperColor;
  final PaperTextureKind paperTexture;
  final FinishingEffectKind finishingEffect;
  final double effectIntensity;
  final ui.Image? layer;
  final ui.Image? outlineOverlay;
  final ui.Image? stickerBaseImage;
  final List<PlacedSticker> stickers;
  final bool isStickerPage;
  final ColoringPageDef? vectorFallbackPage;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    if (isStickerPage || stickerBaseImage != null) {
      const TransparencyCheckerboardPainter(cellSize: 10).paint(canvas, size);
      if (stickerBaseImage != null) {
        canvas.saveLayer(rect, Paint());
      }
    }
    canvas.drawRect(rect, Paint()..color = paperColor);
    PaperAndEffectsHelper.paintPaperTexture(canvas, size, paperTexture);

    if (layer != null) {
      canvas.drawImageRect(
        layer!,
        Rect.fromLTWH(0, 0, layer!.width.toDouble(), layer!.height.toDouble()),
        rect,
        Paint()..filterQuality = FilterQuality.medium,
      );
    }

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

    if (stickers.isNotEmpty) {
      canvas.save();
      canvas.scale(
        size.width / logicalSize.width,
        size.height / logicalSize.height,
      );
      final lightPaper = paperColor.computeLuminance() > 0.5;
      for (final s in stickers) {
        final img = s.image as ui.Image?;
        if (img == null) continue;
        canvas.save();
        canvas.translate(s.position.dx, s.position.dy);
        canvas.rotate(s.angleDeg * math.pi / 180.0);
        final dims = s.logicalDimensions;
        final dst = Rect.fromCenter(
          center: Offset.zero,
          width: dims.width,
          height: dims.height,
        );
        final paint = Paint()..filterQuality = FilterQuality.medium;
        if (s.isCardAsset && lightPaper) {
          paint.blendMode = BlendMode.multiply;
        }
        canvas.drawImageRect(
          img,
          Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()),
          dst,
          paint,
        );
        canvas.restore();
      }
      canvas.restore();
    }

    if (stickerBaseImage != null) {
      canvas.drawImageRect(
        stickerBaseImage!,
        Rect.fromLTWH(
          0,
          0,
          stickerBaseImage!.width.toDouble(),
          stickerBaseImage!.height.toDouble(),
        ),
        rect,
        Paint()
          ..blendMode = BlendMode.dstIn
          ..filterQuality = FilterQuality.medium,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _InProgressCompositePainter oldDelegate) =>
      oldDelegate.logicalSize != logicalSize ||
      oldDelegate.layer != layer ||
      oldDelegate.outlineOverlay != outlineOverlay ||
      oldDelegate.stickerBaseImage != stickerBaseImage ||
      oldDelegate.stickers != stickers ||
      oldDelegate.isStickerPage != isStickerPage ||
      oldDelegate.paperColor != paperColor ||
      oldDelegate.paperTexture != paperTexture ||
      oldDelegate.finishingEffect != finishingEffect ||
      oldDelegate.effectIntensity != effectIntensity ||
      oldDelegate.vectorFallbackPage?.id != vectorFallbackPage?.id;
}
