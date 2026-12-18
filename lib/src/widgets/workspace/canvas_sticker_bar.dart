import 'package:material_ui/material_ui.dart';
import '../../data/coloring_pages.dart';
import '../../engine/app_state_controller.dart';
import '../../engine/canvas_controller.dart';
import '../../models/coloring_models.dart';
import '../../theme/art_desk_theme.dart';
import '../gallery/artwork_grid_card.dart';

/// Shows selectable Open Canvas formats (Open Canvas, A4, A3, Postcard, Square).
class CanvasPresetPickerSheet extends StatelessWidget {
  const CanvasPresetPickerSheet({
    super.key,
    required this.currentPreset,
    required this.colors,
    required this.onSelectPreset,
  });

  final CanvasPreset currentPreset;
  final ArtDeskColors colors;
  final ValueChanged<CanvasPreset> onSelectPreset;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border(top: BorderSide(color: colors.border)),
        ),
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 22),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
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
                  Icon(Icons.aspect_ratio_rounded,
                      size: 20, color: colors.accent),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Choose Canvas Format',
                          style: TextStyle(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w800,
                            color: colors.textPrimary,
                          ),
                        ),
                        Text(
                          'Start blank or pick A4, A3, Postcard, or Square — stickers & strokes clip cleanly inside.',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.close_rounded, color: colors.textSecondary),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final preset in CanvasPreset.values)
                    _PresetCard(
                      preset: preset,
                      selected: preset == currentPreset,
                      colors: colors,
                      onTap: () {
                        Navigator.pop(context);
                        onSelectPreset(preset);
                      },
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PresetCard extends StatelessWidget {
  const _PresetCard({
    required this.preset,
    required this.selected,
    required this.colors,
    required this.onTap,
  });

  final CanvasPreset preset;
  final bool selected;
  final ArtDeskColors colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ratio = preset.logicalSize.width / preset.logicalSize.height;
    final boxW = ratio >= 1.0 ? 34.0 : 34.0 * ratio;
    final boxH = ratio >= 1.0 ? 34.0 / ratio : 34.0;

    return SizedBox(
      width: (MediaQuery.of(context).size.width - 46) / 2,
      child: Material(
        color: selected
            ? colors.accent.withValues(alpha: 0.12)
            : colors.surfaceMuted,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: selected ? colors.accent : colors.border,
            width: selected ? 1.6 : 1.0,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: ValueKey('canvas_preset_${preset.name}'),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: colors.border),
                  ),
                  child: Container(
                    width: boxW,
                    height: boxH,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(3),
                      border: Border.all(
                        color: selected ? colors.accent : colors.textSecondary,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        preset.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: selected ? colors.accent : colors.textPrimary,
                        ),
                      ),
                      Text(
                        preset.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Floating inspector shown whenever a placed sticker is selected on Open Canvas.
class SelectedStickerControlBar extends StatelessWidget {
  const SelectedStickerControlBar({
    super.key,
    required this.sticker,
    required this.colors,
    required this.onSizeChanged,
    required this.onAngleChanged,
    required this.onDelete,
    required this.onDeselect,
  });

  final PlacedSticker sticker;
  final ArtDeskColors colors;
  final ValueChanged<double> onSizeChanged;
  final ValueChanged<double> onAngleChanged;
  final VoidCallback onDelete;
  final VoidCallback onDeselect;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('selected_sticker_controls'),
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 6),
      padding: const EdgeInsets.fromLTRB(12, 8, 10, 8),
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.accent.withValues(alpha: 0.5)),
        boxShadow: [
          BoxShadow(
            color: colors.shadow,
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(
                sticker.isCardAsset
                    ? Icons.card_giftcard_rounded
                    : Icons.sticky_note_2_rounded,
                size: 15,
                color: colors.accent,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${sticker.label} • Drag to move',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: colors.textPrimary,
                  ),
                ),
              ),
              IconButton(
                key: const ValueKey('btn_sticker_delete'),
                tooltip: 'Remove sticker',
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 30, minHeight: 28),
                onPressed: onDelete,
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  size: 18,
                  color: Color(0xFFDC2626),
                ),
              ),
              const SizedBox(width: 4),
              FilledButton(
                key: const ValueKey('btn_sticker_done'),
                onPressed: onDeselect,
                style: FilledButton.styleFrom(
                  backgroundColor: colors.accent,
                  visualDensity: VisualDensity.compact,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  minimumSize: const Size(0, 28),
                ),
                child: const Text(
                  'Done',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              SizedBox(
                width: 48,
                child: Text(
                  'Size ${sticker.size.round()}',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: colors.textSecondary,
                  ),
                ),
              ),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 3,
                    thumbShape:
                        const RoundSliderThumbShape(enabledThumbRadius: 7),
                    overlayShape:
                        const RoundSliderOverlayShape(overlayRadius: 13),
                  ),
                  child: Slider(
                    key: const ValueKey('slider_sticker_size'),
                    value: sticker.size.clamp(60.0, 1400.0),
                    min: 60.0,
                    max: 1400.0,
                    activeColor: colors.accent,
                    onChanged: onSizeChanged,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: () => onAngleChanged(0),
                child: SizedBox(
                  width: 54,
                  child: Text(
                    'Rot ${sticker.angleDeg.round()}°',
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: colors.textSecondary,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 3,
                    thumbShape:
                        const RoundSliderThumbShape(enabledThumbRadius: 7),
                    overlayShape:
                        const RoundSliderOverlayShape(overlayRadius: 13),
                  ),
                  child: Slider(
                    key: const ValueKey('slider_sticker_angle'),
                    value: sticker.angleDeg.clamp(-180.0, 180.0),
                    min: -180.0,
                    max: 180.0,
                    activeColor: colors.accent,
                    onChanged: onAngleChanged,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Bottom sheet letting the user stamp Stickers or Greeting Cards onto Open Canvas.
class StickerPickerModalSheet extends StatefulWidget {
  const StickerPickerModalSheet({
    super.key,
    required this.colors,
    required this.appState,
    required this.canvasController,
    required this.onSelectSticker,
  });

  final ArtDeskColors colors;
  final AppStateController appState;
  final ColoringCanvasController canvasController;
  final void Function(String assetPath, String label) onSelectSticker;

  @override
  State<StickerPickerModalSheet> createState() =>
      _StickerPickerModalSheetState();
}

class _StickerPickerModalSheetState extends State<StickerPickerModalSheet> {
  static const _coloredPack = [
    ('Waving Santa', 'assets/stickers/christmas_colored/santa.png'),
    ('Twinkle Reindeer', 'assets/stickers/christmas_colored/reindeer.png'),
    ('Top-Hat Snowman', 'assets/stickers/christmas_colored/snowman.png'),
    ('Starry Tree', 'assets/stickers/christmas_colored/tree.png'),
    ('Gingerbread Pal', 'assets/stickers/christmas_colored/gingerbread.png'),
    ('Gift Elf', 'assets/stickers/christmas_colored/elf.png'),
    ('Cocoa Mug', 'assets/stickers/christmas_colored/cocoa_mug.png'),
    ('Jingle Bell', 'assets/stickers/christmas_colored/jingle_bell.png'),
    ('Teddy Bear', 'assets/stickers/christmas_colored/teddy_bear.png'),
    ('Snowglobe Penguin', 'assets/stickers/christmas_colored/penguin.png'),
  ];

  int _tabIndex = 0; // 0 = Stickers, 1 = Cards

  void _pickOrUnlock({
    required int pageIdx,
    required ColoringPageDef page,
    required bool isUnlocked,
    required void Function(int resolvedIdx) onUnlocked,
  }) {
    final colors = widget.colors;
    if (!isUnlocked) {
      Navigator.pop(context);
      openArtworkWithProPreview(
        context: context,
        pageIndex: pageIdx,
        deskColors: colors,
        isProUnlocked: widget.appState.hasMonthlySubscription,
        appState: widget.appState,
        canvasController: widget.canvasController,
        onLaunchStudio: onUnlocked,
      );
      return;
    }
    Navigator.pop(context);
    onUnlocked(pageIdx);
  }

  @override
  Widget build(BuildContext context) {
    final colors = widget.colors;
    final stickerDefs = ColoringPages.forCategory(ColoringPageCategory.stickers);
    final cardDefs = ColoringPages.forCategory(ColoringPageCategory.cards);

    return SafeArea(
      child: FractionallySizedBox(
        heightFactor: 0.78,
        child: Container(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border(top: BorderSide(color: colors.border)),
          ),
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(
                    _tabIndex == 0
                        ? Icons.sticky_note_2_rounded
                        : Icons.card_giftcard_rounded,
                    color: colors.accent,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Stickers & Cards for Open Canvas',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.close_rounded, color: colors.textSecondary),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: colors.surfaceMuted,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: colors.border),
                ),
                child: Row(
                  children: [
                    _SheetTabPill(
                      key: const ValueKey('tab_canvas_stickers'),
                      icon: Icons.sticky_note_2_rounded,
                      label: 'Stickers (${stickerDefs.length + _coloredPack.length})',
                      selected: _tabIndex == 0,
                      colors: colors,
                      onTap: () => setState(() => _tabIndex = 0),
                    ),
                    const SizedBox(width: 4),
                    _SheetTabPill(
                      key: const ValueKey('tab_canvas_cards'),
                      icon: Icons.card_giftcard_rounded,
                      label: 'Cards (${cardDefs.length})',
                      selected: _tabIndex == 1,
                      colors: colors,
                      onTap: () => setState(() => _tabIndex = 1),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              if (_tabIndex == 0) ...[
                Text(
                  'Free Colored Studio Pack (ready to stick, resize & rotate)',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 82,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _coloredPack.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final (label, path) = _coloredPack[i];
                      return InkWell(
                        key: ValueKey('pick_colored_sticker_$i'),
                        borderRadius: BorderRadius.circular(14),
                        onTap: () {
                          Navigator.pop(context);
                          widget.onSelectSticker(path, label);
                        },
                        child: Container(
                          width: 76,
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: colors.surfaceMuted,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: colors.border),
                          ),
                          child: Image.asset(
                            path,
                            fit: BoxFit.contain,
                            cacheWidth: 180,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Colorable Sticker Outlines (${stickerDefs.length} • Monthly Sub)',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: GridView.builder(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      childAspectRatio: 0.9,
                    ),
                    itemCount: stickerDefs.length,
                    itemBuilder: (_, idx) {
                      final (pageIdx, page) = stickerDefs[idx];
                      final isUnlocked = widget.appState.isPagePurchased(page);
                      return InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => _pickOrUnlock(
                          pageIdx: pageIdx,
                          page: page,
                          isUnlocked: isUnlocked,
                          onUnlocked: (_) => widget.onSelectSticker(
                            page.assetPath!,
                            page.title,
                          ),
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: colors.surfaceMuted,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: colors.border),
                          ),
                          child: Stack(
                            children: [
                              Column(
                                children: [
                                  Expanded(
                                    child: page.assetPath == null
                                        ? const SizedBox.shrink()
                                        : Image.asset(
                                            page.assetPath!,
                                            fit: BoxFit.contain,
                                            cacheWidth: 160,
                                          ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    page.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w700,
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                              if (!isUnlocked)
                                Positioned(
                                  top: 2,
                                  right: 2,
                                  child: Container(
                                    padding: const EdgeInsets.all(3),
                                    decoration: const BoxDecoration(
                                      color: Color(0xFFF59E0B),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.lock_rounded,
                                      size: 10,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ] else ...[
                Text(
                  'Birthday & Christmas Cards • Tap to add on Open Canvas or open to color',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: GridView.builder(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 0.72,
                    ),
                    itemCount: cardDefs.length,
                    itemBuilder: (_, idx) {
                      final (pageIdx, page) = cardDefs[idx];
                      final isUnlocked = widget.appState.isPagePurchased(page);
                      return InkWell(
                        key: ValueKey('pick_canvas_card_${page.id}'),
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => _pickOrUnlock(
                          pageIdx: pageIdx,
                          page: page,
                          isUnlocked: isUnlocked,
                          onUnlocked: (_) => widget.onSelectSticker(
                            page.assetPath!,
                            page.title,
                          ),
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(
                            color: colors.surfaceMuted,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: colors.border),
                          ),
                          child: Stack(
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Expanded(
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: ColoredBox(
                                        color: Colors.white,
                                        child: page.assetPath == null
                                            ? const SizedBox.shrink()
                                            : Image.asset(
                                                page.assetPath!,
                                                fit: BoxFit.contain,
                                                cacheWidth: 260,
                                              ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              page.title,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 10.5,
                                                fontWeight: FontWeight.w800,
                                                color: colors.textPrimary,
                                              ),
                                            ),
                                            Text(
                                              page.subtitle,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 9,
                                                color: colors.textSecondary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Tooltip(
                                        message: 'Color full card',
                                        child: InkWell(
                                          key: ValueKey(
                                            'btn_color_card_${page.id}',
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          onTap: () => _pickOrUnlock(
                                            pageIdx: pageIdx,
                                            page: page,
                                            isUnlocked: isUnlocked,
                                            onUnlocked: (resolvedIdx) {
                                              widget.canvasController
                                                  .selectPage(resolvedIdx);
                                            },
                                          ),
                                          child: Container(
                                            padding: const EdgeInsets.all(5),
                                            decoration: BoxDecoration(
                                              color: colors.accent
                                                  .withValues(alpha: 0.14),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Icon(
                                              Icons.brush_rounded,
                                              size: 13,
                                              color: colors.accent,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              if (!isUnlocked)
                                Positioned(
                                  top: 4,
                                  right: 4,
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: const BoxDecoration(
                                      color: Color(0xFFF59E0B),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.lock_rounded,
                                      size: 11,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SheetTabPill extends StatelessWidget {
  const _SheetTabPill({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.colors,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final ArtDeskColors colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: selected ? colors.accent : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 15,
                  color: selected ? Colors.white : colors.textSecondary,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: selected ? Colors.white : colors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
