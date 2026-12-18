import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../data/coloring_pages.dart';
import '../data/palettes_data.dart';
import '../engine/app_state_controller.dart';
import '../engine/canvas_controller.dart';
import '../l10n/app_strings.dart';
import '../models/coloring_models.dart';
import '../theme/art_desk_theme.dart';
import '../widgets/coloring_canvas.dart';
import '../widgets/swatch_preview.dart';
import '../widgets/swatches/artist_mixing_palette.dart';
import '../widgets/workspace/pro_unlock_sheet.dart';

/// Authentic Studio try-before-you-buy workspace where users test every PRO
/// brush, Gradient Swatches & Fills (with real Tap-to-Fill & gradient strokes),
/// the real Artist Paint Mixer (Mix), and Textures & Paper Grain on an isolated
/// ColoringCanvasView before adding items to their monthly cart and paying.
class ToolsTryAndCartScreen extends StatefulWidget {
  const ToolsTryAndCartScreen({
    super.key,
    required this.appState,
    required this.colors,
  });

  final AppStateController appState;
  final AppThemeColors colors;

  @override
  State<ToolsTryAndCartScreen> createState() => _ToolsTryAndCartScreenState();
}

enum _CartEntryKind { feature, brush }

enum _TryTab { all, brushes, gradient, mix, textures }

class _CartEntry {
  const _CartEntry({
    required this.key,
    required this.name,
    required this.subtitle,
    required this.icon,
    required this.kind,
    this.feature,
    this.brush,
  });

  final String key;
  final String name;
  final String subtitle;
  final IconData icon;
  final _CartEntryKind kind;
  final StudioFeature? feature;
  final BrushTool? brush;
}

class _ToolsTryAndCartScreenState extends State<ToolsTryAndCartScreen> {
  late final ColoringCanvasController _tryCanvas;
  final TransformationController _tryTransform = TransformationController();

  _TryTab _tab = _TryTab.all;
  bool _useLineArt = false;
  BrushTool _lastBrushTool = BrushTool.pen;

  late final List<_CartEntry> _allEntries = _buildEntries();
  final Set<String> _cartKeys = <String>{};

  static const _quickSolids = <AppSwatch>[
    AppSwatch.solid(name: 'Crimson', color: Color(0xFFE11D48)),
    AppSwatch.solid(name: 'Amber Gold', color: Color(0xFFD97706)),
    AppSwatch.solid(name: 'Pine', color: Color(0xFF059669)),
    AppSwatch.solid(name: 'Cobalt', color: Color(0xFF2563EB)),
    AppSwatch.solid(name: 'Plum', color: Color(0xFF9333EA)),
  ];

  int get _lineArtPageIndex {
    final idx = ColoringPages.all.indexWhere(
      (p) => !p.isBlankCanvas && p.isFree,
    );
    return idx >= 0 ? idx : 0;
  }

  int get _blankPageIndex => ColoringPages.indexById('blank_canvas');

  List<_CartEntry> _buildEntries() {
    final entries = <_CartEntry>[];
    for (final feat in StudioFeature.values) {
      entries.add(
        _CartEntry(
          key: feat.storageKey,
          name: feat.label,
          subtitle: 'Studio Swatch & Color Feature • €0.25/mo',
          icon: feat.icon,
          kind: _CartEntryKind.feature,
          feature: feat,
        ),
      );
    }
    for (final tool in BrushTool.values) {
      if (tool.isPro && !tool.isPointTool) {
        entries.add(
          _CartEntry(
            key: tool.purchaseKey,
            name: tool.label,
            subtitle: '${tool.category.label} PRO Brush • €0.25/mo',
            icon: tool.icon,
            kind: _CartEntryKind.brush,
            brush: tool,
          ),
        );
      }
    }
    return entries;
  }

  @override
  void initState() {
    super.initState();
    _tryCanvas = ColoringCanvasController(
      initialPageIndex: _blankPageIndex,
      initialPreset: CanvasPreset.postcard,
    )..applySettings(
        widget.appState.settings.copyWith(
          defaultBrushSize: 20.0,
          defaultOpacity: 1.0,
          confirmClear: false,
        ),
      );
    _tryCanvas.setStayInsideLines(false);
    _tryCanvas.selectTool(BrushTool.pen);
    _tryCanvas.setBrushSize(20.0);
    _tryCanvas.setBrushOpacity(1.0);
    _tryCanvas.selectSwatch(_quickSolids.first);
  }

  @override
  void dispose() {
    _tryCanvas.dispose();
    _tryTransform.dispose();
    super.dispose();
  }

  bool _isOwned(_CartEntry entry) {
    if (entry.feature != null) {
      return widget.appState.isFeatureUnlocked(entry.feature!);
    }
    if (entry.brush != null) {
      return widget.appState.isBrushUnlocked(entry.brush!);
    }
    return false;
  }

  _CartEntry _entryForFeature(StudioFeature f) =>
      _allEntries.firstWhere((e) => e.feature == f);

  void _armBrush(BrushTool tool) {
    if (!tool.isPointTool) {
      _lastBrushTool = tool;
    }
    _tryCanvas.selectTool(tool);
  }

  void _switchTab(_TryTab next) {
    setState(() => _tab = next);
    if (next == _TryTab.gradient) {
      final firstGrad = PalettesData.gradientPalettes.first;
      _tryCanvas.selectSwatch(firstGrad.swatches.first, palette: firstGrad);
      if (_tryCanvas.selectedTool != BrushTool.fillBucket) {
        _armBrush(BrushTool.pen);
      }
    } else if (next == _TryTab.textures) {
      final firstTex = PalettesData.texturePalettes.first;
      _tryCanvas.selectSwatch(firstTex.swatches.first, palette: firstTex);
    } else if (next == _TryTab.mix) {
      if (_tryCanvas.selectedSwatch.kind != SwatchKind.solid) {
        _tryCanvas.selectSwatch(_quickSolids.first);
      }
    }
  }

  void _openFeaturePanel(StudioFeature feature) {
    switch (feature) {
      case StudioFeature.gradient:
        _switchTab(_TryTab.gradient);
      case StudioFeature.mix:
        _switchTab(_TryTab.mix);
      case StudioFeature.textures:
        _switchTab(_TryTab.textures);
    }
  }

  void _toggleSurfaceMode() {
    final nextLineArt = !_useLineArt;
    setState(() => _useLineArt = nextLineArt);
    _tryTransform.value = Matrix4.identity();
    _tryCanvas.setStayInsideLines(nextLineArt);
    unawaited(
      _tryCanvas
          .setCanvasPreset(
            nextLineArt ? CanvasPreset.openCanvas : CanvasPreset.postcard,
          )
          .then(
            (_) => _tryCanvas.selectPage(
              nextLineArt ? _lineArtPageIndex : _blankPageIndex,
            ),
          ),
    );
  }

  void _toggleFillMode(bool useFill) {
    if (useFill) {
      _tryCanvas.selectTool(BrushTool.fillBucket);
    } else {
      _tryCanvas.selectTool(_lastBrushTool);
    }
  }

  void _toggleCart(_CartEntry entry) {
    if (_isOwned(entry)) return;
    setState(() {
      if (_cartKeys.contains(entry.key)) {
        _cartKeys.remove(entry.key);
      } else {
        _cartKeys.add(entry.key);
      }
    });
  }

  List<_CartEntry> get _cartItems =>
      _allEntries.where((e) => _cartKeys.contains(e.key)).toList();

  Future<AppSwatch?> _openSimpleColorDialog(Color initial) async {
    Color picked = initial;
    final colors = widget.colors;
    return showDialog<AppSwatch>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: colors.surface,
        title: Text(
          'Pick Pigment Color',
          style: TextStyle(color: colors.textPrimary),
        ),
        content: Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final c in const [
              Color(0xFFEF4444),
              Color(0xFFF97316),
              Color(0xFFFACC15),
              Color(0xFF22C55E),
              Color(0xFF06B6D4),
              Color(0xFF3B82F6),
              Color(0xFF8B5CF6),
              Color(0xFFEC4899),
              Color(0xFF8D4B28),
              Color(0xFF1E293B),
              Color(0xFFFFFFFF),
            ])
              GestureDetector(
                onTap: () {
                  picked = c;
                  Navigator.of(ctx).pop(
                    AppSwatch.solid(name: 'Picked', color: picked),
                  );
                },
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: c,
                    shape: BoxShape.circle,
                    border: Border.all(color: colors.border, width: 1.5),
                  ),
                ),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(AppStrings.current.cancel),
          ),
        ],
      ),
    );
  }

  Future<void> _openReceiptSheet() async {
    final s = AppStrings.current;
    final initialItems = _cartItems;
    if (initialItems.isEmpty) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(s.addToolFirstSnack),
            behavior: SnackBarBehavior.floating,
          ),
        );
      return;
    }

    final checkedKeys = Set<String>.from(_cartKeys);
    final result = await showModalBottomSheet<_ReceiptResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final checkedEntries = initialItems
                .where((e) => checkedKeys.contains(e.key))
                .toList();
            final totalEur = checkedEntries.length * 0.25;
            final colors = widget.colors;

            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 24, 12, 12),
                child: Material(
                  color: colors.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                    side: BorderSide(color: colors.border),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: colors.accent.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.receipt_long_rounded,
                                color: colors.accent,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    s.receiptSheetTitle,
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w900,
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    s.receiptSheetSub,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: colors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: s.changeCartBtn,
                              onPressed: () => Navigator.of(sheetCtx)
                                  .pop(_ReceiptResult.modify),
                              icon: const Icon(Icons.close_rounded),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxHeight: 250),
                          child: ListView.separated(
                            shrinkWrap: true,
                            itemCount: initialItems.length,
                            separatorBuilder: (_, _) =>
                                Divider(height: 1, color: colors.border),
                            itemBuilder: (_, idx) {
                              final entry = initialItems[idx];
                              final isChecked = checkedKeys.contains(entry.key);
                              return CheckboxListTile(
                                key: ValueKey('chk_receipt_${entry.key}'),
                                contentPadding: EdgeInsets.zero,
                                dense: true,
                                activeColor: colors.accent,
                                value: isChecked,
                                onChanged: (v) {
                                  setSheetState(() {
                                    if (v == true) {
                                      checkedKeys.add(entry.key);
                                    } else {
                                      checkedKeys.remove(entry.key);
                                    }
                                  });
                                },
                                title: Text(
                                  entry.name,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: isChecked
                                        ? colors.textPrimary
                                        : colors.textSecondary,
                                    decoration: isChecked
                                        ? null
                                        : TextDecoration.lineThrough,
                                  ),
                                ),
                                subtitle: Text(
                                  entry.subtitle,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: colors.textSecondary,
                                  ),
                                ),
                                secondary: Text(
                                  '€0.25/mo',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: isChecked
                                        ? colors.textPrimary
                                        : colors.textSecondary,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const Divider(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                '${s.selectedPrefix} (${checkedEntries.length})',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: colors.textSecondary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  '${s.totalPrefix} €${totalEur.toStringAsFixed(2)}/mo',
                                  key: const ValueKey('text_receipt_total'),
                                  maxLines: 1,
                                  style: TextStyle(
                                    fontSize: 16.5,
                                    fontWeight: FontWeight.w900,
                                    color: colors.accent,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          height: 46,
                          child: FilledButton(
                            key: const ValueKey('btn_receipt_pay_now'),
                            onPressed: checkedEntries.isEmpty
                                ? null
                                : () => Navigator.of(sheetCtx)
                                    .pop(_ReceiptResult.pay),
                            style: FilledButton.styleFrom(
                              backgroundColor: colors.accent,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: Text(
                              checkedEntries.isEmpty
                                  ? s.selectItemToPayBtn
                                  : '${s.payAndUnlockPrefix} (€${totalEur.toStringAsFixed(2)}/mo)',
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                key: const ValueKey('btn_receipt_modify'),
                                onPressed: () => Navigator.of(sheetCtx)
                                    .pop(_ReceiptResult.modify),
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size.fromHeight(44),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    s.changeCartBtn,
                                    maxLines: 1,
                                    softWrap: false,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton(
                                key: const ValueKey('btn_receipt_exit_home'),
                                onPressed: () => Navigator.of(sheetCtx)
                                    .pop(_ReceiptResult.exitHome),
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size.fromHeight(44),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    s.exitToHomeBtn,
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
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    if (!mounted) return;
    setState(() {
      _cartKeys
        ..clear()
        ..addAll(checkedKeys);
    });

    if (result == _ReceiptResult.exitHome) {
      Navigator.of(context).pop();
      return;
    }

    if (result == _ReceiptResult.pay && checkedKeys.isNotEmpty) {
      final allowed = await ensureAccountForPurchase(
        context: context,
        appState: widget.appState,
        colors: widget.colors,
      );
      if (!allowed || !mounted) return;

      int unlockedCount = 0;
      for (final entry in _allEntries) {
        if (!checkedKeys.contains(entry.key)) continue;
        if (entry.feature != null) {
          await widget.appState.purchaseStudioFeature(entry.feature!);
          unlockedCount++;
        } else if (entry.brush != null) {
          await widget.appState.purchaseBrush(entry.brush!);
          unlockedCount++;
        }
      }
      if (!mounted) return;
      setState(() {
        _cartKeys.clear();
      });
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(s.unlockedToolsSnack(unlockedCount)),
            behavior: SnackBarBehavior.floating,
          ),
        );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.current;
    final colors = widget.colors;
    final cartTotal = _cartKeys.length * 0.25;

    return AnimatedBuilder(
      animation: _tryCanvas,
      builder: (context, _) {
        final activeTool = _tryCanvas.selectedTool;
        final activeSwatch = _tryCanvas.selectedSwatch;
        final isFill = activeTool == BrushTool.fillBucket;

        return Scaffold(
          backgroundColor: colors.background,
          body: SafeArea(
            child: Column(
              children: [
                // Top Bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                  child: Row(
                    children: [
                      OutlinedButton.icon(
                        key: const ValueKey('btn_tools_exit_home'),
                        onPressed: () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          visualDensity: VisualDensity.compact,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(Icons.home_rounded, size: 16),
                        label: Text(
                          s.home,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.tryToolsTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w900,
                                color: colors.textPrimary,
                              ),
                            ),
                            Text(
                              s.tryToolsSub,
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
                      GestureDetector(
                        key: const ValueKey('btn_tools_cart_badge'),
                        onTap: _openReceiptSheet,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: colors.accent,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.shopping_cart_rounded,
                                size: 14,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${_cartKeys.length}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Real Studio Interactive Blank Canvas (switches seamlessly to Card sample too)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    key: const ValueKey('pad_try_tools'),
                    width: double.infinity,
                    height: 204,
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: colors.border, width: 1.4),
                      boxShadow: [
                        BoxShadow(
                          color: colors.shadow,
                          blurRadius: 14,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: ColoringCanvasView(
                      controller: _tryCanvas,
                      transformationController: _tryTransform,
                      deskColors: colors,
                    ),
                  ),
                ),

                // Compact Try Canvas Bar (Active Swatch/Tool, Brush vs Fill, Card vs Blank, Undo, Clear)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: Row(
                    children: [
                      SwatchPreviewTile(
                        swatch: activeSwatch,
                        size: 22,
                        borderRadius: 7,
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          '${activeTool.label} • ${activeSwatch.name}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      _TinyModeButton(
                        key: const ValueKey('btn_try_fill_mode'),
                        icon: isFill
                            ? Icons.format_color_fill_rounded
                            : Icons.brush_rounded,
                        label: isFill ? 'Fill' : 'Brush',
                        selected: isFill,
                        colors: colors,
                        onTap: () => _toggleFillMode(!isFill),
                      ),
                      const SizedBox(width: 5),
                      _TinyModeButton(
                        key: const ValueKey('btn_try_surface_mode'),
                        icon: _useLineArt
                            ? Icons.palette_outlined
                            : Icons.crop_portrait_rounded,
                        label: _useLineArt ? 'Card' : 'Blank',
                        selected: false,
                        colors: colors,
                        onTap: _toggleSurfaceMode,
                      ),
                      const SizedBox(width: 5),
                      _MiniPadAction(
                        icon: Icons.undo_rounded,
                        colors: colors,
                        onTap: _tryCanvas.canUndo ? _tryCanvas.undo : null,
                      ),
                      const SizedBox(width: 4),
                      _MiniPadAction(
                        icon: Icons.delete_sweep_rounded,
                        colors: colors,
                        onTap: _tryCanvas.clearCurrentPage,
                      ),
                    ],
                  ),
                ),

                // Authentic Studio Try Tabs
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      _FilterChipButton(
                        key: const ValueKey('tab_try_all'),
                        label: '${s.allLabel} (${_allEntries.length})',
                        selected: _tab == _TryTab.all,
                        colors: colors,
                        onTap: () => _switchTab(_TryTab.all),
                      ),
                      const SizedBox(width: 7),
                      _FilterChipButton(
                        key: const ValueKey('tab_try_brushes'),
                        label: s.proBrushesFilter,
                        selected: _tab == _TryTab.brushes,
                        colors: colors,
                        onTap: () => _switchTab(_TryTab.brushes),
                      ),
                      const SizedBox(width: 7),
                      _FilterChipButton(
                        key: const ValueKey('tab_try_gradient'),
                        label: 'Gradient',
                        selected: _tab == _TryTab.gradient,
                        colors: colors,
                        onTap: () => _switchTab(_TryTab.gradient),
                      ),
                      const SizedBox(width: 7),
                      _FilterChipButton(
                        key: const ValueKey('tab_try_mix'),
                        label: 'Mix',
                        selected: _tab == _TryTab.mix,
                        colors: colors,
                        onTap: () => _switchTab(_TryTab.mix),
                      ),
                      const SizedBox(width: 7),
                      _FilterChipButton(
                        key: const ValueKey('tab_try_textures'),
                        label: 'Textures',
                        selected: _tab == _TryTab.textures,
                        colors: colors,
                        onTap: () => _switchTab(_TryTab.textures),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                // Tab Body matching the exact Studio UI they purchase
                Expanded(
                  child: switch (_tab) {
                    _TryTab.all => _buildAllTab(colors, s),
                    _TryTab.brushes => _buildBrushesTab(colors, s),
                    _TryTab.gradient => _buildGradientTab(colors, s),
                    _TryTab.mix => _buildMixTab(colors, s),
                    _TryTab.textures => _buildTexturesTab(colors, s),
                  },
                ),

                // Sticky Bottom Checkout Bar
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    border: Border(top: BorderSide(color: colors.border)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              s.itemsInCartText(_cartKeys.length),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: colors.textSecondary,
                              ),
                            ),
                            Text(
                              '€${cartTotal.toStringAsFixed(2)}/mo',
                              key: const ValueKey('text_tools_cart_total'),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: colors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      FilledButton.icon(
                        key: const ValueKey('btn_tools_continue_pay'),
                        onPressed: _openReceiptSheet,
                        style: FilledButton.styleFrom(
                          backgroundColor: colors.accent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(Icons.receipt_long_rounded, size: 17),
                        label: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            s.continueToPay,
                            maxLines: 1,
                            softWrap: false,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAllTab(AppThemeColors colors, AppStrings s) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      itemCount: _allEntries.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (_, idx) {
        final entry = _allEntries[idx];
        return _buildEntryRow(entry, colors, s);
      },
    );
  }

  Widget _buildBrushesTab(AppThemeColors colors, AppStrings s) {
    final brushEntries = _allEntries
        .where((e) => e.kind == _CartEntryKind.brush)
        .toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Size: ${_tryCanvas.brushSize.round()} px',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      'Opacity: ${(_tryCanvas.brushOpacity * 100).round()}%',
                      textAlign: TextAlign.end,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: Slider(
                      value: _tryCanvas.brushSize.clamp(1.0, 48.0),
                      min: 1,
                      max: 48,
                      onChanged: _tryCanvas.setBrushSize,
                    ),
                  ),
                  Expanded(
                    child: Slider(
                      value: _tryCanvas.brushOpacity.clamp(0.1, 1.0),
                      min: 0.1,
                      max: 1.0,
                      onChanged: _tryCanvas.setBrushOpacity,
                    ),
                  ),
                ],
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final sw in _quickSolids)
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: GestureDetector(
                          onTap: () => _tryCanvas.selectSwatch(sw),
                          child: SwatchPreviewTile(
                            swatch: sw,
                            size: 26,
                            borderRadius: 13,
                            isSelected:
                                _tryCanvas.selectedSwatch.representativeColor ==
                                    sw.primaryColor,
                          ),
                        ),
                      ),
                    const SizedBox(width: 6),
                    for (final tip in BrushTipShape.values)
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text(tip.label),
                          selected: _tryCanvas.tipShape == tip,
                          showCheckmark: false,
                          visualDensity: VisualDensity.compact,
                          onSelected: (_) => _tryCanvas.setTipShape(tip),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        for (final entry in brushEntries) ...[
          _buildEntryRow(entry, colors, s),
          const SizedBox(height: 8),
        ],
      ],
    );
  }

  Widget _buildGradientTab(AppThemeColors colors, AppStrings s) {
    final entry = _entryForFeature(StudioFeature.gradient);
    final isFill = _tryCanvas.selectedTool == BrushTool.fillBucket;
    return ListView(
      key: const ValueKey('panel_try_gradient'),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      children: [
        _buildFeatureHeaderCard(entry, colors, s),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: colors.border),
          ),
          child: Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  key: const ValueKey('btn_try_grad_fill'),
                  avatar: const Icon(Icons.format_color_fill_rounded, size: 15),
                  label: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('Gradient Fill'),
                  ),
                  selected: isFill,
                  showCheckmark: false,
                  onSelected: (_) => _tryCanvas.selectTool(BrushTool.fillBucket),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ChoiceChip(
                  key: const ValueKey('btn_try_grad_brush'),
                  avatar: const Icon(Icons.brush_rounded, size: 15),
                  label: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('Gradient Brush'),
                  ),
                  selected: !isFill,
                  showCheckmark: false,
                  onSelected: (_) => _armBrush(BrushTool.pen),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        for (int pIdx = 0; pIdx < PalettesData.gradientPalettes.length; pIdx++)
          _buildSwatchPaletteCard(
            palette: PalettesData.gradientPalettes[pIdx],
            paletteKeyPrefix: 'try_grad_$pIdx',
            colors: colors,
          ),
      ],
    );
  }

  Widget _buildMixTab(AppThemeColors colors, AppStrings s) {
    final entry = _entryForFeature(StudioFeature.mix);
    final isFill = _tryCanvas.selectedTool == BrushTool.fillBucket;
    return ListView(
      key: const ValueKey('panel_try_mix'),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      children: [
        _buildFeatureHeaderCard(entry, colors, s),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: colors.border),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Mix pigments below, tap Blend or Add to Palette, then draw above!',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: colors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: Text(isFill ? 'Fill' : 'Paint'),
                selected: isFill,
                showCheckmark: false,
                visualDensity: VisualDensity.compact,
                onSelected: (_) => _toggleFillMode(!isFill),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: colors.border),
          ),
          child: ArtistMixingPaletteView(
            controller: _tryCanvas,
            colors: colors,
            onPickCustomColor: _openSimpleColorDialog,
            onCloseSheetAfterSingleAdd: () {},
          ),
        ),
      ],
    );
  }

  Widget _buildTexturesTab(AppThemeColors colors, AppStrings s) {
    final entry = _entryForFeature(StudioFeature.textures);
    return ListView(
      key: const ValueKey('panel_try_textures'),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      children: [
        _buildFeatureHeaderCard(entry, colors, s),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(12),
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Paper Grain Overlay (Live on Canvas Above)',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  for (final tex in PaperTextureKind.values)
                    ChoiceChip(
                      label: Text(tex.label),
                      selected: _tryCanvas.paperTexture == tex,
                      showCheckmark: false,
                      onSelected: (_) => _tryCanvas.setPaperTexture(tex),
                    ),
                ],
              ),
            ],
          ),
        ),
        for (int pIdx = 0; pIdx < PalettesData.texturePalettes.length; pIdx++)
          _buildSwatchPaletteCard(
            palette: PalettesData.texturePalettes[pIdx],
            paletteKeyPrefix: 'try_tex_$pIdx',
            colors: colors,
          ),
      ],
    );
  }

  Widget _buildFeatureHeaderCard(
    _CartEntry entry,
    AppThemeColors colors,
    AppStrings s,
  ) {
    final owned = _isOwned(entry);
    final inCart = _cartKeys.contains(entry.key);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.accent.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: colors.accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(entry.icon, size: 20, color: colors.accent),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: colors.textPrimary,
                  ),
                ),
                Text(
                  entry.feature!.subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (owned)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF16A34A).withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                s.owned,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF16A34A),
                ),
              ),
            )
          else
            FilledButton.tonal(
              key: ValueKey('btn_cart_toggle_${entry.key}'),
              onPressed: () => _toggleCart(entry),
              style: FilledButton.styleFrom(
                backgroundColor: inCart ? colors.accent : colors.surfaceMuted,
                foregroundColor: inCart ? Colors.white : colors.textPrimary,
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                minimumSize: const Size(0, 34),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                inCart ? s.addedCheck : '+ €0.25',
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSwatchPaletteCard({
    required SwatchPalette palette,
    required String paletteKeyPrefix,
    required AppThemeColors colors,
  }) {
    final active = _tryCanvas.selectedSwatch;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            palette.title,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (int i = 0; i < palette.swatches.length; i++)
                GestureDetector(
                  key: ValueKey('${paletteKeyPrefix}_$i'),
                  onTap: () => _tryCanvas.selectSwatch(
                    palette.swatches[i],
                    palette: palette,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SwatchPreviewTile(
                        swatch: palette.swatches[i],
                        size: 48,
                        borderRadius: 12,
                        isSelected: active.name == palette.swatches[i].name &&
                            active.kind == palette.swatches[i].kind,
                      ),
                      const SizedBox(height: 4),
                      SizedBox(
                        width: 54,
                        child: Text(
                          palette.swatches[i].name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: colors.textSecondary,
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
    );
  }

  Widget _buildEntryRow(_CartEntry entry, AppThemeColors colors, AppStrings s) {
    final owned = _isOwned(entry);
    final inCart = _cartKeys.contains(entry.key);
    final isTrying = entry.brush != null && _tryCanvas.selectedTool == entry.brush;

    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isTrying ? colors.accent : colors.border,
          width: isTrying ? 1.6 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          if (entry.feature != null) {
            _openFeaturePanel(entry.feature!);
          } else if (entry.brush != null) {
            _armBrush(entry.brush!);
          }
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: isTrying
                      ? colors.accent.withValues(alpha: 0.16)
                      : colors.surfaceMuted,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  entry.icon,
                  size: 19,
                  color: isTrying ? colors.accent : colors.textPrimary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: colors.textPrimary,
                      ),
                    ),
                    Text(
                      entry.subtitle,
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
              const SizedBox(width: 6),
              if (entry.feature != null) ...[
                OutlinedButton(
                  key: ValueKey('btn_try_open_${entry.key}'),
                  onPressed: () => _openFeaturePanel(entry.feature!),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: const Size(0, 34),
                    visualDensity: VisualDensity.compact,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'Try',
                    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(width: 6),
              ],
              if (owned)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF16A34A).withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    s.owned,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF16A34A),
                    ),
                  ),
                )
              else
                FilledButton.tonal(
                  key: ValueKey('btn_cart_toggle_${entry.key}'),
                  onPressed: () => _toggleCart(entry),
                  style: FilledButton.styleFrom(
                    backgroundColor: inCart ? colors.accent : colors.surfaceMuted,
                    foregroundColor: inCart ? Colors.white : colors.textPrimary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    minimumSize: const Size(0, 34),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    inCart ? s.addedCheck : '+ €0.25',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _ReceiptResult { pay, modify, exitHome }

class _MiniPadAction extends StatelessWidget {
  const _MiniPadAction({
    required this.icon,
    required this.colors,
    required this.onTap,
  });

  final IconData icon;
  final AppThemeColors colors;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: colors.border),
        ),
        child: Icon(
          icon,
          size: 15,
          color: onTap == null ? colors.textSecondary.withValues(alpha: 0.4) : colors.textPrimary,
        ),
      ),
    );
  }
}

class _TinyModeButton extends StatelessWidget {
  const _TinyModeButton({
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
  final AppThemeColors colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? colors.accent : colors.surface,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: selected ? colors.accent : colors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 13,
              color: selected ? Colors.white : colors.textPrimary,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                color: selected ? Colors.white : colors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChipButton extends StatelessWidget {
  const _FilterChipButton({
    super.key,
    required this.label,
    required this.selected,
    required this.colors,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final AppThemeColors colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? colors.accent : colors.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? colors.accent : colors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
            color: selected ? Colors.white : colors.textPrimary,
          ),
        ),
      ),
    );
  }
}
