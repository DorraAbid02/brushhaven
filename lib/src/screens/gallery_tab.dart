import 'package:material_ui/material_ui.dart';
import '../data/coloring_pages.dart';
import '../engine/app_state_controller.dart';
import '../engine/canvas_controller.dart';
import '../l10n/app_strings.dart';
import '../models/app_models.dart';
import '../theme/app_theme.dart';
import '../theme/seasonal_atmosphere.dart';
import '../utils/platform_storage.dart';
import '../widgets/gallery/artwork_grid_card.dart';
import '../widgets/page_thumbnail.dart';
import '../widgets/workspace/atelier_header_bar.dart';

class GalleryTab extends StatefulWidget {
  const GalleryTab({
    super.key,
    required this.appState,
    required this.themeController,
    required this.atmosphere,
    required this.onOpenPageInStudio,
    this.onOpenSavedArtworkInStudio,
    this.canvasController,
    this.onOpenAccount,
    this.onSwitchToStore,
    this.scrollController,
  });

  final AppStateController appState;
  final AppThemeController themeController;
  final SeasonalAtmosphereProvider atmosphere;
  final ColoringCanvasController? canvasController;
  final ValueChanged<int> onOpenPageInStudio;
  final ValueChanged<GalleryArtwork>? onOpenSavedArtworkInStudio;
  final VoidCallback? onOpenAccount;
  final VoidCallback? onSwitchToStore;
  final ScrollController? scrollController;

  @override
  State<GalleryTab> createState() => _GalleryTabState();
}

class _GalleryTabState extends State<GalleryTab> {
  bool _showMyLibrary = true;
  String _libraryFilter = 'all'; // 'all', 'purchased', 'bookmarked'
  String _savedFilter = 'colored'; // 'colored', 'templates', 'favorites'

  Future<void> _confirmDelete(
    GalleryArtwork item,
    AppThemeColors colors,
  ) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: colors.surface,
        title: Text(
          AppStrings.current.deleteArtworkTitle,
          style: TextStyle(color: colors.textPrimary),
        ),
        content: Text(
          AppStrings.current.deleteArtworkConfirm(item.pageTitle),
          style: TextStyle(color: colors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(AppStrings.current.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
            ),
            child: Text(AppStrings.current.delete),
          ),
        ],
      ),
    );
    if (yes == true) {
      await widget.appState.deleteArtwork(item.id);
    }
  }

  Future<void> _exportSavedItem(
    GalleryArtwork item, {
    required bool share,
  }) async {
    final bytes = widget.appState.getInMemoryArtworkBytes(item.id) ??
        await readSavedArtworkFileBytes(item.imagePath);
    if (bytes == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('Artwork file unavailable for export.'),
        ),
      );
      return;
    }
    final safeName = item.pageTitle
        .replaceAll(RegExp(r'[^a-zA-Z0-9_-]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    final fileName =
        '${safeName.isEmpty ? 'BrushHaven_Art' : safeName}_${item.id}.png';
    final ok = share
        ? await shareArtworkImage(
            pngBytes: bytes,
            fileName: fileName,
            title: item.pageTitle,
          )
        : await saveImageToPhoneGallery(
            pngBytes: bytes,
            fileName: fileName,
          );
    if (!mounted) return;
    if (!share || !ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(
            share
                ? 'Share dialog is unavailable on this device.'
                : (ok
                    ? 'Saved "${item.pageTitle}" to your Phone Gallery!'
                    : 'Could not save to Phone Gallery on this device.'),
          ),
        ),
      );
    }
  }

  void _openPreview(GalleryArtwork item, AppThemeColors colors) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 22),
          child: Column(
            key: const ValueKey('sheet_my_work_preview'),
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.border,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.pageTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Material(
                    color: colors.surfaceMuted,
                    shape: CircleBorder(side: BorderSide(color: colors.border)),
                    clipBehavior: Clip.antiAlias,
                    child: IconButton(
                      key: const ValueKey('btn_work_preview_close'),
                      onPressed: () => Navigator.pop(ctx),
                      visualDensity: VisualDensity.compact,
                      icon: Icon(
                        Icons.close_rounded,
                        size: 20,
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 270,
                width: double.infinity,
                child: SavedWorkCanvasPreview(
                  item: item,
                  memoryBytes:
                      widget.appState.getInMemoryArtworkBytes(item.id),
                  cacheWidth: 720,
                  borderRadius: 16,
                  fallbackBuilder: (_) => Container(
                    color: colors.surfaceMuted,
                    alignment: Alignment.center,
                    child: Text(
                      'Image preview unavailable',
                      style: TextStyle(color: colors.textSecondary),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton.icon(
                  key: const ValueKey('btn_work_preview_open_studio'),
                  onPressed: () {
                    Navigator.pop(ctx);
                    if (widget.onOpenSavedArtworkInStudio != null) {
                      widget.onOpenSavedArtworkInStudio!(item);
                    } else {
                      widget.onOpenPageInStudio(item.pageIndex);
                    }
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.accent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.brush_rounded, size: 19),
                  label: Text(
                    AppStrings.current.openStudioBtn,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _WorkPreviewActionTile(
                      key: const ValueKey('btn_work_preview_download'),
                      icon: Icons.download_rounded,
                      label: AppStrings.current.phoneGalleryBtn,
                      colors: colors,
                      onTap: () {
                        Navigator.pop(ctx);
                        _exportSavedItem(item, share: false);
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _WorkPreviewActionTile(
                      key: const ValueKey('btn_work_preview_send'),
                      icon: Icons.share_rounded,
                      label: AppStrings.current.send,
                      colors: colors,
                      onTap: () {
                        Navigator.pop(ctx);
                        _exportSavedItem(item, share: true);
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _WorkPreviewActionTile(
                      key: const ValueKey('btn_work_preview_fresh'),
                      icon: Icons.refresh_rounded,
                      label: AppStrings.current.colorFreshBtn,
                      colors: colors,
                      onTap: () {
                        final resolvedIdx = ColoringPages.resolvePageIndex(
                          pageId: item.pageId,
                          pageTitle: item.pageTitle,
                          fallbackIndex: item.pageIndex,
                        );
                        widget.canvasController?.resetPageToBlank(resolvedIdx);
                        Navigator.pop(ctx);
                        widget.onOpenPageInStudio(resolvedIdx);
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<(int index, ColoringPageDef page)> _buildPersonalLibraryPages() {
    final out = <(int, ColoringPageDef)>[];
    for (int i = 0; i < ColoringPages.all.length; i++) {
      final page = ColoringPages.all[i];
      if (page.isBlankCanvas) continue;
      if (page.isStoryScene && page.isPro) continue;
      final isPurchased =
          page.isPro && widget.appState.isPagePurchased(page);
      final isBookmarked =
          !page.isPro && widget.appState.isPageBookmarked(page.id);

      if (_libraryFilter == 'purchased' && !isPurchased) continue;
      if (_libraryFilter == 'bookmarked' && !isBookmarked) continue;
      if (!isPurchased && !isBookmarked) continue;

      out.add((i, page));
    }
    return out;
  }

  Future<void> _removeBookmark(String pageId, String title) async {
    await widget.appState.toggleBookmarkPage(pageId);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
          content: Text('Removed "$title" from your Gallery Library'),
        ),
      );
  }

  List<(int index, ColoringPageDef page)> _buildTemplateEntries(
    List<GalleryArtwork> coloredWorks,
  ) {
    final seenIds = <String>{};
    final out = <(int, ColoringPageDef)>[];
    // Strictly show the virgin uncolored outlines of artworks colored & saved in My Works
    for (final art in coloredWorks) {
      final resolvedIdx = ColoringPages.resolvePageIndex(
        pageId: art.pageId,
        pageTitle: art.pageTitle,
        fallbackIndex: art.pageIndex,
      );
      final page = ColoringPages.all[resolvedIdx];
      if (page.isBlankCanvas) continue;
      if (seenIds.add(page.id)) {
        out.add((resolvedIdx, page));
      }
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final colors = widget.themeController.colors;
    final allOwnedCount = ColoringPages.libraryPages
        .where((p) => widget.appState.isPageInLibrary(p))
        .length;
    final libraryItems = _buildPersonalLibraryPages();

    final coloredWorks =
        widget.appState.gallery.where((g) => g.isColoredWork).toList();
    final templateEntries = _buildTemplateEntries(coloredWorks);
    final favoriteWorks = coloredWorks.where((g) => g.isFavorite).toList();
    final favoriteTemplates = templateEntries
        .where((t) => widget.appState.isTemplateFavorited(t.$2.id))
        .toList();
    final favoriteTotalCount = favoriteWorks.length + favoriteTemplates.length;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AtelierHeaderBar(
                appState: widget.appState,
                themeController: widget.themeController,
                atmosphere: widget.atmosphere,
                sectionTitle: AppStrings.current.myGalleryTitle,
                onOpenAccount: widget.onOpenAccount,
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<bool>(
                  segments: [
                    ButtonSegment<bool>(
                      value: true,
                      label: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '${AppStrings.current.myLibraryTab} ($allOwnedCount)',
                          maxLines: 1,
                          softWrap: false,
                        ),
                      ),
                      icon: const Icon(Icons.bookmarks_rounded, size: 17),
                    ),
                    ButtonSegment<bool>(
                      value: false,
                      label: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '${AppStrings.current.myWorksTab} (${coloredWorks.length})',
                          maxLines: 1,
                          softWrap: false,
                        ),
                      ),
                      icon: const Icon(Icons.photo_library_rounded, size: 17),
                    ),
                  ],
                  selected: {_showMyLibrary},
                  onSelectionChanged: (s) =>
                      setState(() => _showMyLibrary = s.first),
                ),
              ),
            ],
          ),
        ),
        if (_showMyLibrary) ...[
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                for (final (key, label) in [
                  ('all', AppStrings.current.filterAll),
                  ('purchased', AppStrings.current.filterPurchased),
                  ('bookmarked', AppStrings.current.filterBookmarked),
                ])
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: ChoiceChip(
                      key: ValueKey('gallery_lib_filter_$key'),
                      label: Text(label),
                      selected: _libraryFilter == key,
                      showCheckmark: false,
                      selectedColor: colors.accent,
                      backgroundColor: colors.surface,
                      side: BorderSide(
                        color:
                            _libraryFilter == key ? colors.accent : colors.border,
                      ),
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: _libraryFilter == key
                            ? Colors.white
                            : colors.textSecondary,
                      ),
                      onSelected: (_) => setState(() => _libraryFilter = key),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: libraryItems.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Image.asset(
                            'assets/stickers/christmas_colored/elf.png',
                            width: 78,
                            height: 78,
                            cacheWidth: 220,
                            fit: BoxFit.contain,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            _libraryFilter == 'purchased'
                                ? AppStrings.current.emptyPurchased
                                : _libraryFilter == 'bookmarked'
                                    ? AppStrings.current.emptyBookmarked
                                    : AppStrings.current.emptyLibrary,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: colors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            AppStrings.current.emptyLibraryBody,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: colors.textSecondary,
                              height: 1.35,
                            ),
                          ),
                          if (widget.onSwitchToStore != null) ...[
                            const SizedBox(height: 14),
                            FilledButton.icon(
                              onPressed: widget.onSwitchToStore,
                              style: FilledButton.styleFrom(
                                backgroundColor: colors.accent,
                              ),
                              icon: const Icon(Icons.storefront_rounded, size: 18),
                              label: Text(AppStrings.current.exploreStoreBtn),
                            ),
                          ],
                        ],
                      ),
                    ),
                  )
                : GridView.builder(
                    controller: widget.scrollController,
                    scrollCacheExtent: const ScrollCacheExtent.pixels(480),
                    physics: const BouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics(),
                    ),
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.75,
                    ),
                    itemCount: libraryItems.length,
                    itemBuilder: (_, idx) {
                      final (pageIdx, page) = libraryItems[idx];
                      final hasProgress =
                          widget.canvasController?.hasProgressForPage(pageIdx) ??
                              false;
                      return ArtworkGridCard(
                        page: page,
                        deskColors: colors,
                        isProUnlocked: widget.appState.hasMonthlySubscription,
                        isPurchased: widget.appState.isPagePurchased(page),
                        isBookmarked: widget.appState.isPageBookmarked(page.id),
                        onToggleBookmark: page.isFree
                            ? () => _removeBookmark(page.id, page.title)
                            : null,
                        hasProgress: hasProgress,
                        actionLabelOverride:
                            hasProgress ? 'Color / Fresh' : 'Color',
                        onTap: () => openArtworkWithProPreview(
                          context: context,
                          pageIndex: pageIdx,
                          deskColors: colors,
                          isProUnlocked: widget.appState.hasMonthlySubscription,
                          appState: widget.appState,
                          canvasController: widget.canvasController,
                          askFreshWhenInProgress: true,
                          onLaunchStudio: widget.onOpenPageInStudio,
                        ),
                      );
                    },
                  ),
          ),
        ] else ...[
          if (widget.canvasController != null &&
              widget.canvasController!.inProgressPageIndices.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 2, 16, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Active Canvases',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  MyWorksStrip(
                    appState: widget.appState,
                    canvasController: widget.canvasController!,
                    deskColors: colors,
                    onResumePage: (idx) => openArtworkWithProPreview(
                      context: context,
                      pageIndex: idx,
                      deskColors: colors,
                      isProUnlocked: widget.appState.hasMonthlySubscription,
                      appState: widget.appState,
                      canvasController: widget.canvasController,
                      onLaunchStudio: widget.onOpenPageInStudio,
                    ),
                    onTapSavedArtwork: (art) => _openPreview(art, colors),
                  ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                for (final (idx, entry) in [
                  ('colored', 'My Works (${coloredWorks.length})'),
                  ('templates', 'Templates (${templateEntries.length})'),
                  ('favorites', 'Favorites ($favoriteTotalCount)'),
                ].indexed) ...[
                  if (idx > 0) const SizedBox(width: 8),
                  Expanded(
                    child: Material(
                      key: ValueKey('works_chip_${entry.$1}'),
                      color: _savedFilter == entry.$1
                          ? colors.accent
                          : colors.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: _savedFilter == entry.$1
                              ? colors.accent
                              : colors.border,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => setState(() => _savedFilter = entry.$1),
                        child: SizedBox(
                          height: 36,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Center(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  entry.$2,
                                  maxLines: 1,
                                  softWrap: false,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: _savedFilter == entry.$1
                                        ? Colors.white
                                        : colors.textSecondary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _savedFilter == 'colored'
                ? _buildColoredWorksGrid(coloredWorks, colors)
                : _savedFilter == 'templates'
                    ? _buildTemplatesGrid(templateEntries, colors)
                    : _buildFavoritesGrid(
                        favoriteWorks,
                        favoriteTemplates,
                        colors,
                      ),
          ),
        ],
      ],
    );
  }

  Widget _buildEmptyWorksState(
    AppThemeColors colors, {
    required String title,
    required String subtitle,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/stickers/christmas_colored/teddy_bear.png',
              width: 78,
              height: 78,
              cacheWidth: 220,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5,
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildColoredWorksGrid(
    List<GalleryArtwork> works,
    AppThemeColors colors,
  ) {
    if (works.isEmpty) {
      return _buildEmptyWorksState(
        colors,
        title: 'No colored artworks yet',
        subtitle:
            'Color a picture in Studio and tap Save / Export or Save & Exit to keep it here.',
      );
    }
    return GridView.builder(
      controller: widget.scrollController,
      scrollCacheExtent: const ScrollCacheExtent.pixels(480),
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.74,
      ),
      itemCount: works.length,
      itemBuilder: (_, idx) => _buildColoredCard(works[idx], colors),
    );
  }

  Widget _buildTemplatesGrid(
    List<(int index, ColoringPageDef page)> templates,
    AppThemeColors colors,
  ) {
    if (templates.isEmpty) {
      return _buildEmptyWorksState(
        colors,
        title: 'No virgin templates yet',
        subtitle:
            'Start coloring a page or bookmark one from the Store to access its uncolored virgin outline here.',
      );
    }
    return GridView.builder(
      controller: widget.scrollController,
      scrollCacheExtent: const ScrollCacheExtent.pixels(480),
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.74,
      ),
      itemCount: templates.length,
      itemBuilder: (_, idx) =>
          _buildTemplateCard(templates[idx].$1, templates[idx].$2, colors),
    );
  }

  Widget _buildFavoritesGrid(
    List<GalleryArtwork> favoriteWorks,
    List<(int index, ColoringPageDef page)> favoriteTemplates,
    AppThemeColors colors,
  ) {
    final total = favoriteWorks.length + favoriteTemplates.length;
    if (total == 0) {
      return _buildEmptyWorksState(
        colors,
        title: 'No favorites bookmarked yet',
        subtitle:
            'Tap the bookmark icon on any colored artwork or virgin template in My Works to save it here.',
      );
    }
    return GridView.builder(
      controller: widget.scrollController,
      scrollCacheExtent: const ScrollCacheExtent.pixels(480),
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.74,
      ),
      itemCount: total,
      itemBuilder: (_, idx) {
        if (idx < favoriteWorks.length) {
          return _buildColoredCard(favoriteWorks[idx], colors, showTag: true);
        }
        final tmpl = favoriteTemplates[idx - favoriteWorks.length];
        return _buildTemplateCard(tmpl.$1, tmpl.$2, colors);
      },
    );
  }

  Widget _buildColoredCard(
    GalleryArtwork item,
    AppThemeColors colors, {
    bool showTag = false,
  }) {
    return RepaintBoundary(
      child: Material(
        color: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: colors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _openPreview(item, colors),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: SavedWorkCanvasPreview(
                          item: item,
                          memoryBytes: widget.appState
                              .getInMemoryArtworkBytes(item.id),
                          borderRadius: 10,
                          fallbackBuilder: (_) => ColoredBox(
                            color: colors.surfaceMuted,
                            child: Icon(
                              Icons.broken_image_outlined,
                              color: colors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                      if (showTag)
                        PositionedDirectional(
                          top: 6,
                          start: 6,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2.5,
                            ),
                            decoration: BoxDecoration(
                              color: colors.accent.withValues(alpha: 0.9),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'COLORED',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 8.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.pageTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    InkWell(
                      key: ValueKey('btn_fav_work_${item.id}'),
                      onTap: () => widget.appState.toggleFavoriteArtwork(item.id),
                      child: Icon(
                        item.isFavorite
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        size: 20,
                        color: item.isFavorite
                            ? colors.accent
                            : colors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 4),
                    InkWell(
                      onTap: () => _confirmDelete(item, colors),
                      child: Icon(
                        Icons.delete_outline_rounded,
                        size: 19,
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
    );
  }

  Widget _buildTemplateCard(
    int pageIndex,
    ColoringPageDef page,
    AppThemeColors colors,
  ) {
    final isFav = widget.appState.isTemplateFavorited(page.id);
    return RepaintBoundary(
      child: Material(
        color: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: colors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: ValueKey('template_card_${page.id}'),
          onTap: () {
            widget.canvasController?.resetPageToBlank(pageIndex);
            widget.onOpenPageInStudio(pageIndex);
          },
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: ColoringPageThumbnail(page: page),
                      ),
                      PositionedDirectional(
                        top: 6,
                        start: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2.5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.65),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'TEMPLATE',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 8.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        page.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    InkWell(
                      key: ValueKey('btn_fav_template_${page.id}'),
                      onTap: () =>
                          widget.appState.toggleFavoriteTemplate(page.id),
                      child: Icon(
                        isFav
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        size: 20,
                        color: isFav ? colors.accent : colors.textSecondary,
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
  }
}

class _WorkPreviewActionTile extends StatelessWidget {
  const _WorkPreviewActionTile({
    super.key,
    required this.icon,
    required this.label,
    required this.colors,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final AppThemeColors colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: colors.surfaceMuted,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: colors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 68,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 20, color: colors.textPrimary),
                const SizedBox(height: 5),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
