import 'package:material_ui/material_ui.dart';
import '../data/coloring_pages.dart';
import '../data/stories_data.dart';
import '../engine/app_state_controller.dart';
import '../engine/canvas_controller.dart';
import '../models/coloring_models.dart';
import '../theme/app_theme.dart';
import '../theme/seasonal_atmosphere.dart';
import '../widgets/workspace/atelier_header_bar.dart';

class StoriesTab extends StatelessWidget {
  const StoriesTab({
    super.key,
    required this.appState,
    required this.canvasController,
    required this.themeController,
    required this.atmosphere,
    required this.onStartStoryChapter,
    this.onOpenAccount,
  });

  final AppStateController appState;
  final ColoringCanvasController canvasController;
  final AppThemeController themeController;
  final SeasonalAtmosphereProvider atmosphere;
  final void Function({
    required int pageIndex,
    required String sourceTag,
    required AppSwatch initialSwatch,
  }) onStartStoryChapter;
  final VoidCallback? onOpenAccount;

  void _openStoryBook(BuildContext context, StoryBookDef book) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _StoryBookDetailScreen(
          book: book,
          appState: appState,
          canvasController: canvasController,
          themeController: themeController,
          onStartChapter: (chapter) {
            final idx = ColoringPages.indexById(chapter.pageId);
            onStartStoryChapter(
              pageIndex: idx,
              sourceTag: 'story_${book.id}',
              initialSwatch: chapter.inspoColors.first,
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = themeController.colors;

    return AnimatedBuilder(
      animation: Listenable.merge([canvasController, appState]),
      builder: (context, _) {
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          children: [
            AtelierHeaderBar(
              appState: appState,
              themeController: themeController,
              atmosphere: atmosphere,
              sectionTitle: 'Coloring Stories',
              onOpenAccount: onOpenAccount,
            ),
            const SizedBox(height: 12),
            Text(
              'Interactive Storybooks',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Color each uncolored scene alongside its storyline, full-color Inspo artwork, and 20 colors picked from the original scene.',
              style: TextStyle(
                fontSize: 12.5,
                color: colors.textSecondary,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 14),
            for (final book in StoriesData.all) ...[
              _StoryBookCard(
                book: book,
                canvasController: canvasController,
                colors: colors,
                onTap: () => _openStoryBook(context, book),
              ),
              const SizedBox(height: 14),
            ],
          ],
        );
      },
    );
  }
}

class _StoryBookCard extends StatelessWidget {
  const _StoryBookCard({
    required this.book,
    required this.canvasController,
    required this.colors,
    required this.onTap,
  });

  final StoryBookDef book;
  final ColoringCanvasController canvasController;
  final AppThemeColors colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    int startedCount = 0;
    for (final ch in book.chapters) {
      final idx = ColoringPages.indexById(ch.pageId);
      if (canvasController.hasProgressForPage(idx)) {
        startedCount++;
      }
    }

    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: colors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  width: 96,
                  height: 124,
                  child: Image.asset(
                    book.coverInspoAssetPath,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: book.accentColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        book.subtitle,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: book.accentColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      book.title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      book.synopsis,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: colors.textSecondary,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          Text(
                            '$startedCount / ${book.chapters.length} colored',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: colors.textSecondary,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: colors.accent,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Read & Color',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(width: 4),
                                Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 14,
                                  color: Colors.white,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StoryBookDetailScreen extends StatelessWidget {
  const _StoryBookDetailScreen({
    required this.book,
    required this.appState,
    required this.canvasController,
    required this.themeController,
    required this.onStartChapter,
  });

  final StoryBookDef book;
  final AppStateController appState;
  final ColoringCanvasController canvasController;
  final AppThemeController themeController;
  final ValueChanged<StoryChapterDef> onStartChapter;

  @override
  Widget build(BuildContext context) {
    final colors = themeController.colors;

    return AnimatedBuilder(
      animation: Listenable.merge([canvasController, themeController]),
      builder: (context, _) {
        return Scaffold(
          backgroundColor: colors.background,
          appBar: AppBar(
            backgroundColor: colors.surface,
            surfaceTintColor: Colors.transparent,
            foregroundColor: colors.textPrimary,
            title: Text(
              book.title,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
            ),
          ),
          body: ListView.separated(
            padding: EdgeInsets.fromLTRB(
              16,
              14,
              16,
              28 + MediaQuery.viewPaddingOf(context).bottom,
            ),
            itemCount: book.chapters.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final ch = book.chapters[index];
              final pageIdx = ColoringPages.indexById(ch.pageId);
              final started = canvasController.hasProgressForPage(pageIdx);

              return Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: colors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Uncolored & Colored Inspo Dual Thumbnail
                        Column(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                width: 82,
                                height: 102,
                                color: Colors.white,
                                child: Image.asset(
                                  ch.uncoloredAssetPath,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: Image.asset(
                                    ch.coloredInspoAssetPath,
                                    width: 36,
                                    height: 44,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Inspo',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: colors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: book.accentColor
                                          .withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      'Scene ${ch.chapterNumber} of ${book.chapters.length}',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        color: book.accentColor,
                                      ),
                                    ),
                                  ),
                                  if (started) ...[
                                    const SizedBox(width: 6),
                                    Icon(
                                      Icons.check_circle_rounded,
                                      size: 14,
                                      color: colors.accent,
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 5),
                              Text(
                                ch.title,
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w800,
                                  color: colors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                ch.storyline,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: colors.textSecondary,
                                  height: 1.38,
                                ),
                              ),
                              const SizedBox(height: 8),
                              // Mini strip of 20 inspo colors
                              Wrap(
                                spacing: 4,
                                runSpacing: 4,
                                children: [
                                  for (final sw in ch.inspoColors)
                                    Container(
                                      width: 13,
                                      height: 13,
                                      decoration: BoxDecoration(
                                        color: sw.representativeColor,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: colors.border,
                                          width: 0.6,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              SizedBox(
                                width: double.infinity,
                                child: FilledButton.icon(
                                  onPressed: () {
                                    Navigator.pop(context);
                                    onStartChapter(ch);
                                  },
                                  style: FilledButton.styleFrom(
                                    backgroundColor: colors.accent,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 9,
                                    ),
                                  ),
                                  icon: const Icon(
                                    Icons.brush_rounded,
                                    size: 16,
                                  ),
                                  label: Text(
                                    started
                                        ? 'Continue Scene ${ch.chapterNumber}'
                                        : 'Color Scene ${ch.chapterNumber}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}
