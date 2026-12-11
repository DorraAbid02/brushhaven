import 'package:material_ui/material_ui.dart';
import '../../data/coloring_pages.dart';
import '../../engine/app_state_controller.dart';
import '../../engine/canvas_controller.dart';
import '../../models/app_models.dart';
import '../../theme/art_desk_theme.dart';
import '../page_thumbnail.dart';
import '../saved_artwork_image.dart';

/// Shared Screen A 2-column artwork card with Pro crown badge & Tactile Art Desk styling.
class ArtworkGridCard extends StatelessWidget {
  const ArtworkGridCard({
    super.key,
    required this.page,
    required this.deskColors,
    required this.isProUnlocked,
    required this.hasProgress,
    required this.onTap,
  });

  final ColoringPageDef page;
  final ArtDeskColors deskColors;
  final bool isProUnlocked;
  final bool hasProgress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final showProBadge = page.isPro && !isProUnlocked;

    return Material(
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
                      child: ColoredBox(
                        color: Colors.white,
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: ColoringPageThumbnail(page: page),
                        ),
                      ),
                    ),
                    if (showProBadge)
                      Positioned(
                        top: 6,
                        right: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF59E0B),
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.18),
                                blurRadius: 4,
                              ),
                            ],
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
                    if (hasProgress)
                      Positioned(
                        bottom: 6,
                        left: 6,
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
                      page.category.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.5,
                        color: deskColors.textSecondary,
                      ),
                    ),
                  ),
                  Text(
                    showProBadge ? 'Try' : 'Color',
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
      final featuredIdx = ColoringPages.all.indexWhere((p) => p.assetPath != null);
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

/// Handles Pro preview check (`Try on Canvas`) or opens directly into studio.
Future<void> openArtworkWithProPreview({
  required BuildContext context,
  required int pageIndex,
  required ArtDeskColors deskColors,
  required bool isProUnlocked,
  required ValueChanged<int> onLaunchStudio,
}) async {
  final page = ColoringPages.all[pageIndex];
  if (!page.isPro || isProUnlocked) {
    onLaunchStudio(pageIndex);
    return;
  }

  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: deskColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => Padding(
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
          const SizedBox(height: 14),
          SizedBox(
            height: 150,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: ColoredBox(
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: ColoringPageThumbnail(page: page),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.workspace_premium_rounded,
                color: Color(0xFFF59E0B),
                size: 18,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  page.title,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: deskColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Pro Studio outline (${page.category.label}). Try every brush, palette, and blending tool for free on the canvas — Pro is only requested if you export high-res PNGs.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              color: deskColors.textSecondary,
              height: 1.35,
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
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              icon: const Icon(Icons.brush_rounded),
              label: const Text(
                'Try on Canvas',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
