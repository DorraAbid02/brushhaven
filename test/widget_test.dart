import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:coloring_app/main.dart';
import 'package:coloring_app/src/data/coloring_pages.dart';
import 'package:coloring_app/src/data/events_and_challenges_data.dart';
import 'package:coloring_app/src/data/palettes_data.dart';
import 'package:coloring_app/src/data/stories_data.dart';
import 'package:coloring_app/src/engine/app_state_controller.dart';
import 'package:coloring_app/src/engine/canvas_controller.dart';
import 'package:coloring_app/src/l10n/app_strings.dart';
import 'package:coloring_app/src/models/app_models.dart';
import 'package:coloring_app/src/models/coloring_models.dart';
import 'package:coloring_app/src/screens/daily_challenge_tab.dart';
import 'package:coloring_app/src/theme/art_desk_theme.dart';
import 'package:coloring_app/src/widgets/brush_haven_logo.dart';
import 'package:coloring_app/src/widgets/gallery/artwork_grid_card.dart';
import 'package:coloring_app/src/widgets/page_thumbnail.dart';
import 'package:coloring_app/src/widgets/swatches/artist_mixing_palette.dart';
import 'package:coloring_app/src/widgets/workspace/atelier_header_bar.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('com.coloring.app/storage');
  final mockStorage = <String, String>{};

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      switch (call.method) {
        case 'getString':
          final key = (call.arguments as Map)['key'] as String;
          return mockStorage[key];
        case 'setString':
          final args = call.arguments as Map;
          mockStorage[args['key'] as String] = args['value'] as String;
          return true;
        case 'remove':
          final key = (call.arguments as Map)['key'] as String;
          mockStorage.remove(key);
          return true;
        case 'getFilesDir':
          return '';
      }
      return null;
    });
  });

  tearDown(() {
    AppStrings.setLanguage(AppLanguage.english);
    mockStorage.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  Future<void> signUpMember(
    WidgetTester tester, {
    String name = 'Dorra',
    String email = 'dorra@brushhaven.app',
  }) async {
    final signUpPill = find.text('Sign Up');
    if (signUpPill.evaluate().isNotEmpty) {
      await tester.tap(signUpPill.first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 180));
    }
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), name);
    await tester.enterText(fields.at(1), email);
    await tester.enterText(fields.at(2), 'artist123');
    await tester.pump();
    await tester.ensureVisible(find.text('Create Account'));
    await tester.tap(find.text('Create Account'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 400));
    final closePaywall = find.byKey(const ValueKey('btn_paywall_close'));
    if (closePaywall.evaluate().isNotEmpty) {
      await tester.tap(closePaywall);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 400));
    }
  }

  test(
      'Calendar seasonal engine, 3 surface themes, 22 PNG assets, and 5-tone seasonal kits',
      () async {
    expect(
      File('assets/icon/app_icon.png').existsSync(),
      isTrue,
      reason: 'Missing BrushHaven app icon asset',
    );
    expect(AppSeason.fromMonth(12), AppSeason.winter);
    expect(AppSeason.fromMonth(1), AppSeason.winter);
    expect(AppSeason.fromMonth(4), AppSeason.spring);
    expect(AppSeason.fromMonth(7), AppSeason.summer);
    expect(AppSeason.fromMonth(10), AppSeason.fall);

    // Featured seasonal pages & kits all exist
    for (final s in AppSeason.values) {
      final idx = ColoringPages.indexById(s.featuredPageId);
      expect(ColoringPages.all[idx].id, s.featuredPageId);
      final kit = PalettesData.seasonalKitFor(s);
      expect(kit.swatches.length, 5);
    }

    // 3 surface themes resolve without error
    final atmosphere = SeasonalAtmosphereProvider(clock: () => DateTime(2026, 12, 10));
    final themeCtrl = AppThemeController(atmosphere: atmosphere);
    expect(themeCtrl.surfaceTheme, SurfaceTheme.obsidianPro);
    expect(themeCtrl.cycleSurfaceTheme(), SurfaceTheme.softSilk);
    expect(themeCtrl.cycleSurfaceTheme(), SurfaceTheme.atelierLight);
    expect(themeCtrl.cycleSurfaceTheme(), SurfaceTheme.obsidianPro);

    // Verify all 195 library/store image assets strictly from Library/ (176 + 19 anime stickers)
    // Story packs (60 scenes across 6 packs) are sold separately (€1.00/pack forever).
    final libraryImagePages = ColoringPages.libraryPages
        .where((p) => p.assetPath != null)
        .toList();
    expect(libraryImagePages.length, 195);
    for (final page in libraryImagePages) {
      expect(File(page.assetPath!).existsSync(), isTrue);
    }

    // Verify ALL story chapters are paid (€3.00 pack forever), never free, and excluded from Store
    final storeIds =
        ColoringPages.forCategory(null).map((e) => e.$2.id).toSet();
    for (final book in StoriesData.all) {
      for (final ch in book.chapters) {
        final page = ColoringPages.all[ColoringPages.indexById(ch.pageId)];
        expect(ch.isFreeChapter, isFalse);
        expect(page.isPro, isTrue);
        expect(page.priceLabel, '€1.00');
        expect(storeIds.contains(page.id), isFalse);
      }
    }

    // Verify all Library pages come strictly from Library assets (no non-Library/procedural store pages)
    for (final p in ColoringPages.libraryPages) {
      expect(p.assetPath, isNotNull);
      expect(File(p.assetPath!).existsSync(), isTrue);
    }

    // Verify all 59 Stickers (40 seasonal + 19 anime), 20 Cards & 30 collection plates are paid subscription (isPro)
    final stickers = ColoringPages.forCategory(ColoringPageCategory.stickers);
    expect(stickers.length, 59);
    for (final entry in stickers) {
      expect(entry.$2.isSticker, isTrue);
      expect(entry.$2.isPro, isTrue);
    }
    final cards = ColoringPages.forCategory(ColoringPageCategory.cards);
    expect(cards.length, 20);
    for (final entry in cards) {
      expect(entry.$2.isSticker, isFalse);
      expect(entry.$2.isPro, isTrue);
      expect(entry.$2.storeBadgeLabel, '€0.10');
      expect(File(entry.$2.assetPath!).existsSync(), isTrue);
    }

    // Verify per-item €0.10 / €0.25 isolation vs €4.00/mo Subscription full unlock
    expect(BrushTool.values.where((b) => b.isPro).length, greaterThan(20));
    expect(BrushTool.waxCrayon.isPro, isFalse);
    expect(BrushTool.airbrush.isPro, isTrue);
    expect(BrushTool.glitter.isPro, isTrue);
    final singleUnlockState = AppStateController();
    // Guests & signed-out users CANNOT become PRO or purchase any item
    expect(singleUnlockState.canMakePurchases, isFalse);
    expect(await singleUnlockState.purchasePage('pro_anime_01'), isFalse);
    expect(await singleUnlockState.activateMonthlySubscription(), isFalse);
    expect(singleUnlockState.hasMonthlySubscription, isFalse);

    await singleUnlockState.signUp(
      name: 'Dorra Test',
      email: 'dorra.unit@brushhaven.app',
      password: 'secret',
      avatarColorValue: 0xFF2563EB,
      avatarIconIndex: 0,
    );
    expect(singleUnlockState.canMakePurchases, isTrue);

    expect(await singleUnlockState.purchasePage('pro_anime_01'), isTrue);
    expect(
      singleUnlockState.isPagePurchased(
        ColoringPages.all[ColoringPages.indexById('pro_anime_01')],
      ),
      isTrue,
    );
    expect(
      singleUnlockState.isPagePurchased(
        ColoringPages.all[ColoringPages.indexById('card_bday_sweetest')],
      ),
      isFalse,
    );
    expect(singleUnlockState.isBrushUnlocked(BrushTool.airbrush), isFalse);
    await singleUnlockState.purchaseBrush(BrushTool.airbrush);
    expect(singleUnlockState.isBrushUnlocked(BrushTool.airbrush), isTrue);
    expect(singleUnlockState.isBrushUnlocked(BrushTool.glitter), isFalse);
    await singleUnlockState.purchaseStudioFeature(StudioFeature.mix);
    expect(singleUnlockState.isFeatureUnlocked(StudioFeature.mix), isTrue);
    expect(singleUnlockState.isFeatureUnlocked(StudioFeature.gradient), isFalse);
    expect(singleUnlockState.isFeatureUnlocked(StudioFeature.textures), isFalse);
    await singleUnlockState.activateMonthlySubscription(autoRenew: true);
    expect(
      singleUnlockState.isPagePurchased(
        ColoringPages.all[ColoringPages.indexById('card_bday_sweetest')],
      ),
      isTrue,
    );
    expect(singleUnlockState.isBrushUnlocked(BrushTool.glitter), isTrue);
    expect(singleUnlockState.isFeatureUnlocked(StudioFeature.gradient), isTrue);
    expect(singleUnlockState.isFeatureUnlocked(StudioFeature.textures), isTrue);

    // Color one pro pic during active Monthly PRO, then test Auto-Renew ON vs OFF at cycle end
    await singleUnlockState.markPageColored('col_xmas_market_jolly');
    await singleUnlockState.processBillingCycleCheck(
      now: DateTime.now().add(const Duration(days: 35)),
    );
    expect(singleUnlockState.hasMonthlySubscription, isTrue);
    // Single monthly tools expired after 30 days and reset to locked when sub isn't covering them
    await singleUnlockState.setAutoRenewSubscription(false);
    await singleUnlockState.processBillingCycleCheck(
      now: DateTime.now().add(const Duration(days: 70)),
    );
    expect(singleUnlockState.hasMonthlySubscription, isFalse);
    // Colored pic + single-purchased pic remain unlocked FOREVER
    expect(
      singleUnlockState.isPagePurchased(
        ColoringPages.all[ColoringPages.indexById('col_xmas_market_jolly')],
      ),
      isTrue,
    );
    expect(
      singleUnlockState.isPagePurchased(
        ColoringPages.all[ColoringPages.indexById('pro_anime_01')],
      ),
      isTrue,
    );
    // Uncolored paid pics & single monthly tools/brushes revert back to locked!
    expect(
      singleUnlockState.isPagePurchased(
        ColoringPages.all[ColoringPages.indexById('card_bday_sweetest')],
      ),
      isFalse,
    );
    expect(singleUnlockState.isBrushUnlocked(BrushTool.airbrush), isFalse);
    expect(singleUnlockState.isBrushUnlocked(BrushTool.glitter), isFalse);
    expect(singleUnlockState.isFeatureUnlocked(StudioFeature.mix), isFalse);
    expect(singleUnlockState.isFeatureUnlocked(StudioFeature.gradient), isFalse);
    expect(singleUnlockState.isFeatureUnlocked(StudioFeature.textures), isFalse);

    // Switching to Guest strips PRO status & blocks further purchases
    await singleUnlockState.activateMonthlySubscription(autoRenew: true);
    expect(singleUnlockState.hasMonthlySubscription, isTrue);
    await singleUnlockState.continueAsGuest();
    expect(singleUnlockState.canMakePurchases, isFalse);
    expect(singleUnlockState.hasMonthlySubscription, isFalse);
    expect(await singleUnlockState.activateMonthlySubscription(), isFalse);
    singleUnlockState.dispose();
    final newCollections = ColoringPages.all
        .where((p) => p.id.startsWith('col_') || p.id.startsWith('sticker_'))
        .toList();
    expect(newCollections.length, 89);
    for (final page in newCollections) {
      expect(page.isPro, isTrue);
      if (page.coloredInspoAssetPath != null) {
        expect(File(page.coloredInspoAssetPath!).existsSync(), isTrue);
      }
    }
    expect(
      newCollections.where((p) => p.coloredInspoAssetPath != null).length,
      10,
    );

    // Verify all 6 Storybooks (including Dragonballz Super: Beerus-sama & Little Lantern's colored inspo), 60 story scene assets, and inspo palettes
    expect(StoriesData.all.length, 6);
    for (final book in StoriesData.all) {
      expect(book.chapters.length, 10);
      expect(File(book.coverInspoAssetPath).existsSync(), isTrue);
      for (final ch in book.chapters) {
        expect(File(ch.uncoloredAssetPath).existsSync(), isTrue);
        expect(File(ch.coloredInspoAssetPath).existsSync(), isTrue);
        expect(ch.inspoColors.length, greaterThanOrEqualTo(16));
        expect(ch.storyline.isNotEmpty, isTrue);
        expect(ColoringPages.indexById(ch.pageId), greaterThanOrEqualTo(0));
      }
    }
    expect(BrushCategory.values.length, 11);
    expect(BrushTool.values.length, 57);
    expect(BrushTool.forCategory(BrushCategory.crayons).length, 4);
    expect(BrushTool.forCategory(BrushCategory.pastels).length, 5);
    expect(BrushTipShape.values.length, 6);
    expect(EventsAndChallengesData.dailyChallenges.length, 5);

    for (final cat in SwatchCategoryFilter.values) {
      final ramps = PalettesData.plainRampsFor(cat, AppSeason.winter);
      expect(ramps.isNotEmpty, isTrue);
      for (final ramp in ramps) {
        expect(ramp.swatches.length, 5);
      }
    }
    expect(SwatchCategoryFilter.values.length, 18);
    expect(PalettesData.curatedComboSections.length, 4);
    expect(PalettesData.gradientPalettes.length, 5);
    expect(PalettesData.texturePalettes.length, 4);
    expect(ColoringPages.forCategory(ColoringPageCategory.anime).length, 23);
    expect(
      ColoringPages.forCategory(ColoringPageCategory.gachaLife).length,
      39,
    );
    expect(
      ColoringPages.forCategory(ColoringPageCategory.portraits).length,
      22,
    );
    expect(
      ColoringPages.searchAndFilter(query: 'anime free').length,
      4,
    );
    expect(
      ColoringPages.searchAndFilter(query: 'anime').length,
      42,
    );
    // Verify "All Pics" catalog mixes free and purchasable items throughout instead of clumping
    final allStoreItems = ColoringPages.searchAndFilter();
    final firstHalfPaid = allStoreItems
        .take(allStoreItems.length ~/ 2)
        .where((e) => e.$2.isPro)
        .length;
    final secondHalfFree = allStoreItems
        .skip(allStoreItems.length ~/ 2)
        .where((e) => e.$2.isFree)
        .length;
    expect(firstHalfPaid, greaterThan(20));
    expect(secondHalfFree, greaterThan(8));
    expect(
      ColoringPages.all.where((p) => p.isPro).length,
      greaterThanOrEqualTo(144),
    );

    // Artist pigment mixer math: Yellow + Blue -> Greenish blend, count weighting shifts output
    final yellowBlueMix = mixPigmentIngredients([
      (color: const Color(0xFFFFEA00), count: 1),
      (color: const Color(0xFF1D4ED8), count: 1),
    ]);
    expect(yellowBlueMix.g, greaterThan(yellowBlueMix.r));
    final heavyRedMix = mixPigmentIngredients([
      (color: const Color(0xFFFF3B30), count: 3),
      (color: const Color(0xFFFFEA00), count: 1),
    ]);
    final evenMix = mixPigmentIngredients([
      (color: const Color(0xFFFF3B30), count: 1),
      (color: const Color(0xFFFFEA00), count: 1),
    ]);
    expect(heavyRedMix.g, lessThan(evenMix.g));

    // Symmetry geometry & curated per-artwork palettes
    expect(
      SymmetryGeometry.mirrorPoints(
        const Offset(200, 300),
        kCanvasLogicalSize,
        SymmetryMode.mandala8,
      ).length,
      8,
    );
    expect(
      SymmetryGeometry.mirrorPoints(
        const Offset(200, 300),
        kCanvasLogicalSize,
        SymmetryMode.quadrant,
      ).length,
      4,
    );
    for (final page in ColoringPages.all.take(10)) {
      final curated =
          PalettesData.suggestedPaletteForPage(page, AppSeason.winter);
      expect(curated.swatches.length, 5);
    }
  });

  testWidgets(
      'Atelier unified luxury-minimalist flows: automatic season hero, 3-surface toggle, Easy/Studio & Swatches',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ColoringStudioApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('BrushHaven'), findsOneWidget);
    expect(find.byType(BrushHavenBadge), findsOneWidget);

    // Pinned Auth top bar stays at the exact same Y coordinate across Sign In & Sign Up
    final topBarFinder = find.byKey(const ValueKey('auth_pinned_top_bar'));
    expect(topBarFinder, findsOneWidget);
    final signInTopY = tester.getTopLeft(topBarFinder).dy;
    await tester.tap(find.text('Sign Up'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 220));
    final signUpTopY = tester.getTopLeft(topBarFinder).dy;
    expect(signUpTopY, closeTo(signInTopY, 0.5));

    await signUpMember(tester, email: 'atelier@brushhaven.app');

    // Screen A: BrushHaven wordmark + aligned PRO badge, clean season strip outside hero card, Storybooks & Store
    final currentSeason = SeasonalAtmosphereProvider.resolveCurrentSeason();
    expect(find.text('BrushHaven'), findsWidgets);
    expect(find.byType(BrushHavenBadge), findsWidgets);
    expect(find.byKey(const ValueKey('badge_header_pro')), findsWidgets);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('badge_header_pro')),
        matching: find.text('STANDARD'),
      ),
      findsWidgets,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('badge_header_pro')),
        matching: find.text('PRO'),
      ),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('home_season_edition_strip')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(ValueKey('seasonal_hero_${currentSeason.name}')),
        matching: find.text('Winter Edition • December'),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: find.byType(AtelierHeaderBar),
        matching: find.text('Winter Edition • December'),
      ),
      findsNothing,
    );
    expect(find.text(currentSeason.featuredTitle), findsWidgets);
    expect(find.byKey(const ValueKey('btn_try_separate_tools')), findsOneWidget);
    expect(find.text('Purchase Separate Tools'), findsOneWidget);
    if (currentSeason == AppSeason.winter) {
      expect(find.text("What's New in This Winter Edition"), findsOneWidget);
      expect(find.byKey(const ValueKey('btn_hero_get_pro')), findsOneWidget);
    }
    expect(find.text('My Works'), findsNothing);
    expect(find.text('Coloring Storybooks (6)'), findsOneWidget);
    expect(find.text('All Seasons'), findsNothing);

    // Visit Daily Ritual tab, verify Daily Ritual Calendar & no Challenge Rotation Gallery or Events tab
    expect(find.text('Events'), findsNothing);
    await tester.tap(find.text('Daily'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 180));
    await tester.scrollUntilVisible(
      find.text('Suggested Ritual Palette'),
      160,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Suggested Ritual Palette'), findsOneWidget);
    expect(find.text('Challenge Rotation Gallery'), findsNothing);
    await tester.scrollUntilVisible(
      find.text('Daily Ritual Calendar'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Daily Ritual Calendar'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('section_daily_ritual_calendar')),
      findsOneWidget,
    );

    // Visit Stories tab and verify all 5 storybooks render cleanly
    await tester.tap(find.text('Stories'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 180));
    expect(find.text('Interactive Storybooks'), findsOneWidget);
    expect(
      find.text("The Little Lantern's Christmas Journey"),
      findsOneWidget,
    );
    expect(find.text("Barnaby's Midnight Bakery"), findsWidgets);
    await tester.tap(find.text('Home'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));

    // Cycle 3 surface themes: Obsidian Pro (default) -> Soft Silk -> Atelier Light
    await tester.tap(find.byKey(const ValueKey('btn_surface_theme_cycle')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 220));
    expect(
      find.byTooltip(
        'Surface Theme: Soft Silk (tap to switch: Light / Obsidian / Soft Silk)',
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('btn_surface_theme_cycle')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 220));
    expect(
      find.byTooltip(
        'Surface Theme: Atelier Light (tap to switch: Light / Obsidian / Soft Silk)',
      ),
      findsOneWidget,
    );

    // Launch featured daily prompt page into Studio Workspace
    final dailyPromptText =
        'Daily Prompt • ${EventsAndChallengesData.todaysChallenge.title}';
    await tester.scrollUntilVisible(
      find.text(dailyPromptText),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -180));
    await tester.pump();
    await tester.ensureVisible(find.text(dailyPromptText));
    await tester.pump();
    await tester.tap(find.text(dailyPromptText));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // Screen B controls — Brushes tray and Shade bar open automatically in Studio!
    expect(find.text('Easy'), findsOneWidget);
    expect(find.text('Studio'), findsOneWidget);
    expect(find.text('Tools'), findsOneWidget);
    expect(find.text('Brushes'), findsOneWidget);
    expect(find.text('Effects'), findsOneWidget);
    expect(find.text('Textures'), findsOneWidget);
    expect(find.text('Swatches'), findsOneWidget);
    expect(find.byKey(const ValueKey('tray_brushes')), findsOneWidget);
    expect(find.byKey(const ValueKey('shade_tone_slider')), findsOneWidget);

    // Rapidly navigate Tools -> Brushes -> Effects (with overlay Intensity) -> Textures -> Tools
    // pumping intermediate animation frames to verify zero transition overflows.
    Future<void> switchDockTab(String label) async {
      await tester.tap(find.text(label));
      for (final ms in const [16, 40, 80, 120, 160]) {
        await tester.pump(Duration(milliseconds: ms));
      }
    }

    await switchDockTab('Tools');
    expect(find.text('Studio Tools & Blending'), findsOneWidget);

    await switchDockTab('Effects');
    expect(find.text('1-Tap Finishing Overlays'), findsOneWidget);
    await tester.tap(find.text('Golden Hour Glow'));
    for (final ms in const [16, 60, 140]) {
      await tester.pump(Duration(milliseconds: ms));
    }
    expect(find.text('Intensity'), findsOneWidget);

    await switchDockTab('Textures');
    expect(find.text('Paper Surface'), findsOneWidget);
    await tester.ensureVisible(find.text('Cold-Press'));
    await tester.tap(find.text('Cold-Press'));
    await tester.pump(const Duration(milliseconds: 50));

    await switchDockTab('Tools');
    expect(find.text('Studio Tools & Blending'), findsOneWidget);
    expect(find.text('Symmetry'), findsOneWidget);
    await tester.ensureVisible(find.text('Mandala'));
    await tester.tap(find.text('Mandala'));
    await tester.pump(const Duration(milliseconds: 50));

    // Open Brushes tray and verify Favorites, Manage sheet, All tab, Crayons & Pastels
    await switchDockTab('Brushes');
    expect(find.text('Favorites'), findsOneWidget);
    await tester.tap(find.text('Favorites'));
    await tester.pump(const Duration(milliseconds: 120));
    expect(find.text('Wax Crayon'), findsOneWidget);
    expect(find.byKey(const ValueKey('btn_manage_favorites')), findsOneWidget);

    // Open Manage Favorite Brushes sheet, add & remove a brush directly
    await tester.tap(find.byKey(const ValueKey('btn_manage_favorites')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Favorite Brushes'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('manage_fav_inkWash')),
      220,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.byKey(const ValueKey('manage_fav_inkWash')));
    await tester.pump(const Duration(milliseconds: 150));
    await tester.tap(find.text('Done'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Ink Wash'), findsOneWidget);

    // Verify locked brush (€0.25/mo) opens BrushHaven PRO paywall, selects Single Item, and unlocks only that brush
    await tester.ensureVisible(find.text('Regular'));
    await tester.tap(find.text('Regular'));
    await tester.pump(const Duration(milliseconds: 160));
    final brushStripScroll = find.descendant(
      of: find.byKey(const ValueKey('list_brush_cards')),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('brush_card_dryBrush')),
      140,
      scrollable: brushStripScroll,
    );
    await tester.drag(brushStripScroll, const Offset(-80, 0));
    await tester.pump(const Duration(milliseconds: 120));
    await tester.tap(find.byKey(const ValueKey('brush_card_dryBrush')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byKey(const ValueKey('plan_pro_monthly')), findsOneWidget);
    expect(find.byKey(const ValueKey('plan_single_item')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('plan_pro_monthly')),
        matching: find.text('€4.00/mo'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('plan_single_item')),
        matching: find.text('€0.25/mo'),
      ),
      findsOneWidget,
    );
    await tester.ensureVisible(find.byKey(const ValueKey('plan_single_item')));
    await tester.tap(find.byKey(const ValueKey('plan_single_item')));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byKey(const ValueKey('btn_paywall_continue')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    // Airbrush should still be locked until bought
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('brush_card_airbrush')),
      -140,
      scrollable: brushStripScroll,
    );
    await tester.ensureVisible(find.byKey(const ValueKey('brush_card_airbrush')));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byKey(const ValueKey('brush_card_airbrush')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byKey(const ValueKey('plan_single_item')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('btn_paywall_close')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    // Switch to All tab to browse every brush in one strip
    await tester.ensureVisible(find.byKey(const ValueKey('chip_all_brushes')));
    await tester.tap(find.byKey(const ValueKey('chip_all_brushes')));
    await tester.pump(const Duration(milliseconds: 150));
    await tester.scrollUntilVisible(
      find.text('Soft Round'),
      -140,
      scrollable: brushStripScroll,
    );
    expect(find.text('Soft Round'), findsOneWidget);

    expect(find.text('Crayons'), findsOneWidget);
    expect(find.text('Pastels'), findsOneWidget);

    await tester.ensureVisible(find.text('Crayons'));
    await tester.tap(find.text('Crayons'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Wax Crayon'), findsOneWidget);

    await tester.ensureVisible(find.text('Pastels'));
    await tester.tap(find.text('Pastels'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Soft Pastel'), findsOneWidget);
    expect(find.text('Oil Pastel'), findsOneWidget);

    // Verify Tip & Angle overlay sheet opens without overflowing sidebar
    await tester.tap(find.byKey(const ValueKey('btn_tip_angle_sheet')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Brush Nib & Angle'), findsOneWidget);
    await tester.tap(find.text('45°'));
    await tester.pump(const Duration(milliseconds: 120));
    await tester.tap(find.byIcon(Icons.close_rounded).last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Verify visual Inside / Free box checkbox on the Kit/Recent palette strip
    expect(find.text('Inside'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('btn_lines_checkbox')));
    await tester.pump(const Duration(milliseconds: 120));
    expect(find.text('Free'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('btn_lines_checkbox')));
    await tester.pump(const Duration(milliseconds: 120));
    expect(find.text('Inside'), findsOneWidget);

    // Verify full Black-to-White Shade slider (already open, can close & reopen)
    expect(find.byKey(const ValueKey('shade_tone_slider')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('btn_shade_close')));
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.byKey(const ValueKey('shade_tone_slider')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('btn_shade_tone_toggle')));
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.byKey(const ValueKey('shade_tone_slider')), findsOneWidget);
    expect(find.text('Base'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('btn_shade_black')));
    await tester.pump(const Duration(milliseconds: 120));
    expect(find.text('-100%'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('btn_shade_white')));
    await tester.pump(const Duration(milliseconds: 120));
    expect(find.text('+100%'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('btn_shade_reset')));
    await tester.pump(const Duration(milliseconds: 120));
    expect(find.text('Base'), findsOneWidget);

    // Switch to Easy mode
    await tester.tap(find.byKey(const ValueKey('mode_pill_easy')));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Inside'), findsOneWidget);

    // Open Screen C Swatches half-sheet and inspect Seasonal harmony kit
    await tester.tap(find.text('Swatches'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.text('Plain'), findsOneWidget);
    expect(find.text('Combos'), findsOneWidget);
    expect(find.text('Mix'), findsOneWidget);
    expect(find.text('Gradient'), findsOneWidget);
    expect(find.text('Texture'), findsOneWidget);
    expect(find.text('Custom'), findsOneWidget);

    Future<void> unlockStudioFeatureViaPaywall(String featureKey) async {
      await tester.ensureVisible(
        find.byKey(ValueKey('btn_open_paywall_$featureKey')),
      );
      await tester.tap(
        find.byKey(ValueKey('btn_open_paywall_$featureKey')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.ensureVisible(find.byKey(const ValueKey('plan_single_item')));
    await tester.tap(find.byKey(const ValueKey('plan_single_item')));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(seconds: 5));
      await tester.tap(find.byKey(const ValueKey('btn_paywall_continue')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }

    // Locked Mix feature opens BrushHaven PRO paywall (€0.25/mo single vs €4.00/mo PRO)
    await tester.tap(find.text('Mix'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const ValueKey('locked_feature_mix')), findsOneWidget);
    await unlockStudioFeatureViaPaywall('mix');
    expect(find.byKey(const ValueKey('mix_dish_drag_target')), findsOneWidget);
    // Tap Lemon twice to add x2 count, and Cadmium once
    await tester.tap(find.byKey(const ValueKey('mix_source_Lemon_1')));
    await tester.pump(const Duration(milliseconds: 80));
    await tester.tap(find.byKey(const ValueKey('mix_source_Lemon_1')));
    await tester.pump(const Duration(milliseconds: 80));
    await tester.tap(find.byKey(const ValueKey('mix_source_Cadmium_2')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Lemon ×2'), findsOneWidget);
    expect(find.text('Cadmium ×1'), findsOneWidget);

    // Finger-swirl across the mixing dish
    await tester.drag(
      find.byKey(const ValueKey('mix_dish_gesture')),
      const Offset(90, 40),
    );
    await tester.pump(const Duration(milliseconds: 100));
    await tester.drag(
      find.byKey(const ValueKey('mix_dish_gesture')),
      const Offset(-80, 30),
    );
    await tester.pump(const Duration(milliseconds: 100));

    await tester.ensureVisible(find.byKey(const ValueKey('btn_add_mixed_to_palette')));
    await tester.tap(find.byKey(const ValueKey('btn_add_mixed_to_palette')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Save Mixed Color'), findsOneWidget);
    expect(find.text('Another Palette'), findsOneWidget);
    expect(find.text('+ New Palette'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('btn_mix_continue_palette')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    // Dish resets so the user can keep mixing for the same palette
    expect(find.text('Lemon ×2'), findsNothing);

    await tester.tap(find.text('Plain'));
    await tester.pump(const Duration(milliseconds: 200));

    await tester.tap(find.text('Combos'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Starlight Witch'), findsOneWidget);
    await tester.tap(find.text('Plain'));
    await tester.pump(const Duration(milliseconds: 200));

    final categoryScrollable = find.descendant(
      of: find.byKey(const ValueKey('swatch_category_bar')),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('Seasonal'),
      140.0,
      scrollable: categoryScrollable,
    );
    await tester.tap(find.text('Seasonal'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.textContaining(currentSeason.swatchKitName), findsOneWidget);

    // Verify Gradient & Texture remain locked after buying Mix alone, then unlock separately via Paywall (€0.25/mo)
    await tester.tap(find.text('Gradient'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.byKey(const ValueKey('locked_feature_gradient')),
      findsOneWidget,
    );
    await unlockStudioFeatureViaPaywall('gradient');
    expect(find.text('Atmospheric Skies'), findsOneWidget);

    await tester.tap(find.text('Texture'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.byKey(const ValueKey('locked_feature_textures')),
      findsOneWidget,
    );
    await unlockStudioFeatureViaPaywall('textures');
    expect(find.text('Paper, Linen & Weave'), findsOneWidget);

    // Close Swatches and test exact +/- steppers & 1px brush size
    await tester.tap(find.byKey(const ValueKey('btn_close_swatches_sheet')));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byKey(const ValueKey('mode_pill_studio')));
    await tester.pump(const Duration(milliseconds: 200));

    final sizeBeforeText = tester.widget<Text>(
      find.byKey(const ValueKey('lbl_brush_size_px')),
    ).data!;
    final sizeBefore = int.parse(sizeBeforeText.replaceAll('px', ''));
    await tester.tap(find.byKey(const ValueKey('btn_size_plus')));
    await tester.pump(const Duration(milliseconds: 80));
    expect(find.text('${sizeBefore + 1}px'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('btn_size_minus')));
    await tester.pump(const Duration(milliseconds: 80));
    expect(find.text('${sizeBefore}px'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('btn_opacity_minus')));
    await tester.pump(const Duration(milliseconds: 80));
    expect(find.text('99%'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('btn_opacity_plus')));
    await tester.pump(const Duration(milliseconds: 80));
    expect(find.text('100%'), findsOneWidget);
  });

  testWidgets(
      'Store vs Personal Gallery: free bookmarking, paid purchasing, and Mix grouped hues',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ColoringStudioApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    await signUpMember(tester, email: 'gallery@brushhaven.app');

    // Personal Gallery starts with 0 items in My Library (not the store catalog)
    await tester.tap(find.text('Gallery'));
    await tester.pump(const Duration(milliseconds: 180));
    expect(find.text('My Library (0)'), findsOneWidget);
    expect(find.text('Your personal Library is empty'), findsOneWidget);

    // Return to Home Store, bookmark a free pic ('Anime Illustration #1'), and verify it appears in My Library
    await tester.tap(find.text('Browse Store'));
    await tester.pump(const Duration(milliseconds: 180));
    final storeHeader = find.textContaining('Coloring Store');
    await tester.scrollUntilVisible(
      storeHeader,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(storeHeader, findsOneWidget);

    final bookmarkBtn = find.byKey(const ValueKey('btn_bookmark_free_anime_01'));
    await tester.scrollUntilVisible(
      bookmarkBtn,
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(bookmarkBtn);
    await tester.pump(const Duration(milliseconds: 80));
    await tester.tap(bookmarkBtn);
    await tester.pump(const Duration(milliseconds: 180));

    await tester.tap(find.text('Gallery'));
    await tester.pump(const Duration(milliseconds: 180));
    expect(find.text('My Library (1)'), findsOneWidget);
    expect(find.text('Anime Illustration #1'), findsOneWidget);

    // Unbookmark directly from Gallery Library
    await tester.tap(find.byKey(const ValueKey('btn_bookmark_free_anime_01')));
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('My Library (0)'), findsOneWidget);

    // Purchase a paid pic from Store and confirm it stays in My Library
    await tester.tap(find.text('Browse Store'));
    await tester.pump(const Duration(milliseconds: 180));
    final paidFilter = find.byKey(const ValueKey('store_filter_paid'));
    await tester.scrollUntilVisible(
      paidFilter,
      220,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(paidFilter);
    await tester.pump(const Duration(milliseconds: 60));
    await tester.tap(paidFilter);
    await tester.pump(const Duration(milliseconds: 180));
    final paidCard = find.text('Anime Pro Collector #1');
    await tester.scrollUntilVisible(
      paidCard,
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(paidCard);
    await tester.pump(const Duration(milliseconds: 80));
    await tester.tap(paidCard);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('plan_single_item')),
        matching: find.text('€0.10'),
      ),
      findsOneWidget,
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('btn_purchase_add_library')),
    );
    await tester.pump(const Duration(milliseconds: 80));
    await tester.tap(find.byKey(const ValueKey('btn_purchase_add_library')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 5));

    await tester.tap(find.text('Gallery'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('My Library (1)'), findsOneWidget);
    expect(find.text('Anime Pro Collector #1'), findsOneWidget);

    // Open Studio and check Mix hue groups (Reds, Skin, Blues)
    await tester.tap(find.text('Anime Pro Collector #1'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Swatches'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.tap(find.text('Mix'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.ensureVisible(
      find.byKey(const ValueKey('btn_open_paywall_mix')),
    );
    await tester.tap(find.byKey(const ValueKey('btn_open_paywall_mix')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.ensureVisible(find.byKey(const ValueKey('plan_single_item')));
    await tester.tap(find.byKey(const ValueKey('plan_single_item')));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byKey(const ValueKey('btn_paywall_continue')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Core Studio Primaries'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('mix_hue_chip_reds')));
    await tester.tap(find.byKey(const ValueKey('mix_hue_chip_reds')));
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text('Reds • Warm Scarlet & Coral'), findsOneWidget);
    expect(find.text('Reds • Cool Crimson & Berry'), findsOneWidget);
  });

  testWidgets(
      'Story Inspo viewer supports live pixel color picking on the Inspo image and Mixer Inspo button',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ColoringStudioApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    await signUpMember(tester, email: 'story@brushhaven.app');

    // Open Stories tab -> open Barnaby's Midnight Bakery -> unlock €3.00 pack -> Scene 1 Studio
    await tester.tap(find.text('Stories'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    final barnabyCard = find.text("Barnaby's Midnight Bakery").first;
    await tester.ensureVisible(barnabyCard);
    await tester.pump();
    await tester.tap(barnabyCard);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('FREE'), findsNothing);
    expect(find.text('Color Scene 1'), findsNothing);
    await tester.tap(
      find.byKey(const ValueKey('btn_unlock_story_story_barnaby_bakery_1')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Unlock 1 Pack • €1.00 Forever'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('btn_story_paywall_continue')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // Tap floating Ch.1 Inspo pill -> verify StoryInspoSheet + InteractiveInspoPicker
    expect(find.byKey(const ValueKey('btn_story_inspo')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('btn_story_inspo')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byKey(const ValueKey('inspo_eyedropper_surface')), findsOneWidget);
    // Allow asset decode to finish inside runAsync, then ensure surface visible & tap
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pump();

    await tester.ensureVisible(
      find.byKey(const ValueKey('inspo_eyedropper_surface')),
    );
    await tester.tap(find.byKey(const ValueKey('inspo_eyedropper_surface')));
    await tester.pump(const Duration(milliseconds: 120));
    expect(find.textContaining('Brush set to #'), findsOneWidget);
    expect(find.text('+ Add to Kit'), findsOneWidget);

    // Close Inspo sheet via Paint button and open Swatches -> Mix -> verify Inspo picker chip
    await tester.ensureVisible(find.text('Paint'));
    await tester.tap(find.text('Paint'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Swatches'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.tap(find.text('Mix'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.ensureVisible(
      find.byKey(const ValueKey('btn_open_paywall_mix')),
    );
    await tester.tap(find.byKey(const ValueKey('btn_open_paywall_mix')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.ensureVisible(find.byKey(const ValueKey('plan_single_item')));
    await tester.tap(find.byKey(const ValueKey('plan_single_item')));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byKey(const ValueKey('btn_paywall_continue')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byKey(const ValueKey('btn_mix_pick_from_inspo')), findsOneWidget);

    // Close Swatches, then zoom in & verify canvas position stays locked across dock tabs, brushes, Swatches & Nib Settings
    await tester.tap(find.byKey(const ValueKey('btn_close_swatches_sheet')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.byIcon(Icons.more_vert_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 220));
    await tester.tap(find.text('Zoom In'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    final zoomedRectBefore =
        tester.getRect(find.byKey(const ValueKey('canvas_paper_surface')));

    await tester.tap(find.text('Tools'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      tester.getRect(find.byKey(const ValueKey('canvas_paper_surface'))),
      zoomedRectBefore,
    );

    await tester.tap(find.text('Brushes'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byKey(const ValueKey('btn_tip_angle_sheet')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byIcon(Icons.close_rounded).last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      tester.getRect(find.byKey(const ValueKey('canvas_paper_surface'))),
      zoomedRectBefore,
    );

    await tester.tap(find.byKey(const ValueKey('btn_studio_back')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 220));
    expect(find.text('Leave Coloring Studio?'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('btn_studio_keep_coloring')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byKey(const ValueKey('btn_story_inspo')), findsOneWidget);
  });

  testWidgets(
      'exportCompositePngBytes renders painted strokes & outlines and MyWorksStrip renders InProgressArtworkPreview',
      (WidgetTester tester) async {
    final controller = ColoringCanvasController();
    final appState = AppStateController();
    addTearDown(controller.dispose);
    addTearDown(appState.dispose);

    Uint8List? exportedPng;
    int imgW = 0;
    int imgH = 0;
    int redPixels = 0;
    int darkOutlinePixels = 0;
    int paperPixels = 0;

    await tester.runAsync(() async {
      await controller.selectPage(0);
      expect(controller.currentArt, isNotNull);

      controller.setWorkspaceMode(WorkspaceMode.studio);
      controller.setStayInsideLines(false);
      controller.selectTool(BrushTool.pen);
      controller.setBrushSize(36);
      controller.setBrushOpacity(1.0);
      controller.selectSwatch(
        const AppSwatch.solid(name: 'Test Crimson', color: Color(0xFFE11D48)),
      );

      controller.handlePointerDown(const Offset(512, 640));
      controller.handlePointerMove(const Offset(560, 640));
      controller.handlePointerUp();

      exportedPng = await controller.exportCompositePngBytes();
      expect(exportedPng, isNotNull);

      final codec = await ui.instantiateImageCodec(exportedPng!);
      final frame = await codec.getNextFrame();
      final img = frame.image;
      imgW = img.width;
      imgH = img.height;
      final bd = await img.toByteData(format: ui.ImageByteFormat.rawRgba);
      img.dispose();
      codec.dispose();

      final rgba = bd!.buffer.asUint8List();
      for (int i = 0; i < rgba.length; i += 4) {
        final r = rgba[i];
        final g = rgba[i + 1];
        final b = rgba[i + 2];
        final a = rgba[i + 3];
        if (a > 240 && r > 180 && g < 80 && b < 110) {
          redPixels++;
        } else if (a > 240 && r < 60 && g < 60 && b < 60) {
          darkOutlinePixels++;
        } else if (a > 240 && r > 235 && g > 230 && b > 220) {
          paperPixels++;
        }
      }
    });

    expect(imgW, 1024);
    expect(imgH, 1280);
    expect(redPixels, greaterThan(500));
    expect(darkOutlinePixels, greaterThan(500));
    expect(paperPixels, greaterThan(10000));
    expect(controller.hasProgressForPage(0), isTrue);

    final themeCtrl = AppThemeController(
      atmosphere: SeasonalAtmosphereProvider(clock: () => DateTime(2026, 12, 10)),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MyWorksStrip(
            appState: appState,
            canvasController: controller,
            deskColors: themeCtrl.colors,
            onResumePage: (_) {},
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(InProgressArtworkPreview), findsOneWidget);
  });

  testWidgets(
    'Transparent sticker pages block exterior spills & export transparent PNGs',
    (WidgetTester tester) async {
      final controller = ColoringCanvasController();
      addTearDown(controller.dispose);
      final stickerIdx = ColoringPages.indexById('sticker_xmas_cocoa_mug');
      final controllerSticker = controller;

      late int imgW;
      late int imgH;
      late int cornerAlpha;
      late int darkOutlinePixels;
      late int whiteDieCutPixels;
      late int transparentExteriorPixels;

      await tester.runAsync(() async {
        await controllerSticker.selectPage(stickerIdx);
        final art = controllerSticker.currentArt!;
        expect(art.stickerBaseImage, isNotNull);
        // Top-left transparent exterior must be blocked against accidental fills
        expect(art.wallMask[0], 1);

        final pngBytes = await controllerSticker.exportCompositePngBytes();
        expect(pngBytes, isNotNull);
        expect(pngBytes!.length, greaterThan(5000));

        final codec = await ui.instantiateImageCodec(pngBytes);
        final frame = await codec.getNextFrame();
        final img = frame.image;
        imgW = img.width;
        imgH = img.height;
        final bd = await img.toByteData(format: ui.ImageByteFormat.rawRgba);
        img.dispose();
        codec.dispose();

        final rgba = bd!.buffer.asUint8List();
        cornerAlpha = rgba[3];
        darkOutlinePixels = 0;
        whiteDieCutPixels = 0;
        transparentExteriorPixels = 0;

        for (int i = 0; i < rgba.length; i += 4) {
          final r = rgba[i];
          final g = rgba[i + 1];
          final b = rgba[i + 2];
          final a = rgba[i + 3];
          if (a == 0) {
            transparentExteriorPixels++;
          } else if (a > 240 && r < 60 && g < 60 && b < 60) {
            darkOutlinePixels++;
          } else if (a > 240 && r > 235 && g > 230 && b > 220) {
            whiteDieCutPixels++;
          }
        }
      });

      expect(imgW, 1024);
      expect(imgH, 1280);
      expect(cornerAlpha, 0);
      expect(transparentExteriorPixels, greaterThan(100000));
      expect(whiteDieCutPixels, greaterThan(10000));
      expect(darkOutlinePixels, greaterThan(500));
    },
  );

  testWidgets(
    'Open Studio launches Open Canvas with A3/A4/Postcard presets and rotatable/resizable clipped stickers',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const ColoringStudioApp());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      final guestBtn = find.text('Continue as Guest');
      await tester.ensureVisible(guestBtn);
      await tester.tap(guestBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 140));

      // Tap Open Studio FAB on Home -> opens Blank Canvas Studio + Choose Canvas Format sheet
      await tester.tap(find.byKey(const ValueKey('fab_open_studio')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Choose Canvas Format'), findsOneWidget);
      expect(find.byKey(const ValueKey('canvas_preset_a3')), findsOneWidget);
      expect(find.byKey(const ValueKey('canvas_preset_a4')), findsOneWidget);
      expect(find.byKey(const ValueKey('canvas_preset_postcard')), findsOneWidget);

      // Select Postcard (3:2 landscape)
      await tester.ensureVisible(
        find.byKey(const ValueKey('canvas_preset_postcard')),
      );
      await tester.tap(find.byKey(const ValueKey('canvas_preset_postcard')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Postcard'), findsOneWidget);

      // Stamp a sticker onto the Postcard canvas & verify Size + Rotation controls
      await tester.tap(find.byKey(const ValueKey('btn_add_canvas_sticker')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));
      // Verify Cards tab is also available alongside Stickers in Open Canvas sheet
      expect(find.byKey(const ValueKey('tab_canvas_cards')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('tab_canvas_cards')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));
      expect(
        find.byKey(const ValueKey('pick_canvas_card_card_bday_sweetest')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('btn_color_card_card_bday_sweetest')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('tab_canvas_stickers')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));
      await tester.tap(find.byKey(const ValueKey('pick_colored_sticker_0')));
      await tester.pump();
      for (int i = 0; i < 30; i++) {
        if (find
            .byKey(const ValueKey('selected_sticker_controls'))
            .evaluate()
            .isNotEmpty) {
          break;
        }
        await tester.runAsync(() async {
          await Future<void>.delayed(const Duration(milliseconds: 150));
        });
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(
        find.byKey(const ValueKey('selected_sticker_controls')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('slider_sticker_size')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('slider_sticker_angle')),
        findsOneWidget,
      );

      // Deselect sticker via Done, then long-press on the sticker on canvas to re-select & move/rotate it
      await tester.tap(find.byKey(const ValueKey('btn_sticker_done')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));
      expect(
        find.byKey(const ValueKey('selected_sticker_controls')),
        findsNothing,
      );

      final paperCenter = tester.getCenter(
        find.byKey(const ValueKey('canvas_paper_surface')),
      );
      final holdGesture = await tester.startGesture(paperCenter);
      await tester.pump(const Duration(milliseconds: 520));
      expect(
        find.byKey(const ValueKey('selected_sticker_controls')),
        findsOneWidget,
      );
      await holdGesture.moveBy(const Offset(24, -18));
      await tester.pump(const Duration(milliseconds: 60));
      await holdGesture.up();
      await tester.pump(const Duration(milliseconds: 120));
      expect(
        find.byKey(const ValueKey('selected_sticker_controls')),
        findsOneWidget,
      );

      // Verify PNG export on Postcard canvas strictly preserves Postcard dimensions (1350x900)
      final controller = ColoringCanvasController();
      addTearDown(controller.dispose);
      late int exportW;
      late int exportH;
      await tester.runAsync(() async {
        await controller.selectPage(ColoringPages.indexById('blank_canvas'));
        await controller.setCanvasPreset(CanvasPreset.postcard);
        await controller.addStickerFromAsset(
          'assets/stickers/christmas_colored/santa.png',
          'Waving Santa',
        );
        // Oversized sticker protruding outside top-left edge is clipped strictly to 1350x900
        controller.updateSelectedSticker(
          position: const Offset(10, 10),
          size: 700,
          angleDeg: 28,
        );
        final bytes = await controller.exportCompositePngBytes();
        expect(bytes, isNotNull);
        final codec = await ui.instantiateImageCodec(bytes!);
        final frame = await codec.getNextFrame();
        exportW = frame.image.width;
        exportH = frame.image.height;
        frame.image.dispose();
        codec.dispose();
      });
      expect(exportW, 1350);
      expect(exportH, 900);
    },
  );

  testWidgets(
    'Try & Buy Separate Tools cart, receipt editing, Settings monthly receipt & future calendar lock',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const ColoringStudioApp());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));

      await signUpMember(tester, email: 'tools@brushhaven.app');

      // Tap "Purchase Separate Tools" from Home Hero Card
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -140));
      await tester.pump();
      await tester.ensureVisible(
        find.byKey(const ValueKey('btn_try_separate_tools')),
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('btn_try_separate_tools')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.byKey(const ValueKey('pad_try_tools')), findsOneWidget);
      final tryCanvasSurface = find.descendant(
        of: find.byKey(const ValueKey('pad_try_tools')),
        matching: find.byKey(const ValueKey('canvas_paper_surface')),
      );
      expect(tryCanvasSurface, findsOneWidget);
      final paperRect = tester.getSize(tryCanvasSurface);
      expect(paperRect.width, greaterThan(40));
      expect(paperRect.height, greaterThan(40));
      expect(find.text('Try & Buy Single Tools'), findsOneWidget);

      // Draw interactively on the Try Pad
      final padCenter = tester.getCenter(
        find.byKey(const ValueKey('pad_try_tools')),
      );
      await tester.dragFrom(padCenter, const Offset(48, 22));
      await tester.pump(const Duration(milliseconds: 80));

      // Verify authentic Studio panels inside Try & Buy: Gradient, Mix & Textures
      await tester.ensureVisible(find.byKey(const ValueKey('tab_try_gradient')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('tab_try_gradient')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 140));
      expect(find.byKey(const ValueKey('try_grad_0_0')), findsOneWidget);
      expect(find.byKey(const ValueKey('btn_try_grad_fill')), findsOneWidget);
      expect(find.byKey(const ValueKey('btn_try_grad_brush')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('btn_try_grad_brush')));
      await tester.pump();
      await tester.dragFrom(padCenter, const Offset(60, 14));
      await tester.pump(const Duration(milliseconds: 80));

      await tester.ensureVisible(find.byKey(const ValueKey('tab_try_mix')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('tab_try_mix')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 160));
      expect(find.byType(ArtistMixingPaletteView), findsOneWidget);
      expect(find.byKey(const ValueKey('mix_dish_gesture')), findsOneWidget);

      await tester.ensureVisible(find.byKey(const ValueKey('tab_try_textures')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('tab_try_textures')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 140));
      expect(find.byKey(const ValueKey('try_tex_0_0')), findsOneWidget);

      // Return to All tab and add Gradient feature (€0.25/mo) and Highlighter brush (€0.25/mo) to Cart
      await tester.ensureVisible(find.byKey(const ValueKey('tab_try_all')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('tab_try_all')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));

      await tester.tap(
        find.byKey(
          ValueKey('btn_cart_toggle_${StudioFeature.gradient.storageKey}'),
        ),
      );
      await tester.pump();
      final verticalTryList = find
          .byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          )
          .last;
      await tester.scrollUntilVisible(
        find.byKey(
          ValueKey('btn_cart_toggle_${BrushTool.highlighter.purchaseKey}'),
        ),
        120,
        scrollable: verticalTryList,
      );
      await tester.tap(
        find.byKey(
          ValueKey('btn_cart_toggle_${BrushTool.highlighter.purchaseKey}'),
        ),
      );
      await tester.pump();
      expect(find.text('€0.50/mo'), findsOneWidget);

      // Continue to Pay -> inspect receipt, unselect Highlighter -> pay €0.25/mo
      await tester.tap(find.byKey(const ValueKey('btn_tools_continue_pay')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Monthly Tools Receipt'), findsOneWidget);
      expect(find.text('Total: €0.50/mo'), findsOneWidget);

      await tester.tap(
        find.byKey(
          ValueKey('chk_receipt_${BrushTool.highlighter.purchaseKey}'),
        ),
      );
      await tester.pump();
      expect(find.text('Total: €0.25/mo'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('btn_receipt_pay_now')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));

      // Returned to Home cleanly; scroll back up and open Settings via aligned Profile shortcut
      await tester.ensureVisible(
        find.byKey(const ValueKey('btn_header_account')),
      );
      await tester.pump();
      expect(find.byKey(const ValueKey('badge_header_pro')), findsWidgets);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('badge_header_pro')),
        matching: find.text('STANDARD'),
      ),
      findsWidgets,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('badge_header_pro')),
        matching: find.text('PRO'),
      ),
      findsNothing,
    );
      await tester.tap(find.byKey(const ValueKey('btn_header_account')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      // Verify clean Settings: itemized Monthly Receipt shows Gradient Fills (€0.25/mo)
      // and Advanced Settings starts collapsed
      expect(
        find.byKey(const ValueKey('section_settings_subscription')),
        findsOneWidget,
      );
      expect(find.text('Monthly Purchases Receipt'), findsOneWidget);
      expect(find.text(StudioFeature.gradient.label), findsOneWidget);
      expect(find.text('€0.25/mo'), findsWidgets);
      expect(find.text('Paper Texture Overlay'), findsNothing);
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('tile_advanced_settings')),
        180,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -160));
      await tester.pump();
      await tester.ensureVisible(
        find.byKey(const ValueKey('tile_advanced_settings')),
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('tile_advanced_settings')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 220));
      expect(find.text('Paper Texture Overlay'), findsOneWidget);

      // Verify future days in Daily Ritual Calendar stay locked until midnight
      final nextDay = DateTime.now().day + 1;
      if (nextDay <= 28) {
        await tester.tap(find.text('Daily'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 220));
        final dailyScrollable = find
            .descendant(
              of: find.byType(DailyChallengeTab),
              matching: find.byType(Scrollable),
            )
            .first;
        await tester.scrollUntilVisible(
          find.byKey(ValueKey('calendar_day_$nextDay')),
          180,
          scrollable: dailyScrollable,
        );
        await tester.drag(dailyScrollable, const Offset(0, -140));
        await tester.pump();
        await tester.ensureVisible(
          find.byKey(ValueKey('calendar_day_$nextDay')),
        );
        await tester.pump();
        expect(
          find.descendant(
            of: find.byKey(ValueKey('calendar_day_$nextDay')),
            matching: find.byIcon(Icons.lock_rounded),
          ),
          findsOneWidget,
        );
        await tester.tap(find.byKey(ValueKey('calendar_day_$nextDay')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.textContaining('unlocks after midnight'), findsOneWidget);
      }
    },
  );

  testWidgets(
    'App language defaults to English, can be switched in Sign-In & Settings, and persists across restart',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      // 1. Fresh install defaults automatically to English
      await tester.pumpWidget(const ColoringStudioApp());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));

      expect(find.text('Continue as Guest'), findsOneWidget);
      expect(find.text('Sign In'), findsWidgets);
      expect(find.text('EN'), findsOneWidget);

      // 2. Switch language directly on the Sign-In screen to French
      await tester.tap(find.byKey(const ValueKey('btn_auth_language')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 220));
      await tester.tap(find.byKey(const ValueKey('auth_lang_fr')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(
        find.descendant(
          of: find.byKey(const ValueKey('btn_auth_language')),
          matching: find.text('FR'),
        ),
        findsOneWidget,
      );
      expect(find.text('Continuer en invité'), findsOneWidget);

      // Enter app as Guest -> Home & Nav render in French
      await tester.ensureVisible(find.text('Continuer en invité'));
      await tester.tap(find.text('Continuer en invité'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 180));

      expect(find.text('Accueil'), findsOneWidget);
      expect(find.text('Histoires'), findsOneWidget);
      expect(find.text('Paramètres'), findsOneWidget);
      expect(find.text('Acheter Outils Séparés'), findsOneWidget);

      // 3. Switch language from Settings to Spanish
      await tester.tap(find.text('Paramètres'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 180));

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('settings_lang_es')),
        180,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.drag(find.byType(Scrollable).last, const Offset(0, -140));
      await tester.pump();
      await tester.ensureVisible(
        find.byKey(const ValueKey('settings_lang_es')),
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('settings_lang_es')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 160));

      expect(find.text('Inicio'), findsOneWidget);
      expect(find.text('Ajustes'), findsOneWidget);
      expect(find.text('Idioma de la App'), findsOneWidget);

      // 4. Simulate closing & reopening the app (new ColoringStudioApp instance with same storage)
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      await tester.pumpWidget(const ColoringStudioApp());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));

      // Still Spanish — Guest restarts to AuthScreen and language did NOT revert to English!
      expect(find.text('ES'), findsOneWidget);
      expect(find.text('Continuar como Invitado'), findsOneWidget);
      await tester.ensureVisible(find.text('Continuar como Invitado'));
      await tester.tap(find.text('Continuar como Invitado'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('Inicio'), findsOneWidget);
      expect(find.text('Ajustes'), findsOneWidget);
      expect(find.text('Home'), findsNothing);
    },
  );

  testWidgets(
    'Guests cannot become PRO or purchase tools and are prompted to sign in or create an account',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const ColoringStudioApp());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));

      final guestBtn = find.text('Continue as Guest');
      await tester.ensureVisible(guestBtn);
      await tester.tap(guestBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 160));

      // Guest header tag shows STANDARD (not PRO)
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('badge_header_pro')),
          matching: find.text('STANDARD'),
        ),
        findsWidgets,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('badge_header_pro')),
          matching: find.text('PRO'),
        ),
        findsNothing,
      );

      // Guest tapping Get PRO on Home Hero opens Paywall but blocks on Continue with Account Required
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -140));
      await tester.pump();
      await tester.ensureVisible(find.byKey(const ValueKey('btn_hero_get_pro')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('btn_hero_get_pro')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      await tester.tap(find.byKey(const ValueKey('btn_paywall_continue')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 220));
      expect(
        find.byKey(const ValueKey('dialog_account_required')),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const ValueKey('btn_account_required_cancel')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      await tester.tap(find.byKey(const ValueKey('btn_paywall_close')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 320));

      // In Settings, Guest sees compact Sign In / Up button, NO cheat toggle, and Subscribe prompts Account Required
      await tester.tap(find.text('Settings'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 220));

      expect(
        find.byKey(const ValueKey('switch_monthly_subscription')),
        findsNothing,
      );

      expect(
        find.descendant(
          of: find.byKey(const ValueKey('btn_settings_account_auth')),
          matching: find.text('Sign In / Up'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('btn_settings_account_auth')),
          matching: find.text('Sign In / Sign Up'),
        ),
        findsNothing,
      );
      final editBtnSize = tester.getSize(
        find.byKey(const ValueKey('btn_settings_edit_profile')),
      );
      final authBtnSize = tester.getSize(
        find.byKey(const ValueKey('btn_settings_account_auth')),
      );
      expect(authBtnSize.height, editBtnSize.height);

      await tester.ensureVisible(
        find.byKey(const ValueKey('btn_settings_subscribe_pro')),
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('btn_settings_subscribe_pro')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 220));
      expect(
        find.byKey(const ValueKey('dialog_account_required')),
        findsOneWidget,
      );

      await tester.tap(
        find.byKey(const ValueKey('btn_account_required_signin')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.byKey(const ValueKey('btn_auth_language')), findsOneWidget);
      expect(find.text('Create Account'), findsNothing);
      expect(find.text('Sign Up'), findsOneWidget);
    },
  );

  testWidgets(
    'Story packs cost €1.00 forever, exclude Monthly PRO, show LOCKED on scenes and OWNED on scenes & packs',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const ColoringStudioApp());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      await signUpMember(tester, email: 'storypacks@brushhaven.app');

      // Home Hero "Unlock Your Way" clarifies €4.00/mo excludes Story Packs (€1.00 forever)
      expect(
        find.textContaining('excl. Story Packs', findRichText: true),
        findsOneWidget,
      );

      // 1. Purchase Monthly PRO (€4.00/mo) from Settings Plans Wall -> verify Story Packs stay LOCKED
      await tester.tap(find.text('Settings'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(
        find.byKey(const ValueKey('switch_monthly_subscription')),
        findsNothing,
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('btn_settings_subscribe_pro')),
      );
      await tester.pump();
      await tester.tap(
        find.byKey(const ValueKey('btn_settings_subscribe_pro')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.byKey(const ValueKey('plan_pro_monthly')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('btn_paywall_continue')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('PRO ACTIVE'), findsOneWidget);

      await tester.tap(find.text('Stories'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 220));
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('badge_header_pro')),
          matching: find.text('PRO'),
        ),
        findsWidgets,
      );
      expect(find.textContaining('Ch.1–2 Free'), findsNothing);

      final barnabyCard = find.text("Barnaby's Midnight Bakery").first;
      await tester.ensureVisible(barnabyCard);
      await tester.pump();
      await tester.tap(barnabyCard);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Color Scene 1'), findsNothing);
      expect(find.text('LOCKED'), findsWidgets);
      expect(find.text('€1.00 PACK'), findsNothing);
      expect(
        find.byKey(const ValueKey('btn_unlock_story_pack_barnaby_bakery')),
        findsOneWidget,
      );

      // 2. Open dedicated Story Packs paywall -> verify NO Monthly PRO plan, multi-select 2 packs (€2.00)
      await tester.tap(
        find.byKey(const ValueKey('btn_unlock_story_pack_barnaby_bakery')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.byKey(const ValueKey('plan_pro_monthly')), findsNothing);
      expect(find.text('Unlock 1 Pack • €1.00 Forever'), findsOneWidget);

      final lanternOption = find.byKey(
        const ValueKey('story_pack_option_little_lantern_christmas'),
      );
      await tester.ensureVisible(lanternOption);
      await tester.pump();
      await tester.tap(lanternOption);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));

      expect(find.text('Unlock 2 Packs • €2.00 Forever'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey('btn_story_paywall_continue')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      // All scenes of Barnaby's Midnight Bakery show OWNED (in AppBar + on each scene)
      expect(find.text('OWNED'), findsWidgets);
      expect(find.text('Color Scene 1'), findsOneWidget);

      // Navigate back -> Pack cards show OWNED / Owned, while Moonlit Garden remains €1.00 Pack
      await tester.pageBack();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('OWNED'), findsWidgets);
      expect(find.textContaining('Owned'), findsWidgets);
      expect(find.text('10 scenes • €1.00 Pack'), findsWidgets);

      // 3. Verify Settings receipt lists owned Story Packs permanently (no PRO toggle exists)
      await tester.tap(find.text('Settings'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 220));
      expect(
        find.byKey(const ValueKey('switch_monthly_subscription')),
        findsNothing,
      );
      expect(
        find.textContaining("Barnaby's Midnight Bakery"),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Preset Lifetime PRO accounts (Dorra, Maram, Youssef) unlock all packs & drops forever and allow password change in Edit Profile',
    (WidgetTester tester) async {
      // 1. Unit check on all 3 Lifetime VIP PRO accounts (Dorra, Maram, Youssef)
      final unitState = AppStateController();
      // Even if a non-VIP account named 'Dorra' exists, username login prefers Lifetime VIP
      expect(
        await unitState.signUp(
          name: 'Dorra',
          email: 'dorra.nonvip@brushhaven.app',
          password: 'user123',
          avatarColorValue: 0xFF2563EB,
          avatarIconIndex: 0,
        ),
        isNull,
      );
      expect(unitState.isLifetimeProAccount, isFalse);
      await unitState.signOut();

      for (final creds in const [
        ('Dorra', 'dorra@vip.brushhaven.app', 'Dorra123*'),
        ('Maram', 'maram@vip.brushhaven.app', 'Maram123*'),
        ('Youssef', 'youssef@vip.brushhaven.app', 'Youssef123*'),
      ]) {
        expect(
          await unitState.signIn(email: creds.$1, password: creds.$3),
          isNull,
        );
        expect(unitState.currentUser?.email, creds.$2);
        expect(unitState.isLifetimeProAccount, isTrue);
        expect(unitState.hasMonthlySubscription, isTrue);
        for (final book in StoriesData.all) {
          expect(unitState.isStoryPackPurchased(book.id), isTrue);
        }
        for (final page in ColoringPages.all) {
          expect(unitState.isPagePurchased(page), isTrue);
        }
        for (final feat in StudioFeature.values) {
          expect(unitState.isFeatureUnlocked(feat), isTrue);
        }
        for (final tool in BrushTool.values) {
          expect(unitState.isBrushUnlocked(tool), isTrue);
        }
        // Future billing checks never lock any Lifetime VIP account
        await unitState.processBillingCycleCheck(
          now: DateTime.now().add(const Duration(days: 3650)),
        );
        expect(unitState.isLifetimeProAccount, isTrue);
        await unitState.signOut();

        // Also works with VIP email directly
        expect(
          await unitState.signIn(email: creds.$2, password: creds.$3),
          isNull,
        );
        expect(unitState.isLifetimeProAccount, isTrue);
        await unitState.signOut();
      }

      // Blank newPassword keeps existing password for Youssef
      expect(
        await unitState.signIn(email: 'Youssef', password: 'Youssef123*'),
        isNull,
      );
      await unitState.updateProfile(
        name: 'Youssef',
        bio: 'Updated bio',
        avatarColorValue: unitState.currentUser!.avatarColorValue,
        avatarIconIndex: 0,
        newPassword: '',
      );
      await unitState.signOut();
      expect(await unitState.signIn(email: 'Youssef', password: 'Youssef123*'), isNull);
      await unitState.signOut();

      // 2. Full UI Sign-In flow as Dorra -> Stories & Store unlocked -> Edit Profile password change
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const ColoringStudioApp());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'Dorra');
      await tester.enterText(fields.at(1), 'Dorra123*');
      await tester.tap(find.text('Sign In').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      // Header badge shows PRO & Home shows PRO UNLOCKED
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('badge_header_pro')),
          matching: find.text('PRO'),
        ),
        findsOneWidget,
      );
      expect(find.text('PRO UNLOCKED'), findsOneWidget);

      // All Story Packs show OWNED and scenes are immediately unlock-free
      await tester.tap(find.text('Stories'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 220));
      expect(find.text('OWNED'), findsWidgets);
      expect(find.text('10 scenes • €1.00 Pack'), findsNothing);

      // Open Settings -> PRO LIFETIME shown -> Edit Profile -> change password
      await tester.tap(find.text('Settings'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 220));
      expect(find.text('PRO LIFETIME'), findsOneWidget);
      expect(
        find.text('Lifetime VIP PRO • €0.00 Free Forever (Never Locks)'),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('btn_settings_edit_profile')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 280));
      await tester.enterText(
        find.byKey(const ValueKey('input_edit_profile_password')),
        'Dorra999*',
      );
      await tester.tap(find.byKey(const ValueKey('btn_edit_profile_save')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      // Sign Out -> old password fails -> new password succeeds with PRO intact
      await tester.tap(find.byKey(const ValueKey('btn_settings_account_auth')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      final signInFields = find.byType(TextField);
      await tester.enterText(signInFields.at(0), 'Dorra');
      await tester.enterText(signInFields.at(1), 'Dorra123*');
      await tester.tap(find.text('Sign In').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 160));
      expect(find.textContaining('Incorrect password'), findsOneWidget);

      await tester.enterText(signInFields.at(1), 'Dorra999*');
      await tester.tap(find.text('Sign In').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('badge_header_pro')),
          matching: find.text('PRO'),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Animated artistic loader leads to AuthScreen on fresh install, Remember Me skips re-login, and Standard Sign-Up/In shows Plans Wall with X to Home',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      // 1. Fresh install shows ArtisticSplashLoader first, then AuthScreen
      await tester.pumpWidget(
        const ColoringStudioApp(splashDuration: Duration(milliseconds: 300)),
      );
      await tester.pump();
      expect(
        find.byKey(const ValueKey('screen_artistic_loader')),
        findsOneWidget,
      );

      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('Continue as Guest'), findsOneWidget);
      expect(find.byKey(const ValueKey('chk_remember_me')), findsOneWidget);

      // 2. Sign Up new Standard account -> Plans Wall opens immediately -> X closes to Home
      await tester.tap(find.text('Sign Up'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 180));
      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'Maya');
      await tester.enterText(fields.at(1), 'maya@brushhaven.app');
      await tester.enterText(fields.at(2), 'maya123');
      await tester.pump();
      await tester.ensureVisible(find.text('Create Account'));
      await tester.tap(find.text('Create Account'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byKey(const ValueKey('plan_pro_monthly')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('btn_paywall_close')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byKey(const ValueKey('badge_header_pro')), findsOneWidget);

      // 3. Restart app: Remember Me is ON by default -> skips Sign-In & goes straight to Home
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      await tester.pumpWidget(const ColoringStudioApp());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));
      expect(find.byKey(const ValueKey('badge_header_pro')), findsOneWidget);
      expect(find.text('Continue as Guest'), findsNothing);

      // 4. Sign Out -> Sign In to Maya with Remember Me OFF -> Plans Wall shown -> X to Home -> cold restart prompts Sign In again
      await tester.tap(find.text('Settings'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 180));
      await tester.tap(find.byKey(const ValueKey('btn_settings_account_auth')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 220));

      await tester.tap(find.byKey(const ValueKey('chk_remember_me')));
      await tester.pump();
      final signInFields = find.byType(TextField);
      await tester.enterText(signInFields.at(0), 'maya@brushhaven.app');
      await tester.enterText(signInFields.at(1), 'maya123');
      await tester.tap(find.text('Sign In').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 400));

      // Plans Wall appears because Maya does not have PRO yet
      expect(find.byKey(const ValueKey('plan_pro_monthly')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('btn_paywall_close')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.byKey(const ValueKey('badge_header_pro')), findsOneWidget);

      // Restart with Remember Me OFF -> asks to sign in again
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      await tester.pumpWidget(const ColoringStudioApp());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));
      expect(find.text('Continue as Guest'), findsOneWidget);
    },
  );

  testWidgets(
    'Accounts isolate My Works, streaks, bookmarks, purchases, and canvas drafts across Dorra, Youssef, Maram, new accounts & Guest',
    (WidgetTester tester) async {
      // Seed legacy un-scoped data (pre-scoping upgrade) -> must belong ONLY to Dorra
      mockStorage['cs_gallery_v1'] = jsonEncode([
        {
          'id': 'art_dorra_legacy',
          'pageIndex': 0,
          'pageTitle': 'Dorra Legacy Snowman',
          'imagePath': '',
          'createdAtIso': '2026-12-10T10:00:00.000',
          'isFavorite': false,
          'sourceTag': 'studio',
        },
      ]);
      mockStorage['cs_streak_count_v1'] = '4';
      mockStorage['cs_completed_challenges_v1'] = jsonEncode([
        AppStateController.todayDateKey(),
      ]);

      final state = AppStateController();
      await state.init();

      // Legacy global keys were cleaned up and migrated to Dorra only
      expect(mockStorage.containsKey('cs_gallery_v1'), isFalse);
      expect(mockStorage.containsKey('cs_streak_count_v1'), isFalse);

      // 1. Youssef signs in -> sees ZERO works, ZERO streak, ZERO completed challenges
      expect(
        await state.signIn(email: 'Youssef', password: 'Youssef123*'),
        isNull,
      );
      expect(state.gallery, isEmpty);
      expect(state.streakCount, 0);
      expect(state.isTodayChallengeCompleted, isFalse);

      // Youssef saves his own artwork & earns his own 1-day streak
      await state.saveArtworkToGallery(
        pngBytes: Uint8List.fromList([1, 2, 3, 4]),
        pageIndex: 1,
        pageTitle: 'Youssef Reindeer',
      );
      await state.markTodayChallengeCompleted();
      await state.toggleBookmarkPage(ColoringPages.all.first.id);
      expect(state.gallery.length, 1);
      expect(state.gallery.first.pageTitle, 'Youssef Reindeer');
      expect(state.streakCount, 1);
      expect(state.isTodayChallengeCompleted, isTrue);

      // 2. Maram signs in -> isolated, sees neither Dorra's nor Youssef's data
      await state.signOut();
      expect(state.gallery, isEmpty);
      expect(state.streakCount, 0);
      expect(await state.signIn(email: 'Maram', password: 'Maram123*'), isNull);
      expect(state.gallery, isEmpty);
      expect(state.streakCount, 0);
      expect(state.bookmarkedPageIds, isEmpty);

      // 3. Brand new Standard account -> isolated, starts clean
      await state.signOut();
      expect(
        await state.signUp(
          name: 'Lina',
          email: 'lina@brushhaven.app',
          password: 'lina123',
          avatarColorValue: 0xFF1F6FEB,
          avatarIconIndex: 0,
        ),
        isNull,
      );
      expect(state.gallery, isEmpty);
      expect(state.streakCount, 0);
      expect(state.isTodayChallengeCompleted, isFalse);

      // 4. Guest -> isolated, starts clean
      await state.signOut();
      await state.continueAsGuest();
      expect(state.gallery, isEmpty);
      expect(state.streakCount, 0);

      // 5. Dorra signs in -> sees ONLY her migrated legacy artwork & streak=4, NOT Youssef's
      await state.signOut();
      expect(await state.signIn(email: 'Dorra', password: 'Dorra123*'), isNull);
      expect(state.gallery.length, 1);
      expect(state.gallery.first.pageTitle, 'Dorra Legacy Snowman');
      expect(state.streakCount, 4);
      expect(state.isTodayChallengeCompleted, isTrue);

      // 6. Full UI check: cold restart remembered Dorra -> shows My Works (1), then sign out -> Youssef shows My Works (0)
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const ColoringStudioApp());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 350));

      await tester.tap(find.text('Gallery'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('My Works (1)'), findsOneWidget);
      await tester.tap(find.text('My Works (1)'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Dorra Legacy Snowman'), findsOneWidget);
      expect(find.text('Youssef Reindeer'), findsNothing);

      await tester.tap(find.text('Settings'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      await tester.tap(find.byKey(const ValueKey('btn_settings_account_auth')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      final signInFields = find.byType(TextField);
      await tester.enterText(signInFields.at(0), 'Youssef');
      await tester.enterText(signInFields.at(1), 'Youssef123*');
      await tester.tap(find.text('Sign In').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 400));

      await tester.tap(find.text('Gallery'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('My Works (1)'), findsOneWidget);
      await tester.tap(find.text('My Works (1)'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Youssef Reindeer'), findsOneWidget);
      expect(find.text('Dorra Legacy Snowman'), findsNothing);
    },
  );

  testWidgets(
    'Store search & category filters find Anime, Gacha Life & Portraits and show Beerus story pack',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const ColoringStudioApp());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      await tester.tap(find.text('Continue as Guest'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      // Verify Storybooks section shows (6) and Stories tab lists Dragonballz Super: Beerus-sama
      expect(find.text('Coloring Storybooks (6)'), findsOneWidget);
      await tester.tap(find.text('Stories'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      await tester.scrollUntilVisible(
        find.text('Dragonballz Super: Beerus-sama'),
        220,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Dragonballz Super: Beerus-sama'), findsOneWidget);

      // Return to Home Store and search "anime" in Store search bar -> updates Coloring Store count to 42 (23 pages + 19 anime stickers)
      await tester.tap(find.text('Home'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      final searchField = find.byKey(const ValueKey('input_store_search'));
      await tester.scrollUntilVisible(
        searchField,
        220,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.enterText(searchField, 'anime');
      await tester.pump(const Duration(milliseconds: 120));
      expect(find.textContaining('Coloring Store (42)'), findsOneWidget);
      expect(find.text('Anime Illustration #1'), findsOneWidget);

      // Combine with "anime free" -> narrows down to 4 Free Anime illustrations
      await tester.enterText(searchField, 'anime free');
      await tester.pump(const Duration(milliseconds: 120));
      expect(find.textContaining('Coloring Store (4)'), findsOneWidget);

      // Clear search and test category chip ("Gacha Life" -> 39 pages)
      await tester.tap(find.byKey(const ValueKey('btn_store_search_clear')));
      await tester.pump(const Duration(milliseconds: 120));
      await tester.tap(find.text('Gacha Life').first);
      await tester.pump(const Duration(milliseconds: 120));
      expect(find.textContaining('Coloring Store (39)'), findsOneWidget);
    },
  );

  testWidgets(
    'Startup loader & first launch default to Obsidian Pro and persist selected Atelier Light / Soft Silk across loader & restarts',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      // 1. Fresh install: loader page is in Obsidian Pro (#111114)
      await tester.pumpWidget(
        const ColoringStudioApp(splashDuration: Duration(milliseconds: 800)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));

      final firstLoaderScaffold = tester.widget<Scaffold>(
        find.byKey(const ValueKey('screen_artistic_loader')),
      );
      expect(
        firstLoaderScaffold.backgroundColor,
        const Color(0xFF111114),
      );

      await tester.pump(const Duration(milliseconds: 850));
      await tester.pump(const Duration(milliseconds: 350));

      // First Auth screen is also Obsidian Pro
      final authScaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
      expect(authScaffold.backgroundColor, const Color(0xFF111114));

      // 2. Enter Guest, switch surface theme to Soft Silk -> cycle once (Obsidian -> Soft Silk)
      await tester.tap(find.text('Continue as Guest'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.tap(find.byKey(const ValueKey('btn_surface_theme_cycle')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      // 3. Cold restart -> loader adapts cleanly to Soft Silk (#F7F4EF) and stays Soft Silk!
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      await tester.pumpWidget(
        const ColoringStudioApp(splashDuration: Duration(milliseconds: 800)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));

      final softSilkLoader = tester.widget<Scaffold>(
        find.byKey(const ValueKey('screen_artistic_loader')),
      );
      expect(softSilkLoader.backgroundColor, const Color(0xFFF7F4EF));

      await tester.pump(const Duration(milliseconds: 850));
      await tester.pump(const Duration(milliseconds: 350));
      final authAfterRestart = tester.widget<Scaffold>(
        find.byType(Scaffold).first,
      );
      expect(authAfterRestart.backgroundColor, const Color(0xFFF7F4EF));

      // 4. Switch to Atelier Light (#FAFAFB) on AuthScreen -> cold restart shows Atelier Light on loader & app
      await tester.tap(find.text('Continue as Guest'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.tap(find.byKey(const ValueKey('btn_surface_theme_cycle')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      await tester.pumpWidget(
        const ColoringStudioApp(splashDuration: Duration(milliseconds: 800)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));

      final atelierLoader = tester.widget<Scaffold>(
        find.byKey(const ValueKey('screen_artistic_loader')),
      );
      expect(atelierLoader.backgroundColor, const Color(0xFFFAFAFB));
      await tester.pump(const Duration(milliseconds: 850));
      await tester.pump(const Duration(milliseconds: 350));

      // 5. Verify signed-in account (even when gallery/filesDir takes 400ms on phone) updates loader BEFORE _initialized finishes
      mockStorage.clear();
      final ctrl = AppStateController();
      await ctrl.init();
      final signInErr = await ctrl.signIn(
        email: 'dorra',
        password: 'Dorra123*',
      );
      expect(signInErr, isNull);
      await ctrl.updateSettings(
        ctrl.settings.copyWith(surfaceTheme: SurfaceTheme.softSilk),
      );
      // Clear cached global key to prove signed-in account settings also drive early loader theme
      mockStorage.remove('cs_surface_theme_v1');

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        switch (call.method) {
          case 'getString':
            final key = (call.arguments as Map)['key'] as String;
            if (key.contains('gallery') || key.contains('accounts')) {
              await Future<void>.delayed(const Duration(milliseconds: 400));
            }
            return mockStorage[key];
          case 'setString':
            final args = call.arguments as Map;
            mockStorage[args['key'] as String] = args['value'] as String;
            return true;
          case 'remove':
            final key = (call.arguments as Map)['key'] as String;
            mockStorage.remove(key);
            return true;
          case 'getFilesDir':
            await Future<void>.delayed(const Duration(milliseconds: 400));
            return '';
        }
        return null;
      });

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      await tester.pumpWidget(
        const ColoringStudioApp(splashDuration: Duration(milliseconds: 800)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 240));

      final delayedAccountLoader = tester.widget<Scaffold>(
        find.byKey(const ValueKey('screen_artistic_loader')),
      );
      expect(delayedAccountLoader.backgroundColor, const Color(0xFFF7F4EF));
      await tester.pump(const Duration(milliseconds: 900));
      await tester.pump(const Duration(milliseconds: 350));
    },
  );

  testWidgets(
    'Arabic sets TextDirection.rtl across the whole app (LTR for others) and Purchase Separate Tools opens visible Blank Canvas immediately',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const ColoringStudioApp());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));

      // Default English -> TextDirection.ltr
      expect(
        Directionality.of(tester.element(find.text('Continue as Guest'))),
        TextDirection.ltr,
      );

      // Switch to Arabic on AuthScreen -> TextDirection.rtl immediately
      await tester.tap(find.byKey(const ValueKey('btn_auth_language')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 220));
      await tester.tap(find.byKey(const ValueKey('auth_lang_ar')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(
        Directionality.of(tester.element(find.text('المتابعة كضيف'))),
        TextDirection.rtl,
      );

      // Enter app in Arabic -> stays RTL and Open Purchase Separate Tools displays visible Blank Canvas with zero spinner
      await tester.ensureVisible(find.text('المتابعة كضيف'));
      await tester.tap(find.text('المتابعة كضيف'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        Directionality.of(
          tester.element(find.byKey(const ValueKey('btn_try_separate_tools'))),
        ),
        TextDirection.rtl,
      );

      await tester.ensureVisible(
        find.byKey(const ValueKey('btn_try_separate_tools')),
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('btn_try_separate_tools')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      // No spinner stuck over blank canvas + paper surface has real visible dimensions
      final tryPad = find.byKey(const ValueKey('pad_try_tools'));
      expect(tryPad, findsOneWidget);
      expect(
        find.descendant(
          of: tryPad,
          matching: find.byType(CircularProgressIndicator),
        ),
        findsNothing,
      );
      final paper = find.descendant(
        of: tryPad,
        matching: find.byKey(const ValueKey('canvas_paper_surface')),
      );
      expect(paper, findsOneWidget);
      final size = tester.getSize(paper);
      expect(size.width, greaterThan(180));
      expect(size.height, greaterThan(120));
    },
  );

  testWidgets(
    'Bottom nav bar resets scrolled tab offset when switching away/returning and scrolls Home to top when tapping active Home icon',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const ColoringStudioApp());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      await tester.tap(find.text('Continue as Guest'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      // 1. Scroll down on Home -> tap active Home icon in NavigationBar -> Home returns to top
      final homeScroll = find.byType(CustomScrollView).first;
      await tester.drag(homeScroll, const Offset(0, -600));
      await tester.pump(const Duration(milliseconds: 120));
      final homeController =
          tester.widget<CustomScrollView>(homeScroll).controller!;
      expect(homeController.offset, greaterThan(200));

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Home'),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(homeController.offset, lessThan(2.0));

      // 2. Navigate to Stories, scroll down -> navigate to Home -> return to Stories -> Stories starts at top (offset == 0)
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Stories'),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 220));

      final storiesList = find.byType(ListView).last;
      final storiesController = tester.widget<ListView>(storiesList).controller!;
      await tester.drag(storiesList, const Offset(0, -500));
      await tester.pump(const Duration(milliseconds: 120));
      expect(storiesController.offset, greaterThan(150));

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Home'),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 220));

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Stories'),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 220));
      expect(storiesController.offset, 0.0);
    },
  );

  testWidgets(
    'My Works artwork tap opens UI/UX preview sheet with Open Studio CTA and 3 equal action tiles',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      mockStorage['u_guest_cs_gallery_v1'] = jsonEncode([
        {
          'id': 'art_demo_1',
          'pageIndex': 0,
          'pageTitle': 'Anime Illustration #1',
          'imagePath': '',
          'createdAtIso': '2026-12-19T10:00:00.000',
          'isFavorite': false,
          'sourceTag': 'studio',
        },
      ]);

      await tester.pumpWidget(const ColoringStudioApp());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));

      // Enter Guest -> open Gallery -> switch to My Works
      await tester.tap(find.text('Continue as Guest'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Gallery'),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      await tester.tap(find.text('My Works (1)'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      // Tap saved work card -> opens clean modal bottom sheet preview
      await tester.tap(find.text('Anime Illustration #1').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.byKey(const ValueKey('sheet_my_work_preview')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('btn_work_preview_open_studio')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('btn_work_preview_download')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('btn_work_preview_send')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('btn_work_preview_fresh')),
        findsOneWidget,
      );

      // Verify all 3 bottom tiles sit aligned on one horizontal row with equal widths
      final dlRect = tester.getRect(
        find.byKey(const ValueKey('btn_work_preview_download')),
      );
      final sendRect = tester.getRect(
        find.byKey(const ValueKey('btn_work_preview_send')),
      );
      final freshRect = tester.getRect(
        find.byKey(const ValueKey('btn_work_preview_fresh')),
      );
      expect((dlRect.top - sendRect.top).abs(), lessThan(1.0));
      expect((sendRect.top - freshRect.top).abs(), lessThan(1.0));
      expect((dlRect.width - sendRect.width).abs(), lessThan(2.0));
      expect((sendRect.width - freshRect.width).abs(), lessThan(2.0));
    },
  );

  testWidgets(
    'Saved works preserve independent editable versions across Open Studio vs Color Fresh',
    (WidgetTester tester) async {
      final appState = AppStateController();
      await appState.init();
      await appState.continueAsGuest();

      final ctrl = ColoringCanvasController(deferInitialLoad: true);
      addTearDown(() {
        ctrl.dispose();
        appState.dispose();
      });

      GalleryArtwork? artV1;
      GalleryArtwork? artV2;
      int v1RedPixels = 0;
      int v2BluePixels = 0;

      await tester.runAsync(() async {
        await ctrl.selectPage(0);
        ctrl.setWorkspaceMode(WorkspaceMode.studio);
        ctrl.setStayInsideLines(false);
        ctrl.selectTool(BrushTool.pen);
        ctrl.setBrushSize(40);
        ctrl.setBrushOpacity(1.0);

        // Save Version 1 with Crimson Red strokes
        ctrl.selectSwatch(
          const AppSwatch.solid(name: 'Red', color: Color(0xFFE11D48)),
        );
        ctrl.handlePointerDown(const Offset(512, 640));
        ctrl.handlePointerMove(const Offset(580, 640));
        ctrl.handlePointerUp();

        final png1 = await ctrl.exportCompositePngBytes();
        final snap1 = await ctrl.exportEditableSnapshot();
        artV1 = await appState.saveArtworkToGallery(
          pngBytes: png1!,
          pageIndex: 0,
          pageTitle: 'Version 1',
          snapshot: snap1,
        );

        // Start Color Fresh (0% blank) and paint Version 2 with Sapphire Blue strokes
        ctrl.resetPageToBlank(0);
        expect(ctrl.layerForPage(0), isNull);

        ctrl.selectSwatch(
          const AppSwatch.solid(name: 'Blue', color: Color(0xFF2563EB)),
        );
        ctrl.handlePointerDown(const Offset(512, 700));
        ctrl.handlePointerMove(const Offset(580, 700));
        ctrl.handlePointerUp();

        final png2 = await ctrl.exportCompositePngBytes();
        final snap2 = await ctrl.exportEditableSnapshot();
        artV2 = await appState.saveArtworkToGallery(
          pngBytes: png2!,
          pageIndex: 0,
          pageTitle: 'Version 2',
          snapshot: snap2,
        );

        // Reset canvas (simulating fresh/closed session) -> both saved versions remain
        ctrl.resetPageToBlank(0);
        expect(appState.gallery.length, 2);

        // Reopen Version 1 via Open Studio -> Crimson Red pixels restored
        final l1 = await appState.loadArtworkLayerBytes(artV1!);
        expect(l1, isNotNull);
        await ctrl.restoreSavedArtwork(artV1!, layerBytes: l1);
        final bd1 = await ctrl.layerForPage(0)!.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        );
        final rgba1 = bd1!.buffer.asUint8List();
        for (int i = 0; i < rgba1.length; i += 4) {
          if (rgba1[i + 3] > 200 && rgba1[i] > 180 && rgba1[i + 2] < 110) {
            v1RedPixels++;
          }
        }

        // Reopen Version 2 via Open Studio -> Sapphire Blue pixels restored (Version 1 untouched)
        final l2 = await appState.loadArtworkLayerBytes(artV2!);
        expect(l2, isNotNull);
        await ctrl.restoreSavedArtwork(artV2!, layerBytes: l2);
        final bd2 = await ctrl.layerForPage(0)!.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        );
        final rgba2 = bd2!.buffer.asUint8List();
        for (int i = 0; i < rgba2.length; i += 4) {
          if (rgba2[i + 3] > 200 && rgba2[i + 2] > 180 && rgba2[i] < 100) {
            v2BluePixels++;
          }
        }
      });

      expect(v1RedPixels, greaterThan(400));
      expect(v2BluePixels, greaterThan(400));
      expect(appState.gallery.length, 2);
      // Stale numeric fallbackIndex (141) resolves by pageTitle back to the exact card outline
      expect(
        ColoringPages.resolvePageIndex(
          pageTitle: 'Have the Sweetest Birthday!',
          fallbackIndex: 141,
        ),
        ColoringPages.indexById('card_bday_sweetest'),
      );
    },
  );

  testWidgets(
    'My Works shows colored pics, Templates shows virgin outlines, and Favorites shows both bookmarked colored & virgin pics',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      mockStorage['u_guest_cs_gallery_v1'] = jsonEncode([
        {
          'id': 'art_colored_1',
          'pageIndex': 0,
          'pageTitle': 'Anime Illustration #1',
          'imagePath': '',
          'createdAtIso': '2026-12-19T12:00:00.000',
          'isFavorite': false,
          'sourceTag': 'studio',
          'isColored': true,
        },
        {
          'id': 'art_colored_2',
          'pageIndex': 1,
          'pageTitle': 'Anime Illustration #2',
          'imagePath': '',
          'createdAtIso': '2026-12-19T11:59:30.000',
          'isFavorite': false,
          'sourceTag': 'studio',
          'isColored': true,
        },
        {
          'id': 'art_virgin_blank',
          'pageIndex': 2,
          'pageTitle': 'Anime Illustration #3',
          'imagePath': '',
          'createdAtIso': '2026-12-19T11:59:00.000',
          'isFavorite': false,
          'sourceTag': 'studio',
          'isColored': false,
        },
      ]);
      // Library-only bookmarked outline (never colored) must stay in My Library, NOT My Works -> Templates
      mockStorage['u_guest_cs_bookmarked_pages_v1'] = jsonEncode([
        ColoringPages.all[3].id,
      ]);

      await tester.pumpWidget(const ColoringStudioApp());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));

      await tester.tap(find.text('Continue as Guest'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Gallery'),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      // Top My Works tab counts only colored works (2), not virgin blank entry
      expect(find.text('My Works (2)'), findsWidgets);
      await tester.tap(find.text('My Works (2)').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      // Inside My Works: chips are My Works (2), Templates (2), Favorites (0)
      expect(find.byKey(const ValueKey('works_chip_colored')), findsOneWidget);
      expect(find.byKey(const ValueKey('works_chip_templates')), findsOneWidget);
      expect(find.byKey(const ValueKey('works_chip_favorites')), findsOneWidget);
      expect(find.text('Anime Illustration #1'), findsOneWidget);
      expect(find.text('Anime Illustration #2'), findsOneWidget);
      expect(find.text('Anime Illustration #3'), findsNothing);

      // Bookmark colored work into Favorites
      await tester.tap(find.byKey(const ValueKey('btn_fav_work_art_colored_1')));
      await tester.pump(const Duration(milliseconds: 150));

      // Switch to Templates -> shows ONLY virgin templates for colored works (2), NOT Library or uncolored saves
      await tester.tap(find.byKey(const ValueKey('works_chip_templates')));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('TEMPLATE'), findsNWidgets(2));
      expect(find.text('Anime Illustration #3'), findsNothing);
      expect(find.text(ColoringPages.all[3].title), findsNothing);
      final secondTemplateId = ColoringPages.all[1].id;
      await tester.tap(
        find.byKey(ValueKey('btn_fav_template_$secondTemplateId')),
      );
      await tester.pump(const Duration(milliseconds: 150));

      // Switch to Favorites -> shows BOTH bookmarked colored work & bookmarked virgin template!
      await tester.tap(find.byKey(const ValueKey('works_chip_favorites')));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('COLORED'), findsOneWidget);
      expect(find.text('TEMPLATE'), findsOneWidget);
      expect(find.text('Anime Illustration #1'), findsOneWidget);
      expect(find.text('Anime Illustration #2'), findsOneWidget);
    },
  );
}
