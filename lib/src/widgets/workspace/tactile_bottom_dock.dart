import 'dart:math' as math;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../engine/brush_renderer.dart';
import '../../engine/canvas_controller.dart';
import '../../engine/texture_generator.dart';
import '../../models/coloring_models.dart';
import '../../theme/art_desk_theme.dart';
import 'tip_angle_sheet.dart';

enum DeskDockTab { tools, brushes, effects, textures }

class _TextureCardPreset {
  const _TextureCardPreset({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.swatch,
    required this.tool,
  });

  final String label;
  final String subtitle;
  final IconData icon;
  final AppSwatch swatch;
  final BrushTool tool;
}

class TactileBottomDock extends StatefulWidget {
  const TactileBottomDock({
    super.key,
    required this.controller,
    required this.deskColors,
    required this.mode,
    required this.onOpenSwatches,
    required this.onPaperTextureSelected,
    this.onFavoritesChanged,
  });

  final ColoringCanvasController controller;
  final ArtDeskColors deskColors;
  final WorkspaceMode mode;
  final VoidCallback onOpenSwatches;
  final ValueChanged<PaperTextureKind> onPaperTextureSelected;
  final ValueChanged<List<String>>? onFavoritesChanged;

  @override
  State<TactileBottomDock> createState() => _TactileBottomDockState();
}

class _TactileBottomDockState extends State<TactileBottomDock> {
  DeskDockTab? _activeTab;
  bool _showToneBar = false;
  bool _showFavoritesTab = false;
  bool _showRecentSwatches = false;

  void _openTipAndAngleSheet(
    BuildContext context,
    ColoringCanvasController ctrl,
    ArtDeskColors colors,
  ) {
    HapticFeedback.selectionClick();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.14),
      builder: (_) => TipAngleBottomSheet(
        controller: ctrl,
        deskColors: colors,
      ),
    );
  }

  BrushCategory get _brushSubCategory {
    final c = widget.controller.selectedCategory;
    if (c == BrushCategory.brushes ||
        c == BrushCategory.markers ||
        c == BrushCategory.crayons ||
        c == BrushCategory.pastels ||
        c == BrushCategory.oil ||
        c == BrushCategory.watercolor ||
        c == BrushCategory.sketch ||
        c == BrushCategory.blending) {
      return c;
    }
    return BrushCategory.brushes;
  }

  void _toggleTab(DeskDockTab tab) {
    HapticFeedback.selectionClick();
    setState(() {
      if (_activeTab == tab) {
        _activeTab = null;
      } else {
        _activeTab = tab;
        if (tab == DeskDockTab.brushes &&
            !_isBrushSubCategory(widget.controller.selectedCategory)) {
          widget.controller.selectCategory(BrushCategory.brushes);
        }
      }
    });
  }

  bool _isBrushSubCategory(BrushCategory c) =>
      c == BrushCategory.brushes ||
      c == BrushCategory.markers ||
      c == BrushCategory.crayons ||
      c == BrushCategory.pastels ||
      c == BrushCategory.oil ||
      c == BrushCategory.watercolor ||
      c == BrushCategory.sketch ||
      c == BrushCategory.blending;

  static const _texturePresets = [
    _TextureCardPreset(
      label: 'Watercolor Paper',
      subtitle: 'Soft wet wash',
      icon: Icons.water_drop_rounded,
      tool: BrushTool.wetWash,
      swatch: AppSwatch.texture(
        name: 'Watercolor Paper',
        foreground: Color(0xFF8FB8DE),
        background: Color(0xFFEFF6FC),
        textureKind: TexturePatternKind.terrazzo,
      ),
    ),
    _TextureCardPreset(
      label: 'Glitter Shimmer',
      subtitle: 'Sparkle confetti',
      icon: Icons.auto_awesome_rounded,
      tool: BrushTool.glitter,
      swatch: AppSwatch.texture(
        name: 'Glitter Shimmer',
        foreground: Color(0xFFF59E0B),
        background: Color(0xFFFEF3C7),
        textureKind: TexturePatternKind.polkaDots,
      ),
    ),
    _TextureCardPreset(
      label: 'Woven Linen',
      subtitle: 'Fabric cross grain',
      icon: Icons.texture_rounded,
      tool: BrushTool.canvasWeave,
      swatch: AppSwatch.texture(
        name: 'Woven Linen',
        foreground: Color(0xFFA78B6F),
        background: Color(0xFFF3ECE2),
        textureKind: TexturePatternKind.linen,
      ),
    ),
    _TextureCardPreset(
      label: 'Metallic Foil',
      subtitle: 'Warm gold leaf',
      icon: Icons.brightness_high_rounded,
      tool: BrushTool.impasto,
      swatch: AppSwatch.gradient(
        name: 'Metallic Foil',
        colors: [Color(0xFFFDE68A), Color(0xFFD97706), Color(0xFF92400E)],
      ),
    ),
    _TextureCardPreset(
      label: 'Pastel Grain',
      subtitle: 'Chalky stipple',
      icon: Icons.grain_rounded,
      tool: BrushTool.stipple,
      swatch: AppSwatch.texture(
        name: 'Pastel Grain',
        foreground: Color(0xFFDB8A9E),
        background: Color(0xFFFCEEF2),
        textureKind: TexturePatternKind.terrazzo,
      ),
    ),
    _TextureCardPreset(
      label: 'Canvas Weave',
      subtitle: 'Crisp studio weave',
      icon: Icons.grid_4x4_rounded,
      tool: BrushTool.canvasWeave,
      swatch: AppSwatch.texture(
        name: 'Canvas Weave',
        foreground: Color(0xFF6B5B4D),
        background: Color(0xFFEDE2D3),
        textureKind: TexturePatternKind.canvasWeave,
      ),
    ),
    _TextureCardPreset(
      label: 'Candy Stripes',
      subtitle: 'Diagonal pattern',
      icon: Icons.format_align_justify_rounded,
      tool: BrushTool.stripes,
      swatch: AppSwatch.texture(
        name: 'Candy Stripes',
        foreground: Color(0xFFE15D79),
        background: Color(0xFFFDF0F3),
        textureKind: TexturePatternKind.diagonalStripes,
      ),
    ),
    _TextureCardPreset(
      label: 'Polka Dots',
      subtitle: 'Playful dots',
      icon: Icons.blur_on_rounded,
      tool: BrushTool.polkaBrush,
      swatch: AppSwatch.texture(
        name: 'Polka Dots',
        foreground: Color(0xFF4F46E5),
        background: Color(0xFFE0E7FF),
        textureKind: TexturePatternKind.polkaDots,
      ),
    ),
    _TextureCardPreset(
      label: 'Crosshatch',
      subtitle: 'Engraved ink lines',
      icon: Icons.tag_rounded,
      tool: BrushTool.crosshatchBrush,
      swatch: AppSwatch.texture(
        name: 'Crosshatch',
        foreground: Color(0xFF334155),
        background: Color(0xFFE2E8F0),
        textureKind: TexturePatternKind.crosshatch,
      ),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final colors = widget.deskColors;
    final isEasy = widget.mode == WorkspaceMode.easy;

    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Expandable Sub-Tray above the primary dock (scroll-wrapped so AnimatedSize never constrains Column mid-transition)
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: Alignment.bottomCenter,
            clipBehavior: Clip.hardEdge,
            child: _activeTab == null
                ? const SizedBox.shrink()
                : Container(
                    width: double.infinity,
                    margin: const EdgeInsets.fromLTRB(10, 0, 10, 8),
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: colors.border),
                      boxShadow: [
                        BoxShadow(
                          color: colors.shadow,
                          blurRadius: 18,
                          offset: const Offset(0, -2),
                        ),
                      ],
                    ),
                    child: SingleChildScrollView(
                      physics: const ClampingScrollPhysics(),
                      child: switch (_activeTab!) {
                        DeskDockTab.tools => _buildToolsTray(ctrl, colors, isEasy),
                        DeskDockTab.brushes =>
                          _buildBrushesTray(ctrl, colors, isEasy),
                        DeskDockTab.effects => _buildEffectsTray(ctrl, colors),
                        DeskDockTab.textures => _buildTexturesTray(ctrl, colors),
                      },
                    ),
                  ),
          ),

          // Compact Quick-Pick Curated / Recent Palette & Tone Strip
          _QuickHarmonyStrip(
            controller: ctrl,
            colors: colors,
            isEasy: isEasy,
            showToneBar: _showToneBar && !isEasy,
            showRecent: _showRecentSwatches && ctrl.recentSwatches.isNotEmpty,
            onToggleRecent: () =>
                setState(() => _showRecentSwatches = !_showRecentSwatches),
            onToggleToneBar: () => setState(() => _showToneBar = !_showToneBar),
          ),

          // Tactile Lift-Up Primary Dock
          Container(
            margin: const EdgeInsets.fromLTRB(10, 4, 10, 6),
            padding: EdgeInsets.symmetric(
              horizontal: 8,
              vertical: isEasy ? 8 : 6,
            ),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: colors.border),
              boxShadow: [
                BoxShadow(
                  color: colors.shadow,
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: _DockTabButton(
                    icon: Icons.format_color_fill_rounded,
                    label: 'Tools',
                    selected: _activeTab == DeskDockTab.tools,
                    large: isEasy,
                    colors: colors,
                    onTap: () => _toggleTab(DeskDockTab.tools),
                  ),
                ),
                Expanded(
                  child: _DockTabButton(
                    icon: Icons.brush_rounded,
                    label: 'Brushes',
                    selected: _activeTab == DeskDockTab.brushes,
                    large: isEasy,
                    colors: colors,
                    onTap: () => _toggleTab(DeskDockTab.brushes),
                  ),
                ),
                Expanded(
                  child: _DockTabButton(
                    icon: Icons.auto_awesome_rounded,
                    label: 'Effects',
                    selected: _activeTab == DeskDockTab.effects,
                    large: isEasy,
                    colors: colors,
                    onTap: () => _toggleTab(DeskDockTab.effects),
                  ),
                ),
                Expanded(
                  child: _DockTabButton(
                    icon: Icons.texture_rounded,
                    label: 'Textures',
                    selected: _activeTab == DeskDockTab.textures,
                    large: isEasy,
                    colors: colors,
                    onTap: () => _toggleTab(DeskDockTab.textures),
                  ),
                ),
                const SizedBox(width: 4),
                _SwatchesPillButton(
                  swatch: ctrl.selectedSwatch,
                  colors: colors,
                  large: isEasy,
                  onTap: widget.onOpenSwatches,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToolsTray(
    ColoringCanvasController ctrl,
    ArtDeskColors colors,
    bool isEasy,
  ) {
    final toolChoices = isEasy
        ? const [
            BrushTool.fillBucket,
            BrushTool.pen,
            BrushTool.eraser,
            BrushTool.eyedropper,
            BrushTool.smudgeFinger,
          ]
        : const [
            BrushTool.fillBucket,
            BrushTool.eyedropper,
            BrushTool.eraser,
            BrushTool.smudgeFinger,
            BrushTool.softBlender,
            BrushTool.pen,
            BrushTool.calligraphyPen,
          ];

    return Column(
      key: const ValueKey('tray_tools'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                isEasy ? 'Essential Tools' : 'Studio Tools & Blending',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: colors.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              ctrl.selectedTool.label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: colors.accent,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: isEasy ? 78 : 72,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: toolChoices.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, index) {
              final tool = toolChoices[index];
              final selected = ctrl.selectedTool == tool;
              return _ToolTile(
                tool: tool,
                selected: selected,
                large: isEasy,
                colors: colors,
                onTap: () {
                  ctrl.triggerHaptic();
                  ctrl.selectTool(tool);
                },
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Icon(
              Icons.filter_vintage_rounded,
              size: 14,
              color: ctrl.symmetryMode != SymmetryMode.off
                  ? colors.accent
                  : colors.textSecondary,
            ),
            const SizedBox(width: 5),
            Text(
              'Symmetry',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final sym in SymmetryMode.values)
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text(sym.label),
                          selected: ctrl.symmetryMode == sym,
                          showCheckmark: false,
                          visualDensity: VisualDensity.compact,
                          selectedColor: colors.accent.withValues(alpha: 0.16),
                          backgroundColor: colors.surfaceMuted,
                          side: BorderSide(
                            color: ctrl.symmetryMode == sym
                                ? colors.accent
                                : colors.border,
                          ),
                          labelStyle: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: ctrl.symmetryMode == sym
                                ? colors.accent
                                : colors.textSecondary,
                          ),
                          onSelected: (_) => ctrl.setSymmetryMode(sym),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBrushesTray(
    ColoringCanvasController ctrl,
    ArtDeskColors colors,
    bool isEasy,
  ) {
    final subCats = isEasy
        ? const [
            (BrushCategory.brushes, 'Regular'),
            (BrushCategory.markers, 'Markers'),
            (BrushCategory.crayons, 'Crayons'),
            (BrushCategory.pastels, 'Pastels'),
            (BrushCategory.watercolor, 'Watercolor'),
            (BrushCategory.sketch, 'Pencil'),
          ]
        : const [
            (BrushCategory.brushes, 'Regular'),
            (BrushCategory.markers, 'Markers'),
            (BrushCategory.crayons, 'Crayons'),
            (BrushCategory.pastels, 'Pastels'),
            (BrushCategory.oil, 'Oil'),
            (BrushCategory.watercolor, 'Watercolor'),
            (BrushCategory.sketch, 'Sketch'),
            (BrushCategory.blending, 'Smudge'),
          ];

    final activeCat = _brushSubCategory;
    final tools = _showFavoritesTab
        ? ctrl.favoriteTools
        : BrushTool.forCategory(activeCat);
    final previewColor = ctrl.selectedSwatch.representativeColor;

    return Column(
      key: const ValueKey('tray_brushes'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        avatar: Icon(
                          Icons.star_rounded,
                          size: 14,
                          color: _showFavoritesTab
                              ? colors.accent
                              : const Color(0xFFF59E0B),
                        ),
                        label: const Text('Favorites'),
                        selected: _showFavoritesTab,
                        showCheckmark: false,
                        selectedColor: colors.accent.withValues(alpha: 0.16),
                        backgroundColor: colors.surfaceMuted,
                        side: BorderSide(
                          color: _showFavoritesTab
                              ? colors.accent
                              : colors.border,
                        ),
                        labelStyle: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: _showFavoritesTab
                              ? colors.accent
                              : colors.textSecondary,
                        ),
                        visualDensity: VisualDensity.compact,
                        onSelected: (_) =>
                            setState(() => _showFavoritesTab = true),
                      ),
                    ),
                    for (final (cat, label) in subCats)
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text(label),
                          selected: !_showFavoritesTab && activeCat == cat,
                          showCheckmark: false,
                          selectedColor: colors.accent.withValues(alpha: 0.16),
                          backgroundColor: colors.surfaceMuted,
                          side: BorderSide(
                            color: !_showFavoritesTab && activeCat == cat
                                ? colors.accent
                                : colors.border,
                          ),
                          labelStyle: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: !_showFavoritesTab && activeCat == cat
                                ? colors.accent
                                : colors.textSecondary,
                          ),
                          visualDensity: VisualDensity.compact,
                          onSelected: (_) {
                            setState(() => _showFavoritesTab = false);
                            ctrl.triggerHaptic();
                            ctrl.selectCategory(cat);
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (!isEasy)
              InkWell(
                key: const ValueKey('btn_tip_angle_sheet'),
                onTap: () => _openTipAndAngleSheet(context, ctrl, colors),
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surfaceMuted,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: colors.border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      RotatedTipGlyph(
                        tipShape: ctrl.tipShape,
                        angleDeg: ctrl.brushAngleDeg,
                        color: colors.accent,
                        size: 16,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        '${ctrl.tipShape.label} ${ctrl.brushAngleDeg.round()}°',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(
                        Icons.keyboard_arrow_up_rounded,
                        size: 14,
                        color: colors.textSecondary,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: isEasy ? 102 : 96,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: tools.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, index) {
              final tool = tools[index];
              final selected = ctrl.selectedTool == tool;
              return _BrushStrokeCard(
                tool: tool,
                selected: selected,
                isFavorite: ctrl.isFavoriteTool(tool),
                previewColor: previewColor,
                tipShape: ctrl.tipShape,
                angleDeg: ctrl.brushAngleDeg,
                textures: ctrl.textures,
                colors: colors,
                onTap: () {
                  ctrl.triggerHaptic();
                  ctrl.selectTool(tool);
                },
                onToggleFavorite: () {
                  final nextFavs = ctrl.toggleFavoriteTool(tool);
                  widget.onFavoritesChanged?.call(nextFavs);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEffectsTray(
    ColoringCanvasController ctrl,
    ArtDeskColors colors,
  ) {
    final effectBrushes = BrushTool.forCategory(BrushCategory.effects);

    return Column(
      key: const ValueKey('tray_effects'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '1-Tap Finishing Overlays',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: colors.textPrimary,
                ),
              ),
            ),
            if (ctrl.finishingEffect != FinishingEffectKind.none) ...[
              const SizedBox(width: 8),
              Text(
                '${(ctrl.effectIntensity * 100).round()}%',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: colors.accent,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 66,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (final effect in FinishingEffectKind.values)
                if (effect != FinishingEffectKind.none)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _FinishingEffectCard(
                      effect: effect,
                      selected: ctrl.finishingEffect == effect,
                      colors: colors,
                      onTap: () {
                        ctrl.setFinishingEffect(
                          ctrl.finishingEffect == effect
                              ? FinishingEffectKind.none
                              : effect,
                        );
                      },
                    ),
                  ),
            ],
          ),
        ),
        if (ctrl.finishingEffect != FinishingEffectKind.none) ...[
          const SizedBox(height: 4),
          Row(
            children: [
              Text(
                'Intensity',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: colors.textSecondary,
                ),
              ),
              Expanded(
                child: Slider(
                  value: ctrl.effectIntensity,
                  min: 0.1,
                  max: 1.0,
                  activeColor: colors.accent,
                  onChanged: ctrl.setEffectIntensity,
                ),
              ),
            ],
          ),
        ] else
          const SizedBox(height: 8),
        Text(
          'Effect Brushes',
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
            color: colors.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 68,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: effectBrushes.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, index) {
              final tool = effectBrushes[index];
              return _ToolTile(
                tool: tool,
                selected: ctrl.selectedTool == tool,
                large: false,
                colors: colors,
                onTap: () {
                  ctrl.triggerHaptic();
                  ctrl.selectTool(tool);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTexturesTray(
    ColoringCanvasController ctrl,
    ArtDeskColors colors,
  ) {
    return Column(
      key: const ValueKey('tray_textures'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Paper Surface',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final p in PaperTextureKind.values)
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text(p.label),
                          selected: ctrl.paperTexture == p,
                          showCheckmark: false,
                          selectedColor: colors.accent.withValues(alpha: 0.16),
                          backgroundColor: colors.surfaceMuted,
                          side: BorderSide(
                            color:
                                ctrl.paperTexture == p ? colors.accent : colors.border,
                          ),
                          labelStyle: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: ctrl.paperTexture == p
                                ? colors.accent
                                : colors.textSecondary,
                          ),
                          visualDensity: VisualDensity.compact,
                          onSelected: (_) {
                            ctrl.setPaperTexture(p);
                            widget.onPaperTextureSelected(p);
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Textured Fills & Brushes',
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
            color: colors.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 92,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _texturePresets.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, index) {
              final preset = _texturePresets[index];
              final selected = ctrl.selectedTool == preset.tool &&
                  ctrl.baseSwatch.name == preset.swatch.name;
              return GestureDetector(
                onTap: () {
                  ctrl.triggerHaptic();
                  ctrl.selectSwatch(preset.swatch);
                  ctrl.selectTool(preset.tool);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 112,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: selected
                        ? colors.accent.withValues(alpha: 0.14)
                        : colors.surfaceMuted,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: selected ? colors.accent : colors.border,
                      width: selected ? 1.8 : 1.0,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: preset.swatch.kind == SwatchKind.gradient
                                  ? preset.swatch.toGradient()
                                  : null,
                              color: preset.swatch.kind == SwatchKind.gradient
                                  ? null
                                  : preset.swatch.primaryColor,
                              border: Border.all(
                                color: preset.swatch.secondaryColor,
                                width: 2,
                              ),
                            ),
                            child: Icon(
                              preset.icon,
                              size: 13,
                              color: Colors.white,
                            ),
                          ),
                          const Spacer(),
                          if (selected)
                            Icon(
                              Icons.check_circle_rounded,
                              size: 15,
                              color: colors.accent,
                            ),
                        ],
                      ),
                      Text(
                        preset.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: colors.textPrimary,
                        ),
                      ),
                      Text(
                        preset.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 9.5,
                          color: colors.textSecondary,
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
    );
  }
}

class _DockTabButton extends StatelessWidget {
  const _DockTabButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.large,
    required this.colors,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final bool large;
  final ArtDeskColors colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final targetHeight = large ? 54.0 : 46.0;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        height: targetHeight,
        transform: Matrix4.translationValues(0, selected ? -6.0 : 0.0, 0),
        margin: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          color: selected
              ? colors.accent.withValues(alpha: 0.14)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected
                ? colors.accent.withValues(alpha: 0.45)
                : Colors.transparent,
          ),
          boxShadow: [
            BoxShadow(
              color: selected
                  ? colors.accent.withValues(alpha: 0.2)
                  : Colors.transparent,
              blurRadius: selected ? 10 : 0,
              offset: Offset(0, selected ? 4 : 0),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: large ? 22 : 19,
              color: selected ? colors.accent : colors.textSecondary,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: large ? 10.5 : 10,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                color: selected ? colors.accent : colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SwatchesPillButton extends StatelessWidget {
  const _SwatchesPillButton({
    required this.swatch,
    required this.colors,
    required this.large,
    required this.onTap,
  });

  final AppSwatch swatch;
  final ArtDeskColors colors;
  final bool large;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isGrad = swatch.kind == SwatchKind.gradient;
    return Material(
      color: colors.accent,
      borderRadius: BorderRadius.circular(18),
      elevation: 2,
      shadowColor: colors.accent.withValues(alpha: 0.35),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          height: large ? 54 : 46,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: large ? 24 : 20,
                height: large ? 24 : 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: isGrad ? swatch.toGradient() : null,
                  color: isGrad ? null : swatch.representativeColor,
                  border: Border.all(color: Colors.white, width: 2),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                'Swatches',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: large ? 12 : 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickHarmonyStrip extends StatelessWidget {
  const _QuickHarmonyStrip({
    required this.controller,
    required this.colors,
    required this.isEasy,
    required this.showToneBar,
    required this.showRecent,
    required this.onToggleRecent,
    required this.onToggleToneBar,
  });

  final ColoringCanvasController controller;
  final ArtDeskColors colors;
  final bool isEasy;
  final bool showToneBar;
  final bool showRecent;
  final VoidCallback onToggleRecent;
  final VoidCallback onToggleToneBar;

  @override
  Widget build(BuildContext context) {
    final hasRecents = controller.recentSwatches.isNotEmpty;
    final paletteSwatches =
        showRecent && hasRecents ? controller.recentSwatches : controller.activePalette.swatches;
    final items = isEasy && !showRecent
        ? (paletteSwatches.length > 5
            ? paletteSwatches.take(5).toList()
            : paletteSwatches)
        : paletteSwatches;

    return Container(
      margin: const EdgeInsets.fromLTRB(10, 0, 10, 0),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              // Visual Inside-Lines / Freehand Box Checkbox directly on Kit/Recent strip
              _StayInLinesBoxCheckbox(
                inside: isEasy || controller.stayInsideLines,
                isLockedEasy: isEasy,
                fillColor: controller.selectedSwatch.representativeColor,
                colors: colors,
                onTap: () {
                  if (isEasy) {
                    controller.setStayInsideLines(true);
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Inside-Lines is checked in Easy mode. Switch to Studio for Freehand.',
                          ),
                          behavior: SnackBarBehavior.floating,
                          duration: Duration(seconds: 2),
                        ),
                      );
                    return;
                  }
                  controller.toggleStayInsideLines();
                },
              ),
              const SizedBox(width: 6),
              if (hasRecents)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: InkWell(
                    key: const ValueKey('btn_toggle_recent_swatches'),
                    onTap: onToggleRecent,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: showRecent
                            ? colors.accent.withValues(alpha: 0.14)
                            : colors.surfaceMuted,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: showRecent ? colors.accent : colors.border,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            showRecent
                                ? Icons.history_rounded
                                : Icons.palette_outlined,
                            size: 13,
                            color: showRecent ? colors.accent : colors.textSecondary,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            showRecent ? 'Recent' : 'Kit',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: showRecent
                                  ? colors.accent
                                  : colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else if (isEasy)
                const SizedBox.shrink(),
              Expanded(
                child: SizedBox(
                  height: isEasy ? 34 : 30,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: items.length,
                    separatorBuilder: (_, _) =>
                        SizedBox(width: isEasy ? 10 : 7),
                    itemBuilder: (_, index) {
                      final sw = items[index];
                      final selected = controller.baseSwatch.name == sw.name &&
                          controller.baseSwatch.kind == sw.kind &&
                          controller.baseSwatch.representativeColor ==
                              sw.representativeColor;
                      final shaded = selected && controller.toneShift != 0
                          ? sw.shadedBy(controller.toneShift)
                          : sw;
                      final sz = isEasy ? 32.0 : 28.0;
                      return GestureDetector(
                        onTap: () {
                          controller.triggerHaptic();
                          controller.selectSwatch(sw);
                        },
                        child: AnimatedScale(
                          scale: selected ? 1.12 : 1.0,
                          duration: const Duration(milliseconds: 160),
                          child: Container(
                            width: sz,
                            height: sz,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: shaded.kind == SwatchKind.gradient
                                  ? shaded.toGradient()
                                  : null,
                              color: shaded.kind == SwatchKind.gradient
                                  ? null
                                  : shaded.representativeColor,
                              border: Border.all(
                                color: selected
                                    ? colors.accent
                                    : (shaded.representativeColor
                                                .computeLuminance() >
                                            0.85
                                        ? colors.border
                                        : colors.surface),
                                width: selected ? 2.5 : 1.5,
                              ),
                              boxShadow: selected
                                  ? [
                                      BoxShadow(
                                        color:
                                            colors.accent.withValues(alpha: 0.3),
                                        blurRadius: 6,
                                      ),
                                    ]
                                  : null,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              if (!isEasy) ...[
                const SizedBox(width: 6),
                InkWell(
                  key: const ValueKey('btn_shade_tone_toggle'),
                  onTap: onToggleToneBar,
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: showToneBar || controller.toneShift != 0
                          ? colors.accent.withValues(alpha: 0.14)
                          : colors.surfaceMuted,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: showToneBar || controller.toneShift != 0
                            ? colors.accent
                            : colors.border,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [
                                Colors.black,
                                controller.selectedSwatch.representativeColor,
                                Colors.white,
                              ],
                            ),
                            border: Border.all(color: colors.border),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Shade',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: colors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (showToneBar && !isEasy) ...[
            const SizedBox(height: 8),
            _VisualShadeBar(controller: controller, colors: colors),
          ],
        ],
      ),
    );
  }
}

class _ToolTile extends StatelessWidget {
  const _ToolTile({
    required this.tool,
    required this.selected,
    required this.large,
    required this.colors,
    required this.onTap,
  });

  final BrushTool tool;
  final bool selected;
  final bool large;
  final ArtDeskColors colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: large ? 82 : 76,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        decoration: BoxDecoration(
          color: selected
              ? colors.accent.withValues(alpha: 0.14)
              : colors.surfaceMuted,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? colors.accent : colors.border,
            width: selected ? 1.8 : 1.0,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              tool.icon,
              size: large ? 24 : 21,
              color: selected ? colors.accent : colors.textPrimary,
            ),
            const SizedBox(height: 4),
            Text(
              tool.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                color: selected ? colors.accent : colors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BrushStrokeCard extends StatelessWidget {
  const _BrushStrokeCard({
    required this.tool,
    required this.selected,
    required this.isFavorite,
    required this.previewColor,
    required this.tipShape,
    required this.angleDeg,
    required this.textures,
    required this.colors,
    required this.onTap,
    required this.onToggleFavorite,
  });

  final BrushTool tool;
  final bool selected;
  final bool isFavorite;
  final Color previewColor;
  final BrushTipShape tipShape;
  final double angleDeg;
  final TextureCache textures;
  final ArtDeskColors colors;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 118,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: selected
              ? colors.accent.withValues(alpha: 0.14)
              : colors.surfaceMuted,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? colors.accent : colors.border,
            width: selected ? 1.8 : 1.0,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _BrushTipIllustration(
                  tool: tool,
                  color: selected ? colors.accent : colors.textPrimary,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    tool.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
                      color: selected ? colors.accent : colors.textPrimary,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: onToggleFavorite,
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 2),
                    child: Icon(
                      isFavorite
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      size: 14,
                      color: isFavorite
                          ? const Color(0xFFF59E0B)
                          : colors.textSecondary.withValues(alpha: 0.55),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: ColoredBox(
                  color: colors.isDark
                      ? const Color(0xFF1A1A20)
                      : const Color(0xFFFFFDF9),
                  child: CustomPaint(
                    size: Size.infinite,
                    painter: _MiniStrokePreviewPainter(
                      tool: tool,
                      color: previewColor,
                      tipShape: tipShape,
                      angleDeg: angleDeg,
                      textures: textures,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BrushTipIllustration extends StatelessWidget {
  const _BrushTipIllustration({required this.tool, required this.color});

  final BrushTool tool;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 22,
      height: 22,
      child: CustomPaint(
        painter: _TipGlyphPainter(tool: tool, color: color),
      ),
    );
  }
}

class _TipGlyphPainter extends CustomPainter {
  const _TipGlyphPainter({required this.tool, required this.color});

  final BrushTool tool;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    final cx = size.width / 2;
    final cy = size.height / 2;

    if (tool.category == BrushCategory.markers) {
      // Angled chisel marker nib
      final path = Path()
        ..moveTo(5, 16)
        ..lineTo(13, 4)
        ..lineTo(18, 8)
        ..lineTo(10, 19)
        ..close();
      canvas.drawPath(path, p);
    } else if (tool.category == BrushCategory.crayons) {
      // Classic blunt wax crayon cone + paper sleeve collar
      final sleeve = Path()
        ..moveTo(8, 13)
        ..lineTo(15, 5)
        ..lineTo(19, 9)
        ..lineTo(12, 17)
        ..close();
      canvas.drawPath(sleeve, stroke);
      final waxTip = Path()
        ..moveTo(4, 17.5)
        ..lineTo(8, 13)
        ..lineTo(12, 17)
        ..lineTo(6, 19)
        ..close();
      canvas.drawPath(waxTip, p);
    } else if (tool.category == BrushCategory.pastels) {
      // Soft chalk / oil pastel block with dusty specks
      canvas.save();
      canvas.translate(cx, cy);
      canvas.rotate(-math.pi / 5);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: 14, height: 7.5),
          const Radius.circular(2),
        ),
        p..color = color.withValues(alpha: 0.78),
      );
      canvas.restore();
      canvas.drawCircle(const Offset(5, 17), 1.4, p);
      canvas.drawCircle(const Offset(9, 18.5), 1.1, p);
      canvas.drawCircle(const Offset(17, 6), 1.2, p);
    } else if (tool.category == BrushCategory.sketch) {
      // Sharp tapered pencil tip
      final body = Path()
        ..moveTo(4, 17)
        ..lineTo(9, 12)
        ..lineTo(16, 4)
        ..lineTo(19, 7)
        ..lineTo(12, 15)
        ..close();
      canvas.drawPath(body, stroke);
      canvas.drawCircle(const Offset(4.5, 16.5), 1.8, p);
    } else if (tool.category == BrushCategory.oil) {
      // Wide bristle / knife tip
      final knife = Path()
        ..moveTo(4, 15)
        ..quadraticBezierTo(10, 4, 18, 5)
        ..quadraticBezierTo(16, 15, 7, 18)
        ..close();
      canvas.drawPath(knife, p);
    } else if (tool.category == BrushCategory.watercolor) {
      // Soft wet droplet brush tip
      final drop = Path()
        ..moveTo(cx, 3)
        ..cubicTo(cx + 7, 10, cx + 6, 18, cx, 18)
        ..cubicTo(cx - 6, 18, cx - 7, 10, cx, 3)
        ..close();
      canvas.drawPath(drop, p..color = color.withValues(alpha: 0.72));
    } else {
      // Round / soft brush ferrule + bristles
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx, cy), width: 12, height: 15),
        p,
      );
      canvas.drawArc(
        Rect.fromCenter(center: Offset(cx, cy), width: 16, height: 18),
        -math.pi * 0.7,
        math.pi * 0.9,
        false,
        stroke,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TipGlyphPainter oldDelegate) =>
      oldDelegate.tool != tool || oldDelegate.color != color;
}

class _MiniStrokePreviewPainter extends CustomPainter {
  const _MiniStrokePreviewPainter({
    required this.tool,
    required this.color,
    required this.tipShape,
    required this.angleDeg,
    required this.textures,
  });

  final BrushTool tool;
  final Color color;
  final BrushTipShape tipShape;
  final double angleDeg;
  final TextureCache textures;

  @override
  void paint(Canvas canvas, Size size) {
    final pts = <Offset>[];
    const count = 14;
    for (var i = 0; i < count; i++) {
      final t = i / (count - 1);
      final x = 10 + t * (size.width - 20);
      final y = size.height * 0.5 + math.sin(t * math.pi * 2.0) * (size.height * 0.24);
      pts.add(Offset(x, y));
    }

    final previewStroke = StrokeData(
      tool: tool,
      swatch: AppSwatch.solid(name: 'Preview', color: color),
      size: 7.5,
      opacity: 0.92,
      tipShape: tipShape,
      angleDeg: angleDeg,
      points: pts,
      seed: 42,
    );
    BrushRenderer.paintStroke(canvas, previewStroke, textures);
  }

  @override
  bool shouldRepaint(covariant _MiniStrokePreviewPainter oldDelegate) =>
      oldDelegate.tool != tool ||
      oldDelegate.color != color ||
      oldDelegate.tipShape != tipShape ||
      oldDelegate.angleDeg != angleDeg;
}

class _FinishingEffectCard extends StatelessWidget {
  const _FinishingEffectCard({
    required this.effect,
    required this.selected,
    required this.colors,
    required this.onTap,
  });

  final FinishingEffectKind effect;
  final bool selected;
  final ArtDeskColors colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final icon = switch (effect) {
      FinishingEffectKind.goldenHourGlow => Icons.wb_sunny_rounded,
      FinishingEffectKind.softPaperGrain => Icons.grain_rounded,
      FinishingEffectKind.sparkleGlitter => Icons.auto_awesome_rounded,
      FinishingEffectKind.vintageVignette => Icons.vignette_rounded,
      FinishingEffectKind.none => Icons.block_rounded,
    };

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 110,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? colors.accent.withValues(alpha: 0.15)
              : colors.surfaceMuted,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? colors.accent : colors.border,
            width: selected ? 1.8 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 18,
              color: selected ? colors.accent : colors.textPrimary,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                effect.label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  color: selected ? colors.accent : colors.textPrimary,
                  height: 1.15,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VisualShadeBar extends StatelessWidget {
  const _VisualShadeBar({
    required this.controller,
    required this.colors,
  });

  final ColoringCanvasController controller;
  final ArtDeskColors colors;

  @override
  Widget build(BuildContext context) {
    final baseColor = controller.baseSwatch.representativeColor;
    final currentColor = controller.selectedSwatch.representativeColor;
    final shift = controller.toneShift.clamp(-1.0, 1.0);
    final pct = (shift * 100).round();
    final hasShift = shift.abs() >= 0.01;

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 5, 10, 5),
      decoration: BoxDecoration(
        color: colors.surfaceMuted,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          GestureDetector(
            key: const ValueKey('btn_shade_black'),
            onTap: () {
              controller.triggerHaptic();
              controller.setToneShift(-1.0);
            },
            child: Tooltip(
              message: 'Darker to Black',
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.black,
                  border: Border.all(
                    color: shift <= -0.98 ? colors.accent : colors.border,
                    width: shift <= -0.98 ? 2.2 : 1.2,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: SizedBox(
              height: 28,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    height: 14,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      gradient: LinearGradient(
                        colors: [Colors.black, baseColor, Colors.white],
                      ),
                      border: Border.all(color: colors.border, width: 1),
                    ),
                  ),
                  // Center notch marking the unshifted base color (0%)
                  IgnorePointer(
                    child: Container(
                      width: 2,
                      height: 16,
                      decoration: BoxDecoration(
                        color: baseColor.computeLuminance() > 0.65
                            ? Colors.black45
                            : Colors.white70,
                        borderRadius: BorderRadius.circular(1),
                      ),
                    ),
                  ),
                  SliderTheme(
                    data: SliderThemeData(
                      trackHeight: 14,
                      activeTrackColor: Colors.transparent,
                      inactiveTrackColor: Colors.transparent,
                      overlayShape:
                          const RoundSliderOverlayShape(overlayRadius: 14),
                      overlayColor: colors.accent.withValues(alpha: 0.16),
                      thumbShape: _ShadeThumbShape(
                        fillColor: currentColor,
                        ringColor: colors.surface,
                        borderColor: colors.accent,
                      ),
                    ),
                    child: Slider(
                      key: const ValueKey('shade_tone_slider'),
                      value: shift,
                      min: -1.0,
                      max: 1.0,
                      onChanged: (v) => controller.setToneShift(v),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            key: const ValueKey('btn_shade_white'),
            onTap: () {
              controller.triggerHaptic();
              controller.setToneShift(1.0);
            },
            child: Tooltip(
              message: 'Lighter to White',
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  border: Border.all(
                    color: shift >= 0.98 ? colors.accent : colors.border,
                    width: shift >= 0.98 ? 2.2 : 1.2,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          GestureDetector(
            key: const ValueKey('btn_shade_reset'),
            onTap: hasShift
                ? () {
                    controller.triggerHaptic();
                    controller.setToneShift(0.0);
                  }
                : null,
            child: Container(
              constraints: const BoxConstraints(minWidth: 42),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              decoration: BoxDecoration(
                color: hasShift
                    ? colors.accent.withValues(alpha: 0.14)
                    : colors.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: hasShift ? colors.accent : colors.border,
                ),
              ),
              child: Text(
                hasShift ? (pct > 0 ? '+$pct%' : '$pct%') : 'Base',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                  color: hasShift ? colors.accent : colors.textSecondary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShadeThumbShape extends SliderComponentShape {
  const _ShadeThumbShape({
    required this.fillColor,
    required this.ringColor,
    required this.borderColor,
  });

  final Color fillColor;
  final Color ringColor;
  final Color borderColor;

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) => const Size(22, 22);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final canvas = context.canvas;
    canvas.drawCircle(
      center.translate(0, 1),
      10.5,
      Paint()..color = Colors.black.withValues(alpha: 0.22),
    );
    canvas.drawCircle(center, 10.0, Paint()..color = ringColor);
    canvas.drawCircle(
      center,
      10.0,
      Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    canvas.drawCircle(center, 7.2, Paint()..color = fillColor);
  }
}

/// Visual box checkbox: paint stays neatly INSIDE the box lines vs spills OUTSIDE the box lines.
class _StayInLinesBoxCheckbox extends StatelessWidget {
  const _StayInLinesBoxCheckbox({
    required this.inside,
    required this.isLockedEasy,
    required this.fillColor,
    required this.colors,
    required this.onTap,
  });

  final bool inside;
  final bool isLockedEasy;
  final Color fillColor;
  final ArtDeskColors colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final activeTint = inside ? colors.accent : const Color(0xFFEA580C);
    final paintSample =
        fillColor.computeLuminance() > 0.88 ? activeTint : fillColor;

    return Tooltip(
      message: inside
          ? 'Color Inside Lines (checked)'
          : 'Freehand Mode (color can go outside lines)',
      child: InkWell(
        key: const ValueKey('btn_lines_checkbox'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
          decoration: BoxDecoration(
            color: inside
                ? colors.accent.withValues(alpha: 0.12)
                : const Color(0xFFEA580C).withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: inside
                  ? colors.accent.withValues(alpha: 0.55)
                  : const Color(0xFFEA580C).withValues(alpha: 0.55),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 20,
                height: 20,
                child: CustomPaint(
                  painter: _LinesBoxCheckboxPainter(
                    inside: inside,
                    boxStrokeColor: colors.textPrimary,
                    paintColor: paintSample,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Text(
                inside ? 'Inside' : 'Free',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: activeTint,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LinesBoxCheckboxPainter extends CustomPainter {
  const _LinesBoxCheckboxPainter({
    required this.inside,
    required this.boxStrokeColor,
    required this.paintColor,
  });

  final bool inside;
  final Color boxStrokeColor;
  final Color paintColor;

  @override
  void paint(Canvas canvas, Size size) {
    final boxRect = Rect.fromLTWH(3, 3, size.width - 6, size.height - 6);
    final rrect = RRect.fromRectAndRadius(boxRect, const Radius.circular(3.5));

    if (inside) {
      // Paint stays strictly INSIDE the box boundary lines
      canvas.save();
      canvas.clipRRect(rrect);
      canvas.drawRect(
        Rect.fromLTWH(boxRect.left, boxRect.top + 3, boxRect.width, boxRect.height),
        Paint()..color = paintColor.withValues(alpha: 0.85),
      );
      canvas.restore();
    } else {
      // Paint playfully goes OUTSIDE the box boundary lines
      final spillPath = Path()
        ..addOval(Rect.fromCircle(center: const Offset(11, 11), radius: 7.5))
        ..addOval(Rect.fromCircle(center: const Offset(16, 6), radius: 3.4))
        ..addOval(Rect.fromCircle(center: const Offset(5, 16), radius: 3.2));
      canvas.drawPath(
        spillPath,
        Paint()..color = paintColor.withValues(alpha: 0.82),
      );
    }

    // Crisp box frame always drawn cleanly on top
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = boxStrokeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
  }

  @override
  bool shouldRepaint(covariant _LinesBoxCheckboxPainter oldDelegate) =>
      oldDelegate.inside != inside ||
      oldDelegate.boxStrokeColor != boxStrokeColor ||
      oldDelegate.paintColor != paintColor;
}
