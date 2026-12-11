import 'package:material_ui/material_ui.dart';
import '../data/coloring_pages.dart';
import '../data/events_and_challenges_data.dart';
import '../data/palettes_data.dart';
import '../data/stories_data.dart';
import '../engine/app_state_controller.dart';
import '../engine/canvas_controller.dart';
import '../models/coloring_models.dart';
import '../theme/app_theme.dart';
import '../theme/seasonal_atmosphere.dart';
import '../widgets/gallery/artwork_grid_card.dart';
import '../widgets/seasonal_mascots.dart';
import '../widgets/workspace/atelier_header_bar.dart';

class HomeHubTab extends StatefulWidget {
  const HomeHubTab({
    super.key,
    required this.appState,
    required this.canvasController,
    required this.themeController,
    required this.atmosphere,
    required this.onOpenStudio,
    required this.onSwitchTab,
  });

  final AppStateController appState;
  final ColoringCanvasController canvasController;
  final AppThemeController themeController;
  final SeasonalAtmosphereProvider atmosphere;
  final void Function({
    required int pageIndex,
    String sourceTag,
    bool challengeMode,
    String? eventId,
    AppSwatch? initialSwatch,
    BrushTool? initialTool,
  }) onOpenStudio;
  final ValueChanged<int> onSwitchTab;

  @override
  State<HomeHubTab> createState() => _HomeHubTabState();
}

class _HomeHubTabState extends State<HomeHubTab> {
  ColoringPageCategory? _selectedCategory;

  @override
  Widget build(BuildContext context) {
    final settings = widget.appState.settings;
    final colors = widget.themeController.colors;
    final season = widget.atmosphere.season;
    final daily = EventsAndChallengesData.todaysChallenge;
    final isDailyDone = widget.appState.isTodayChallengeCompleted;
    final items = ColoringPages.forCategory(_selectedCategory);

    return AnimatedBuilder(
      animation: widget.canvasController,
      builder: (context, _) {
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 92),
          children: [
            // Screen A Header: BrushHaven wordmark + seasonal badge + surface cycler + profile
            AtelierHeaderBar(
              appState: widget.appState,
              themeController: widget.themeController,
              atmosphere: widget.atmosphere,
              onOpenAccount: () => widget.onSwitchTab(5),
            ),
            const SizedBox(height: 16),

            // Seasonal Mascot Hero Card (automatic calendar season)
            SeasonalMascotHeroCard(
              atmosphere: widget.atmosphere,
              colors: colors,
              onStartFeatured: () {
                final pageIdx = ColoringPages.indexById(season.featuredPageId);
                final seasonalKit = PalettesData.seasonalKitFor(season);
                widget.onOpenStudio(
                  pageIndex: pageIdx,
                  sourceTag: 'seasonal_${season.name}',
                  initialSwatch: seasonalKit.swatches[2],
                );
              },
            ),
            const SizedBox(height: 20),

            // "My Works" Horizontal Quick-Resume Strip
            Row(
              children: [
                Expanded(
                  child: Text(
                    'My Works',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: colors.textPrimary,
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => widget.onSwitchTab(4),
                  child: Text(
                    'All Saved (${widget.appState.gallery.length})',
                    style: TextStyle(
                      color: colors.accent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            MyWorksStrip(
              appState: widget.appState,
              canvasController: widget.canvasController,
              deskColors: colors,
              onResumePage: (pageIndex) => openArtworkWithProPreview(
                context: context,
                pageIndex: pageIndex,
                deskColors: colors,
                isProUnlocked: settings.isProUnlocked,
                onLaunchStudio: (idx) => widget.onOpenStudio(pageIndex: idx),
              ),
              onTapSavedArtwork: (_) => widget.onSwitchTab(4),
            ),
            const SizedBox(height: 16),

            // Storybooks Carousel
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Coloring Storybooks (${StoriesData.all.length})',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: colors.textPrimary,
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => widget.onSwitchTab(1),
                  child: Text(
                    'All Stories',
                    style: TextStyle(
                      color: colors.accent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(
              height: 124,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: StoriesData.all.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (_, idx) {
                  final book = StoriesData.all[idx];
                  return Material(
                    color: colors.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: colors.border),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => widget.onSwitchTab(1),
                      child: SizedBox(
                        width: 215,
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.asset(
                                  book.coverInspoAssetPath,
                                  width: 74,
                                  height: 100,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      book.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w800,
                                        color: colors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${book.chapters.length} Scenes • Inspo',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                        color: book.accentColor,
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
                },
              ),
            ),
            const SizedBox(height: 16),

            // Daily Prompt Banner
            Material(
              color: colors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: BorderSide(color: colors.border),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => widget.onOpenStudio(
                  pageIndex: daily.pageIndex,
                  sourceTag: 'daily',
                  challengeMode: true,
                  initialSwatch: daily.suggestedSwatches.first,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: colors.accent.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          isDailyDone
                              ? Icons.verified_rounded
                              : Icons.local_fire_department_rounded,
                          color: colors.accent,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Daily Prompt • ${daily.title}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                color: colors.textPrimary,
                              ),
                            ),
                            Text(
                              isDailyDone
                                  ? 'Completed today! Tap to paint a new variation.'
                                  : daily.prompt,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                color: colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: colors.textSecondary,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Artwork Grid Header + Category Chips
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Curated Library (${items.length})',
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: colors.textPrimary,
                    letterSpacing: -0.2,
                  ),
                ),
                if (settings.isProUnlocked)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF59E0B).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      'PRO UNLOCKED',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFFD97706),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 36,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: const Text('All'),
                      selected: _selectedCategory == null,
                      showCheckmark: false,
                      selectedColor: colors.accent,
                      backgroundColor: colors.surface,
                      side: BorderSide(
                        color: _selectedCategory == null
                            ? colors.accent
                            : colors.border,
                      ),
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: _selectedCategory == null
                            ? Colors.white
                            : colors.textSecondary,
                      ),
                      onSelected: (_) =>
                          setState(() => _selectedCategory = null),
                    ),
                  ),
                  for (final cat in ColoringPageCategory.values)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        avatar: Icon(
                          cat.isSeasonal ? season.icon : cat.icon,
                          size: 15,
                          color: _selectedCategory == cat
                              ? Colors.white
                              : colors.textSecondary,
                        ),
                        label: Text(cat.displayLabel(season)),
                        selected: _selectedCategory == cat,
                        showCheckmark: false,
                        selectedColor: colors.accent,
                        backgroundColor: colors.surface,
                        side: BorderSide(
                          color: _selectedCategory == cat
                              ? colors.accent
                              : colors.border,
                        ),
                        labelStyle: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: _selectedCategory == cat
                              ? Colors.white
                              : colors.textSecondary,
                        ),
                        onSelected: (_) =>
                            setState(() => _selectedCategory = cat),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // 2-Column Artwork Grid
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.78,
              ),
              itemCount: items.length,
              itemBuilder: (_, idx) {
                final (pageIdx, page) = items[idx];
                return ArtworkGridCard(
                  page: page,
                  deskColors: colors,
                  isProUnlocked: settings.isProUnlocked,
                  hasProgress: widget.canvasController.hasProgressForPage(pageIdx),
                  onTap: () => openArtworkWithProPreview(
                    context: context,
                    pageIndex: pageIdx,
                    deskColors: colors,
                    isProUnlocked: settings.isProUnlocked,
                    onLaunchStudio: (pIdx) =>
                        widget.onOpenStudio(pageIndex: pIdx),
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}
