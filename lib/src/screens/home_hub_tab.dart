import 'package:material_ui/material_ui.dart';
import '../data/coloring_pages.dart';
import '../data/events_and_challenges_data.dart';
import '../data/stories_data.dart';
import '../engine/app_state_controller.dart';
import '../engine/canvas_controller.dart';
import '../l10n/app_strings.dart';
import '../models/coloring_models.dart';
import '../theme/app_theme.dart';
import '../theme/seasonal_atmosphere.dart';
import '../widgets/gallery/artwork_grid_card.dart';
import '../widgets/seasonal_mascots.dart';
import '../widgets/workspace/atelier_header_bar.dart';
import '../widgets/workspace/pro_unlock_sheet.dart';
import 'tools_try_cart_screen.dart';

class HomeHubTab extends StatefulWidget {
  const HomeHubTab({
    super.key,
    required this.appState,
    required this.canvasController,
    required this.themeController,
    required this.atmosphere,
    required this.onOpenStudio,
    required this.onSwitchTab,
    this.scrollController,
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
  final ScrollController? scrollController;

  @override
  State<HomeHubTab> createState() => _HomeHubTabState();
}

class _HomeHubTabState extends State<HomeHubTab> {
  ColoringPageCategory? _selectedCategory;
  String _storePriceFilter = 'all'; // 'all', 'free', 'paid'
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  List<(int, ColoringPageDef)>? _cachedItems;
  ColoringPageCategory? _cachedCategory;
  String? _cachedPriceFilter;
  String? _cachedQuery;
  AppSeason? _cachedSeason;

  List<(int, ColoringPageDef)> _filteredItems(AppSeason season) {
    if (_cachedItems != null &&
        _cachedCategory == _selectedCategory &&
        _cachedPriceFilter == _storePriceFilter &&
        _cachedQuery == _searchQuery &&
        _cachedSeason == season) {
      return _cachedItems!;
    }
    _cachedCategory = _selectedCategory;
    _cachedPriceFilter = _storePriceFilter;
    _cachedQuery = _searchQuery;
    _cachedSeason = season;
    _cachedItems = ColoringPages.searchAndFilter(
      category: _selectedCategory,
      priceFilter: _storePriceFilter,
      query: _searchQuery,
      season: season,
    );
    return _cachedItems!;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _toggleBookmark(String pageId, String title) async {
    final wasBookmarked = widget.appState.isPageBookmarked(pageId);
    await widget.appState.toggleBookmarkPage(pageId);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
          content: Text(
            wasBookmarked
                ? 'Removed "$title" from your Gallery Library'
                : 'Bookmarked "$title" to your Gallery Library',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final colors = widget.themeController.colors;
    final season = widget.atmosphere.season;
    final daily = EventsAndChallengesData.todaysChallenge;
    final isDailyDone = widget.appState.isTodayChallengeCompleted;
    final items = _filteredItems(season);

    return AnimatedBuilder(
      animation: Listenable.merge([widget.canvasController, widget.appState]),
      builder: (context, _) {
        return CustomScrollView(
          controller: widget.scrollController,
          scrollCacheExtent: const ScrollCacheExtent.pixels(480),
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Screen A Header: BrushHaven wordmark + seasonal badge + surface cycler + profile
                    AtelierHeaderBar(
                      appState: widget.appState,
                      themeController: widget.themeController,
                      atmosphere: widget.atmosphere,
                      onOpenAccount: () => widget.onSwitchTab(4),
                    ),
                    const SizedBox(height: 10),

                    // Clean editorial seasonal strip (outside the PRO hero card)
                    Container(
                      key: const ValueKey('home_season_edition_strip'),
                      child: Row(
                        children: [
                          Icon(
                            season.icon,
                            size: 14,
                            color: colors.accent,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              widget.atmosphere.editionBadgeText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: colors.textSecondary,
                                letterSpacing: 0.2,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Container(
                              height: 1,
                              color: colors.border.withValues(alpha: 0.8),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Seasonal Mascot Hero Card (automatic calendar season)
                    RepaintBoundary(
                      child: SeasonalMascotHeroCard(
                        atmosphere: widget.atmosphere,
                        colors: colors,
                        isProUnlocked: widget.appState.hasMonthlySubscription,
                        onUnlockPro: () => showMonthlyPlansWall(
                          context: context,
                          colors: colors,
                          appState: widget.appState,
                        ),
                        onStartFeatured: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => ToolsTryAndCartScreen(
                                appState: widget.appState,
                                colors: colors,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Storybooks Carousel
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${AppStrings.current.coloringStorybooksHeading} (${StoriesData.all.length})',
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
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(
                            AppStrings.current.filterAll,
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
                          return RepaintBoundary(
                            child: Material(
                              color: colors.surface,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                                side: BorderSide(color: colors.border),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                onTap: () => widget.onSwitchTab(1),
                                child: SizedBox(
                                  width: 224,
                                  child: Padding(
                                    padding: const EdgeInsets.all(10),
                                    child: Row(
                                      children: [
                                        ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(11),
                                          child: Image.asset(
                                            book.coverInspoAssetPath,
                                            width: 72,
                                            height: 96,
                                            cacheWidth: 240,
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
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
                                              const SizedBox(height: 5),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 7,
                                                  vertical: 2,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: book.accentColor
                                                      .withValues(alpha: 0.12),
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                child: Text(
                                                  '${book.chapters.length} ${AppStrings.current.scenesInspoBadge} • ${widget.appState.isStoryPackPurchased(book.id) ? 'Owned' : '€1.00'}',
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w700,
                                                    color: book.accentColor,
                                                  ),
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
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 14),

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
                                width: 46,
                                height: 46,
                                decoration: BoxDecoration(
                                  color: colors.accent.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                padding: const EdgeInsets.all(4),
                                child: Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    Positioned.fill(
                                      child: Image.asset(
                                        'assets/stickers/christmas_colored/jingle_bell.png',
                                        fit: BoxFit.contain,
                                        cacheWidth: 140,
                                      ),
                                    ),
                                    if (isDailyDone)
                                      Positioned(
                                        right: -4,
                                        bottom: -4,
                                        child: Container(
                                          decoration: const BoxDecoration(
                                            color: Color(0xFF059669),
                                            shape: BoxShape.circle,
                                          ),
                                          padding: const EdgeInsets.all(2),
                                          child: const Icon(
                                            Icons.check_rounded,
                                            size: 11,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${AppStrings.current.dailyPromptPrefix} • ${daily.title}',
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
                                          ? AppStrings.current.dailyPromptDoneSub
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
                    const SizedBox(height: 18),

                    // Artwork Store Header + Free/Paid & Category Chips
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '${AppStrings.current.coloringStoreHeading} (${items.length})',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: colors.textPrimary,
                              letterSpacing: -0.2,
                            ),
                          ),
                        ),
                        if (widget.appState.hasMonthlySubscription) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF59E0B)
                                  .withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              AppStrings.current.proUnlockedBadge,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFFD97706),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Search bar for quick filtering (e.g. anime, gacha, portrait, stickers, free)
                    TextField(
                      key: const ValueKey('input_store_search'),
                      controller: _searchController,
                      onChanged: (v) => setState(() => _searchQuery = v),
                      style: TextStyle(
                        fontSize: 13.5,
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                      decoration: InputDecoration(
                        isDense: true,
                        filled: true,
                        fillColor: colors.surface,
                        hintText: 'Search anime, gacha, portrait, stickers, free...',
                        hintStyle: TextStyle(
                          fontSize: 12.5,
                          color: colors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          size: 19,
                          color: colors.textSecondary,
                        ),
                        suffixIcon: _searchQuery.isEmpty
                            ? null
                            : IconButton(
                                key: const ValueKey('btn_store_search_clear'),
                                icon: Icon(
                                  Icons.close_rounded,
                                  size: 18,
                                  color: colors.textSecondary,
                                ),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _searchQuery = '');
                                },
                              ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: colors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: colors.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: colors.accent, width: 1.5),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final (key, label) in [
                            ('all', AppStrings.current.filterAllPics),
                            ('free', AppStrings.current.filterFree),
                            ('paid', AppStrings.current.filterPayToColor),
                          ])
                            Padding(
                              padding: const EdgeInsetsDirectional.only(end: 6),
                              child: ChoiceChip(
                                key: ValueKey('store_filter_$key'),
                                label: Text(label),
                                selected: _storePriceFilter == key,
                                showCheckmark: false,
                                visualDensity: VisualDensity.compact,
                                selectedColor:
                                    colors.accent.withValues(alpha: 0.16),
                                backgroundColor: colors.surface,
                                side: BorderSide(
                                  color: _storePriceFilter == key
                                      ? colors.accent
                                      : colors.border,
                                ),
                                labelStyle: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: _storePriceFilter == key
                                      ? colors.accent
                                      : colors.textSecondary,
                                ),
                                onSelected: (_) =>
                                    setState(() => _storePriceFilter = key),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 36,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: 6),
                            child: ChoiceChip(
                              label: Text(AppStrings.current.filterAll),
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
                              padding: const EdgeInsetsDirectional.only(end: 6),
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
                    if (_selectedCategory == ColoringPageCategory.stickers) ...[
                      Container(
                        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: colors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Image.asset(
                                  'assets/stickers/christmas_colored/santa.png',
                                  width: 24,
                                  height: 24,
                                  cacheWidth: 80,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    'Christmas Colored Reference',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                ),
                                Text(
                                  'Tap to color',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: colors.accent,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              height: 62,
                              child: ListView(
                                scrollDirection: Axis.horizontal,
                                children: [
                                  for (final (stickerId, thumbPath) in const [
                                    (
                                      'sticker_xmas_waving_santa',
                                      'assets/stickers/christmas_colored/santa.png'
                                    ),
                                    (
                                      'sticker_xmas_twinkle_reindeer',
                                      'assets/stickers/christmas_colored/reindeer.png'
                                    ),
                                    (
                                      'sticker_xmas_top_hat_snowman',
                                      'assets/stickers/christmas_colored/snowman.png'
                                    ),
                                    (
                                      'sticker_xmas_starry_tree',
                                      'assets/stickers/christmas_colored/tree.png'
                                    ),
                                    (
                                      'sticker_xmas_gingerbread_pal',
                                      'assets/stickers/christmas_colored/gingerbread.png'
                                    ),
                                    (
                                      'sticker_xmas_gift_elf',
                                      'assets/stickers/christmas_colored/elf.png'
                                    ),
                                    (
                                      'sticker_xmas_cocoa_mug',
                                      'assets/stickers/christmas_colored/cocoa_mug.png'
                                    ),
                                    (
                                      'sticker_xmas_jingle_bell',
                                      'assets/stickers/christmas_colored/jingle_bell.png'
                                    ),
                                    (
                                      'sticker_xmas_candy_bear',
                                      'assets/stickers/christmas_colored/teddy_bear.png'
                                    ),
                                    (
                                      'sticker_xmas_snowglobe_penguin',
                                      'assets/stickers/christmas_colored/penguin.png'
                                    ),
                                  ])
                                    Padding(
                                      padding: const EdgeInsetsDirectional.only(
                                        end: 8,
                                      ),
                                      child: GestureDetector(
                                        onTap: () => openArtworkWithProPreview(
                                          context: context,
                                          pageIndex: ColoringPages.indexById(
                                            stickerId,
                                          ),
                                          deskColors: colors,
                                          isProUnlocked: widget
                                              .appState.hasMonthlySubscription,
                                          appState: widget.appState,
                                          canvasController:
                                              widget.canvasController,
                                          onLaunchStudio: (pIdx) =>
                                              widget.onOpenStudio(
                                            pageIndex: pIdx,
                                          ),
                                        ),
                                        child: Container(
                                          width: 60,
                                          height: 60,
                                          padding: const EdgeInsets.all(4),
                                          decoration: BoxDecoration(
                                            color: colors.surfaceMuted,
                                            borderRadius:
                                                BorderRadius.circular(14),
                                            border: Border.all(
                                              color: colors.border,
                                            ),
                                          ),
                                          child: Image.asset(
                                            thumbPath,
                                            fit: BoxFit.contain,
                                            cacheWidth: 160,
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
                    ],
                  ],
                ),
              ),
            ),

            // Lazy 2-Column Store Grid (or clean empty state when search/filters match nothing)
            if (items.isEmpty)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
                sliver: SliverToBoxAdapter(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 28,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: colors.border),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.search_off_rounded,
                          size: 34,
                          color: colors.textSecondary,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'No matching artwork found',
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Try searching "anime", "gacha", "portrait", or reset filters.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            color: colors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton(
                          key: const ValueKey('btn_store_reset_filters'),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {
                              _searchQuery = '';
                              _selectedCategory = null;
                              _storePriceFilter = 'all';
                            });
                          },
                          child: const Text('Reset Filters'),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                sliver: SliverGrid.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.75,
                  ),
                  itemCount: items.length,
                  itemBuilder: (_, idx) {
                    final (pageIdx, page) = items[idx];
                    return ArtworkGridCard(
                      page: page,
                      deskColors: colors,
                      isProUnlocked: widget.appState.hasMonthlySubscription,
                      isPurchased: widget.appState.isPagePurchased(page),
                      isBookmarked: widget.appState.isPageBookmarked(page.id),
                      showFreeBadge: true,
                      onToggleBookmark: page.isFree
                          ? () => _toggleBookmark(page.id, page.title)
                          : null,
                      hasProgress:
                          widget.canvasController.hasProgressForPage(pageIdx),
                      onTap: () => openArtworkWithProPreview(
                        context: context,
                        pageIndex: pageIdx,
                        deskColors: colors,
                        isProUnlocked: widget.appState.hasMonthlySubscription,
                        appState: widget.appState,
                        canvasController: widget.canvasController,
                        onLaunchStudio: (pIdx) =>
                            widget.onOpenStudio(pageIndex: pIdx),
                      ),
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}
