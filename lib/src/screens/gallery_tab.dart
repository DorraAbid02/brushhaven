import 'package:material_ui/material_ui.dart';
import '../data/coloring_pages.dart';
import '../engine/app_state_controller.dart';
import '../engine/canvas_controller.dart';
import '../models/app_models.dart';
import '../theme/app_theme.dart';
import '../theme/seasonal_atmosphere.dart';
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
  });

  final AppStateController appState;
  final AppThemeController themeController;
  final SeasonalAtmosphereProvider atmosphere;
  final ColoringCanvasController? canvasController;
  final ValueChanged<int> onOpenPageInStudio;
  final VoidCallback? onOpenAccount;

  @override
  State<GalleryTab> createState() => _GalleryTabState();
}

class _GalleryTabState extends State<GalleryTab> {
  bool _showCatalog = true;
  ColoringPageCategory? _selectedCategory;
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
          'Delete artwork?',
          style: TextStyle(color: colors.textPrimary),
        ),
        content: Text(
          'Remove "${item.pageTitle}" from your saved Gallery?',
          style: TextStyle(color: colors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (yes == true) {
      await widget.appState.deleteArtwork(item.id);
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
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  FilledButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      widget.onOpenPageInStudio(item.pageIndex);
                    },
                    style: FilledButton.styleFrom(backgroundColor: colors.accent),
                    icon: const Icon(Icons.brush_rounded, size: 18),
                    label: const Text('Open in Studio'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = widget.appState.settings;
    final colors = widget.themeController.colors;
    final season = widget.atmosphere.season;
    final catalogItems = ColoringPages.forCategory(_selectedCategory);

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
                sectionTitle: 'Gallery',
                onOpenAccount: widget.onOpenAccount,
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<bool>(
                  segments: [
                    ButtonSegment<bool>(
                      value: true,
                      label: Text('Library (${ColoringPages.libraryPages.length})'),
                      icon: const Icon(Icons.auto_stories_rounded, size: 18),
                    ),
                    ButtonSegment<bool>(
                      value: false,
                      label: Text('My Works (${widget.appState.gallery.length})'),
                      icon: const Icon(Icons.photo_library_rounded, size: 18),
                    ),
                  ],
                  selected: {_showCatalog},
                  onSelectionChanged: (s) =>
                      setState(() => _showCatalog = s.first),
                ),
              ),
            ],
          ),
        ),
        if (_showCatalog) ...[
          if (widget.canvasController != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 2, 16, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'My Works',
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
                      isProUnlocked: settings.isProUnlocked,
                      onLaunchStudio: widget.onOpenPageInStudio,
                    ),
                    onTapSavedArtwork: (art) => _openPreview(art, colors),
                  ),
                ],
              ),
            ),
          SizedBox(
            height: 38,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 14),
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
          const SizedBox(height: 10),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(16, 2, 16, 24),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.78,
              ),
              itemCount: catalogItems.length,
              itemBuilder: (_, idx) {
                final (pageIdx, page) = catalogItems[idx];
                return ArtworkGridCard(
                  page: page,
                  deskColors: colors,
                  isProUnlocked: settings.isProUnlocked,
                  hasProgress:
                      widget.canvasController?.hasProgressForPage(pageIdx) ??
                          false,
                  onTap: () => openArtworkWithProPreview(
                    context: context,
                    pageIndex: pageIdx,
                    deskColors: colors,
                    isProUnlocked: settings.isProUnlocked,
                    onLaunchStudio: widget.onOpenPageInStudio,
                  ),
                );
              },
            ),
          ),
        ] else ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                for (final (key, label) in const [
                  ('all', 'All'),
                  ('favorites', 'Favorites'),
                  ('challenges', 'Daily'),
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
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
                          Icon(
                            Icons.photo_library_outlined,
                            size: 48,
                            color: colors.textSecondary,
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
                            'Color a page in Studio and tap Save / Export to build your collection.',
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
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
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
                      return Material(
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
                      );
                    },
                  ),
          ),
        ],
      ],
    );
  }
}
