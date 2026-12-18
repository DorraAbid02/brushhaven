import 'dart:math' as math;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../data/palettes_data.dart';
import '../engine/app_state_controller.dart';
import '../engine/canvas_controller.dart';
import '../models/coloring_models.dart';
import '../theme/art_desk_theme.dart';
import 'swatch_preview.dart';
import 'swatches/artist_mixing_palette.dart';
import 'workspace/pro_unlock_sheet.dart';

enum _SwatchTopTab { plain, combos, mix, gradient, texture, custom }

class SwatchesHubSheet extends StatefulWidget {
  const SwatchesHubSheet({
    super.key,
    required this.controller,
    this.appState,
    this.deskColors,
    this.season,
  });

  final ColoringCanvasController controller;
  final AppStateController? appState;
  final ArtDeskColors? deskColors;
  final AppSeason? season;

  @override
  State<SwatchesHubSheet> createState() => _SwatchesHubSheetState();
}

class _SwatchesHubSheetState extends State<SwatchesHubSheet> {
  final DraggableScrollableController _sheetController =
      DraggableScrollableController();
  ScrollController? _activeScrollController;
  _SwatchTopTab _tab = _SwatchTopTab.plain;
  SwatchCategoryFilter _category = SwatchCategoryFilter.basics;
  String? _bouncingKey;

  @override
  void dispose() {
    _sheetController.dispose();
    super.dispose();
  }

  void _selectTab(_SwatchTopTab nextTab) {
    setState(() => _tab = nextTab);
    if (_activeScrollController != null && _activeScrollController!.hasClients) {
      _activeScrollController!.jumpTo(0);
    }
    if (_sheetController.isAttached) {
      final isLocked = widget.appState != null &&
          switch (nextTab) {
            _SwatchTopTab.mix =>
              !widget.appState!.isFeatureUnlocked(StudioFeature.mix),
            _SwatchTopTab.gradient =>
              !widget.appState!.isFeatureUnlocked(StudioFeature.gradient),
            _SwatchTopTab.texture =>
              !widget.appState!.isFeatureUnlocked(StudioFeature.textures),
            _ => false,
          };
      final target =
          nextTab == _SwatchTopTab.mix ? 0.72 : (isLocked ? 0.62 : 0.46);
      _sheetController.animateTo(
        target,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  void initState() {
    super.initState();
    final current = widget.controller.selectedSwatch;
    if (current.kind == SwatchKind.gradient) {
      _tab = _SwatchTopTab.gradient;
    } else if (current.kind == SwatchKind.texture) {
      _tab = _SwatchTopTab.texture;
    }
  }

  void _pickSwatch(AppSwatch swatch, {SwatchPalette? palette}) {
    if (widget.controller.hapticsEnabled) {
      HapticFeedback.lightImpact();
    }
    setState(() => _bouncingKey = '${swatch.name}_${swatch.kind.name}');
    Future<void>.delayed(const Duration(milliseconds: 180), () {
      if (mounted) {
        setState(() => _bouncingKey = null);
      }
    });
    widget.controller.selectSwatch(swatch, palette: palette);
  }

  void _usePaletteAsKit(SwatchPalette palette) {
    if (widget.controller.hapticsEnabled) {
      HapticFeedback.lightImpact();
    }
    if (palette.swatches.isNotEmpty) {
      widget.controller.selectSwatch(
        palette.swatches.first,
        palette: palette,
      );
    } else {
      widget.controller.setActivePalette(palette);
    }
  }

  bool _isSelected(AppSwatch s) =>
      widget.controller.baseSwatch.name == s.name &&
      widget.controller.baseSwatch.kind == s.kind &&
      widget.controller.baseSwatch.representativeColor == s.representativeColor;

  Future<void> _openCreateSwatchBuilder(ArtDeskColors colors) async {
    final created = await showDialog<AppSwatch>(
      context: context,
      builder: (_) => _CreateCustomSwatchDialog(
        initialColor: widget.controller.selectedSwatch.representativeColor,
        colors: colors,
      ),
    );
    if (created != null) {
      widget.controller.addCustomAppSwatch(created);
      if (widget.controller.hapticsEnabled) {
        HapticFeedback.lightImpact();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = widget.deskColors ??
        AppThemeColors.from(
          surfaceTheme: Theme.of(context).brightness == Brightness.dark
              ? SurfaceTheme.obsidianPro
              : SurfaceTheme.atelierLight,
          season: widget.season ??
              SeasonalAtmosphereProvider.resolveCurrentSeason(),
        );

    return DraggableScrollableSheet(
      controller: _sheetController,
      initialChildSize: _tab == _SwatchTopTab.mix ? 0.72 : 0.48,
      minChildSize: 0.34,
      maxChildSize: 0.90,
      expand: false,
      builder: (context, scrollController) {
        _activeScrollController = scrollController;
        return AnimatedBuilder(
          animation: Listenable.merge([
            widget.controller,
            if (widget.appState != null) widget.appState!,
          ]),
          builder: (context, _) {
            final active = widget.controller.selectedSwatch;
            StudioFeature? featureFor(_SwatchTopTab tab) => switch (tab) {
                  _SwatchTopTab.mix => StudioFeature.mix,
                  _SwatchTopTab.gradient => StudioFeature.gradient,
                  _SwatchTopTab.texture => StudioFeature.textures,
                  _ => null,
                };
            bool isTabLocked(_SwatchTopTab tab) {
              final feat = featureFor(tab);
              final app = widget.appState;
              if (feat == null || app == null) return false;
              return !app.isFeatureUnlocked(feat);
            }
            return Material(
              color: colors.surface,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(26)),
              clipBehavior: Clip.antiAlias,
              child: Container(
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(26)),
                  border: Border(top: BorderSide(color: colors.border)),
                  boxShadow: [
                    BoxShadow(
                      color: colors.shadow,
                      blurRadius: 24,
                      offset: const Offset(0, -6),
                    ),
                  ],
                ),
                child: Column(
                children: [
                  const SizedBox(height: 10),
                  Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: colors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 12, 8),
                    child: Row(
                      children: [
                        SwatchPreviewTile(
                          swatch: active,
                          size: 34,
                          borderRadius: 10,
                          isSelected: false,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                active.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: colors.textPrimary,
                                ),
                              ),
                              Text(
                                'Swipe down to minimize • Tap color to test on canvas',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: colors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          key: const ValueKey('btn_close_swatches_sheet'),
                          onPressed: () => Navigator.pop(context),
                          icon: Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Top Segmented Tabs: Plain | Gradient | Texture | Custom
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Container(
                      height: 38,
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: colors.surfaceMuted,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: colors.border),
                      ),
                      child: Row(
                        children: [
                          for (final tab in _SwatchTopTab.values)
                            Expanded(
                              child: GestureDetector(
                                onTap: () => _selectTab(tab),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: _tab == tab
                                        ? colors.surface
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(11),
                                    boxShadow: _tab == tab
                                        ? [
                                            BoxShadow(
                                              color: colors.shadow,
                                              blurRadius: 4,
                                              offset: const Offset(0, 1),
                                            ),
                                          ]
                                        : null,
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            switch (tab) {
                                              _SwatchTopTab.plain => 'Plain',
                                              _SwatchTopTab.combos => 'Combos',
                                              _SwatchTopTab.mix => 'Mix',
                                              _SwatchTopTab.gradient =>
                                                'Gradient',
                                              _SwatchTopTab.texture => 'Texture',
                                              _SwatchTopTab.custom => 'Custom',
                                            },
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: _tab == tab
                                                  ? FontWeight.w800
                                                  : FontWeight.w600,
                                              color: _tab == tab
                                                  ? colors.accent
                                                  : colors.textSecondary,
                                            ),
                                          ),
                                          if (isTabLocked(tab)) ...[
                                            const SizedBox(width: 2),
                                            const Icon(
                                              Icons.lock_rounded,
                                              size: 10,
                                              color: Color(0xFFD97706),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),

                  if (_tab == _SwatchTopTab.plain) ...[
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 34,
                      child: ListView.separated(
                        key: const ValueKey('swatch_category_bar'),
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        itemCount: SwatchCategoryFilter.values.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 6),
                        itemBuilder: (_, idx) {
                          final cat = SwatchCategoryFilter.values[idx];
                          final selected = _category == cat;
                          return ChoiceChip(
                            label: Text(cat.label),
                            selected: selected,
                            showCheckmark: false,
                            visualDensity: VisualDensity.compact,
                            selectedColor:
                                colors.accent.withValues(alpha: 0.16),
                            backgroundColor: colors.surfaceMuted,
                            side: BorderSide(
                              color: selected ? colors.accent : colors.border,
                            ),
                            labelStyle: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: selected
                                  ? colors.accent
                                  : colors.textSecondary,
                            ),
                            onSelected: (_) => setState(() => _category = cat),
                          );
                        },
                      ),
                    ),
                  ],

                  const SizedBox(height: 8),
                  Expanded(
                    child: ListView(
                      controller: scrollController,
                      padding: EdgeInsets.fromLTRB(
                        14,
                        4,
                        14,
                        24 + MediaQuery.viewPaddingOf(context).bottom,
                      ),
                      children: [
                        if (_tab == _SwatchTopTab.plain)
                          ..._buildPlainHarmonies(colors),
                        if (_tab == _SwatchTopTab.combos)
                          ..._buildCombosTab(colors),
                        if (_tab == _SwatchTopTab.mix)
                          if (isTabLocked(_SwatchTopTab.mix))
                            LockedStudioFeatureCard(
                              feature: StudioFeature.mix,
                              colors: colors,
                              appState: widget.appState!,
                            )
                          else
                            ArtistMixingPaletteView(
                              controller: widget.controller,
                              colors: colors,
                              onPickCustomColor: (initial) =>
                                  showDialog<AppSwatch>(
                                context: context,
                                builder: (_) => _CreateCustomSwatchDialog(
                                  initialColor: initial,
                                  colors: colors,
                                ),
                              ),
                              onCloseSheetAfterSingleAdd: () {
                                if (Navigator.of(context).canPop()) {
                                  Navigator.of(context).pop();
                                }
                              },
                            ),
                        if (_tab == _SwatchTopTab.gradient)
                          if (isTabLocked(_SwatchTopTab.gradient))
                            LockedStudioFeatureCard(
                              feature: StudioFeature.gradient,
                              colors: colors,
                              appState: widget.appState!,
                            )
                          else
                            ..._buildPalettesList(
                              PalettesData.gradientPalettes,
                              colors,
                            ),
                        if (_tab == _SwatchTopTab.texture)
                          if (isTabLocked(_SwatchTopTab.texture))
                            LockedStudioFeatureCard(
                              feature: StudioFeature.textures,
                              colors: colors,
                              appState: widget.appState!,
                            )
                          else
                            ..._buildPalettesList(
                              PalettesData.texturePalettes,
                              colors,
                            ),
                        if (_tab == _SwatchTopTab.custom)
                          ..._buildCustomTab(colors),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            );
          },
        );
      },
    );
  }

  Widget _buildUseKitPill(SwatchPalette palette, ArtDeskColors colors) {
    final isActiveKit = widget.controller.activePalette.title == palette.title;
    return InkWell(
      onTap: () => _usePaletteAsKit(palette),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: isActiveKit
              ? colors.accent
              : colors.accent.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          isActiveKit ? 'In Kit' : 'Use Kit',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            color: isActiveKit ? Colors.white : colors.accent,
          ),
        ),
      ),
    );
  }

  List<Widget> _buildCombosTab(ArtDeskColors colors) {
    return [
      for (final section in PalettesData.curatedComboSections) ...[
        Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                section.title,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: colors.textPrimary,
                ),
              ),
              Text(
                section.subtitle,
                style: TextStyle(
                  fontSize: 11,
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        for (final pal in section.palettes)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            decoration: BoxDecoration(
              color: colors.surfaceMuted,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: colors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        pal.title,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    _buildUseKitPill(pal, colors),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    for (var i = 0; i < pal.swatches.length; i++)
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            right: i == pal.swatches.length - 1 ? 0 : 6,
                          ),
                          child: _HarmonySwatchCell(
                            swatch: pal.swatches[i],
                            roleLabel: pal.swatches[i].name.split(' ').first,
                            selected: _isSelected(pal.swatches[i]),
                            bouncing: _bouncingKey ==
                                '${pal.swatches[i].name}_${pal.swatches[i].kind.name}',
                            colors: colors,
                            onTap: () =>
                                _pickSwatch(pal.swatches[i], palette: pal),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
      ],
    ];
  }

  List<Widget> _buildPlainHarmonies(ArtDeskColors colors) {
    final activeSeason =
        widget.season ?? SeasonalAtmosphereProvider.resolveCurrentSeason();
    final ramps = PalettesData.plainRampsFor(_category, activeSeason);
    return [
      for (final ramp in ramps) ...[
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
          decoration: BoxDecoration(
            color: colors.surfaceMuted,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: colors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      ramp.title,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  _buildUseKitPill(
                    SwatchPalette(title: ramp.title, swatches: ramp.swatches),
                    colors,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  for (var i = 0; i < ramp.swatches.length; i++)
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: i == ramp.swatches.length - 1 ? 0 : 6,
                        ),
                        child: _HarmonySwatchCell(
                          swatch: ramp.swatches[i],
                          roleLabel: i < PalettesData.rampLabels.length
                              ? PalettesData.rampLabels[i]
                              : '',
                          selected: _isSelected(ramp.swatches[i]),
                          bouncing: _bouncingKey ==
                              '${ramp.swatches[i].name}_${ramp.swatches[i].kind.name}',
                          colors: colors,
                          onTap: () => _pickSwatch(
                            ramp.swatches[i],
                            palette: SwatchPalette(
                              title: ramp.title,
                              swatches: ramp.swatches,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    ];
  }

  List<Widget> _buildPalettesList(
    List<SwatchPalette> palettes,
    ArtDeskColors colors, {
    bool includeCustom = true,
  }) {
    return [
      for (final pal in palettes)
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: colors.surfaceMuted,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: colors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      pal.title,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  _buildUseKitPill(pal, colors),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final sw in pal.swatches)
                    GestureDetector(
                      onTap: () => _pickSwatch(sw, palette: pal),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          RepaintBoundary(
                            child: SwatchPreviewTile(
                              swatch: sw,
                              size: 52,
                              borderRadius: 14,
                              isSelected: _isSelected(sw),
                            ),
                          ),
                          const SizedBox(height: 4),
                          SizedBox(
                            width: 58,
                            child: Text(
                              sw.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: _isSelected(sw)
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                                color: _isSelected(sw)
                                    ? colors.accent
                                    : colors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      if (includeCustom && widget.controller.customPalettes.isNotEmpty) ...[
        const SizedBox(height: 16),
        Text(
          'Saved Mixed & Custom Palettes',
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
            color: colors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        ..._buildPalettesList(
          widget.controller.customPalettes,
          colors,
          includeCustom: false,
        ),
      ],
    ];
  }

  List<Widget> _buildCustomTab(ArtDeskColors colors) {
    final customList = widget.controller.customSwatches;
    return [
      Material(
        color: colors.accent.withValues(alpha: 0.1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: colors.accent.withValues(alpha: 0.45)),
        ),
        child: InkWell(
          onTap: () => _openCreateSwatchBuilder(colors),
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: colors.accent,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.add_rounded,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '+ Create Swatch',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: colors.textPrimary,
                        ),
                      ),
                      Text(
                        'Mix a custom solid color via Wheel / Hex or build a 2-stop gradient',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: colors.accent),
              ],
            ),
          ),
        ),
      ),
      const SizedBox(height: 14),
      Text(
        'Saved Custom Swatches',
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w800,
          color: colors.textPrimary,
        ),
      ),
      const SizedBox(height: 8),
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: colors.surfaceMuted,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: colors.border),
        ),
        child: Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final sw in customList)
              GestureDetector(
                onTap: () => _pickSwatch(
                  sw,
                  palette: SwatchPalette(
                    title: 'Custom Studio',
                    swatches: customList,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SwatchPreviewTile(
                      swatch: sw,
                      size: 48,
                      borderRadius: 14,
                      isSelected: _isSelected(sw),
                    ),
                    const SizedBox(height: 4),
                    SizedBox(
                      width: 56,
                      child: Text(
                        sw.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 10,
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
    ];
  }
}

class _HarmonySwatchCell extends StatelessWidget {
  const _HarmonySwatchCell({
    required this.swatch,
    required this.roleLabel,
    required this.selected,
    required this.bouncing,
    required this.colors,
    required this.onTap,
  });

  final AppSwatch swatch;
  final String roleLabel;
  final bool selected;
  final bool bouncing;
  final ArtDeskColors colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = swatch.representativeColor;
    final needsBorder = c.computeLuminance() > 0.85;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedScale(
        scale: bouncing ? 1.16 : (selected ? 1.06 : 1.0),
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutBack,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              height: 44,
              decoration: BoxDecoration(
                color: c,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: selected
                      ? colors.accent
                      : (needsBorder ? colors.border : Colors.transparent),
                  width: selected ? 3 : 1,
                ),
                boxShadow: selected
                    ? [
                        BoxShadow(
                          color: colors.accent.withValues(alpha: 0.35),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.06),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
              ),
              child: selected
                  ? Center(
                      child: Icon(
                        Icons.check_rounded,
                        size: 18,
                        color: c.computeLuminance() > 0.58
                            ? Colors.black87
                            : Colors.white,
                      ),
                    )
                  : null,
            ),
            const SizedBox(height: 4),
            Text(
              roleLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 9.5,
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

class _CreateCustomSwatchDialog extends StatefulWidget {
  const _CreateCustomSwatchDialog({
    required this.initialColor,
    required this.colors,
  });

  final Color initialColor;
  final ArtDeskColors colors;

  @override
  State<_CreateCustomSwatchDialog> createState() =>
      _CreateCustomSwatchDialogState();
}

class _CreateCustomSwatchDialogState extends State<_CreateCustomSwatchDialog> {
  late HSVColor _hsv;
  late HSVColor _hsvEnd;
  bool _isGradient = false;
  late TextEditingController _hexCtrl;
  late TextEditingController _nameCtrl;

  @override
  void initState() {
    super.initState();
    _hsv = HSVColor.fromColor(widget.initialColor);
    _hsvEnd = HSVColor.fromAHSV(
      1.0,
      (_hsv.hue + 45) % 360,
      math.max(0.45, _hsv.saturation),
      0.92,
    );
    _hexCtrl = TextEditingController(text: _toHex(_hsv.toColor()));
    _nameCtrl = TextEditingController(text: 'Custom Mix');
  }

  @override
  void dispose() {
    _hexCtrl.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  String _toHex(Color c) {
    final rgb = c.toARGB32() & 0xFFFFFF;
    return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }

  void _applyHex(String text) {
    final cleaned = text.replaceAll('#', '').trim();
    if (cleaned.length != 6) return;
    final parsed = int.tryParse(cleaned, radix: 16);
    if (parsed == null) return;
    setState(() {
      _hsv = HSVColor.fromColor(Color(0xFF000000 | parsed));
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = widget.colors;
    final primary = _hsv.toColor();
    final secondary = _hsvEnd.toColor();

    return AlertDialog(
      backgroundColor: colors.surface,
      title: Text(
        'Create Custom Swatch',
        style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.w800),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    gradient: _isGradient
                        ? LinearGradient(colors: [primary, secondary])
                        : null,
                    color: _isGradient ? null : primary,
                    border: Border.all(color: colors.border),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _nameCtrl,
                    style: TextStyle(
                      fontSize: 13,
                      color: colors.textPrimary,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Swatch Name',
                      isDense: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('Solid')),
                ButtonSegment(value: true, label: Text('Gradient')),
              ],
              selected: {_isGradient},
              onSelectionChanged: (s) =>
                  setState(() => _isGradient = s.first),
            ),
            const SizedBox(height: 12),
            Center(
              child: _ColorWheelPicker(
                hsv: _hsv,
                onChanged: (next) {
                  setState(() {
                    _hsv = next;
                    _hexCtrl.text = _toHex(next.toColor());
                  });
                },
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Brightness',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: colors.textSecondary,
              ),
            ),
            Slider(
              value: _hsv.value,
              min: 0.08,
              max: 1.0,
              activeColor: colors.accent,
              onChanged: (v) {
                setState(() {
                  _hsv = _hsv.withValue(v);
                  _hexCtrl.text = _toHex(_hsv.toColor());
                });
              },
            ),
            TextField(
              controller: _hexCtrl,
              style: TextStyle(fontSize: 13, color: colors.textPrimary),
              decoration: InputDecoration(
                labelText: 'Hex Code (#RRGGBB)',
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onChanged: _applyHex,
            ),
            if (_isGradient) ...[
              const SizedBox(height: 12),
              Text(
                'Second Gradient Stop Hue',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: colors.textSecondary,
                ),
              ),
              Slider(
                value: _hsvEnd.hue,
                min: 0,
                max: 360,
                activeColor: secondary,
                onChanged: (h) => setState(() => _hsvEnd = _hsvEnd.withHue(h)),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final label = _nameCtrl.text.trim().isEmpty
                ? (_isGradient ? 'Custom Gradient' : _toHex(primary))
                : _nameCtrl.text.trim();
            final sw = _isGradient
                ? AppSwatch.gradient(name: label, colors: [primary, secondary])
                : AppSwatch.solid(name: label, color: primary);
            Navigator.pop(context, sw);
          },
          style: FilledButton.styleFrom(backgroundColor: colors.accent),
          child: const Text('Save Swatch'),
        ),
      ],
    );
  }
}

class _ColorWheelPicker extends StatelessWidget {
  const _ColorWheelPicker({required this.hsv, required this.onChanged});

  final HSVColor hsv;
  final ValueChanged<HSVColor> onChanged;

  void _updateFromLocal(Offset localPos, double size) {
    final radius = size / 2;
    final dx = localPos.dx - radius;
    final dy = localPos.dy - radius;
    final dist = math.sqrt(dx * dx + dy * dy);
    final sat = (dist / radius).clamp(0.0, 1.0);
    final hue = ((math.atan2(dy, dx) * 180 / math.pi) + 360) % 360;
    onChanged(hsv.withHue(hue).withSaturation(sat));
  }

  @override
  Widget build(BuildContext context) {
    const wheelSize = 148.0;
    final radius = wheelSize / 2;
    final rad = hsv.hue * math.pi / 180;
    final indicatorOffset = Offset(
      radius + math.cos(rad) * hsv.saturation * radius,
      radius + math.sin(rad) * hsv.saturation * radius,
    );

    return GestureDetector(
      onPanDown: (d) => _updateFromLocal(d.localPosition, wheelSize),
      onPanUpdate: (d) => _updateFromLocal(d.localPosition, wheelSize),
      child: SizedBox(
        width: wheelSize,
        height: wheelSize,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            CustomPaint(
              size: const Size(wheelSize, wheelSize),
              painter: _WheelPainter(brightness: hsv.value),
            ),
            Positioned(
              left: indicatorOffset.dx - 10,
              top: indicatorOffset.dy - 10,
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: hsv.toColor(),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2.5),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      blurRadius: 4,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WheelPainter extends CustomPainter {
  const _WheelPainter({required this.brightness});
  final double brightness;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final center = size.center(Offset.zero);
    final radius = size.width / 2;

    const hueColors = [
      Color(0xFFFF0000),
      Color(0xFFFFFF00),
      Color(0xFF00FF00),
      Color(0xFF00FFFF),
      Color(0xFF0000FF),
      Color(0xFFFF00FF),
      Color(0xFFFF0000),
    ];

    final sweep = Paint()
      ..shader = const SweepGradient(colors: hueColors).createShader(rect);
    canvas.drawCircle(center, radius, sweep);

    final radial = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white,
          Colors.white.withValues(alpha: 0.0),
        ],
      ).createShader(rect);
    canvas.drawCircle(center, radius, radial);

    if (brightness < 0.99) {
      canvas.drawCircle(
        center,
        radius,
        Paint()..color = Colors.black.withValues(alpha: 1.0 - brightness),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WheelPainter oldDelegate) =>
      oldDelegate.brightness != brightness;
}
