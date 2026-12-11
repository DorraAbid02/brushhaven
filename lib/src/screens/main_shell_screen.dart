import 'package:material_ui/material_ui.dart';
import '../data/events_and_challenges_data.dart';
import '../engine/app_state_controller.dart';
import '../engine/canvas_controller.dart';
import '../models/coloring_models.dart';
import '../theme/app_theme.dart';
import '../theme/seasonal_atmosphere.dart';
import '../widgets/seasonal_particles.dart';
import 'account_settings_tab.dart';
import 'coloring_studio_screen.dart';
import 'daily_challenge_tab.dart';
import 'events_tab.dart';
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

class _MainShellScreenState extends State<MainShellScreen> {
  int _tabIndex = 0;

  void _openStudio({
    required int pageIndex,
    String sourceTag = 'studio',
    bool challengeMode = false,
    String? eventId,
    AppSwatch? initialSwatch,
    BrushTool? initialTool,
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
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = widget.themeController.colors;

    final pages = [
      HomeHubTab(
        appState: widget.appState,
        canvasController: widget.canvasController,
        themeController: widget.themeController,
        atmosphere: widget.atmosphere,
        onOpenStudio: _openStudio,
        onSwitchTab: (idx) => setState(() => _tabIndex = idx),
      ),
      StoriesTab(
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
        onOpenAccount: () => setState(() => _tabIndex = 5),
      ),
      DailyChallengeTab(
        appState: widget.appState,
        themeController: widget.themeController,
        atmosphere: widget.atmosphere,
        onStartChallenge: _openStudio,
        onOpenAccount: () => setState(() => _tabIndex = 5),
      ),
      EventsTab(
        appState: widget.appState,
        themeController: widget.themeController,
        atmosphere: widget.atmosphere,
        onOpenEventStudio: _openStudio,
        onOpenAccount: () => setState(() => _tabIndex = 5),
      ),
      GalleryTab(
        appState: widget.appState,
        canvasController: widget.canvasController,
        themeController: widget.themeController,
        atmosphere: widget.atmosphere,
        onOpenPageInStudio: (pageIndex) => _openStudio(pageIndex: pageIndex),
        onOpenAccount: () => setState(() => _tabIndex = 5),
      ),
      AccountSettingsTab(
        appState: widget.appState,
        themeController: widget.themeController,
        atmosphere: widget.atmosphere,
      ),
    ];

    return Scaffold(
      backgroundColor: colors.background,
      body: Stack(
        children: [
          Positioned.fill(
            child: SeasonalParticlesOverlay(
              season: widget.atmosphere.season,
              isDark: colors.isDark,
              density: 22,
            ),
          ),
          SafeArea(
            bottom: false,
            child: IndexedStack(
              index: _tabIndex,
              children: pages,
            ),
          ),
        ],
      ),
      floatingActionButton: _tabIndex == 0
          ? FloatingActionButton.extended(
              key: const ValueKey('fab_open_studio'),
              onPressed: () =>
                  _openStudio(pageIndex: widget.canvasController.pageIndex),
              backgroundColor: colors.accent,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.brush_rounded),
              label: const Text(
                'Open Studio',
                style: TextStyle(fontWeight: FontWeight.w700),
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
          onDestinationSelected: (idx) => setState(() => _tabIndex = idx),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.auto_stories_outlined),
              selectedIcon: Icon(Icons.auto_stories_rounded),
              label: 'Stories',
            ),
            NavigationDestination(
              icon: Icon(Icons.local_fire_department_outlined),
              selectedIcon: Icon(Icons.local_fire_department_rounded),
              label: 'Daily',
            ),
            NavigationDestination(
              icon: Icon(Icons.celebration_outlined),
              selectedIcon: Icon(Icons.celebration_rounded),
              label: 'Events',
            ),
            NavigationDestination(
              icon: Icon(Icons.photo_library_outlined),
              selectedIcon: Icon(Icons.photo_library_rounded),
              label: 'Gallery',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}
