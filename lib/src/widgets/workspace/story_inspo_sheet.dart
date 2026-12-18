import 'dart:ui' as ui;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../data/coloring_pages.dart';
import '../../data/stories_data.dart';
import '../../engine/canvas_controller.dart';
import '../../models/coloring_models.dart';
import '../../theme/app_theme.dart';

/// Reusable interactive Inspo artwork box supporting both Pinch/Zoom and Tap/Drag Eyedropper color picking.
class InteractiveInspoPicker extends StatefulWidget {
  const InteractiveInspoPicker({
    super.key,
    required this.assetPath,
    required this.colors,
    required this.onColorPicked,
    this.height = 290,
  });

  final String assetPath;
  final AppThemeColors colors;
  final ValueChanged<Color> onColorPicked;
  final double height;

  @override
  State<InteractiveInspoPicker> createState() => _InteractiveInspoPickerState();
}

class _InteractiveInspoPickerState extends State<InteractiveInspoPicker> {
  static final Map<String, ({Uint8List rgba, int w, int h})> _pixelCache = {};

  final TransformationController _transformCtrl = TransformationController();
  final ValueNotifier<({Color color, Offset loupe})?> _liveSample =
      ValueNotifier(null);
  bool _pickMode = true; // true = Tap/Drag Eyedropper, false = Pinch/Pan Zoom
  Uint8List? _rgba;
  int _imgW = 0;
  int _imgH = 0;
  Color? _lastSampledColor;

  @override
  void initState() {
    super.initState();
    _loadPixels();
  }

  @override
  void didUpdateWidget(covariant InteractiveInspoPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.assetPath != widget.assetPath) {
      _lastSampledColor = null;
      _liveSample.value = null;
      _transformCtrl.value = Matrix4.identity();
      _loadPixels();
    }
  }

  @override
  void dispose() {
    _liveSample.dispose();
    _transformCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadPixels() async {
    final cached = _pixelCache[widget.assetPath];
    if (cached != null) {
      _rgba = cached.rgba;
      _imgW = cached.w;
      _imgH = cached.h;
      return;
    }
    try {
      final data = await rootBundle.load(widget.assetPath);
      final codec = await ui.instantiateImageCodec(
        data.buffer.asUint8List(),
        targetWidth: 240,
      );
      final frame = await codec.getNextFrame();
      final img = frame.image;
      final bd = await img.toByteData(format: ui.ImageByteFormat.rawRgba);
      final w = img.width;
      final h = img.height;
      img.dispose();
      codec.dispose();
      if (bd == null) return;
      final bytes = bd.buffer.asUint8List();
      if (_pixelCache.length >= 8) {
        _pixelCache.remove(_pixelCache.keys.first);
      }
      _pixelCache[widget.assetPath] = (rgba: bytes, w: w, h: h);
      if (!mounted) return;
      _rgba = bytes;
      _imgW = w;
      _imgH = h;
    } catch (_) {}
  }

  void _sampleLiveAt(Offset localPos, Size boxSize) {
    final rgba = _rgba;
    if (rgba == null || _imgW <= 0 || _imgH <= 0) return;

    final scenePos = _transformCtrl.toScene(localPos);
    final fitted = applyBoxFit(
      BoxFit.contain,
      Size(_imgW.toDouble(), _imgH.toDouble()),
      boxSize,
    );
    final imageRect = Alignment.center.inscribe(
      fitted.destination,
      Offset.zero & boxSize,
    );
    if (!imageRect.contains(scenePos)) return;

    final nx = ((scenePos.dx - imageRect.left) / imageRect.width)
        .clamp(0.0, 0.9999);
    final ny = ((scenePos.dy - imageRect.top) / imageRect.height)
        .clamp(0.0, 0.9999);
    final px = (nx * _imgW).floor().clamp(0, _imgW - 1);
    final py = (ny * _imgH).floor().clamp(0, _imgH - 1);
    final off = (py * _imgW + px) * 4;
    if (off + 2 >= rgba.length) return;

    final sampled = Color.fromARGB(255, rgba[off], rgba[off + 1], rgba[off + 2]);
    _lastSampledColor = sampled;
    _liveSample.value = (
      color: sampled,
      loupe: Offset(
        localPos.dx.clamp(24.0, boxSize.width - 24.0),
        localPos.dy.clamp(24.0, boxSize.height - 24.0),
      ),
    );
  }

  void _commitSample() {
    final sampled = _lastSampledColor;
    if (sampled != null) {
      widget.onColorPicked(sampled);
    }
  }

  String _toHex(Color c) {
    final rgb = c.toARGB32() & 0xFFFFFF;
    return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }

  @override
  Widget build(BuildContext context) {
    final colors = widget.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(Icons.colorize_rounded, size: 15, color: colors.accent),
            const SizedBox(width: 5),
            Expanded(
              child: Text(
                _pickMode
                    ? 'Tap or drag on Inspo to pick any color'
                    : 'Pinch or drag to zoom Inspo',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: colors.textSecondary,
                ),
              ),
            ),
            const SizedBox(width: 6),
            SegmentedButton<bool>(
              style: const ButtonStyle(
                visualDensity: VisualDensity.compact,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(
                  value: true,
                  icon: Icon(Icons.colorize_rounded, size: 14),
                  label: Text('Pick', style: TextStyle(fontSize: 11)),
                ),
                ButtonSegment(
                  value: false,
                  icon: Icon(Icons.pinch_rounded, size: 14),
                  label: Text('Zoom', style: TextStyle(fontSize: 11)),
                ),
              ],
              selected: {_pickMode},
              onSelectionChanged: (s) => setState(() => _pickMode = s.first),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Container(
            height: widget.height,
            decoration: BoxDecoration(
              color: colors.surfaceMuted,
              border: Border.all(color: colors.border),
              borderRadius: BorderRadius.circular(16),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final boxSize = Size(
                  constraints.maxWidth,
                  constraints.maxHeight,
                );
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    InteractiveViewer(
                      transformationController: _transformCtrl,
                      panEnabled: !_pickMode,
                      scaleEnabled: !_pickMode,
                      minScale: 1.0,
                      maxScale: 5.0,
                      child: SizedBox(
                        width: boxSize.width,
                        height: boxSize.height,
                        child: Center(
                          child: Image.asset(
                            widget.assetPath,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                    if (_pickMode)
                      GestureDetector(
                        key: const ValueKey('inspo_eyedropper_surface'),
                        behavior: HitTestBehavior.translucent,
                        onTapDown: (d) => _sampleLiveAt(d.localPosition, boxSize),
                        onTapUp: (_) => _commitSample(),
                        onPanStart: (d) => _sampleLiveAt(d.localPosition, boxSize),
                        onPanUpdate: (d) =>
                            _sampleLiveAt(d.localPosition, boxSize),
                        onPanEnd: (_) => _commitSample(),
                      ),
                    ValueListenableBuilder<({Color color, Offset loupe})?>(
                      valueListenable: _liveSample,
                      builder: (_, sample, _) {
                        if (sample == null) return const SizedBox.shrink();
                        return Stack(
                          children: [
                            Positioned(
                              left: sample.loupe.dx - 20,
                              top: (sample.loupe.dy - 54)
                                  .clamp(6.0, boxSize.height - 46),
                              child: IgnorePointer(
                                child: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: sample.color,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 3,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color:
                                            Colors.black.withValues(alpha: 0.35),
                                        blurRadius: 8,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 8,
                              left: 10,
                              child: IgnorePointer(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: colors.surface.withValues(alpha: 0.94),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: colors.border),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 14,
                                        height: 14,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: sample.color,
                                          border:
                                              Border.all(color: colors.border),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Picked ${_toHex(sample.color)}',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          color: colors.textPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

/// Studio modal showing the colored Inspo image (with live color picking!), chapter storyline,
/// 20 extracted colors, and Prev/Next scene navigation while coloring a storybook chapter.
class StoryInspoSheet extends StatefulWidget {
  const StoryInspoSheet({
    super.key,
    required this.chapter,
    required this.book,
    required this.controller,
    required this.colors,
    required this.onJumpToChapter,
  });

  final StoryChapterDef chapter;
  final StoryBookDef book;
  final ColoringCanvasController controller;
  final AppThemeColors colors;
  final ValueChanged<StoryChapterDef> onJumpToChapter;

  @override
  State<StoryInspoSheet> createState() => _StoryInspoSheetState();
}

class _StoryInspoSheetState extends State<StoryInspoSheet> {
  Color? _lastPickedColor;

  String _toHex(Color c) {
    final rgb = c.toARGB32() & 0xFFFFFF;
    return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }

  void _applyPickedColor(Color c) {
    setState(() => _lastPickedColor = c);
    final hex = _toHex(c);
    final sw = AppSwatch.solid(name: 'Inspo $hex', color: c);
    widget.controller.selectSwatch(sw, resetTone: true);
  }

  @override
  Widget build(BuildContext context) {
    final chapter = widget.chapter;
    final book = widget.book;
    final colors = widget.colors;
    final controller = widget.controller;
    final hasPrev = chapter.chapterNumber > 1;
    final hasNext = chapter.chapterNumber < book.chapters.length;

    return DraggableScrollableSheet(
      initialChildSize: 0.74,
      minChildSize: 0.44,
      maxChildSize: 0.94,
      expand: false,
      builder: (context, scrollController) {
        return AnimatedBuilder(
          animation: controller,
          builder: (context, _) {
            return Container(
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(26)),
                border: Border(top: BorderSide(color: colors.border)),
              ),
              child: ListView(
                controller: scrollController,
                padding: EdgeInsets.fromLTRB(
                  18,
                  12,
                  18,
                  28 + MediaQuery.viewPaddingOf(context).bottom,
                ),
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 4,
                      decoration: BoxDecoration(
                        color: colors.border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: book.accentColor.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${book.title} • Ch.${chapter.chapterNumber}/${book.chapters.length}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: book.accentColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: Icon(
                          Icons.close_rounded,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    chapter.title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Storyline card
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colors.surfaceMuted,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: colors.border),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.menu_book_rounded,
                          size: 18,
                          color: colors.accent,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            chapter.storyline,
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.4,
                              color: colors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Interactive Colored Inspo Reference + Color Picker
                  if (chapter.coloredInspoAssetPath !=
                      chapter.uncoloredAssetPath)
                    InteractiveInspoPicker(
                      assetPath: chapter.coloredInspoAssetPath,
                      colors: colors,
                      onColorPicked: _applyPickedColor,
                    ),

                  if (_lastPickedColor != null) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: colors.accent.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: colors.accent.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 22,
                                height: 22,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: _lastPickedColor,
                                  border: Border.all(color: colors.border),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  'Brush set to ${_toHex(_lastPickedColor!)}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: colors.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          TextButton(
                            onPressed: () {
                              final c = _lastPickedColor!;
                              controller.addMixedSwatchToPalette(
                                swatch: AppSwatch.solid(
                                  name: 'Inspo ${_toHex(c)}',
                                  color: c,
                                ),
                              );
                            },
                            style: TextButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                            ),
                            child: const Text('+ Add to Kit'),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.pop(context),
                            style: FilledButton.styleFrom(
                              backgroundColor: colors.accent,
                              visualDensity: VisualDensity.compact,
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                            ),
                            child: const Text('Paint'),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),

                  // 20 Picked Colors from Inspo
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Inspo Palette (${chapter.inspoColors.length} Colors)',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () {
                          final pal = SwatchPalette(
                            title: 'Inspo • Ch.${chapter.chapterNumber}',
                            swatches: chapter.inspoColors,
                          );
                          controller.selectSwatch(
                            chapter.inspoColors.first,
                            palette: pal,
                          );
                          Navigator.pop(context);
                        },
                        icon: const Icon(Icons.palette_outlined, size: 16),
                        label: const Text('Use Kit'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final sw in chapter.inspoColors)
                        GestureDetector(
                          onTap: () {
                            controller.triggerHaptic();
                            controller.selectSwatch(
                              sw,
                              palette: SwatchPalette(
                                title: 'Inspo • Ch.${chapter.chapterNumber}',
                                swatches: chapter.inspoColors,
                              ),
                            );
                          },
                          child: Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: sw.representativeColor,
                              border: Border.all(
                                color: controller
                                            .baseSwatch.representativeColor ==
                                        sw.representativeColor
                                    ? colors.accent
                                    : colors.border,
                                width: controller
                                            .baseSwatch.representativeColor ==
                                        sw.representativeColor
                                    ? 2.6
                                    : 1.3,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Chapter Navigation
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: hasPrev
                              ? () {
                                  final prev =
                                      book.chapters[chapter.chapterNumber - 2];
                                  Navigator.pop(context);
                                  widget.onJumpToChapter(prev);
                                }
                              : null,
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(44),
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                          ),
                          icon: const Icon(Icons.arrow_back_rounded, size: 17),
                          label: const FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'Prev Scene',
                              maxLines: 1,
                              softWrap: false,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: hasNext
                              ? () {
                                  final next =
                                      book.chapters[chapter.chapterNumber];
                                  Navigator.pop(context);
                                  widget.onJumpToChapter(next);
                                }
                              : null,
                          style: FilledButton.styleFrom(
                            backgroundColor: colors.accent,
                            minimumSize: const Size.fromHeight(44),
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                          ),
                          icon: const Icon(
                            Icons.arrow_forward_rounded,
                            size: 17,
                          ),
                          label: const FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'Next Scene',
                              maxLines: 1,
                              softWrap: false,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

/// Dialog allowing the user to pick a color from a Story's colored Inspo artwork
/// directly from inside the Artist Mixing Palette.
Future<AppSwatch?> showInspoColorPickerDialog({
  required BuildContext context,
  required StoryChapterDef chapter,
  required AppThemeColors colors,
}) {
  Color? picked;
  return showDialog<AppSwatch>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setLocal) => AlertDialog(
        backgroundColor: colors.surface,
        title: Text(
          'Pick from Inspo • Ch.${chapter.chapterNumber}',
          style: TextStyle(
            fontSize: 15.5,
            fontWeight: FontWeight.w800,
            color: colors.textPrimary,
          ),
        ),
        content: SizedBox(
          width: 310,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                InteractiveInspoPicker(
                  assetPath: chapter.coloredInspoAssetPath,
                  colors: colors,
                  height: 250,
                  onColorPicked: (c) => setLocal(() => picked = c),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: picked == null
                ? null
                : () {
                    final rgb = picked!.toARGB32() & 0xFFFFFF;
                    final hex =
                        '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
                    Navigator.pop(
                      ctx,
                      AppSwatch.solid(name: 'Inspo $hex', color: picked!),
                    );
                  },
            style: FilledButton.styleFrom(backgroundColor: colors.accent),
            child: const Text('Drop in Mixer'),
          ),
        ],
      ),
    ),
  );
}

/// Helper to resolve pageIndex for a story chapter safely.
int pageIndexForStoryChapter(StoryChapterDef chapter) =>
    ColoringPages.indexById(chapter.pageId);
