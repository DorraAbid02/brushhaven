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
import '../widgets/saved_artwork_image.dart';
import '../widgets/workspace/atelier_header_bar.dart';

class GalleryTab extends StatefulWidget {
  const GalleryTab({
    super.key,
    required this.appState,
    required this.themeController,
    required this.atmosphere,
    required this.onOpenPageInStudio,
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
  final VoidCallback? onOpenAccount;
  final VoidCallback? onSwitchToStore;
  final ScrollController? scrollController;

  @override
  State<GalleryTab> createState() => _GalleryTabState();
}

class _GalleryTabState extends State<GalleryTab> {
  bool _showMyLibrary = true;
  String _libraryFilter = 'all'; // 'all', 'purchased', 'bookmarked'
  String _savedFilter = 'all';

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
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: colors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.pageTitle,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(ctx),
                    icon: Icon(Icons.close_rounded, color: colors.textSecondary),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  height: 300,
                  child: buildSavedArtworkImage(
                    imagePath: item.imagePath,
                    memoryBytes:
                        widget.appState.getInMemoryArtworkBytes(item.id),
                    fit: BoxFit.contain,
                    fallbackBuilder: (_) => Container(
                      height: 200,
                      color: colors.surfaceMuted,
                      alignment: Alignment.center,
                      child: Text(
                        'Image preview unavailable',
                        style: TextStyle(color: colors.textSecondary),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.end,
                children: [
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      _exportSavedItem(item, share: false);
                    },
                    icon: const Icon(Icons.download_rounded, size: 17),
                    label: Text(AppStrings.current.phoneGalleryBtn),
                  ),
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      _exportSavedItem(item, share: true);
                    },
                    icon: const Icon(Icons.share_rounded, size: 17),
                    label: Text(AppStrings.current.send),
                  ),
                  OutlinedButton.icon(
                    onPressed: () {
                      widget.canvasController?.resetPageToBlank(item.pageIndex);
                      Navigator.pop(ctx);
                      widget.onOpenPageInStudio(item.pageIndex);
                    },
                    icon: const Icon(Icons.refresh_rounded, size: 17),
                    label: Text(AppStrings.current.colorFreshBtn),
                  ),
                  FilledButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      widget.onOpenPageInStudio(item.pageIndex);
                    },
                    style: FilledButton.styleFrom(backgroundColor: colors.accent),
                    icon: const Icon(Icons.brush_rounded, size: 18),
                    label: Text(AppStrings.current.openStudioBtn),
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

  @override
  Widget build(BuildContext context) {
    final colors = widget.themeController.colors;
    final allOwnedCount = ColoringPages.libraryPages
        .where((p) => widget.appState.isPageInLibrary(p))
        .length;
    final libraryItems = _buildPersonalLibraryPages();

    final filteredSaved = widget.appState.gallery.where((g) {
      if (_savedFilter == 'favorites') return g.isFavorite;
      if (_savedFilter == 'challenges') return g.sourceTag == 'daily';
      return true;
    }).toList();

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
                          '${AppStrings.current.myWorksTab} (${widget.appState.gallery.length})',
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
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                for (final (key, label) in const [
                  ('all', 'All'),
                  ('favorites', 'Favorites'),
                  ('challenges', 'Daily'),
                ])
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: ChoiceChip(
                      label: Text(label),
                      selected: _savedFilter == key,
                      showCheckmark: false,
                      selectedColor: colors.accent,
                      backgroundColor: colors.surface,
                      side: BorderSide(
                        color:
                            _savedFilter == key ? colors.accent : colors.border,
                      ),
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: _savedFilter == key
                            ? Colors.white
                            : colors.textSecondary,
                      ),
                      onSelected: (_) => setState(() => _savedFilter = key),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: filteredSaved.isEmpty
                ? Center(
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
                            'No saved artworks yet',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: colors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Color a page in Studio and tap Save / Export to save it to My Works while keeping your original in My Library.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: colors.textSecondary,
                            ),
                          ),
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
                      childAspectRatio: 0.74,
                    ),
                    itemCount: filteredSaved.length,
                    itemBuilder: (_, idx) {
                      final item = filteredSaved[idx];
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
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: ColoredBox(
                                      color: Colors.white,
                                      child: SizedBox.expand(
                                        child: buildSavedArtworkImage(
                                          imagePath: item.imagePath,
                                          memoryBytes: widget.appState
                                              .getInMemoryArtworkBytes(item.id),
                                          fit: BoxFit.contain,
                                          fallbackBuilder: (_) => ColoredBox(
                                            color: colors.surfaceMuted,
                                            child: Icon(
                                              Icons.broken_image_outlined,
                                              color: colors.textSecondary,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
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
                                      onTap: () => widget.appState
                                          .toggleFavoriteArtwork(item.id),
                                      child: Icon(
                                        item.isFavorite
                                            ? Icons.star_rounded
                                            : Icons.star_border_rounded,
                                        size: 20,
                                        color: item.isFavorite
                                            ? const Color(0xFFF59E0B)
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
                    },
                  ),
          ),
        ],
      ],
    );
  }
}
