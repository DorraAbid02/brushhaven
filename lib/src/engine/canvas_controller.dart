import 'dart:collection';
import 'dart:ui' as ui;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../data/coloring_pages.dart';
import '../data/palettes_data.dart';
import '../models/app_models.dart';
import '../models/coloring_models.dart';
import '../theme/art_desk_theme.dart';
import '../widgets/workspace/paper_and_effects_painter.dart';
import 'brush_renderer.dart';
import 'flood_fill_engine.dart';
import 'texture_generator.dart';

class _PageLayerHistory {
  ui.Image? currentLayer;
  final List<ui.Image?> undoStack = [];
  final List<ui.Image?> redoStack = [];

  void dispose() {
    currentLayer?.dispose();
    for (final img in undoStack) {
      img?.dispose();
    }
    for (final img in redoStack) {
      img?.dispose();
    }
  }
}

/// Manages coloring pages, active tools, swatches, undo/redo, fill bucket, and eyedropper
/// with synchronous stroke baking to prevent flicker or lost strokes on rapid tool switches.
class ColoringCanvasController extends ChangeNotifier {
  ColoringCanvasController() {
    _warmUpCommonShaders();
    selectPage(0);
  }

  static const int _maxHistory = 20;
  static const int _maxPreparedArtCache = 4;

  final TextureCache textures = TextureCache();
  final LinkedHashMap<int, PreparedPageArt> _preparedArts = LinkedHashMap();
  final Map<int, _PageLayerHistory> _pageHistories = {};

  int _pageIndex = 0;
  bool _isLoadingPage = true;
  bool _disposed = false;
  bool _stayInsideLines = true;

  BrushCategory _selectedCategory = BrushCategory.basic;
  BrushTool _selectedTool = BrushTool.fillBucket;
  BrushTool _lastPaintingTool = BrushTool.fillBucket;
  double _brushSize = 22.0;
  double _brushOpacity = 1.0;
  BrushTipShape _tipShape = BrushTipShape.round;
  double _brushAngleDeg = 35.0;
  Color _paperColor = Colors.white;
  PaperTextureKind _paperTexture = PaperTextureKind.coldPress;
  FinishingEffectKind _finishingEffect = FinishingEffectKind.none;
  double _effectIntensity = 0.65;
  WorkspaceMode _workspaceMode = WorkspaceMode.studio;
  SymmetryMode _symmetryMode = SymmetryMode.off;
  bool _hapticsEnabled = true;
  bool _confirmClear = true;
  bool _gestureShortcuts = true;
  bool _hasAppliedInitialSettings = false;

  AppSwatch _baseSwatch = PalettesData.defaultSwatch;
  double _toneShift = 0.0;
  SwatchPalette _activePalette = PalettesData.suggestedPaletteForPage(
    ColoringPages.all.first,
    SeasonalAtmosphereProvider.resolveCurrentSeason(),
  );
  final List<AppSwatch> _customSwatches =
      List.of(PalettesData.initialCustomSwatches);
  final List<SwatchPalette> _customPalettes = [];
  final List<AppSwatch> _recentSwatches = [];
  List<BrushTool> _favoriteTools = const [
    BrushTool.fillBucket,
    BrushTool.waxCrayon,
    BrushTool.softPastel,
    BrushTool.wetWash,
    BrushTool.softRound,
    BrushTool.smudgeFinger,
  ];

  StrokeData? _activeStroke;
  int _strokeSeedCounter = 1001;

  Offset? _eyedropperPoint;
  Color? _eyedropperColor;
  ByteData? _eyedropperCache;

  Uint8List? _blendPixelsCache;
  int _blendPixelsPageIndex = -1;

  int get pageIndex => _pageIndex;
  ColoringPageDef get currentPage => ColoringPages.all[_pageIndex];
  bool get isLoadingPage => _isLoadingPage;
  bool get stayInsideLines => _stayInsideLines;

  BrushCategory get selectedCategory => _selectedCategory;
  BrushTool get selectedTool => _selectedTool;
  double get brushSize => _brushSize;
  double get brushOpacity => _brushOpacity;
  BrushTipShape get tipShape => _tipShape;
  double get brushAngleDeg => _brushAngleDeg;
  Color get paperColor => _paperColor;
  PaperTextureKind get paperTexture => _paperTexture;
  FinishingEffectKind get finishingEffect => _finishingEffect;
  double get effectIntensity => _effectIntensity;
  WorkspaceMode get workspaceMode => _workspaceMode;
  SymmetryMode get symmetryMode => _symmetryMode;
  bool get hapticsEnabled => _hapticsEnabled;
  bool get confirmClear => _confirmClear;
  bool get gestureShortcuts => _gestureShortcuts;
  List<AppSwatch> get recentSwatches => List.unmodifiable(_recentSwatches);
  List<BrushTool> get favoriteTools => List.unmodifiable(_favoriteTools);
  bool isFavoriteTool(BrushTool tool) => _favoriteTools.contains(tool);

  bool hasProgressForPage(int index) {
    final history = _pageHistories[index];
    return history != null && history.currentLayer != null;
  }

  List<int> get inProgressPageIndices => _pageHistories.entries
      .where((e) => e.value.currentLayer != null)
      .map((e) => e.key)
      .toList();
  AppSwatch get baseSwatch => _baseSwatch;
  double get toneShift => _toneShift;
  AppSwatch get selectedSwatch => _baseSwatch.shadedBy(_toneShift);
  SwatchPalette get activePalette => _activePalette;

  List<AppSwatch> get customSwatches => List.unmodifiable(_customSwatches);
  List<SwatchPalette> get customPalettes => List.unmodifiable(_customPalettes);
  StrokeData? get activeStroke => _activeStroke;
  Offset? get eyedropperPoint => _eyedropperPoint;
  Color? get eyedropperColor => _eyedropperColor;

  PreparedPageArt? get currentArt => _preparedArts[_pageIndex];
  PreparedPageArt? preparedArtForPage(int index) => _preparedArts[index];
  ui.Image? get currentLayerImage => _pageHistories[_pageIndex]?.currentLayer;
  ui.Image? layerForPage(int index) => _pageHistories[index]?.currentLayer;

  bool get canUndo => (_pageHistories[_pageIndex]?.undoStack.isNotEmpty) ?? false;
  bool get canRedo => (_pageHistories[_pageIndex]?.redoStack.isNotEmpty) ?? false;

  void applySettings(AppSettings settings) {
    _paperColor = settings.paperTone.color;
    _paperTexture = settings.paperTexture;
    _workspaceMode = settings.workspaceMode;
    if (_workspaceMode == WorkspaceMode.easy) {
      _stayInsideLines = true;
    }
    _hapticsEnabled = settings.hapticFeedback;
    _confirmClear = settings.confirmClear;
    _gestureShortcuts = settings.gestureShortcuts;
    final parsedFavs = settings.favoriteTools
        .map((n) => BrushTool.values.where((t) => t.name == n).firstOrNull)
        .whereType<BrushTool>()
        .toList();
    if (parsedFavs.isNotEmpty) {
      _favoriteTools = parsedFavs;
    }
    if (!_hasAppliedInitialSettings) {
      _brushSize = settings.defaultBrushSize;
      _brushOpacity = settings.defaultOpacity;
      _hasAppliedInitialSettings = true;
    }
    notifyListeners();
  }

  void setSymmetryMode(SymmetryMode mode) {
    if (_symmetryMode == mode) return;
    _commitPendingStrokeIfAny();
    _symmetryMode = mode;
    triggerHaptic();
    notifyListeners();
  }

  List<String> toggleFavoriteTool(BrushTool tool) {
    final next = List<BrushTool>.of(_favoriteTools);
    if (next.contains(tool)) {
      if (next.length > 1) {
        next.remove(tool);
      }
    } else {
      next.insert(0, tool);
      if (next.length > 10) {
        next.removeLast();
      }
    }
    _favoriteTools = next;
    triggerHaptic();
    notifyListeners();
    return _favoriteTools.map((t) => t.name).toList(growable: false);
  }

  void _recordRecentSwatch(AppSwatch swatch) {
    _recentSwatches.removeWhere(
      (s) =>
          s.name == swatch.name &&
          s.kind == swatch.kind &&
          s.representativeColor == swatch.representativeColor,
    );
    _recentSwatches.insert(0, swatch);
    if (_recentSwatches.length > 10) {
      _recentSwatches.removeLast();
    }
  }

  void setWorkspaceMode(WorkspaceMode mode) {
    if (_workspaceMode == mode) return;
    _commitPendingStrokeIfAny();
    _workspaceMode = mode;
    if (mode == WorkspaceMode.easy) {
      _stayInsideLines = true;
    }
    triggerHaptic();
    notifyListeners();
  }

  void setPaperTexture(PaperTextureKind kind) {
    if (_paperTexture == kind) return;
    _paperTexture = kind;
    triggerHaptic();
    notifyListeners();
  }

  void setFinishingEffect(FinishingEffectKind effect) {
    if (_finishingEffect == effect) return;
    _finishingEffect = effect;
    triggerHaptic();
    notifyListeners();
  }

  void setEffectIntensity(double value) {
    _effectIntensity = value.clamp(0.0, 1.0);
    notifyListeners();
  }

  void triggerHaptic() {
    if (_hapticsEnabled) {
      HapticFeedback.selectionClick();
    }
  }

  Future<void> _warmUpCommonShaders() async {
    for (final kind in [
      TexturePatternKind.canvasWeave,
      TexturePatternKind.diagonalStripes,
      TexturePatternKind.polkaDots,
      TexturePatternKind.crosshatch,
    ]) {
      await textures.getTileImage(
        kind,
        const Color(0xFF8C7A6B),
        const Color(0xFFEFE6D8),
        tileSize: 48,
      );
    }
  }

  Future<void> selectPage(int index) async {
    _commitPendingStrokeIfAny();
    _pageIndex = index;
    _pageHistories.putIfAbsent(index, () => _PageLayerHistory());

    final page = ColoringPages.all[index];
    _activePalette = PalettesData.suggestedPaletteForPage(
      page,
      SeasonalAtmosphereProvider.resolveCurrentSeason(),
    );
    if (page.isStoryScene && _activePalette.swatches.isNotEmpty) {
      _baseSwatch = _activePalette.swatches.first;
      _toneShift = 0.0;
    }

    final existing = _preparedArts.remove(index);
    if (existing != null) {
      _preparedArts[index] = existing;
      _isLoadingPage = false;
      if (_selectedTool.isBlendTool) {
        _refreshBlendPixelsCache();
      }
      notifyListeners();
      return;
    }

    _isLoadingPage = true;
    notifyListeners();

    final art = await FloodFillEngine.preparePageArt(
      width: kCanvasLogicalSize.width.toInt(),
      height: kCanvasLogicalSize.height.toInt(),
      drawLineArt: page.drawLineArt,
      assetPath: page.assetPath,
    );

    if (_disposed) {
      art.dispose();
      return;
    }

    if (_preparedArts.length >= _maxPreparedArtCache) {
      final oldestKey = _preparedArts.keys.first;
      if (oldestKey != _pageIndex) {
        _preparedArts.remove(oldestKey)?.dispose();
      }
    }
    _preparedArts[index] = art;

    if (_pageIndex == index && !_disposed) {
      _isLoadingPage = false;
      if (_selectedTool.isBlendTool) {
        _refreshBlendPixelsCache();
      }
      notifyListeners();
    }
  }

  void toggleStayInsideLines() {
    _commitPendingStrokeIfAny();
    _stayInsideLines = !_stayInsideLines;
    triggerHaptic();
    notifyListeners();
  }

  void setStayInsideLines(bool inside) {
    if (_stayInsideLines == inside) return;
    _commitPendingStrokeIfAny();
    _stayInsideLines = inside;
    notifyListeners();
  }

  void selectCategory(BrushCategory category) {
    _commitPendingStrokeIfAny();
    _selectedCategory = category;
    final tools = BrushTool.forCategory(category);
    if (!tools.contains(_selectedTool) && tools.isNotEmpty) {
      selectTool(tools.first);
    } else {
      notifyListeners();
    }
  }

  void selectTool(BrushTool tool) {
    _commitPendingStrokeIfAny();
    if (_selectedTool != BrushTool.eyedropper) {
      _lastPaintingTool = _selectedTool;
    }
    _selectedTool = tool;
    _selectedCategory = tool.category;
    if (_isTextureBrush(tool)) {
      _warmSelectedTextureForBrush(tool);
    }
    if (tool.isBlendTool) {
      _refreshBlendPixelsCache();
    }
    notifyListeners();
  }

  bool _isTextureBrush(BrushTool tool) =>
      tool == BrushTool.canvasWeave ||
      tool == BrushTool.stripes ||
      tool == BrushTool.polkaBrush ||
      tool == BrushTool.crosshatchBrush;

  Future<void> _warmSelectedTextureForBrush(BrushTool tool) async {
    final active = selectedSwatch;
    final kind = switch (tool) {
      BrushTool.canvasWeave => TexturePatternKind.canvasWeave,
      BrushTool.polkaBrush => TexturePatternKind.polkaDots,
      BrushTool.crosshatchBrush => TexturePatternKind.crosshatch,
      _ => TexturePatternKind.diagonalStripes,
    };
    final fg = active.kind == SwatchKind.texture
        ? active.primaryColor
        : Color.lerp(active.representativeColor, Colors.black, 0.28)!;
    final bg = active.kind == SwatchKind.texture
        ? active.secondaryColor
        : Color.lerp(active.representativeColor, Colors.white, 0.35)!;
    await textures.getTileImage(kind, fg, bg, tileSize: 48);
  }

  Future<void> _refreshBlendPixelsCache() async {
    final idx = _pageIndex;
    final layer = _pageHistories[idx]?.currentLayer;
    if (layer == null) {
      _blendPixelsCache = null;
      _blendPixelsPageIndex = idx;
      return;
    }
    final bd = await layer.toByteData(format: ui.ImageByteFormat.rawRgba);
    if (_pageIndex == idx) {
      _blendPixelsCache = bd?.buffer.asUint8List();
      _blendPixelsPageIndex = idx;
    }
  }

  void setBrushSize(double size) {
    _brushSize = size.clamp(2.0, 64.0);
    notifyListeners();
  }

  void setBrushOpacity(double opacity) {
    _brushOpacity = opacity.clamp(0.1, 1.0);
    notifyListeners();
  }

  void setTipShape(BrushTipShape shape) {
    _tipShape = shape;
    notifyListeners();
  }

  void setBrushAngle(double degrees) {
    _brushAngleDeg = degrees.clamp(0.0, 180.0);
    notifyListeners();
  }

  Future<void> setToneShift(double shift) async {
    _toneShift = shift.clamp(-1.0, 1.0);
    final active = selectedSwatch;
    if (active.kind == SwatchKind.texture && active.textureKind != null) {
      await textures.getTileImage(
        active.textureKind!,
        active.primaryColor,
        active.secondaryColor,
        tileSize: 64,
      );
      await textures.getTileImage(
        active.textureKind!,
        active.primaryColor,
        active.secondaryColor,
        tileSize: 48,
      );
    }
    if (_isTextureBrush(_selectedTool)) {
      await _warmSelectedTextureForBrush(_selectedTool);
    }
    notifyListeners();
  }

  void setActivePalette(SwatchPalette palette) {
    _activePalette = palette;
    notifyListeners();
  }

  Future<void> selectSwatch(
    AppSwatch swatch, {
    SwatchPalette? palette,
    bool resetTone = true,
  }) async {
    _commitPendingStrokeIfAny();
    _baseSwatch = swatch;
    if (resetTone) _toneShift = 0.0;
    if (palette != null) _activePalette = palette;

    final active = selectedSwatch;
    if (active.kind == SwatchKind.texture && active.textureKind != null) {
      await textures.getTileImage(
        active.textureKind!,
        active.primaryColor,
        active.secondaryColor,
        tileSize: 64,
      );
      await textures.getTileImage(
        active.textureKind!,
        active.primaryColor,
        active.secondaryColor,
        tileSize: 48,
      );
    }
    if (_selectedTool == BrushTool.eraser ||
        _selectedTool == BrushTool.eyedropper) {
      _selectedTool = _lastPaintingTool == BrushTool.eraser
          ? BrushTool.pen
          : _lastPaintingTool;
      _selectedCategory = _selectedTool.category;
    }
    notifyListeners();
  }

  void addCustomAppSwatch(AppSwatch swatch) {
    _customSwatches.insert(0, swatch);
    if (_customSwatches.length > 36) {
      _customSwatches.removeLast();
    }
    selectSwatch(
      swatch,
      palette: SwatchPalette(title: 'Custom Studio', swatches: _customSwatches),
    );
  }

  /// Returns editable palettes for the Artist Mixer's "Add to Palette" picker.
  List<SwatchPalette> availableTargetPalettes() {
    final seen = <String>{};
    final out = <SwatchPalette>[];

    void addUnique(SwatchPalette p) {
      if (seen.add(p.title)) out.add(p);
    }

    addUnique(_activePalette);
    for (final cp in _customPalettes) {
      addUnique(cp);
    }
    addUnique(
      SwatchPalette(
        title: 'Custom Studio',
        swatches: List.unmodifiable(_customSwatches),
      ),
    );
    for (final section in PalettesData.curatedComboSections) {
      for (final pal in section.palettes) {
        addUnique(pal);
      }
    }
    return out;
  }

  /// Saves a finger-mixed swatch into `_customSwatches` AND adds it to either:
  /// - a brand-new palette (`createNewPalette: true`),
  /// - the current existing `_activePalette`, or
  /// - another chosen palette (`targetPaletteTitle`).
  SwatchPalette addMixedSwatchToPalette({
    required AppSwatch swatch,
    String? targetPaletteTitle,
    bool createNewPalette = false,
    String? newPaletteName,
  }) {
    if (!_customSwatches.any((s) => s.primaryColor == swatch.primaryColor)) {
      _customSwatches.insert(0, swatch);
      if (_customSwatches.length > 36) {
        _customSwatches.removeLast();
      }
    }

    SwatchPalette updated;
    if (createNewPalette) {
      final cleaned = (newPaletteName ?? '').trim();
      final title = cleaned.isEmpty
          ? 'Mixed Palette ${_customPalettes.length + 1}'
          : cleaned;
      final existingIdx = _customPalettes.indexWhere((p) => p.title == title);
      if (existingIdx >= 0) {
        final prev = _customPalettes[existingIdx];
        updated = SwatchPalette(
          title: prev.title,
          swatches: [...prev.swatches, swatch],
        );
        _customPalettes[existingIdx] = updated;
      } else {
        updated = SwatchPalette(title: title, swatches: [swatch]);
        _customPalettes.insert(0, updated);
      }
    } else {
      final wantedTitle = targetPaletteTitle ?? _activePalette.title;
      if (wantedTitle == 'Custom Studio') {
        updated = SwatchPalette(
          title: 'Custom Studio',
          swatches: List.unmodifiable(_customSwatches),
        );
      } else {
        final allCandidates = availableTargetPalettes();
        final base = allCandidates.firstWhere(
          (p) => p.title == wantedTitle,
          orElse: () => _activePalette,
        );
        updated = SwatchPalette(
          title: base.title,
          swatches: [...base.swatches, swatch],
        );
        final cpIdx = _customPalettes.indexWhere((p) => p.title == base.title);
        if (cpIdx >= 0) {
          _customPalettes[cpIdx] = updated;
        } else {
          _customPalettes.insert(0, updated);
        }
      }
    }

    selectSwatch(swatch, palette: updated);
    return updated;
  }

  void addCustomSwatch(Color color) {
    final hex = color
        .toARGB32()
        .toRadixString(16)
        .padLeft(8, '0')
        .substring(2)
        .toUpperCase();
    final swatch = AppSwatch.solid(name: 'Custom #$hex', color: color);
    _customSwatches.removeWhere((s) => s.primaryColor == color);
    _customSwatches.insert(0, swatch);
    if (_customSwatches.length > 24) {
      _customSwatches.removeLast();
    }
    _baseSwatch = swatch;
    _toneShift = 0.0;
    _activePalette = SwatchPalette(
      title: 'Custom Swatches',
      swatches: List.unmodifiable(_customSwatches),
    );
    notifyListeners();
  }

  void removeCustomSwatch(AppSwatch swatch) {
    _customSwatches.remove(swatch);
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // CANVAS INTERACTION (100% synchronous stroke lifecycle)
  // ---------------------------------------------------------------------------

  void _commitPendingStrokeIfAny() {
    final stroke = _activeStroke;
    if (stroke == null) return;
    _activeStroke = null;
    _bakeStrokeToLayerSync(stroke);
  }

  void cancelActiveStroke() {
    if (_activeStroke == null && _eyedropperPoint == null) return;
    _activeStroke = null;
    _eyedropperPoint = null;
    _eyedropperColor = null;
    _eyedropperCache = null;
    notifyListeners();
  }

  Future<void> triggerFillAt(Offset canvasPoint) async {
    if (_isLoadingPage) return;
    final clamped = _clampToCanvas(canvasPoint);
    await _applyFloodFill(clamped);
  }

  void handlePointerDown(Offset canvasPoint) {
    if (_isLoadingPage) return;
    final clamped = _clampToCanvas(canvasPoint);

    if (_selectedTool == BrushTool.fillBucket) {
      // Fill Bucket triggers cleanly on single-finger tap-up so 2-finger pinch never fills.
      return;
    }

    if (_selectedTool == BrushTool.eyedropper) {
      _prepareEyedropperCache().then((_) => _updateEyedropper(clamped));
      return;
    }

    // If a previous stroke wasn't finalized yet, bake it synchronously first.
    _commitPendingStrokeIfAny();

    final art = currentArt;
    final symPoints = SymmetryGeometry.mirrorPoints(
      clamped,
      kCanvasLogicalSize,
      _symmetryMode,
    );
    final symMasks = <FloodFillResult?>[];
    if (_stayInsideLines && art != null) {
      for (final pt in symPoints) {
        symMasks.add(
          FloodFillEngine.computeRegionMaskSync(art: art, tapPoint: pt),
        );
      }
    }
    final clipMask = symMasks.isNotEmpty ? symMasks.first : null;

    Uint8List? blendPixels;
    if (_selectedTool.isBlendTool && _blendPixelsPageIndex == _pageIndex) {
      blendPixels = _blendPixelsCache;
    }

    _activeStroke = StrokeData(
      tool: _selectedTool,
      swatch: selectedSwatch,
      size: _brushSize,
      opacity: _brushOpacity,
      seed: _strokeSeedCounter++,
      tipShape: _tipShape,
      angleDeg: _brushAngleDeg,
      symmetryMode: _symmetryMode,
      clipMask: clipMask,
      symmetryClipMasks: symMasks,
      blendSourcePixels: blendPixels,
      blendWidth: art?.width ?? kCanvasLogicalSize.width.toInt(),
      blendHeight: art?.height ?? kCanvasLogicalSize.height.toInt(),
      paperColor: _paperColor,
      points: [clamped],
    );
    notifyListeners();
  }

  /// Long-press instant eyedropper without permanently leaving the active brush.
  Future<void> startInstantEyedropperAt(Offset canvasPoint) async {
    if (_isLoadingPage) return;
    _activeStroke = null;
    final clamped = _clampToCanvas(canvasPoint);
    await _prepareEyedropperCache();
    _updateEyedropper(clamped);
    triggerHaptic();
  }

  void updateInstantEyedropper(Offset canvasPoint) {
    _updateEyedropper(_clampToCanvas(canvasPoint));
  }

  void finishInstantEyedropper() {
    final picked = _eyedropperColor;
    _eyedropperPoint = null;
    _eyedropperColor = null;
    _eyedropperCache = null;
    if (picked != null) {
      final hex = picked
          .toARGB32()
          .toRadixString(16)
          .padLeft(8, '0')
          .substring(2)
          .toUpperCase();
      final sw = AppSwatch.solid(name: 'Picked #$hex', color: picked);
      _baseSwatch = sw;
      _toneShift = 0.0;
      _recordRecentSwatch(sw);
      triggerHaptic();
    }
    notifyListeners();
  }

  void handlePointerMove(Offset canvasPoint) {
    final clamped = _clampToCanvas(canvasPoint);

    if (_selectedTool == BrushTool.eyedropper) {
      _updateEyedropper(clamped);
      return;
    }

    final stroke = _activeStroke;
    if (stroke == null) return;
    if (stroke.points.isNotEmpty &&
        (stroke.points.last - clamped).distance < 1.5) {
      return;
    }
    stroke.points.add(clamped);
    notifyListeners();
  }

  void handlePointerUp() {
    if (_selectedTool == BrushTool.eyedropper) {
      final picked = _eyedropperColor;
      _eyedropperPoint = null;
      _eyedropperColor = null;
      _eyedropperCache = null;
      if (picked != null) {
        final hex = picked
            .toARGB32()
            .toRadixString(16)
            .padLeft(8, '0')
            .substring(2)
            .toUpperCase();
        _baseSwatch = AppSwatch.solid(name: 'Picked #$hex', color: picked);
        _toneShift = 0.0;
        _selectedTool = _lastPaintingTool == BrushTool.eyedropper
            ? BrushTool.fillBucket
            : _lastPaintingTool;
        _selectedCategory = _selectedTool.category;
      }
      notifyListeners();
      return;
    }

    final stroke = _activeStroke;
    if (stroke == null) return;
    _bakeStrokeToLayerSync(stroke);
    _activeStroke = null;
    notifyListeners();
  }

  Offset _clampToCanvas(Offset p) => Offset(
        p.dx.clamp(0.0, kCanvasLogicalSize.width - 1),
        p.dy.clamp(0.0, kCanvasLogicalSize.height - 1),
      );

  Future<void> _prepareEyedropperCache() async {
    final layer = currentLayerImage;
    if (layer == null) {
      _eyedropperCache = null;
      return;
    }
    _eyedropperCache = await layer.toByteData(format: ui.ImageByteFormat.rawRgba);
  }

  void _updateEyedropper(Offset pt) {
    _eyedropperPoint = pt;
    final bytes = _eyedropperCache;
    if (bytes == null) {
      _eyedropperColor = _paperColor;
      notifyListeners();
      return;
    }
    final w = kCanvasLogicalSize.width.toInt();
    final h = kCanvasLogicalSize.height.toInt();
    final x = pt.dx.round().clamp(0, w - 1);
    final y = pt.dy.round().clamp(0, h - 1);
    final idx = (y * w + x) * 4;
    final r = bytes.getUint8(idx);
    final g = bytes.getUint8(idx + 1);
    final b = bytes.getUint8(idx + 2);
    final a = bytes.getUint8(idx + 3);
    if (a == 0) {
      _eyedropperColor = _paperColor;
    } else {
      final alpha = a / 255.0;
      final bgR = (_paperColor.r * 255).round();
      final bgG = (_paperColor.g * 255).round();
      final bgB = (_paperColor.b * 255).round();
      final outR = (r * alpha + bgR * (1 - alpha)).round().clamp(0, 255);
      final outG = (g * alpha + bgG * (1 - alpha)).round().clamp(0, 255);
      final outB = (b * alpha + bgB * (1 - alpha)).round().clamp(0, 255);
      _eyedropperColor = Color.fromARGB(255, outR, outG, outB);
    }
    notifyListeners();
  }

  Future<void> _applyFloodFill(Offset tapPoint) async {
    final art = currentArt;
    final history = _pageHistories[_pageIndex];
    if (art == null || history == null) return;

    final symPoints = SymmetryGeometry.mirrorPoints(
      tapPoint,
      kCanvasLogicalSize,
      _symmetryMode,
    );
    final seenRegions = <int>{};
    final regions = <FloodFillResult>[];
    for (final pt in symPoints) {
      final res = FloodFillEngine.computeRegionMaskSync(art: art, tapPoint: pt);
      if (res != null && seenRegions.add(res.regionId)) {
        regions.add(res);
      }
    }
    if (regions.isEmpty) return;

    final w = art.width;
    final h = art.height;
    final fullRect = Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble());

    final activeSwatch = selectedSwatch;
    _recordRecentSwatch(activeSwatch);

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, fullRect);
    if (history.currentLayer != null) {
      canvas.drawImage(history.currentLayer!, Offset.zero, Paint());
    }

    for (final result in regions) {
      final fillPaint = Paint()..blendMode = BlendMode.srcIn;
      if (activeSwatch.kind == SwatchKind.solid) {
        fillPaint.color =
            activeSwatch.primaryColor.withValues(alpha: _brushOpacity);
      } else if (activeSwatch.kind == SwatchKind.gradient) {
        final grad = activeSwatch.toGradient();
        if (grad != null) {
          fillPaint.shader = grad.createShader(result.bounds);
          fillPaint.color = Colors.white.withValues(alpha: _brushOpacity);
        } else {
          fillPaint.color =
              activeSwatch.representativeColor.withValues(alpha: _brushOpacity);
        }
      } else if (activeSwatch.kind == SwatchKind.texture &&
          activeSwatch.textureKind != null) {
        final shader = await textures.getOrBuildShader(
          activeSwatch.textureKind!,
          activeSwatch.primaryColor,
          activeSwatch.secondaryColor,
          tileSize: 64,
        );
        fillPaint.shader = shader;
        fillPaint.color = Colors.white.withValues(alpha: _brushOpacity);
      }

      canvas.saveLayer(result.bounds, Paint());
      canvas.drawImage(result.maskImage, Offset.zero, Paint());
      canvas.drawRect(result.bounds, fillPaint);
      canvas.restore();
    }

    final picture = recorder.endRecording();
    final nextImage = await picture.toImage(w, h);
    picture.dispose();
    if (_disposed) {
      nextImage.dispose();
      return;
    }

    _pushUndoAndSetLayer(history, nextImage);
    triggerHaptic();
  }

  void _bakeStrokeToLayerSync(StrokeData stroke) {
    final art = currentArt;
    final history = _pageHistories[_pageIndex];
    if (art == null || history == null) return;

    if (stroke.tool != BrushTool.eraser) {
      _recordRecentSwatch(stroke.swatch);
    }

    final w = art.width;
    final h = art.height;
    final fullRect = Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble());

    final branches = SymmetryGeometry.expandPoints(
      stroke.points,
      kCanvasLogicalSize,
      stroke.symmetryMode,
    );

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, fullRect);

    // Handle eraser with region masking cleanly first if needed
    if (stroke.tool == BrushTool.eraser && stroke.clipMask != null) {
      if (history.currentLayer != null) {
        canvas.saveLayer(fullRect, Paint());
        canvas.drawImage(history.currentLayer!, Offset.zero, Paint());
        for (int i = 0; i < branches.length; i++) {
          final mask = i < stroke.symmetryClipMasks.length
              ? stroke.symmetryClipMasks[i]
              : stroke.clipMask;
          if (mask != null) {
            canvas.drawImage(
              mask.maskImage,
              Offset.zero,
              Paint()..blendMode = BlendMode.dstOut,
            );
          }
        }
        canvas.restore();

        for (int i = 0; i < branches.length; i++) {
          final mask = i < stroke.symmetryClipMasks.length
              ? stroke.symmetryClipMasks[i]
              : stroke.clipMask;
          if (mask == null) continue;
          final branchStroke =
              stroke.copyWithPoints(branches[i], overrideMask: mask);
          canvas.saveLayer(mask.bounds, Paint());
          canvas.drawImage(history.currentLayer!, Offset.zero, Paint());
          canvas.drawImage(
            mask.maskImage,
            Offset.zero,
            Paint()..blendMode = BlendMode.dstIn,
          );
          BrushRenderer.paintStroke(canvas, branchStroke, textures);
          canvas.restore();
        }
      }
    } else {
      if (history.currentLayer != null) {
        canvas.drawImage(history.currentLayer!, Offset.zero, Paint());
      }
      for (int i = 0; i < branches.length; i++) {
        final mask = i < stroke.symmetryClipMasks.length
            ? stroke.symmetryClipMasks[i]
            : stroke.clipMask;
        final branchStroke = stroke.copyWithPoints(branches[i], overrideMask: mask);
        if (mask != null) {
          canvas.saveLayer(mask.bounds, Paint());
          BrushRenderer.paintStroke(canvas, branchStroke, textures);
          canvas.drawImage(
            mask.maskImage,
            Offset.zero,
            Paint()..blendMode = BlendMode.dstIn,
          );
          canvas.restore();
        } else {
          BrushRenderer.paintStroke(canvas, branchStroke, textures);
        }
      }
    }

    final picture = recorder.endRecording();
    final nextImage = picture.toImageSync(w, h);
    picture.dispose();

    _pushUndoAndSetLayer(history, nextImage);
    triggerHaptic();
  }

  Future<Uint8List?> exportCompositePngBytes() async {
    _commitPendingStrokeIfAny();
    final art = currentArt;
    final history = _pageHistories[_pageIndex];
    if (art == null || history == null) return null;
    final w = art.width;
    final h = art.height;
    final rect = Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble());

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, rect);
    canvas.drawRect(rect, Paint()..color = _paperColor);
    PaperAndEffectsHelper.paintPaperTexture(
      canvas,
      rect.size,
      _paperTexture,
    );
    if (history.currentLayer != null) {
      canvas.drawImage(history.currentLayer!, Offset.zero, Paint());
    }
    PaperAndEffectsHelper.paintFinishingEffect(
      canvas,
      rect.size,
      _finishingEffect,
      _effectIntensity,
    );
    canvas.drawImage(art.outlineOverlay, Offset.zero, Paint());
    final picture = recorder.endRecording();
    final img = await picture.toImage(w, h);
    picture.dispose();
    final byteData = await img.toByteData(format: ui.ImageByteFormat.png);
    img.dispose();
    return byteData?.buffer.asUint8List();
  }

  void _pushUndoAndSetLayer(_PageLayerHistory history, ui.Image? nextImage) {
    history.undoStack.add(history.currentLayer);
    if (history.undoStack.length > _maxHistory) {
      final evicted = history.undoStack.removeAt(0);
      evicted?.dispose();
    }
    for (final img in history.redoStack) {
      img?.dispose();
    }
    history.redoStack.clear();
    history.currentLayer = nextImage;
    if (_selectedTool.isBlendTool) {
      _refreshBlendPixelsCache();
    }
    notifyListeners();
  }

  void undo() {
    _commitPendingStrokeIfAny();
    final history = _pageHistories[_pageIndex];
    if (history == null || history.undoStack.isEmpty) return;
    history.redoStack.add(history.currentLayer);
    history.currentLayer = history.undoStack.removeLast();
    if (_selectedTool.isBlendTool) {
      _refreshBlendPixelsCache();
    }
    triggerHaptic();
    notifyListeners();
  }

  void redo() {
    _commitPendingStrokeIfAny();
    final history = _pageHistories[_pageIndex];
    if (history == null || history.redoStack.isEmpty) return;
    history.undoStack.add(history.currentLayer);
    history.currentLayer = history.redoStack.removeLast();
    if (_selectedTool.isBlendTool) {
      _refreshBlendPixelsCache();
    }
    triggerHaptic();
    notifyListeners();
  }

  void clearCurrentPage() {
    _activeStroke = null;
    final history = _pageHistories[_pageIndex];
    if (history == null || history.currentLayer == null) return;
    _pushUndoAndSetLayer(history, null);
  }

  @override
  void dispose() {
    _disposed = true;
    for (final art in _preparedArts.values) {
      art.dispose();
    }
    _preparedArts.clear();
    for (final history in _pageHistories.values) {
      history.dispose();
    }
    _pageHistories.clear();
    textures.dispose();
    super.dispose();
  }
}
