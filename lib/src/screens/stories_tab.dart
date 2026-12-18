import 'package:material_ui/material_ui.dart';
import '../data/coloring_pages.dart';
import '../data/stories_data.dart';
import '../engine/app_state_controller.dart';
import '../engine/canvas_controller.dart';
import '../l10n/app_strings.dart';
import '../models/coloring_models.dart';
import '../theme/app_theme.dart';
import '../theme/seasonal_atmosphere.dart';
import '../widgets/workspace/atelier_header_bar.dart';
import '../widgets/workspace/story_packs_paywall_sheet.dart';

class StoriesTab extends StatelessWidget {
  const StoriesTab({
    super.key,
    required this.appState,
    required this.canvasController,
    required this.themeController,
    required this.atmosphere,
    required this.onStartStoryChapter,
    this.onOpenAccount,
    this.scrollController,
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
  final ScrollController? scrollController;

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
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            AtelierHeaderBar(
              appState: appState,
              themeController: themeController,
              atmosphere: atmosphere,
              sectionTitle: AppStrings.current.coloringStoriesTitle,
              onOpenAccount: onOpenAccount,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Text(
                    AppStrings.current.interactiveStorybooks,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
                FilledButton.tonalIcon(
                  key: const ValueKey('btn_open_story_packs_wall'),
                  onPressed: () => showStoryPacksPaywall(
                    context: context,
                    colors: colors,
                    appState: appState,
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.accent.withValues(alpha: 0.14),
                    foregroundColor: colors.accent,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
                  icon: const Icon(Icons.shopping_bag_rounded, size: 15),
                  label: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'Packs • €1.00',
                      maxLines: 1,
                      softWrap: false,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              AppStrings.current.storiesSubtitle,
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
                isPackOwned: appState.isStoryPackPurchased(book.id),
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
    required this.isPackOwned,
    required this.canvasController,
    required this.colors,
    required this.onTap,
  });

  final StoryBookDef book;
  final bool isPackOwned;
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
                  child: ColoredBox(
                    color: Colors.white,
                    child: Image.asset(
                      book.coverInspoAssetPath,
                      fit: BoxFit.cover,
                      cacheWidth: 260,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Container(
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
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: book.accentColor,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: isPackOwned
                                ? const Color(0xFF059669).withValues(alpha: 0.14)
                                : colors.accent.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            isPackOwned ? 'OWNED' : '€1.00',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              color: isPackOwned
                                  ? const Color(0xFF059669)
                                  : colors.accent,
                            ),
                          ),
                        ),
                      ],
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
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            isPackOwned
                                ? '$startedCount / ${book.chapters.length} colored • Owned'
                                : '${book.chapters.length} scenes • €1.00 Pack',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: isPackOwned
                                  ? const Color(0xFF059669)
                                  : colors.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: isPackOwned
                                ? const Color(0xFF059669)
                                : colors.accent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                isPackOwned ? 'Read & Color' : 'View Pack',
                                maxLines: 1,
                                softWrap: false,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.arrow_forward_rounded,
                                size: 14,
                                color: Colors.white,
                              ),
                            ],
                          ),
                        ),
                      ],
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
      animation: Listenable.merge([canvasController, themeController, appState]),
      builder: (context, _) {
        final isPackOwned = appState.isStoryPackPurchased(book.id);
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
            actions: [
              if (!isPackOwned)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 16),
                  child: FilledButton(
                    key: ValueKey('btn_unlock_story_pack_${book.id}'),
                    onPressed: () => showStoryPacksPaywall(
                      context: context,
                      colors: colors,
                      appState: appState,
                      initialStoryId: book.id,
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: colors.accent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                    child: const Text(
                      'Buy €1.00',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF059669).withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: const Text(
                      'OWNED',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF059669),
                      ),
                    ),
                  ),
                ),
            ],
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
              final page = ColoringPages.all[pageIdx];
              final started = canvasController.hasProgressForPage(pageIdx);
              final isUnlocked = appState.isPagePurchased(page);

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
                                  cacheWidth: 240,
                                ),
                              ),
                            ),
                            if (ch.coloredInspoAssetPath !=
                                ch.uncoloredAssetPath) ...[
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
                                      cacheWidth: 120,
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
                          ],
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Container(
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
                                        'Scene ${ch.chapterNumber}/${book.chapters.length}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                          color: book.accentColor,
                                        ),
                                      ),
                                    ),
                                  ),
                                  if (started) ...[
                                    const SizedBox(width: 5),
                                    Icon(
                                      Icons.check_circle_rounded,
                                      size: 14,
                                      color: colors.accent,
                                    ),
                                  ],
                                  const Spacer(),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isUnlocked
                                          ? const Color(0xFF059669)
                                              .withValues(alpha: 0.14)
                                          : colors.accent
                                              .withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (!isUnlocked) ...[
                                          Icon(
                                            Icons.lock_rounded,
                                            size: 10,
                                            color: colors.accent,
                                          ),
                                          const SizedBox(width: 3),
                                        ],
                                        Text(
                                          isUnlocked ? 'OWNED' : 'LOCKED',
                                          style: TextStyle(
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.w800,
                                            color: isUnlocked
                                                ? const Color(0xFF059669)
                                                : colors.accent,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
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
                                child: isUnlocked
                                    ? FilledButton.icon(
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
                                      )
                                    : FilledButton.icon(
                                        key: ValueKey(
                                          'btn_unlock_story_${ch.pageId}',
                                        ),
                                        onPressed: () => showStoryPacksPaywall(
                                          context: context,
                                          colors: colors,
                                          appState: appState,
                                          initialStoryId: book.id,
                                          onUnlocked: () {
                                            if (appState
                                                .isStoryPackPurchased(
                                                    book.id)) {
                                              Navigator.pop(context);
                                              onStartChapter(ch);
                                            }
                                          },
                                        ),
                                        style: FilledButton.styleFrom(
                                          backgroundColor: colors.accent,
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 9,
                                          ),
                                        ),
                                        icon: const Icon(
                                          Icons.lock_rounded,
                                          size: 16,
                                        ),
                                        label: const Text(
                                          'Unlock Story Pack',
                                          style: TextStyle(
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
