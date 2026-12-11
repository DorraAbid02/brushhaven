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
import 'package:coloring_app/src/models/coloring_models.dart';
import 'package:coloring_app/src/theme/art_desk_theme.dart';
import 'package:coloring_app/src/widgets/brush_haven_logo.dart';
import 'package:coloring_app/src/widgets/gallery/artwork_grid_card.dart';
import 'package:coloring_app/src/widgets/page_thumbnail.dart';
import 'package:coloring_app/src/widgets/swatches/artist_mixing_palette.dart';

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

    // Verify all 26 library image assets + 40 story scenes + 57 tools + 5-tone harmony ramps
    final libraryImagePages = ColoringPages.libraryPages
        .where((p) => p.assetPath != null)
        .toList();
    expect(libraryImagePages.length, 26);
    for (final page in libraryImagePages) {
      expect(File(page.assetPath!).existsSync(), isTrue);
    }

    // Verify all 4 Storybooks, 40 uncolored/colored scene assets, and 20-color inspo palettes
    expect(StoriesData.all.length, 4);
    for (final book in StoriesData.all) {
      expect(book.chapters.length, 10);
      for (final ch in book.chapters) {
        expect(File(ch.uncoloredAssetPath).existsSync(), isTrue);
        expect(File(ch.coloredInspoAssetPath).existsSync(), isTrue);
        expect(ch.inspoColors.length, 20);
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
    expect(ColoringPages.forCategory(ColoringPageCategory.cartoon).length, 4);
    expect(
      ColoringPages.forCategory(ColoringPageCategory.characters).length,
      5,
    );
    expect(
      ColoringPages.forCategory(ColoringPageCategory.landscapes).length,
      5,
    );
    expect(ColoringPages.all.where((p) => p.isPro).length, greaterThanOrEqualTo(19));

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
    expect(find.text('Coloring Storybooks (4)'), findsOneWidget);
    expect(find.text('All Seasons'), findsNothing);

    // Visit Stories tab and verify all 4 storybooks render cleanly
    await tester.tap(find.text('Stories'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 180));
    expect(find.text('Interactive Storybooks'), findsOneWidget);
    expect(find.text("Barnaby's Midnight Bakery"), findsWidgets);
    await tester.tap(find.text('Home'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));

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
    expect(find.text('Mix'), findsOneWidget);
    expect(find.text('Gradient'), findsOneWidget);
    expect(find.text('Texture'), findsOneWidget);
    expect(find.text('Custom'), findsOneWidget);

    await tester.tap(find.text('Mix'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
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

    final guestBtn = find.text('Continue as Guest');
    await tester.ensureVisible(guestBtn);
    await tester.tap(guestBtn);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 140));

    // Open Stories tab -> open Barnaby's Midnight Bakery -> Color Scene 1
    await tester.tap(find.text('Stories'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text("Barnaby's Midnight Bakery").first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Color Scene 1'));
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
    expect(find.byKey(const ValueKey('btn_mix_pick_from_inspo')), findsOneWidget);

    // Close Swatches and verify Studio Back guard asks confirmation before exiting
    await tester.tap(find.byIcon(Icons.keyboard_arrow_down_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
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
}
