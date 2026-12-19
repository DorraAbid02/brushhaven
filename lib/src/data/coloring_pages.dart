import 'package:material_ui/material_ui.dart';
import '../theme/seasonal_atmosphere.dart';
import 'library_anime_gacha_portrait_pages.dart';
import 'sticker_and_collection_pages.dart';
import 'stories_data.dart';

enum ColoringPageCategory {
  anime('Anime', Icons.auto_awesome_rounded),
  gachaLife('Gacha Life', Icons.face_retouching_natural_rounded),
  portraits('Portraits', Icons.face_3_rounded),
  animals('Wildlife & Animals', Icons.pets_rounded),
  winter('Seasonal Spotlight', Icons.ac_unit_rounded, isSeasonal: true),
  ocean('Under the Sea', Icons.water_rounded),
  fantasy('Pro Edition', Icons.castle_rounded),
  cards('Cards', Icons.card_giftcard_rounded),
  stickers('Stickers', Icons.sticky_note_2_rounded);

  const ColoringPageCategory(
    this.label,
    this.icon, {
    this.isSeasonal = false,
  });

  final String label;
  final IconData icon;
  final bool isSeasonal;

  String displayLabel([AppSeason? season]) {
    if (!isSeasonal) return label;
    final active = season ?? SeasonalAtmosphereProvider.resolveCurrentSeason();
    return '${active.label} Season';
  }
}

class ColoringPageDef {
  const ColoringPageDef({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.icon,
    this.drawLineArt,
    this.assetPath,
    this.isPro = false,
    this.priceLabel,
    this.isStoryScene = false,
    this.isSticker = false,
    this.isBlankCanvas = false,
    this.coloredInspoAssetPath,
  });

  final String id;
  final String title;
  final String subtitle;
  final ColoringPageCategory category;
  final IconData icon;
  final void Function(Canvas canvas, Size size)? drawLineArt;
  final String? assetPath;
  final bool isPro;
  final String? priceLabel;
  final bool isStoryScene;
  final bool isSticker;
  final bool isBlankCanvas;
  final String? coloredInspoAssetPath;

  bool get isPaid => isPro;
  bool get isFree => !isPro;
  String get storeBadgeLabel => isPro ? (priceLabel ?? '€0.10') : 'FREE';
}

/// Canonical logical canvas size (4:5 portrait ratio optimized for Galaxy A15).
const Size kCanvasLogicalSize = Size(1024, 1280);

class ColoringPages {
  ColoringPages._();

  static int indexById(String id) {
    final idx = all.indexWhere((p) => p.id == id);
    return idx >= 0 ? idx : 0;
  }

  /// Resolves a saved work's canonical page index by stable [pageId] first, then exact/case-insensitive
  /// [pageTitle] (migrating pre-existing works whose numeric index shifted when new assets were added),
  /// falling back to [fallbackIndex].
  static int resolvePageIndex({
    String pageId = '',
    String? pageTitle,
    int fallbackIndex = 0,
  }) {
    if (pageId.isNotEmpty) {
      final byId = all.indexWhere((p) => p.id == pageId);
      if (byId >= 0) return byId;
    }
    final cleanTitle = pageTitle?.trim().toLowerCase() ?? '';
    if (cleanTitle.isNotEmpty) {
      final byTitle = all.indexWhere(
        (p) => p.title.trim().toLowerCase() == cleanTitle,
      );
      if (byTitle >= 0) return byTitle;
    }
    return fallbackIndex.clamp(0, all.length - 1);
  }

  static List<(int index, ColoringPageDef page)> forCategory(
    ColoringPageCategory? category,
  ) {
    final out = <(int, ColoringPageDef)>[];
    for (int i = 0; i < all.length; i++) {
      if (all[i].isBlankCanvas) continue;
      // Story Pack scenes are sold exclusively as permanent €1.00 packs in Stories.
      if (all[i].isStoryScene) continue;
      if (category == null || all[i].category == category) {
        out.add((i, all[i]));
      }
    }
    return _mixCatalogEntries(out);
  }

  /// Deterministically mixes free & purchasable entries proportionally while rotating categories,
  /// so free artwork never clumps all together before paid artwork.
  static List<(int index, ColoringPageDef page)> _mixCatalogEntries(
    List<(int index, ColoringPageDef page)> items,
  ) {
    if (items.length <= 2) return items;

    List<(int, ColoringPageDef)> interleaveCategories(
      List<(int, ColoringPageDef)> source,
    ) {
      if (source.length <= 2) return source;
      final buckets = <ColoringPageCategory, List<(int, ColoringPageDef)>>{};
      for (final entry in source) {
        buckets.putIfAbsent(entry.$2.category, () => []).add(entry);
      }
      if (buckets.length <= 1) return source;
      final lists = buckets.values.toList();
      final result = <(int, ColoringPageDef)>[];
      var depth = 0;
      while (result.length < source.length) {
        var added = false;
        for (final bucket in lists) {
          if (depth < bucket.length) {
            result.add(bucket[depth]);
            added = true;
          }
        }
        if (!added) break;
        depth++;
      }
      return result;
    }

    final freeItems = interleaveCategories(
      items.where((e) => e.$2.isFree).toList(),
    );
    final paidItems = interleaveCategories(
      items.where((e) => e.$2.isPro).toList(),
    );

    if (freeItems.isEmpty) return paidItems;
    if (paidItems.isEmpty) return freeItems;

    // Distribute free & paid items evenly across the full list (starting with first free card
    // so featured free starters remain visible on the first row right beside paid pieces).
    final total = freeItems.length + paidItems.length;
    final mixed = <(int, ColoringPageDef)>[];
    var fIdx = 0;
    var pIdx = 0;
    for (int step = 0; step < total; step++) {
      final pickFree = fIdx < freeItems.length &&
          (pIdx >= paidItems.length ||
              step == 0 ||
              (fIdx * total) <= (step * freeItems.length));
      if (pickFree) {
        mixed.add(freeItems[fIdx++]);
      } else {
        mixed.add(paidItems[pIdx++]);
      }
    }
    return mixed;
  }

  /// Filters non-story library pages by [category], [priceFilter] (`'all'`, `'free'`, `'paid'`),
  /// and case-insensitive multi-term [query] (matching title, subtitle, category, id, and keywords).
  static List<(int index, ColoringPageDef page)> searchAndFilter({
    ColoringPageCategory? category,
    String priceFilter = 'all',
    String query = '',
    AppSeason? season,
  }) {
    final tokens = query
        .trim()
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((t) => t.isNotEmpty)
        .toList();

    final out = <(int, ColoringPageDef)>[];
    for (int i = 0; i < all.length; i++) {
      final page = all[i];
      if (page.isBlankCanvas || page.isStoryScene) continue;
      if (category != null && page.category != category) continue;
      if (priceFilter == 'free' && page.isPro) continue;
      if (priceFilter == 'paid' && !page.isPro) continue;

      if (tokens.isNotEmpty) {
        final searchable = [
          page.title,
          page.subtitle,
          page.id,
          page.category.label,
          page.category.displayLabel(season),
          page.isFree ? 'free' : 'pro paid',
          if (page.isSticker) 'sticker png chat',
          if (page.category == ColoringPageCategory.gachaLife) 'gatcha gacha',
          if (page.category == ColoringPageCategory.winter) 'christmas winter holiday',
          if (page.category == ColoringPageCategory.ocean) 'sea ocean under steampunk',
        ].join(' ').toLowerCase();

        final matchesAll = tokens.every((t) => searchable.contains(t));
        if (!matchesAll) continue;
      }
      out.add((i, page));
    }
    return _mixCatalogEntries(out);
  }

  static List<ColoringPageDef> get libraryPages => all
      .where((p) => !p.isBlankCanvas && !p.isStoryScene)
      .toList(growable: false);

  static final List<ColoringPageDef> all = [
    // Library Free (indices 0..31) & Library Pro (Anime, Gacha Life, Portraits):
    ...buildLibraryCharacterAndPortraitPages(),

    // Steampunk Marine / Under the Sea Pro Gallery Collection (from Library/pro imgs/under the sea)
    const ColoringPageDef(
      id: 'pro_clockwork_sea_turtle',
      title: 'Clockwork Sea Turtle',
      subtitle: 'Intricate Brass Shell Gears, Jellyfish & Kelp',
      category: ColoringPageCategory.ocean,
      icon: Icons.water_rounded,
      assetPath: 'assets/coloring_pages/pro_clockwork_sea_turtle.webp',
      isPro: true,
    ),
    const ColoringPageDef(
      id: 'pro_nautilus_submarine',
      title: 'Nautilus Submarine & Reef',
      subtitle: 'Steampunk Propeller Sub & Coral Colony',
      category: ColoringPageCategory.ocean,
      icon: Icons.water_rounded,
      assetPath: 'assets/coloring_pages/pro_nautilus_submarine.webp',
      isPro: true,
    ),
    const ColoringPageDef(
      id: 'pro_clockwork_seahorses',
      title: 'Clockwork Seahorses & Treasure',
      subtitle: 'Twin Mechanical Seahorses & Sunken Chest',
      category: ColoringPageCategory.ocean,
      icon: Icons.water_rounded,
      assetPath: 'assets/coloring_pages/pro_clockwork_seahorses.webp',
      isPro: true,
    ),
    const ColoringPageDef(
      id: 'pro_sunken_clock_tower',
      title: 'Sunken Clock Tower & Octopus',
      subtitle: 'Underwater Gothic Spire & Pocket Watch',
      category: ColoringPageCategory.ocean,
      icon: Icons.water_rounded,
      assetPath: 'assets/coloring_pages/pro_sunken_clock_tower.webp',
      isPro: true,
    ),

    // Bundled Paid Collections (Animals, Christmas, Pro Edition), Stickers & Greeting Cards (all from Library/)
    ...buildBundledCollectionAndStickerPages(),

    // Story Packs (€1.00/pack forever, excluded from Monthly PRO; no free chapters).
    for (final book in StoriesData.all)
      for (final ch in book.chapters)
        ColoringPageDef(
          id: ch.pageId,
          title: '${book.title} • Ch.${ch.chapterNumber}',
          subtitle: ch.title,
          category: book.category,
          icon: Icons.auto_stories_rounded,
          assetPath: ch.uncoloredAssetPath,
          isPro: true,
          priceLabel: StoryBookDef.packPriceLabel,
          isStoryScene: true,
          coloredInspoAssetPath: ch.coloredInspoAssetPath,
        ),

    // Open Studio Blank Canvas (accessed via Open Studio CTA; supports A4/A3/Postcard + Stickers)
    ColoringPageDef(
      id: 'blank_canvas',
      title: 'Open Canvas Studio',
      subtitle: 'Blank Sketchbook & Sticker Collage',
      category: ColoringPageCategory.stickers,
      icon: Icons.draw_rounded,
      isBlankCanvas: true,
      drawLineArt: (canvas, size) {
        canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);
      },
    ),
  ];
}
