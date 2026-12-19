import 'package:material_ui/material_ui.dart';
import '../data/coloring_pages.dart';
import '../data/stories_data.dart';
import '../engine/app_state_controller.dart';
import '../engine/canvas_controller.dart';
import '../l10n/app_strings.dart';
import '../models/coloring_models.dart';
import '../theme/art_desk_theme.dart';
import '../utils/platform_storage.dart';
import '../widgets/coloring_canvas.dart';
import '../widgets/page_picker_sheet.dart';
import '../widgets/swatches_sheet.dart';
import '../widgets/top_toolbar.dart';
import '../widgets/workspace/canvas_sticker_bar.dart';
import '../widgets/workspace/export_share_sheet.dart';
import '../widgets/workspace/left_edge_sliders.dart';
import '../widgets/workspace/story_inspo_sheet.dart';
import '../widgets/workspace/story_packs_paywall_sheet.dart';
import '../widgets/workspace/tactile_bottom_dock.dart';

/// Main coloring workspace (75-80% unobstructed canvas) unified under AppThemeController.
class ColoringStudioScreen extends StatefulWidget {
  const ColoringStudioScreen({
    super.key,
    required this.canvasController,
    required this.appState,
    this.themeController,
    this.atmosphere,
    this.sourceTag = 'studio',
    this.challengeMode = false,
    this.eventId,
    this.showCanvasSetupOnOpen = false,
  });

  final ColoringCanvasController canvasController;
  final AppStateController appState;
  final AppThemeController? themeController;
  final SeasonalAtmosphereProvider? atmosphere;
  final String sourceTag;
  final bool challengeMode;
  final String? eventId;
  final bool showCanvasSetupOnOpen;

  @override
  State<ColoringStudioScreen> createState() => _ColoringStudioScreenState();
}

class _ColoringStudioScreenState extends State<ColoringStudioScreen> {
  late final TransformationController _transformationController;
  bool _isSaving = false;
  bool _hideUi = false;
  bool _isExitDialogOpen = false;

  @override
  void initState() {
    super.initState();
    _transformationController = TransformationController();
    widget.canvasController.onPageColored = widget.appState.markPageColored;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.canvasController.ensurePagePrepared();
      }
    });
    if (widget.showCanvasSetupOnOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final colors = widget.themeController?.colors ??
            widget.appState.settings.deskColors;
        _openCanvasPresetPicker(colors);
      });
    }
  }

  @override
  void dispose() {
    if (widget.canvasController.onPageColored ==
        widget.appState.markPageColored) {
      widget.canvasController.onPageColored = null;
    }
    _transformationController.dispose();
    super.dispose();
  }

  void _handleModeChanged(WorkspaceMode nextMode) {
    widget.canvasController.setWorkspaceMode(nextMode);
    widget.appState.updateSettings(
      widget.appState.settings.copyWith(workspaceMode: nextMode),
    );
  }

  Future<void> _confirmExitStudio(AppThemeColors colors) async {
    if (_isExitDialogOpen || widget.canvasController.activeStroke != null) {
      return;
    }
    _isExitDialogOpen = true;
    final action = await showDialog<String>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: colors.surface,
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26),
          side: BorderSide(color: colors.border),
        ),
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: colors.accent.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.palette_outlined,
                  color: colors.accent,
                  size: 24,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                AppStrings.current.leaveStudioTitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                AppStrings.current.leaveStudioBody,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12.5,
                  color: colors.textSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: FilledButton.icon(
                  key: const ValueKey('btn_studio_keep_coloring'),
                  onPressed: () => Navigator.pop(ctx, 'stay'),
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.accent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.brush_rounded, size: 17),
                  label: Text(
                    AppStrings.current.keepColoring,
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: OutlinedButton(
                        key: const ValueKey('btn_studio_save_and_exit'),
                        onPressed: () => Navigator.pop(ctx, 'save_exit'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: colors.textPrimary,
                          side: BorderSide(color: colors.border),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            AppStrings.current.saveAndExit,
                            maxLines: 1,
                            softWrap: false,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: OutlinedButton(
                        key: const ValueKey('btn_studio_exit_discard'),
                        onPressed: () => Navigator.pop(ctx, 'exit'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFDC2626),
                          side: BorderSide(
                            color: const Color(0xFFDC2626).withValues(alpha: 0.35),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            AppStrings.current.exitBtn,
                            maxLines: 1,
                            softWrap: false,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 12.5,
                            ),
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
      ),
    );
    _isExitDialogOpen = false;
    if (!mounted) return;
    if (action == 'exit') {
      Navigator.of(context).pop();
    } else if (action == 'save_exit') {
      final bytes = await widget.canvasController.exportCompositePngBytes();
      await Future<void>.delayed(Duration.zero);
      final snapshot = await widget.canvasController.exportEditableSnapshot();
      if (bytes != null) {
        final page = widget.canvasController.currentPage;
        await widget.appState.saveArtworkToGallery(
          pngBytes: bytes,
          pageIndex: widget.canvasController.pageIndex,
          pageTitle: page.title,
          sourceTag: widget.sourceTag,
          snapshot: snapshot,
        );
      }
      if (mounted) Navigator.of(context).pop();
    }
  }

  void _openCanvasPresetPicker(AppThemeColors colors) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CanvasPresetPickerSheet(
        currentPreset: widget.canvasController.canvasPreset,
        colors: colors,
        onSelectPreset: (preset) {
          _transformationController.value = Matrix4.identity();
          widget.canvasController.setCanvasPreset(preset);
        },
      ),
    );
  }

  void _openStickerComposerPicker(AppThemeColors colors) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StickerPickerModalSheet(
        colors: colors,
        appState: widget.appState,
        canvasController: widget.canvasController,
        onSelectSticker: (assetPath, label) {
          widget.canvasController.addStickerFromAsset(assetPath, label);
        },
      ),
    );
  }

  void _openPagePicker(AppThemeColors colors) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => PagePickerSheet(
        currentIndex: widget.canvasController.pageIndex,
        deskColors: colors,
        isProUnlocked: widget.appState.hasMonthlySubscription,
        appState: widget.appState,
        onSelectPage: (index) {
          _transformationController.value = Matrix4.identity();
          widget.canvasController.selectPage(index);
        },
      ),
    );
  }

  void _openStoryInspoSheet(
    StoryChapterDef chapter,
    AppThemeColors colors,
  ) {
    final book = StoriesData.bookForId(chapter.storyId);
    if (book == null) return;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StoryInspoSheet(
        chapter: chapter,
        book: book,
        controller: widget.canvasController,
        colors: colors,
        onJumpToChapter: (nextChapter) {
          final nextIdx = pageIndexForStoryChapter(nextChapter);
          final nextPage = ColoringPages.all[nextIdx];
          if (!widget.appState.isPagePurchased(nextPage)) {
            showStoryPacksPaywall(
              context: context,
              colors: colors,
              appState: widget.appState,
              initialStoryId: nextChapter.storyId,
              onUnlocked: () {
                _transformationController.value = Matrix4.identity();
                widget.canvasController.selectPage(nextIdx);
              },
            );
            return;
          }
          _transformationController.value = Matrix4.identity();
          widget.canvasController.selectPage(nextIdx);
        },
      ),
    );
  }

  void _openStickerInspoSheet(
    String title,
    String assetPath,
    AppThemeColors colors,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => SafeArea(
        child: Container(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border(top: BorderSide(color: colors.border)),
          ),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$title • Color Inspo',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: colors.textPrimary,
                          ),
                        ),
                        Text(
                          'Tap any color on the finished sticker to load your brush',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(ctx),
                    icon: Icon(Icons.close_rounded, color: colors.textSecondary),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              InteractiveInspoPicker(
                assetPath: assetPath,
                colors: colors,
                height: 290,
                onColorPicked: (picked) {
                  widget.canvasController.selectSwatch(
                    AppSwatch.solid(name: 'Inspo Pick', color: picked),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openSwatchesHub(AppThemeColors colors, AppSeason season) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.14),
      builder: (_) => SwatchesHubSheet(
        controller: widget.canvasController,
        appState: widget.appState,
        deskColors: colors,
        season: season,
      ),
    );
  }

  Future<void> _openExportAndSave(AppThemeColors colors) async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    final bytes = await widget.canvasController.exportCompositePngBytes();
    await Future<void>.delayed(Duration.zero);
    final snapshot = await widget.canvasController.exportEditableSnapshot();
    if (!mounted) return;
    setState(() => _isSaving = false);

    if (bytes == null) return;

    final page = widget.canvasController.currentPage;
    final isProGated = page.isPro && !widget.appState.isPagePurchased(page);

    Future<void> persistArtwork() async {
      await widget.appState.saveArtworkToGallery(
        pngBytes: bytes,
        pageIndex: widget.canvasController.pageIndex,
        pageTitle: page.title,
        sourceTag: widget.sourceTag,
        snapshot: snapshot,
      );
      if (widget.challengeMode) {
        await widget.appState.markTodayChallengeCompleted();
      }
      if (widget.eventId != null) {
        await widget.appState.toggleEventMilestone(widget.eventId!, 2);
      }
      widget.canvasController.triggerHaptic();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(
            widget.challengeMode
                ? 'Artwork saved & Daily Challenge completed!'
                : 'Saved "${page.title}" to My Works Gallery!',
          ),
          action: SnackBarAction(
            label: 'Done',
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ),
      );
    }

    Future<void> savePhoneGallery() async {
      final safeName = page.title
          .replaceAll(RegExp(r'[^a-zA-Z0-9_-]+'), '_')
          .replaceAll(RegExp(r'^_+|_+$'), '');
      final fileName =
          '${safeName.isEmpty ? 'BrushHaven_Art' : safeName}_${DateTime.now().millisecondsSinceEpoch}.png';
      final ok = await saveImageToPhoneGallery(
        pngBytes: bytes,
        fileName: fileName,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(
            ok
                ? 'Saved "${page.title}" to your Phone Gallery!'
                : 'Could not save to Phone Gallery on this device.',
          ),
        ),
      );
    }

    Future<void> shareArtwork() async {
      final safeName = page.title
          .replaceAll(RegExp(r'[^a-zA-Z0-9_-]+'), '_')
          .replaceAll(RegExp(r'^_+|_+$'), '');
      final fileName =
          '${safeName.isEmpty ? 'BrushHaven_Art' : safeName}_${DateTime.now().millisecondsSinceEpoch}.png';
      final ok = await shareArtworkImage(
        pngBytes: bytes,
        fileName: fileName,
        title: page.title,
      );
      if (!mounted || ok) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('Share dialog is unavailable on this device.'),
        ),
      );
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ExportShareSheet(
        colors: colors,
        artworkTitle: page.title,
        pngBytes: bytes,
        paperLabel: widget.canvasController.paperTexture.label,
        effectLabel: widget.canvasController.finishingEffect.label,
        isChallenge: widget.challengeMode,
        isProGated: isProGated,
        isSticker: page.isSticker,
        onUnlockAndSave: () async {
          await widget.appState.purchasePage(page.id);
          await persistArtwork();
        },
        onSaveConfirmed: persistArtwork,
        onSaveToPhoneGallery: savePhoneGallery,
        onShareArtwork: shareArtwork,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final listenables = <Listenable>[
      widget.canvasController,
      widget.appState,
      if (widget.themeController != null) widget.themeController!,
    ];

    return AnimatedBuilder(
      animation: Listenable.merge(listenables),
      builder: (context, _) {
        final settings = widget.appState.settings;
        final colors = widget.themeController?.colors ?? settings.deskColors;
        final season = widget.atmosphere?.season ?? settings.currentSeason;
        final mode = settings.workspaceMode;
        final storyChapter =
            StoriesData.chapterForPageId(widget.canvasController.currentPage.id);

        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) {
              _confirmExitStudio(colors);
            }
          },
          child: Scaffold(
            backgroundColor: colors.background,
          body: Stack(
            children: [
              Column(
                children: [
                  if (!_hideUi)
                    TopToolbar(
                      controller: widget.canvasController,
                      transformationController: _transformationController,
                      deskColors: colors,
                      mode: mode,
                      onModeChanged: _handleModeChanged,
                      onOpenPagePicker: () => _openPagePicker(colors),
                      onHideUi: () => setState(() => _hideUi = true),
                      onBack: () => _confirmExitStudio(colors),
                      onSaveToGallery: _isSaving
                          ? null
                          : () => _openExportAndSave(colors),
                    ),
                  Expanded(
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: ColoringCanvasView(
                            controller: widget.canvasController,
                            transformationController: _transformationController,
                            deskColors: colors,
                          ),
                        ),

                        // Collapsible Left/Right-edge Brush Size & Opacity sliders (Studio mode only)
                        if (!_hideUi && mode == WorkspaceMode.studio)
                          Positioned(
                            left: settings.slidersOnRight ? null : 8,
                            right: settings.slidersOnRight ? 8 : null,
                            top: 0,
                            bottom: 0,
                            child: Center(
                              child: LeftEdgeSliders(
                                controller: widget.canvasController,
                                deskColors: colors,
                                isRightEdge: settings.slidersOnRight,
                                onFlipEdge: () {
                                  widget.appState.updateSettings(
                                    settings.copyWith(
                                      slidersOnRight: !settings.slidersOnRight,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),

                        // Storyline & Colored Inspo floating pill when coloring a storybook scene
                        if (!_hideUi && storyChapter != null)
                          Positioned(
                            top: 8,
                            right: 10,
                            child: Material(
                              key: const ValueKey('btn_story_inspo'),
                              color: colors.surface.withValues(alpha: 0.94),
                              elevation: 3,
                              shadowColor: colors.shadow,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                                side: BorderSide(color: colors.border),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                onTap: () =>
                                    _openStoryInspoSheet(storyChapter, colors),
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    6,
                                    5,
                                    10,
                                    5,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: Image.asset(
                                          storyChapter.coloredInspoAssetPath,
                                          width: 26,
                                          height: 32,
                                          cacheWidth: 96,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                      const SizedBox(width: 7),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            'Ch.${storyChapter.chapterNumber} • Inspo',
                                            style: TextStyle(
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w800,
                                              color: colors.accent,
                                            ),
                                          ),
                                          Text(
                                            'Story & ${storyChapter.inspoColors.length} Colors',
                                            style: TextStyle(
                                              fontSize: 9.5,
                                              fontWeight: FontWeight.w600,
                                              color: colors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        if (!_hideUi &&
                            storyChapter == null &&
                            widget.canvasController.currentPage
                                    .coloredInspoAssetPath !=
                                null)
                          Positioned(
                            top: 10,
                            right: 12,
                            child: Material(
                              key: const ValueKey('btn_sticker_inspo'),
                              color: colors.surface.withValues(alpha: 0.94),
                              elevation: 3,
                              shadowColor: colors.shadow,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                                side: BorderSide(color: colors.border),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                onTap: () => _openStickerInspoSheet(
                                  widget.canvasController.currentPage.title,
                                  widget.canvasController.currentPage
                                      .coloredInspoAssetPath!,
                                  colors,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    6,
                                    5,
                                    10,
                                    5,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Image.asset(
                                        widget.canvasController.currentPage
                                            .coloredInspoAssetPath!,
                                        width: 28,
                                        height: 28,
                                        cacheWidth: 90,
                                        fit: BoxFit.contain,
                                      ),
                                      const SizedBox(width: 6),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            'Color Inspo',
                                            style: TextStyle(
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w800,
                                              color: colors.accent,
                                            ),
                                          ),
                                          Text(
                                            'Tap to pick',
                                            style: TextStyle(
                                              fontSize: 9.5,
                                              fontWeight: FontWeight.w600,
                                              color: colors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        if (!_hideUi &&
                            widget.canvasController.currentPage.isBlankCanvas)
                          Positioned(
                            top: 10,
                            right: 12,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Material(
                                  key: const ValueKey('btn_canvas_format'),
                                  color: colors.surface.withValues(alpha: 0.96),
                                  elevation: 1,
                                  shadowColor:
                                      Colors.black.withValues(alpha: 0.08),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    side: BorderSide(color: colors.border),
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: InkWell(
                                    onTap: () =>
                                        _openCanvasPresetPicker(colors),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 7,
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            widget.canvasController.canvasPreset
                                                .icon,
                                            size: 15,
                                            color: colors.accent,
                                          ),
                                          const SizedBox(width: 5),
                                          Text(
                                            widget.canvasController.canvasPreset
                                                .label,
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w800,
                                              color: colors.textPrimary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Material(
                                  key: const ValueKey('btn_add_canvas_sticker'),
                                  color: colors.accent,
                                  elevation: 1,
                                  shadowColor:
                                      Colors.black.withValues(alpha: 0.08),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: InkWell(
                                    onTap: () =>
                                        _openStickerComposerPicker(colors),
                                    child: const Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 11,
                                        vertical: 7,
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.sticky_note_2_rounded,
                                            size: 15,
                                            color: Colors.white,
                                          ),
                                          SizedBox(width: 5),
                                          Text(
                                            '+ Stickers & Cards',
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w800,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ],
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
                  if (!_hideUi &&
                      widget.canvasController.selectedSticker != null)
                    SelectedStickerControlBar(
                      sticker: widget.canvasController.selectedSticker!,
                      colors: colors,
                      onSizeChanged: (v) =>
                          widget.canvasController.updateSelectedSticker(
                        size: v,
                      ),
                      onAngleChanged: (v) =>
                          widget.canvasController.updateSelectedSticker(
                        angleDeg: v,
                      ),
                      onDelete: () =>
                          widget.canvasController.removeSelectedSticker(),
                      onDeselect: () =>
                          widget.canvasController.selectSticker(null),
                    ),
                  if (!_hideUi)
                    TactileBottomDock(
                      controller: widget.canvasController,
                      appState: widget.appState,
                      deskColors: colors,
                      mode: mode,
                      onOpenSwatches: () =>
                          _openSwatchesHub(colors, season),
                      onPaperTextureSelected: (tex) {
                        widget.appState.updateSettings(
                          widget.appState.settings.copyWith(
                            paperTexture: tex,
                          ),
                        );
                      },
                      onFavoritesChanged: (favs) {
                        widget.appState.updateSettings(
                          widget.appState.settings.copyWith(
                            favoriteTools: favs,
                          ),
                        );
                      },
                    ),
                ],
              ),

              // Floating restore UI pill in Hide UI full-canvas mode
              if (_hideUi)
                Positioned(
                  top: MediaQuery.of(context).padding.top + 10,
                  right: 12,
                  child: Material(
                    color: colors.surface.withValues(alpha: 0.92),
                    elevation: 4,
                    shadowColor: colors.shadow,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(color: colors.border),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => setState(() => _hideUi = false),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.visibility_rounded,
                              size: 18,
                              color: colors.accent,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Show UI',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: colors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
      },
    );
  }
}
