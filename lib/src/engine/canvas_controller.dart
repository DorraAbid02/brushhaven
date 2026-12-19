import 'dart:collection';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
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
  ColoringCanvasController({
    int initialPageIndex = 0,
    CanvasPreset initialPreset = CanvasPreset.openCanvas,
    bool deferInitialLoad = false,
  })  : _pageIndex = initialPageIndex,
        _canvasPreset = initialPreset {
    if (!deferInitialLoad) {
      _warmUpCommonShaders();
      selectPage(initialPageIndex);
    } else {
      _isLoadingPage = false;
    }
  }

  /// Ensures the active page art and shaders are prepared when deferred at boot.
  Future<void> ensurePagePrepared() async {
    if (_disposed) return;
    _warmUpCommonShaders();
    if (!_preparedArts.containsKey(_pageIndex)) {
      await selectPage(_pageIndex);
    }
  }

  static const int _maxHistory = 20;
  static const int _maxPreparedArtCache = 4;

  final TextureCache textures = TextureCache();
  final LinkedHashMap<int, PreparedPageArt> _preparedArts = LinkedHashMap();
  final Map<int, _PageLayerHistory> _pageHistories = {};

  int _pageIndex;
  CanvasPreset _canvasPreset;
  bool _isLoadingPage = true;
  bool _disposed = false;
  bool _stayInsideLines = true;
  final Map<int, List<PlacedSticker>> _pageStickers = {};
  String? _selectedStickerId;
  int _stickerCounter = 0;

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
  void Function(String pageId)? onPageColored;

  int get pageIndex => _pageIndex;
  ColoringPageDef get currentPage => ColoringPages.all[_pageIndex];
  CanvasPreset get canvasPreset => _canvasPreset;
  Size get canvasLogicalSize =>
      currentPage.isBlankCanvas ? _canvasPreset.logicalSize : kCanvasLogicalSize;
  Size logicalSizeForPage(int index) =>
      (index >= 0 &&
              index < ColoringPages.all.length &&
              ColoringPages.all[index].isBlankCanvas)
          ? _canvasPreset.logicalSize
          : kCanvasLogicalSize;
  List<PlacedSticker> get currentStickers =>
      List.unmodifiable(_pageStickers[_pageIndex] ?? const <PlacedSticker>[]);
  List<PlacedSticker> stickersForPage(int index) =>
      List.unmodifiable(_pageStickers[index] ?? const <PlacedSticker>[]);
  String? get selectedStickerId => _selectedStickerId;
  PlacedSticker? get selectedSticker {
    final id = _selectedStickerId;
    if (id == null) return null;
    for (final s in _pageStickers[_pageIndex] ?? const <PlacedSticker>[]) {
      if (s.id == id) return s;
    }
    return null;
  }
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
    final stickers = _pageStickers[index];
    return (history != null && history.currentLayer != null) ||
        (stickers != null && stickers.isNotEmpty);
  }

  List<int> get inProgressPageIndices {
    final out = <int>{};
    for (final e in _pageHistories.entries) {
      if (e.value.currentLayer != null) out.add(e.key);
    }
    for (final e in _pageStickers.entries) {
      if (e.value.isNotEmpty) out.add(e.key);
    }
    return out.toList();
  }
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
      next.remove(tool);
    } else {
      next.insert(0, tool);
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
    for (final pal in PalettesData.texturePalettes) {
      for (final sw in pal.swatches) {
        if (sw.kind == SwatchKind.texture && sw.textureKind != null) {
          await textures.getOrBuildShader(
            sw.textureKind!,
            sw.primaryColor,
            sw.secondaryColor,
            tileSize: 64,
          );
          await textures.getOrBuildShader(
            sw.textureKind!,
            sw.primaryColor,
            sw.secondaryColor,
            tileSize: 48,
          );
        }
      }
    }
  }

  Future<void> setCanvasPreset(CanvasPreset preset) async {
    _commitPendingStrokeIfAny();
    _canvasPreset = preset;
    if (!currentPage.isBlankCanvas) {
      notifyListeners();
      return;
    }
    _preparedArts.remove(_pageIndex)?.dispose();
    final history = _pageHistories[_pageIndex];
    if (history != null) {
      history.currentLayer?.dispose();
      history.currentLayer = null;
      for (final img in history.undoStack) {
        img?.dispose();
      }
      for (final img in history.redoStack) {
        img?.dispose();
      }
      history.undoStack.clear();
      history.redoStack.clear();
    }
    final list = _pageStickers[_pageIndex];
    if (list != null) {
      final sz = canvasLogicalSize;
      for (int i = 0; i < list.length; i++) {
        list[i] = list[i].copyWith(
          position: Offset(
            list[i].position.dx.clamp(0.0, sz.width),
            list[i].position.dy.clamp(0.0, sz.height),
          ),
        );
      }
    }
    await selectPage(_pageIndex);
  }

  Future<void> addStickerFromAsset(String assetPath, String label) async {
    final data = await rootBundle.load(assetPath);
    final codec = await ui.instantiateImageCodec(
      data.buffer.asUint8List(),
      targetWidth: 720,
    );
    final frame = await codec.getNextFrame();
    codec.dispose();
    if (_disposed) {
      frame.image.dispose();
      return;
    }
    final sz = canvasLogicalSize;
    final isCard = assetPath.startsWith('assets/cards/');
    final defaultSize = math.min(sz.width, sz.height) * (isCard ? 0.78 : 0.42);
    final sticker = PlacedSticker(
      id: 'stk_${++_stickerCounter}',
      assetPath: assetPath,
      label: label,
      position: Offset(sz.width / 2, sz.height / 2),
      size: defaultSize,
      angleDeg: 0.0,
      image: frame.image,
    );
    final list = _pageStickers.putIfAbsent(_pageIndex, () => <PlacedSticker>[]);
    list.add(sticker);
    _selectedStickerId = sticker.id;
    triggerHaptic();
    notifyListeners();
  }

  PlacedSticker? hitTestSticker(Offset logicalPt) {
    final list = _pageStickers[_pageIndex];
    if (list == null || list.isEmpty) return null;
    for (int i = list.length - 1; i >= 0; i--) {
      final s = list[i];
      final dx = logicalPt.dx - s.position.dx;
      final dy = logicalPt.dy - s.position.dy;
      final rad = -s.angleDeg * math.pi / 180.0;
      final lx = dx * math.cos(rad) - dy * math.sin(rad);
      final ly = dx * math.sin(rad) + dy * math.cos(rad);
      final dims = s.logicalDimensions;
      if (lx.abs() <= dims.width * 0.52 && ly.abs() <= dims.height * 0.52) {
        return s;
      }
    }
    return null;
  }

  void selectSticker(String? id) {
    if (_selectedStickerId == id) return;
    _selectedStickerId = id;
    notifyListeners();
  }

  void updateSelectedSticker({
    Offset? position,
    double? size,
    double? angleDeg,
  }) {
    final id = _selectedStickerId;
    final list = _pageStickers[_pageIndex];
    if (id == null || list == null) return;
    final idx = list.indexWhere((s) => s.id == id);
    if (idx < 0) return;
    list[idx] = list[idx].copyWith(
      position: position,
      size: size,
      angleDeg: angleDeg,
    );
    notifyListeners();
  }

  void removeSelectedSticker() {
    final id = _selectedStickerId;
    final list = _pageStickers[_pageIndex];
    if (id == null || list == null) return;
    final idx = list.indexWhere((s) => s.id == id);
    if (idx < 0) return;
    (list[idx].image as ui.Image?)?.dispose();
    list.removeAt(idx);
    _selectedStickerId = null;
    triggerHaptic();
    notifyListeners();
  }

  Future<void> selectPage(int index) async {
    _commitPendingStrokeIfAny();
    _pageIndex = index;
    _selectedStickerId = null;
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

    final targetSize = canvasLogicalSize;
    if (page.isBlankCanvas) {
      final blankArt = FloodFillEngine.prepareBlankArtSync(
        width: targetSize.width.toInt(),
        height: targetSize.height.toInt(),
      );
      if (_preparedArts.length >= _maxPreparedArtCache) {
        final oldestKey = _preparedArts.keys.first;
        if (oldestKey != _pageIndex) {
          _preparedArts.remove(oldestKey)?.dispose();
        }
      }
      _preparedArts[index] = blankArt;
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
      width: targetSize.width.toInt(),
      height: targetSize.height.toInt(),
      drawLineArt: page.drawLineArt,
      assetPath: page.assetPath,
      isSticker: page.isSticker,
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
    _brushSize = size.clamp(1.0, 64.0);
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
    notifyListeners();
    final active = selectedSwatch;
    bool warmed = false;
    if (active.kind == SwatchKind.texture && active.textureKind != null) {
      await textures.getOrBuildShader(
        active.textureKind!,
        active.primaryColor,
        active.secondaryColor,
        tileSize: 64,
      );
      await textures.getOrBuildShader(
        active.textureKind!,
        active.primaryColor,
        active.secondaryColor,
        tileSize: 48,
      );
      warmed = true;
    }
    if (_isTextureBrush(_selectedTool)) {
      await _warmSelectedTextureForBrush(_selectedTool);
      warmed = true;
    }
    if (warmed && !_disposed) {
      notifyListeners();
    }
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
    if (_selectedTool == BrushTool.eraser ||
        _selectedTool == BrushTool.eyedropper) {
      _selectedTool = _lastPaintingTool == BrushTool.eraser
          ? BrushTool.pen
          : _lastPaintingTool;
      _selectedCategory = _selectedTool.category;
    }
    notifyListeners();

    final active = selectedSwatch;
    if (active.kind == SwatchKind.texture && active.textureKind != null) {
      await textures.getOrBuildShader(
        active.textureKind!,
        active.primaryColor,
        active.secondaryColor,
        tileSize: 64,
      );
      await textures.getOrBuildShader(
        active.textureKind!,
        active.primaryColor,
        active.secondaryColor,
        tileSize: 48,
      );
      if (!_disposed) {
        notifyListeners();
      }
    }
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
      canvasLogicalSize,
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
      blendWidth: art?.width ?? canvasLogicalSize.width.toInt(),
      blendHeight: art?.height ?? canvasLogicalSize.height.toInt(),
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
        p.dx.clamp(0.0, canvasLogicalSize.width - 1),
        p.dy.clamp(0.0, canvasLogicalSize.height - 1),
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
    final w = canvasLogicalSize.width.toInt();
    final h = canvasLogicalSize.height.toInt();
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
      canvasLogicalSize,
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
      canvasLogicalSize,
      stroke.symmetryMode,
    );

    final stickerMask = currentArt?.stickerBaseImage;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, fullRect);
    if (stickerMask != null) {
      canvas.saveLayer(fullRect, Paint());
    }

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

    if (stickerMask != null) {
      canvas.drawImage(
        stickerMask,
        Offset.zero,
        Paint()..blendMode = BlendMode.dstIn,
      );
      canvas.restore();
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
    canvas.clipRect(rect);
    final stickerMask = art.stickerBaseImage;
    if (stickerMask != null) {
      // Transparent PNG sticker export: preserve alpha == 0 outside die-cut border
      canvas.saveLayer(rect, Paint());
    }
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
    final lightPaper = _paperColor.computeLuminance() > 0.5;
    for (final sticker in currentStickers) {
      final img = sticker.image as ui.Image?;
      if (img == null) continue;
      canvas.save();
      canvas.translate(sticker.position.dx, sticker.position.dy);
      canvas.rotate(sticker.angleDeg * math.pi / 180.0);
      final dims = sticker.logicalDimensions;
      final dst = Rect.fromCenter(
        center: Offset.zero,
        width: dims.width,
        height: dims.height,
      );
      final paint = Paint()..filterQuality = FilterQuality.high;
      if (sticker.isCardAsset && lightPaper) {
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
    if (stickerMask != null) {
      canvas.drawImage(
        stickerMask,
        Offset.zero,
        Paint()..blendMode = BlendMode.dstIn,
      );
      canvas.restore();
    }
    final picture = recorder.endRecording();
    final img = await picture.toImage(w, h);
    picture.dispose();
    final byteData = await img.toByteData(format: ui.ImageByteFormat.png);
    img.dispose();
    return byteData?.buffer.asUint8List();
  }

  /// Captures the editable transparent paint layer, paper/finish settings, and stickers
  /// so any saved version can be reopened and continued later in Studio.
  Future<EditableCanvasSnapshot?> exportEditableSnapshot() async {
    _commitPendingStrokeIfAny();
    final history = _pageHistories[_pageIndex];
    Uint8List? paintLayerBytes;
    if (history?.currentLayer != null) {
      final bd = await history!.currentLayer!.toByteData(
        format: ui.ImageByteFormat.png,
      );
      paintLayerBytes = bd?.buffer.asUint8List();
    }
    final stickers = currentStickers
        .map(
          (s) => <String, dynamic>{
            'assetPath': s.assetPath,
            'label': s.label,
            'dx': s.position.dx,
            'dy': s.position.dy,
            'size': s.size,
            'angleDeg': s.angleDeg,
          },
        )
        .toList(growable: false);
    return EditableCanvasSnapshot(
      paintLayerBytes: paintLayerBytes,
      paperColorValue: _paperColor.toARGB32(),
      paperTextureIndex: _paperTexture.index,
      finishingEffectIndex: _finishingEffect.index,
      effectIntensity: _effectIntensity,
      canvasPresetIndex: _canvasPreset.index,
      stickers: stickers,
    );
  }

  /// Restores a previously saved [GalleryArtwork] (its exact transparent paint layer,
  /// paper tone, texture, finishing effect, canvas format, and stickers) into Studio.
  Future<void> restoreSavedArtwork(
    GalleryArtwork artwork, {
    Uint8List? layerBytes,
    Uint8List? compositeFallbackBytes,
  }) async {
    _commitPendingStrokeIfAny();
    final idx = ColoringPages.resolvePageIndex(
      pageId: artwork.pageId,
      pageTitle: artwork.pageTitle,
      fallbackIndex: artwork.pageIndex,
    );

    if (artwork.canvasPresetIndex != null) {
      final nextPreset = CanvasPreset.values[
          artwork.canvasPresetIndex!.clamp(0, CanvasPreset.values.length - 1)];
      if (_canvasPreset != nextPreset) {
        _canvasPreset = nextPreset;
        if (ColoringPages.all[idx].isBlankCanvas) {
          _preparedArts.remove(idx)?.dispose();
        }
      }
    }
    if (artwork.paperColorValue != null) {
      _paperColor = Color(artwork.paperColorValue!);
    }
    if (artwork.paperTextureIndex != null) {
      _paperTexture = PaperTextureKind.values[artwork.paperTextureIndex!
          .clamp(0, PaperTextureKind.values.length - 1)];
    }
    if (artwork.finishingEffectIndex != null) {
      _finishingEffect = FinishingEffectKind.values[artwork
          .finishingEffectIndex!
          .clamp(0, FinishingEffectKind.values.length - 1)];
    }
    if (artwork.effectIntensity != null) {
      _effectIntensity = artwork.effectIntensity!.clamp(0.0, 1.0);
    }

    await selectPage(idx);
    if (_disposed || _pageIndex != idx) return;

    final existingStickers = _pageStickers.remove(idx);
    if (existingStickers != null) {
      for (final s in existingStickers) {
        (s.image as ui.Image?)?.dispose();
      }
    }
    _selectedStickerId = null;

    if (artwork.stickersJson.isNotEmpty) {
      final restoredList = <PlacedSticker>[];
      for (final raw in artwork.stickersJson) {
        final assetPath = raw['assetPath'] as String? ?? '';
        if (assetPath.isEmpty) continue;
        try {
          final data = await rootBundle.load(assetPath);
          final codec = await ui.instantiateImageCodec(
            data.buffer.asUint8List(),
            targetWidth: 720,
          );
          final frame = await codec.getNextFrame();
          codec.dispose();
          if (_disposed) {
            frame.image.dispose();
            return;
          }
          restoredList.add(
            PlacedSticker(
              id: 'stk_${++_stickerCounter}',
              assetPath: assetPath,
              label: raw['label'] as String? ?? 'Sticker',
              position: Offset(
                (raw['dx'] as num?)?.toDouble() ?? canvasLogicalSize.width / 2,
                (raw['dy'] as num?)?.toDouble() ?? canvasLogicalSize.height / 2,
              ),
              size: (raw['size'] as num?)?.toDouble() ?? 360.0,
              angleDeg: (raw['angleDeg'] as num?)?.toDouble() ?? 0.0,
              image: frame.image,
            ),
          );
        } catch (_) {}
      }
      if (restoredList.isNotEmpty) {
        _pageStickers[idx] = restoredList;
      }
    }

    final history = _pageHistories.putIfAbsent(idx, () => _PageLayerHistory());
    ui.Image? restoredLayer;
    if (layerBytes != null && layerBytes.isNotEmpty) {
      try {
        final codec = await ui.instantiateImageCodec(layerBytes);
        final frame = await codec.getNextFrame();
        restoredLayer = frame.image;
        codec.dispose();
      } catch (_) {}
    } else if (compositeFallbackBytes != null &&
        compositeFallbackBytes.isNotEmpty) {
      restoredLayer = await _extractFallbackPaintLayer(
        compositeFallbackBytes,
        targetWidth: canvasLogicalSize.width.toInt(),
        targetHeight: canvasLogicalSize.height.toInt(),
      );
    }

    if (_disposed) {
      restoredLayer?.dispose();
      return;
    }

    for (final img in history.undoStack) {
      img?.dispose();
    }
    history.undoStack.clear();
    for (final img in history.redoStack) {
      img?.dispose();
    }
    history.redoStack.clear();
    history.currentLayer?.dispose();
    history.currentLayer = restoredLayer;

    if (_selectedTool.isBlendTool) {
      _refreshBlendPixelsCache();
    }
    notifyListeners();
  }

  Future<ui.Image?> _extractFallbackPaintLayer(
    Uint8List pngBytes, {
    required int targetWidth,
    required int targetHeight,
  }) async {
    try {
      final codec = await ui.instantiateImageCodec(
        pngBytes,
        targetWidth: targetWidth,
        targetHeight: targetHeight,
      );
      final frame = await codec.getNextFrame();
      final img = frame.image;
      codec.dispose();
      final bd = await img.toByteData(format: ui.ImageByteFormat.rawRgba);
      img.dispose();
      if (bd == null) return null;
      final outRgba = kIsWeb
          ? _stripWhitePaperPixels(bd.buffer.asUint8List())
          : await compute(_stripWhitePaperPixels, bd.buffer.asUint8List());
      if (outRgba == null) return null;
      final buffer = await ui.ImmutableBuffer.fromUint8List(outRgba);
      final descriptor = ui.ImageDescriptor.raw(
        buffer,
        width: targetWidth,
        height: targetHeight,
        pixelFormat: ui.PixelFormat.rgba8888,
      );
      final rawCodec = await descriptor.instantiateCodec();
      final outFrame = await rawCodec.getNextFrame();
      rawCodec.dispose();
      descriptor.dispose();
      buffer.dispose();
      return outFrame.image;
    } catch (_) {
      return null;
    }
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
    if (nextImage != null) {
      onPageColored?.call(currentPage.id);
    }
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
    final list = _pageStickers.remove(_pageIndex);
    if (list != null) {
      for (final s in list) {
        (s.image as ui.Image?)?.dispose();
      }
    }
    _selectedStickerId = null;
    final history = _pageHistories[_pageIndex];
    if (history == null || history.currentLayer == null) {
      notifyListeners();
      return;
    }
    _pushUndoAndSetLayer(history, null);
  }

  void resetPageToBlank(int index) {
    if (index == _pageIndex) {
      clearCurrentPage();
      return;
    }
    final list = _pageStickers.remove(index);
    if (list != null) {
      for (final s in list) {
        (s.image as ui.Image?)?.dispose();
      }
    }
    final history = _pageHistories[index];
    if (history == null || history.currentLayer == null) return;
    history.undoStack.add(history.currentLayer);
    if (history.undoStack.length > _maxHistory) {
      final evicted = history.undoStack.removeAt(0);
      evicted?.dispose();
    }
    history.redoStack.clear();
    history.currentLayer = null;
    notifyListeners();
  }

  /// Clears all in-memory coloring layers, stickers, recent/custom swatches,
  /// and per-user tool preferences when switching or signing out of an account.
  void resetForAccountSwitch() {
    _activeStroke = null;
    _selectedStickerId = null;
    _eyedropperPoint = null;
    _eyedropperColor = null;
    _eyedropperCache = null;
    _blendPixelsCache = null;
    _blendPixelsPageIndex = -1;

    for (final list in _pageStickers.values) {
      for (final s in list) {
        (s.image as ui.Image?)?.dispose();
      }
    }
    _pageStickers.clear();

    for (final history in _pageHistories.values) {
      history.dispose();
    }
    _pageHistories.clear();

    _recentSwatches.clear();
    _customPalettes.clear();
    _customSwatches
      ..clear()
      ..addAll(PalettesData.initialCustomSwatches);
    _favoriteTools = const [
      BrushTool.fillBucket,
      BrushTool.waxCrayon,
      BrushTool.softPastel,
      BrushTool.wetWash,
      BrushTool.softRound,
      BrushTool.smudgeFinger,
    ];
    _canvasPreset = CanvasPreset.openCanvas;
    _workspaceMode = WorkspaceMode.studio;
    _stayInsideLines = true;
    _brushSize = 22.0;
    _brushOpacity = 1.0;
    _tipShape = BrushTipShape.round;
    _brushAngleDeg = 35.0;
    _paperColor = Colors.white;
    _paperTexture = PaperTextureKind.coldPress;
    _finishingEffect = FinishingEffectKind.none;
    _effectIntensity = 0.65;
    _symmetryMode = SymmetryMode.off;
    _hapticsEnabled = true;
    _confirmClear = true;
    _gestureShortcuts = true;
    _hasAppliedInitialSettings = false;

    if (_pageIndex != 0) {
      selectPage(0);
    } else {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    for (final list in _pageStickers.values) {
      for (final s in list) {
        (s.image as ui.Image?)?.dispose();
      }
    }
    _pageStickers.clear();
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

Uint8List? _stripWhitePaperPixels(Uint8List rgba) {
  final out = Uint8List.fromList(rgba);
  int coloredPixels = 0;
  for (int i = 0; i < out.length; i += 4) {
    final r = out[i];
    final g = out[i + 1];
    final b = out[i + 2];
    final a = out[i + 3];
    if (a == 0) continue;
    final minC = math.min(r, math.min(g, b));
    final maxC = math.max(r, math.max(g, b));
    // Strip pure white paper & neutral grayscale outline fringes so older saved
    // works recover only painted pigment without ghosting black/gray line art.
    if ((maxC - minC) <= 16) {
      out[i + 3] = 0;
    } else if (a > 24) {
      coloredPixels++;
    }
  }
  return coloredPixels >= 40 ? out : null;
}
