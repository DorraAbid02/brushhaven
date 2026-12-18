import 'package:material_ui/material_ui.dart';
import '../../data/coloring_pages.dart';
import '../../data/stories_data.dart';
import '../../engine/app_state_controller.dart';
import '../../engine/canvas_controller.dart';
import '../../models/app_models.dart';
import '../../theme/art_desk_theme.dart';
import '../page_thumbnail.dart';
import '../saved_artwork_image.dart';
import '../workspace/pro_unlock_sheet.dart';
import '../workspace/story_packs_paywall_sheet.dart';

/// Shared Screen A 2-column artwork card with Store Free/Paid/Owned & Bookmark badges.
class ArtworkGridCard extends StatelessWidget {
  const ArtworkGridCard({
    super.key,
    required this.page,
    required this.deskColors,
    required this.isProUnlocked,
    required this.hasProgress,
    required this.onTap,
    this.isPurchased = false,
    this.isBookmarked = false,
    this.onToggleBookmark,
    this.showFreeBadge = false,
    this.actionLabelOverride,
  });

  final ColoringPageDef page;
  final ArtDeskColors deskColors;
  final bool isProUnlocked;
  final bool hasProgress;
  final VoidCallback onTap;
  final bool isPurchased;
  final bool isBookmarked;
  final VoidCallback? onToggleBookmark;
  final bool showFreeBadge;
  final String? actionLabelOverride;

  @override
  Widget build(BuildContext context) {
    final isOwned = !page.isPro || isProUnlocked || isPurchased;
    final showProBadge = page.isPro && !isOwned;

    return RepaintBoundary(
      child: Material(
        color: deskColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: deskColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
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
                        child: page.isSticker
                            ? ColoringPageThumbnail(page: page)
                            : ColoredBox(
                                color: Colors.white,
                                child: Padding(
                                  padding: const EdgeInsets.all(6),
                                  child: ColoringPageThumbnail(page: page),
                                ),
                              ),
                      ),
                    if (showProBadge)
                      PositionedDirectional(
                        top: 6,
                        end: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF59E0B),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.4),
                              width: 0.8,
                            ),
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
                      )
                    else if (page.isPro && isOwned)
                      PositionedDirectional(
                        top: 6,
                        end: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF059669),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.4),
                              width: 0.8,
                            ),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.check_circle_rounded,
                                size: 11,
                                color: Colors.white,
                              ),
                              SizedBox(width: 2),
                              Text(
                                'OWNED',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else if (!page.isPro && onToggleBookmark != null)
                      PositionedDirectional(
                        top: 6,
                        end: 6,
                        child: Material(
                          color: isBookmarked
                              ? deskColors.accent
                              : Colors.black.withValues(alpha: 0.45),
                          shape: const CircleBorder(),
                          child: InkWell(
                            key: ValueKey('btn_bookmark_${page.id}'),
                            customBorder: const CircleBorder(),
                            onTap: onToggleBookmark,
                            child: Padding(
                              padding: const EdgeInsets.all(5),
                              child: Icon(
                                isBookmarked
                                    ? Icons.bookmark_rounded
                                    : Icons.bookmark_border_rounded,
                                size: 15,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (!page.isPro && showFreeBadge)
                      PositionedDirectional(
                        top: 6,
                        start: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2.5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0D9488).withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'FREE',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 8.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    if (hasProgress)
                      PositionedDirectional(
                        bottom: 6,
                        start: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: deskColors.accent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            'In Progress',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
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
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: deskColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      page.category.displayLabel(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.5,
                        color: deskColors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    actionLabelOverride ?? (showProBadge ? 'Buy' : 'Color'),
                    maxLines: 1,
                    softWrap: false,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: deskColors.accent,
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

/// Horizontal quick-resume strip showing active in-progress canvases & saved pieces.
class MyWorksStrip extends StatelessWidget {
  const MyWorksStrip({
    super.key,
    required this.appState,
    required this.canvasController,
    required this.deskColors,
    required this.onResumePage,
    this.onTapSavedArtwork,
  });

  final AppStateController appState;
  final ColoringCanvasController canvasController;
  final ArtDeskColors deskColors;
  final ValueChanged<int> onResumePage;
  final ValueChanged<GalleryArtwork>? onTapSavedArtwork;

  @override
  Widget build(BuildContext context) {
    final inProgress = canvasController.inProgressPageIndices;
    final saved = appState.gallery;

    final entries = <_WorkThumbEntry>[
      for (final idx in inProgress)
        if (idx >= 0 && idx < ColoringPages.all.length)
          _WorkThumbEntry(
            pageIndex: idx,
            title: ColoringPages.all[idx].title,
            badge: 'In Progress',
            isLive: true,
          ),
      for (final art in saved.take(8))
        _WorkThumbEntry(
          pageIndex: art.pageIndex,
          title: art.pageTitle,
          badge: art.sourceTag == 'daily' ? 'Daily' : 'Saved',
          savedArtwork: art,
        ),
    ];

    if (entries.isEmpty) {
      // Friendly starter quick-resume cards when user hasn't started yet
      entries.add(
        _WorkThumbEntry(
          pageIndex: canvasController.pageIndex,
          title: canvasController.currentPage.title,
          badge: 'Ready',
          isLive: true,
        ),
      );
      final featuredIdx = ColoringPages.all.indexWhere(
        (p) => p.assetPath != null && p.isFree && !p.isStoryScene,
      );
      if (featuredIdx >= 0 && featuredIdx != canvasController.pageIndex) {
        entries.add(
          _WorkThumbEntry(
            pageIndex: featuredIdx,
            title: ColoringPages.all[featuredIdx].title,
            badge: 'Featured',
            isLive: true,
          ),
        );
      }
    }

    return SizedBox(
      height: 132,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: entries.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (_, idx) {
          final item = entries[idx];
          final safePage = item.pageIndex >= 0 &&
                  item.pageIndex < ColoringPages.all.length
              ? ColoringPages.all[item.pageIndex]
              : ColoringPages.all.first;

          return Material(
            color: deskColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: deskColors.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () {
                if (item.savedArtwork != null && onTapSavedArtwork != null) {
                  onTapSavedArtwork!(item.savedArtwork!);
                } else {
                  onResumePage(item.pageIndex);
                }
              },
              child: Container(
                width: 104,
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: ColoredBox(
                              color: Colors.white,
                              child: item.savedArtwork != null
                                  ? ColoredBox(
                                      color: Colors.white,
                                      child: buildSavedArtworkImage(
                                        imagePath: item.savedArtwork!.imagePath,
                                        memoryBytes: appState
                                            .getInMemoryArtworkBytes(
                                                item.savedArtwork!.id),
                                        fit: BoxFit.contain,
                                        fallbackBuilder: (_) =>
                                            ColoringPageThumbnail(page: safePage),
                                      ),
                                    )
                                  : Padding(
                                      padding: const EdgeInsets.all(4),
                                      child: InProgressArtworkPreview(
                                        page: safePage,
                                        pageIndex: item.pageIndex,
                                        canvasController: canvasController,
                                      ),
                                    ),
                            ),
                          ),
                          Positioned(
                            top: 4,
                            left: 4,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: item.isLive
                                    ? deskColors.accent
                                    : Colors.black.withValues(alpha: 0.68),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                item.badge,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: deskColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _WorkThumbEntry {
  const _WorkThumbEntry({
    required this.pageIndex,
    required this.title,
    required this.badge,
    this.isLive = false,
    this.savedArtwork,
  });

  final int pageIndex;
  final String title;
  final String badge;
  final bool isLive;
  final GalleryArtwork? savedArtwork;
}

/// Handles Store Purchase for Paid outlines, Fresh vs Resume choice for in-progress pages,
/// or launches directly into Studio.
Future<void> openArtworkWithProPreview({
  required BuildContext context,
  required int pageIndex,
  required ArtDeskColors deskColors,
  required bool isProUnlocked,
  required ValueChanged<int> onLaunchStudio,
  AppStateController? appState,
  ColoringCanvasController? canvasController,
  bool askFreshWhenInProgress = false,
}) async {
  final page = ColoringPages.all[pageIndex];
  final isOwned = page.isStoryScene
      ? (appState?.isPagePurchased(page) ?? false)
      : (!page.isPro ||
          isProUnlocked ||
          (appState?.isPagePurchased(page) ?? false));

  if (!isOwned) {
    if (appState != null) {
      if (page.isStoryScene) {
        final chapter = StoriesData.chapterForPageId(page.id);
        await showStoryPacksPaywall(
          context: context,
          colors: deskColors,
          appState: appState,
          initialStoryId: chapter?.storyId,
          onUnlocked: () => onLaunchStudio(pageIndex),
        );
        return;
      }
      await showStudioUnlockSheet(
        context: context,
        colors: deskColors,
        appState: appState,
        title: page.title,
        subtitle: page.subtitle,
        icon: page.icon,
        singleItemKeySuffix: 'page_${page.id}',
        priceLabel: page.storeBadgeLabel,
        previewWidget: ColoredBox(
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: ColoringPageThumbnail(page: page),
          ),
        ),
        onAddToLibraryOnly: () async {
          await appState.purchasePage(page.id);
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              behavior: SnackBarBehavior.floating,
              content: Text(
                '"${page.title}" (${page.storeBadgeLabel}) added to your Gallery Library!',
              ),
            ),
          );
        },
        onPurchaseSingle: () => appState.purchasePage(page.id),
        onUnlocked: () => onLaunchStudio(pageIndex),
      );
    }
    return;
  }

  final hasProgress =
      canvasController?.hasProgressForPage(pageIndex) ?? false;
  if (askFreshWhenInProgress && hasProgress) {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: deskColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: deskColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              page.title,
              style: TextStyle(
                fontSize: 16.5,
                fontWeight: FontWeight.w800,
                color: deskColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'You already have an active coloring for this outline. Continue where you left off, or start a fresh original copy (your saved Works stay safe).',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: deskColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  onLaunchStudio(pageIndex);
                },
                style: FilledButton.styleFrom(
                  backgroundColor: deskColors.accent,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                ),
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text(
                  'Continue Coloring',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                key: const ValueKey('btn_color_fresh_original'),
                onPressed: () {
                  canvasController?.resetPageToBlank(pageIndex);
                  Navigator.pop(ctx);
                  onLaunchStudio(pageIndex);
                },
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 13),
                ),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text(
                  'Color Fresh Original',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
          ),
        ),
      ),
    );
    return;
  }

  onLaunchStudio(pageIndex);
}
