import 'package:material_ui/material_ui.dart';
import 'coloring_pages.dart';

String _pad2(int n) => n.toString().padLeft(2, '0');

/// Builds the 32 Free and 50 PRO coloring pages imported directly from the
/// `Library/free` and `Library/pro imgs` collections (Anime, Gacha Life, Portrait).
List<ColoringPageDef> buildLibraryCharacterAndPortraitPages() => [
      // ── Free Anime (4 pages, indices 0..3) ──
      for (int i = 1; i <= 4; i++)
        ColoringPageDef(
          id: 'free_anime_${_pad2(i)}',
          title: 'Anime Illustration #$i',
          subtitle: 'Manga & Anime Line Art • Free Library',
          category: ColoringPageCategory.anime,
          icon: Icons.auto_awesome_rounded,
          assetPath: 'assets/coloring_pages/free/anime/anime_${_pad2(i)}.jpg',
          isPro: false,
        ),

      // ── Free Gacha Life (18 pages, indices 4..21) ──
      for (int i = 1; i <= 18; i++)
        ColoringPageDef(
          id: 'free_gacha_${_pad2(i)}',
          title: 'Gacha Chibi Pose #$i',
          subtitle: 'Gacha Life & Gatcha Cute Look • Free Library',
          category: ColoringPageCategory.gachaLife,
          icon: Icons.face_retouching_natural_rounded,
          assetPath:
              'assets/coloring_pages/free/gacha/gatcha_${_pad2(i)}.jpg',
          isPro: false,
        ),

      // ── Free Portraits (10 pages, indices 22..31) ──
      for (int i = 1; i <= 10; i++)
        ColoringPageDef(
          id: 'free_portrait_${_pad2(i)}',
          title: 'Atelier Portrait #$i',
          subtitle: 'Beauty, Hair & Studio Portrait • Free Library',
          category: ColoringPageCategory.portraits,
          icon: Icons.face_3_rounded,
          assetPath:
              'assets/coloring_pages/free/portrait/portrait_${_pad2(i)}.jpg',
          isPro: false,
        ),

      // ── PRO Anime (19 pages) ──
      for (int i = 1; i <= 19; i++)
        ColoringPageDef(
          id: 'pro_anime_${_pad2(i)}',
          title: 'Anime Pro Collector #$i',
          subtitle: 'Detailed Manga Scene & Action Ink • PRO',
          category: ColoringPageCategory.anime,
          icon: Icons.auto_awesome_rounded,
          assetPath:
              'assets/coloring_pages/pro/anime/anime_pro_${_pad2(i)}.jpg',
          isPro: true,
        ),

      // ── PRO Gacha Life (21 pages) ──
      for (int i = 1; i <= 21; i++)
        ColoringPageDef(
          id: 'pro_gacha_${_pad2(i)}',
          title: 'Gacha Pro Edition #$i',
          subtitle: 'Deluxe Gacha Life & Gatcha Fashion • PRO',
          category: ColoringPageCategory.gachaLife,
          icon: Icons.face_retouching_natural_rounded,
          assetPath:
              'assets/coloring_pages/pro/gacha/gatcha_pro_${_pad2(i)}.jpg',
          isPro: true,
        ),

      // ── PRO Portraits (10 pages) ──
      for (int i = 1; i <= 10; i++)
        ColoringPageDef(
          id: 'pro_portrait_${_pad2(i)}',
          title: 'Glam Portrait Pro #$i',
          subtitle: 'High-Detail Fashion Portrait • PRO',
          category: ColoringPageCategory.portraits,
          icon: Icons.face_3_rounded,
          assetPath:
              'assets/coloring_pages/pro/portrait/portrait_pro_${_pad2(i)}.jpg',
          isPro: true,
        ),
    ];
