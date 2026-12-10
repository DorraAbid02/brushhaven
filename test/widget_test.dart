import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:coloring_app/main.dart';
import 'package:coloring_app/src/data/coloring_pages.dart';
import 'package:coloring_app/src/data/events_and_challenges_data.dart';
import 'package:coloring_app/src/data/palettes_data.dart';
import 'package:coloring_app/src/models/coloring_models.dart';
import 'package:coloring_app/src/theme/app_theme.dart';
import 'package:coloring_app/src/theme/seasonal_atmosphere.dart';
import 'package:coloring_app/src/widgets/brush_haven_logo.dart';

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
    mockStorage.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test(
      'Calendar seasonal engine, 3 surface themes, 22 PNG assets, and 5-tone seasonal kits',
      () {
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
    expect(themeCtrl.surfaceTheme, SurfaceTheme.atelierLight);
    expect(themeCtrl.cycleSurfaceTheme(), SurfaceTheme.obsidianPro);
    expect(themeCtrl.cycleSurfaceTheme(), SurfaceTheme.softSilk);
    expect(themeCtrl.cycleSurfaceTheme(), SurfaceTheme.atelierLight);

    // Verify all 22 PNG files + 48 tools + 5-tone harmony ramps
    final pngPages =
        ColoringPages.all.where((p) => p.assetPath != null).toList();
    expect(pngPages.length, 22);
    for (final page in pngPages) {
      expect(File(page.assetPath!).existsSync(), isTrue);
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
    expect(ColoringPages.forCategory(ColoringPageCategory.cartoon).length, 4);
    expect(
      ColoringPages.forCategory(ColoringPageCategory.characters).length,
      5,
    );
    expect(
      ColoringPages.forCategory(ColoringPageCategory.landscapes).length,
      5,
    );
    expect(ColoringPages.all.where((p) => p.isPro).length, greaterThanOrEqualTo(15));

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
    final guestBtn = find.text('Continue as Guest');
    await tester.ensureVisible(guestBtn);
    await tester.tap(guestBtn);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 140));

    // Screen A: BrushHaven wordmark + badge, automatic season hero, My Works, zero manual switcher
    final currentSeason = SeasonalAtmosphereProvider.resolveCurrentSeason();
    expect(find.text('BrushHaven'), findsWidgets);
    expect(find.byType(BrushHavenBadge), findsWidgets);
    expect(find.text(currentSeason.featuredTitle), findsWidgets);
    expect(find.text(currentSeason.ctaLabel), findsOneWidget);
    expect(find.text('My Works'), findsOneWidget);
    expect(find.text('All Seasons'), findsNothing);

    // Cycle 3 surface themes: Atelier Light -> Obsidian Pro -> Soft Silk
    await tester.tap(find.byKey(const ValueKey('btn_surface_theme_cycle')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 220));
    expect(find.textContaining('Obsidian Pro'), findsWidgets);

    await tester.tap(find.byKey(const ValueKey('btn_surface_theme_cycle')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 220));
    expect(find.textContaining('Soft Silk'), findsWidgets);

    // Launch featured seasonal page into Studio Workspace via Hero CTA
    await tester.tap(find.byKey(const ValueKey('btn_color_seasonal_special')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // Screen B controls
    expect(find.text('Easy'), findsOneWidget);
    expect(find.text('Studio'), findsOneWidget);
    expect(find.text('Tools'), findsOneWidget);
    expect(find.text('Brushes'), findsOneWidget);
    expect(find.text('Effects'), findsOneWidget);
    expect(find.text('Textures'), findsOneWidget);
    expect(find.text('Swatches'), findsOneWidget);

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

    // Open Brushes tray and verify Favorites, Crayons & Pastels with live stroke previews
    await switchDockTab('Brushes');
    expect(find.text('Favorites'), findsOneWidget);
    await tester.tap(find.text('Favorites'));
    await tester.pump(const Duration(milliseconds: 120));
    expect(find.text('Wax Crayon'), findsOneWidget);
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

    // Verify full Black-to-White Shade slider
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
    expect(find.text('Gradient'), findsOneWidget);
    expect(find.text('Texture'), findsOneWidget);
    expect(find.text('Custom'), findsOneWidget);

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
  });
}
