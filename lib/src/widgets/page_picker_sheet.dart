import 'package:material_ui/material_ui.dart';
import '../data/coloring_pages.dart';
import '../engine/app_state_controller.dart';
import '../theme/art_desk_theme.dart';
import 'gallery/artwork_grid_card.dart';
import 'page_thumbnail.dart';

class PagePickerSheet extends StatefulWidget {
  const PagePickerSheet({
    super.key,
    required this.currentIndex,
    required this.onSelectPage,
    this.deskColors,
    this.isProUnlocked = false,
    this.appState,
  });

  final int currentIndex;
  final ValueChanged<int> onSelectPage;
  final ArtDeskColors? deskColors;
  final bool isProUnlocked;
  final AppStateController? appState;

  @override
  State<PagePickerSheet> createState() => _PagePickerSheetState();
}

class _PagePickerSheetState extends State<PagePickerSheet> {
  ColoringPageCategory? _selectedCategory;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final season = SeasonalAtmosphereProvider.resolveCurrentSeason();
    final items = ColoringPages.searchAndFilter(
      category: _selectedCategory,
      query: _searchQuery,
      season: season,
    );
    final colors = widget.deskColors ??
        AppThemeColors.from(
          surfaceTheme: Theme.of(context).brightness == Brightness.dark
              ? SurfaceTheme.obsidianPro
              : SurfaceTheme.atelierLight,
          season: season,
        );

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.78,
      minChildSize: 0.45,
      maxChildSize: 0.92,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border(top: BorderSide(color: colors.border)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: colors.border,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 12, 10, 8),
                child: Row(
                  children: [
                    Icon(Icons.auto_stories_rounded, color: colors.accent),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Coloring Pages (${ColoringPages.libraryPages.length})',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close_rounded, color: colors.textSecondary),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: TextField(
                  key: const ValueKey('input_picker_search'),
                  controller: _searchController,
                  onChanged: (v) => setState(() => _searchQuery = v),
                  style: TextStyle(
                    fontSize: 13,
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    filled: true,
                    fillColor: colors.surfaceMuted,
                    hintText: 'Search anime, gacha, portrait, stickers...',
                    hintStyle: TextStyle(fontSize: 12, color: colors.textSecondary),
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      size: 18,
                      color: colors.textSecondary,
                    ),
                    suffixIcon: _searchQuery.isEmpty
                        ? null
                        : IconButton(
                            key: const ValueKey('btn_picker_search_clear'),
                            icon: Icon(
                              Icons.close_rounded,
                              size: 17,
                              color: colors.textSecondary,
                            ),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: colors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: colors.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: colors.accent, width: 1.5),
                    ),
                  ),
                ),
              ),

              // Category filter strip
              SizedBox(
                height: 38,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  children: [
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 6),
                      child: ChoiceChip(
                        label: const Text('All'),
                        selected: _selectedCategory == null,
                        showCheckmark: false,
                        selectedColor: colors.accent,
                        backgroundColor: colors.surfaceMuted,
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
                    ...ColoringPageCategory.values.map((cat) {
                      final sel = _selectedCategory == cat;
                      return Padding(
                        padding: const EdgeInsetsDirectional.only(end: 6),
                        child: ChoiceChip(
                          avatar: Icon(
                            cat.isSeasonal ? season.icon : cat.icon,
                            size: 15,
                            color: sel ? Colors.white : colors.textSecondary,
                          ),
                          label: Text(cat.displayLabel(season)),
                          selected: sel,
                          showCheckmark: false,
                          selectedColor: colors.accent,
                          backgroundColor: colors.surfaceMuted,
                          side: BorderSide(
                            color: sel ? colors.accent : colors.border,
                          ),
                          labelStyle: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: sel ? Colors.white : colors.textSecondary,
                          ),
                          onSelected: (_) =>
                              setState(() => _selectedCategory = cat),
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: GridView.builder(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.75,
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, pos) {
                    final (pageIdx, page) = items[pos];
                    final isSelected = pageIdx == widget.currentIndex;
                    final isOwned = !page.isPro ||
                        widget.isProUnlocked ||
                        (widget.appState?.isPagePurchased(page) ?? false);

                    return RepaintBoundary(
                      child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () {
                        if (!isOwned) {
                          Navigator.pop(context);
                          openArtworkWithProPreview(
                            context: context,
                            pageIndex: pageIdx,
                            deskColors: colors,
                            isProUnlocked: widget.isProUnlocked,
                            appState: widget.appState,
                            onLaunchStudio: widget.onSelectPage,
                          );
                          return;
                        }
                        widget.onSelectPage(pageIdx);
                        Navigator.pop(context);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? colors.accent.withValues(alpha: 0.1)
                              : colors.surfaceMuted,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: isSelected ? colors.accent : colors.border,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: ColoredBox(
                                      color: Colors.white,
                                      child: Padding(
                                        padding: const EdgeInsets.all(6),
                                        child: ColoringPageThumbnail(page: page),
                                      ),
                                    ),
                                  ),
                                  if (!isOwned)
                                    PositionedDirectional(
                                      top: 6,
                                      end: 6,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF59E0B),
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.workspace_premium_rounded,
                                              size: 11,
                                              color: Colors.white,
                                            ),
                                            const SizedBox(width: 2),
                                            Text(
                                              page.storeBadgeLabel,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 9,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              page.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: isSelected
                                    ? colors.accent
                                    : colors.textPrimary,
                              ),
                            ),
                            Text(
                              page.subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10.5,
                                color: colors.textSecondary,
                              ),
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
          ),
        );
      },
    );
  }
}
