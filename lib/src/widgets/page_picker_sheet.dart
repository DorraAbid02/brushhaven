import 'package:material_ui/material_ui.dart';
import '../data/coloring_pages.dart';
import '../theme/art_desk_theme.dart';
import 'page_thumbnail.dart';

class PagePickerSheet extends StatefulWidget {
  const PagePickerSheet({
    super.key,
    required this.currentIndex,
    required this.onSelectPage,
    this.deskColors,
    this.isProUnlocked = false,
  });

  final int currentIndex;
  final ValueChanged<int> onSelectPage;
  final ArtDeskColors? deskColors;
  final bool isProUnlocked;

  @override
  State<PagePickerSheet> createState() => _PagePickerSheetState();
}

class _PagePickerSheetState extends State<PagePickerSheet> {
  ColoringPageCategory? _selectedCategory;

  @override
  Widget build(BuildContext context) {
    final season = SeasonalAtmosphereProvider.resolveCurrentSeason();
    final items = ColoringPages.forCategory(_selectedCategory);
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

              // Category filter strip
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
                        padding: const EdgeInsets.only(right: 6),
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
                    childAspectRatio: 0.78,
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, pos) {
                    final (pageIdx, page) = items[pos];
                    final isSelected = pageIdx == widget.currentIndex;

                    return InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () {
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
                                  if (page.isPro && !widget.isProUnlocked)
                                    Positioned(
                                      top: 6,
                                      right: 6,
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
                                        child: const Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.workspace_premium_rounded,
                                              size: 11,
                                              color: Colors.white,
                                            ),
                                            SizedBox(width: 2),
                                            Text(
                                              'PRO',
                                              style: TextStyle(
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
