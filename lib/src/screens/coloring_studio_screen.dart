import 'package:material_ui/material_ui.dart';
import '../engine/app_state_controller.dart';
import '../engine/canvas_controller.dart';
import '../theme/art_desk_theme.dart';
import '../widgets/coloring_canvas.dart';
import '../widgets/page_picker_sheet.dart';
import '../widgets/swatches_sheet.dart';
import '../widgets/top_toolbar.dart';
import '../widgets/workspace/export_share_sheet.dart';
import '../widgets/workspace/left_edge_sliders.dart';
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
  });

  final ColoringCanvasController canvasController;
  final AppStateController appState;
  final AppThemeController? themeController;
  final SeasonalAtmosphereProvider? atmosphere;
  final String sourceTag;
  final bool challengeMode;
  final String? eventId;

  @override
  State<ColoringStudioScreen> createState() => _ColoringStudioScreenState();
}

class _ColoringStudioScreenState extends State<ColoringStudioScreen> {
  late final TransformationController _transformationController;
  bool _isSaving = false;
  bool _hideUi = false;

  @override
  void initState() {
    super.initState();
    _transformationController = TransformationController();
    _transformationController.addListener(_onTransformChanged);
  }

  void _onTransformChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _transformationController.removeListener(_onTransformChanged);
    _transformationController.dispose();
    super.dispose();
  }

  void _handleModeChanged(WorkspaceMode nextMode) {
    widget.canvasController.setWorkspaceMode(nextMode);
    widget.appState.updateSettings(
      widget.appState.settings.copyWith(workspaceMode: nextMode),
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
        isProUnlocked: widget.appState.settings.isProUnlocked,
        onSelectPage: (index) {
          _transformationController.value = Matrix4.identity();
          widget.canvasController.selectPage(index);
        },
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
        deskColors: colors,
        season: season,
      ),
    );
  }

  Future<void> _openExportAndSave(AppThemeColors colors) async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    final bytes = await widget.canvasController.exportCompositePngBytes();
    if (!mounted) return;
    setState(() => _isSaving = false);

    if (bytes == null) return;

    final page = widget.canvasController.currentPage;
    final isProGated = page.isPro && !widget.appState.settings.isProUnlocked;

    Future<void> persistArtwork() async {
      await widget.appState.saveArtworkToGallery(
        pngBytes: bytes,
        pageIndex: widget.canvasController.pageIndex,
        pageTitle: page.title,
        sourceTag: widget.sourceTag,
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
        onUnlockAndSave: () async {
          await widget.appState.updateSettings(
            widget.appState.settings.copyWith(isProUnlocked: true),
          );
          await persistArtwork();
        },
        onSaveConfirmed: persistArtwork,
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

        return Scaffold(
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
                      onBack: () => Navigator.of(context).pop(),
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
                      ],
                    ),
                  ),
                  if (!_hideUi)
                    TactileBottomDock(
                      controller: widget.canvasController,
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
        );
      },
    );
  }
}
