import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../data/coloring_pages.dart';
import '../data/events_and_challenges_data.dart';
import '../engine/app_state_controller.dart';
import '../engine/canvas_controller.dart';
import '../l10n/app_strings.dart';
import '../models/app_models.dart';
import '../models/coloring_models.dart';
import '../theme/app_theme.dart';
import '../theme/seasonal_atmosphere.dart';
import '../widgets/seasonal_particles.dart';
import '../widgets/workspace/pro_unlock_sheet.dart';
import 'account_settings_tab.dart';
import 'coloring_studio_screen.dart';
import 'daily_challenge_tab.dart';
import 'gallery_tab.dart';
import 'home_hub_tab.dart';
import 'stories_tab.dart';

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({
    super.key,
    required this.appState,
    required this.canvasController,
    required this.themeController,
    required this.atmosphere,
  });

  final AppStateController appState;
  final ColoringCanvasController canvasController;
  final AppThemeController themeController;
  final SeasonalAtmosphereProvider atmosphere;

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen>
    with SingleTickerProviderStateMixin {
  int _tabIndex = 0;
  final Set<int> _mountedTabs = <int>{0};
  final ValueNotifier<bool> _isScrollingNotifier = ValueNotifier<bool>(false);
  Timer? _scrollIdleTimer;
  bool _isOpeningSavedWork = false;
  late final AnimationController _tabFadeCtrl;
  late final Animation<double> _tabFadeAnim;
  late final List<ScrollController> _tabScrollControllers =
      List<ScrollController>.generate(5, (_) => ScrollController());

  @override
  void initState() {
    super.initState();
    _tabFadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 190),
      value: 1.0,
    );
    _tabFadeAnim = CurvedAnimation(
      parent: _tabFadeCtrl,
      curve: Curves.easeOutCubic,
    );
    _checkPendingPlansWall();
  }

  void _selectTab(int idx) {
    if (idx == _tabIndex) {
      final ctrl = _tabScrollControllers[idx];
      if (ctrl.hasClients && ctrl.offset > 0) {
        ctrl.animateTo(
          0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
        );
      }
      return;
    }

    final leavingCtrl = _tabScrollControllers[_tabIndex];
    if (leavingCtrl.hasClients && leavingCtrl.offset > 0) {
      leavingCtrl.jumpTo(0);
    }

    setState(() {
      _mountedTabs.add(idx);
      _tabIndex = idx;
    });
    _tabFadeCtrl.forward(from: 0.72);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final enteringCtrl = _tabScrollControllers[idx];
      if (enteringCtrl.hasClients && enteringCtrl.offset > 0) {
        enteringCtrl.jumpTo(0);
      }
    });
  }

  @override
  void didUpdateWidget(covariant MainShellScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    _checkPendingPlansWall();
  }

  void _checkPendingPlansWall() {
    if (!widget.appState.shouldShowPlansAfterAuth) return;
    widget.appState.consumePlansAfterAuth();
    if (widget.appState.hasMonthlySubscription ||
        widget.appState.isGuestUser) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showMonthlyPlansWall(
        context: context,
        colors: widget.themeController.colors,
        appState: widget.appState,
      );
    });
  }

  @override
  void dispose() {
    _scrollIdleTimer?.cancel();
    _isScrollingNotifier.dispose();
    _tabFadeCtrl.dispose();
    for (final ctrl in _tabScrollControllers) {
      ctrl.dispose();
    }
    super.dispose();
  }

  bool _handleScrollNotification(ScrollNotification notification) {
    if (notification is ScrollStartNotification) {
      _scrollIdleTimer?.cancel();
      if (!_isScrollingNotifier.value) {
        _isScrollingNotifier.value = true;
      }
    } else if (notification is ScrollEndNotification) {
      _scrollIdleTimer?.cancel();
      _scrollIdleTimer = Timer(const Duration(milliseconds: 180), () {
        if (mounted && _isScrollingNotifier.value) {
          _isScrollingNotifier.value = false;
        }
      });
    }
    return false;
  }

  void _openStudio({
    required int pageIndex,
    String sourceTag = 'studio',
    bool challengeMode = false,
    String? eventId,
    AppSwatch? initialSwatch,
    BrushTool? initialTool,
    bool showCanvasSetup = false,
  }) {
    widget.canvasController.selectPage(pageIndex);
    if (initialSwatch != null) {
      final challengePalette = challengeMode
          ? SwatchPalette(
              title: EventsAndChallengesData.todaysChallenge.title,
              swatches: EventsAndChallengesData.todaysChallenge.suggestedSwatches,
            )
          : null;
      widget.canvasController.selectSwatch(
        initialSwatch,
        palette: challengePalette,
      );
    }
    if (initialTool != null) {
      widget.canvasController.selectTool(initialTool);
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ColoringStudioScreen(
          canvasController: widget.canvasController,
          appState: widget.appState,
          themeController: widget.themeController,
          atmosphere: widget.atmosphere,
          sourceTag: sourceTag,
          challengeMode: challengeMode,
          eventId: eventId,
          showCanvasSetupOnOpen: showCanvasSetup,
        ),
      ),
    );
  }

  Future<void> _openSavedArtworkInStudio(GalleryArtwork item) async {
    if (_isOpeningSavedWork) return;
    _isOpeningSavedWork = true;
    try {
      final layerBytes = await widget.appState.loadArtworkLayerBytes(item);
      final compositeBytes = layerBytes == null
          ? await widget.appState.loadArtworkCompositeBytes(item)
          : null;
      if (!mounted) return;
      await widget.canvasController.restoreSavedArtwork(
        item,
        layerBytes: layerBytes,
        compositeFallbackBytes: compositeBytes,
      );
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ColoringStudioScreen(
            canvasController: widget.canvasController,
            appState: widget.appState,
            themeController: widget.themeController,
            atmosphere: widget.atmosphere,
            sourceTag: item.sourceTag,
          ),
        ),
      );
    } finally {
      _isOpeningSavedWork = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = widget.themeController.colors;

    Widget buildTab(int idx) {
      return switch (idx) {
        0 => HomeHubTab(
            appState: widget.appState,
            canvasController: widget.canvasController,
            themeController: widget.themeController,
            atmosphere: widget.atmosphere,
            onOpenStudio: _openStudio,
            onSwitchTab: _selectTab,
            scrollController: _tabScrollControllers[0],
          ),
        1 => StoriesTab(
            appState: widget.appState,
            canvasController: widget.canvasController,
            themeController: widget.themeController,
            atmosphere: widget.atmosphere,
            onStartStoryChapter: ({
              required int pageIndex,
              required String sourceTag,
              required AppSwatch initialSwatch,
            }) =>
                _openStudio(
              pageIndex: pageIndex,
              sourceTag: sourceTag,
              initialSwatch: initialSwatch,
            ),
            onOpenAccount: () => _selectTab(4),
            scrollController: _tabScrollControllers[1],
          ),
        2 => DailyChallengeTab(
            appState: widget.appState,
            themeController: widget.themeController,
            atmosphere: widget.atmosphere,
            onStartChallenge: _openStudio,
            onOpenAccount: () => _selectTab(4),
            scrollController: _tabScrollControllers[2],
          ),
        3 => GalleryTab(
            appState: widget.appState,
            canvasController: widget.canvasController,
            themeController: widget.themeController,
            atmosphere: widget.atmosphere,
            onOpenPageInStudio: (pageIndex) =>
                _openStudio(pageIndex: pageIndex),
            onOpenSavedArtworkInStudio: _openSavedArtworkInStudio,
            onOpenAccount: () => _selectTab(4),
            onSwitchToStore: () => _selectTab(0),
            scrollController: _tabScrollControllers[3],
          ),
        _ => AccountSettingsTab(
            appState: widget.appState,
            themeController: widget.themeController,
            atmosphere: widget.atmosphere,
            scrollController: _tabScrollControllers[4],
          ),
      };
    }

    return Scaffold(
      backgroundColor: colors.background,
      body: Stack(
        children: [
          Positioned.fill(
            child: RepaintBoundary(
              child: ValueListenableBuilder<bool>(
                valueListenable: _isScrollingNotifier,
                builder: (_, isScrolling, _) => SeasonalParticlesOverlay(
                  season: widget.atmosphere.season,
                  isDark: colors.isDark,
                  density: 8,
                  paused: isScrolling,
                ),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: NotificationListener<ScrollNotification>(
              onNotification: _handleScrollNotification,
              child: FadeTransition(
                opacity: _tabFadeAnim,
                child: AnimatedBuilder(
                  animation: widget.appState,
                  builder: (_, _) => Stack(
                    fit: StackFit.expand,
                    children: [
                      for (int i = 0; i < 5; i++)
                        if (_mountedTabs.contains(i))
                          Offstage(
                            offstage: _tabIndex != i,
                            child: TickerMode(
                              enabled: _tabIndex == i,
                              child: RepaintBoundary(child: buildTab(i)),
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
      floatingActionButton: _tabIndex == 0
          ? FloatingActionButton.extended(
              key: const ValueKey('fab_open_studio'),
              onPressed: () => _openStudio(
                pageIndex: ColoringPages.indexById('blank_canvas'),
                sourceTag: 'open_canvas',
                showCanvasSetup: true,
              ),
              backgroundColor: colors.accent,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.draw_rounded),
              label: Text(
                AppStrings.current.openStudioFab,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            )
          : null,
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            final selected = states.contains(WidgetState.selected);
            return TextStyle(
              fontSize: 10.5,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              color: selected ? colors.accent : colors.textSecondary,
            );
          }),
        ),
        child: NavigationBar(
          selectedIndex: _tabIndex,
          backgroundColor: colors.surface,
          surfaceTintColor: Colors.transparent,
          indicatorColor: colors.accent.withValues(alpha: 0.16),
          onDestinationSelected: _selectTab,
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home_rounded),
              label: AppStrings.current.navHome,
            ),
            NavigationDestination(
              icon: const Icon(Icons.auto_stories_outlined),
              selectedIcon: const Icon(Icons.auto_stories_rounded),
              label: AppStrings.current.navStories,
            ),
            NavigationDestination(
              icon: const Icon(Icons.local_fire_department_outlined),
              selectedIcon: const Icon(Icons.local_fire_department_rounded),
              label: AppStrings.current.navDaily,
            ),
            NavigationDestination(
              icon: const Icon(Icons.photo_library_outlined),
              selectedIcon: const Icon(Icons.photo_library_rounded),
              label: AppStrings.current.navGallery,
            ),
            NavigationDestination(
              icon: const Icon(Icons.person_outline_rounded),
              selectedIcon: const Icon(Icons.person_rounded),
              label: AppStrings.current.navSettings,
            ),
          ],
        ),
      ),
    );
  }
}
