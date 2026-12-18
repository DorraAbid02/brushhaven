import 'package:material_ui/material_ui.dart';
import '../models/app_models.dart';
import '../models/coloring_models.dart';

class EventsAndChallengesData {
  EventsAndChallengesData._();

  static const List<DailyChallengeDef> dailyChallenges = [
    DailyChallengeDef(
      id: 'dc_anime_hero',
      title: 'Sakura Anime Study',
      prompt:
          'Shade crisp cel highlights on the hair and costume using Aura Violet, Sakura Pink, and Ki Azure.',
      pageIndex: 0,
      recommendedTool: BrushTool.softRound,
      rewardBadge: 'Anime Luminist',
      suggestedSwatches: [
        AppSwatch.solid(name: 'Aura Violet', color: Color(0xFF7C3AED)),
        AppSwatch.solid(name: 'Sakura Pink', color: Color(0xFFF472B6)),
        AppSwatch.solid(name: 'Ki Azure', color: Color(0xFF0EA5E9)),
        AppSwatch.solid(name: 'Warm Peach', color: Color(0xFFF3C6A5)),
        AppSwatch.gradient(
          name: 'Sunset Glow',
          colors: [Color(0xFFFF5F6D), Color(0xFFFFC371), Color(0xFFFFE29F)],
        ),
      ],
    ),
    DailyChallengeDef(
      id: 'dc_golden_portrait',
      title: 'Golden Hour Portrait',
      prompt:
          'Blend warm caramel or porcelain skin tones with Sunset Glow hair highlights and soft rosy blush.',
      pageIndex: 22,
      recommendedTool: BrushTool.softRound,
      rewardBadge: 'Portrait Luminary',
      suggestedSwatches: [
        AppSwatch.solid(name: 'Light Peach', color: Color(0xFFF3C6A5)),
        AppSwatch.solid(name: 'Copper Ginger', color: Color(0xFFC85A32)),
        AppSwatch.solid(name: 'Rosy Blush', color: Color(0xFFF28482)),
        AppSwatch.solid(name: 'Berry Wine', color: Color(0xFF8E244D)),
        AppSwatch.gradient(
          name: 'Golden Hour',
          colors: [Color(0xFFF77F00), Color(0xFFFCBF49), Color(0xFFEAE2B7)],
        ),
      ],
    ),
    DailyChallengeDef(
      id: 'dc_gacha_pop',
      title: 'Pastel Gacha Star',
      prompt:
          'Color cute chibi outfits with Candy Dream gradients, Bubblegum Pink, and Sparkling Glitter.',
      pageIndex: 4,
      recommendedTool: BrushTool.glitter,
      rewardBadge: 'Gacha Stylist',
      suggestedSwatches: [
        AppSwatch.gradient(
          name: 'Aurora Night',
          colors: [Color(0xFF1A1F4B), Color(0xFF2EC4B6), Color(0xFF80ED99)],
        ),
        AppSwatch.gradient(
          name: 'Berry Sorbet',
          colors: [Color(0xFFFF006E), Color(0xFF8338EC), Color(0xFF3A86FF)],
        ),
        AppSwatch.solid(name: 'Electric Cyan', color: Color(0xFF00BBF9)),
        AppSwatch.solid(name: 'Royal Violet', color: Color(0xFF6A4C93)),
        AppSwatch.texture(
          name: 'Sage Terrazzo',
          textureKind: TexturePatternKind.terrazzo,
          foreground: Color(0xFF4F772D),
          background: Color(0xFFF1F7ED),
        ),
      ],
    ),
    DailyChallengeDef(
      id: 'dc_anime_twilight',
      title: 'Neon Anime Duel',
      prompt:
          'Layer dramatic anime lighting with Ember Orange, Shadow Ink, and Wet Wash twilight aura.',
      pageIndex: 1,
      recommendedTool: BrushTool.wetWash,
      rewardBadge: 'Ink Master',
      suggestedSwatches: [
        AppSwatch.solid(name: 'Pumpkin Spice', color: Color(0xFFD95D39)),
        AppSwatch.solid(name: 'Maple Crimson', color: Color(0xFF9E2A2B)),
        AppSwatch.solid(name: 'Ochre Gold', color: Color(0xFFE09F3E)),
        AppSwatch.solid(name: 'Shadow Ink', color: Color(0xFF1E1B4B)),
        AppSwatch.gradient(
          name: 'Twilight Mist',
          colors: [Color(0xFF2B2D42), Color(0xFF7B2CBF), Color(0xFFFF9EBB)],
        ),
      ],
    ),
    DailyChallengeDef(
      id: 'dc_gacha_pastel',
      title: 'Candy Chibi Dream',
      prompt:
          'Fill accessories with Candy Dream & Tropical Lagoon gradients and add crisp ink polka-dot accents.',
      pageIndex: 5,
      recommendedTool: BrushTool.fillBucket,
      rewardBadge: 'Pastel Dreamer',
      suggestedSwatches: [
        AppSwatch.gradient(
          name: 'Candy Dream',
          colors: [Color(0xFFFFAFCC), Color(0xFFBDE0FE), Color(0xFFCDB4DB)],
        ),
        AppSwatch.texture(
          name: 'Berry Dots',
          textureKind: TexturePatternKind.polkaDots,
          foreground: Color(0xFFFF3366),
          background: Color(0xFFFFE5EC),
        ),
        AppSwatch.solid(name: 'Cherry Blossom', color: Color(0xFFFFB3C6)),
        AppSwatch.solid(name: 'Sprout Mint', color: Color(0xFF95D5B2)),
        AppSwatch.solid(name: 'Buttercup', color: Color(0xFFFFE66D)),
      ],
    ),
  ];

  static DailyChallengeDef get todaysChallenge => challengeForDate(DateTime.now());

  static DailyChallengeDef challengeForDate(DateTime date) {
    final dayOfYear = date.difference(DateTime(date.year, 1, 1)).inDays;
    return dailyChallenges[dayOfYear % dailyChallenges.length];
  }

  static const List<ColoringEventDef> events = [
    ColoringEventDef(
      id: 'ev_anime_festival',
      title: 'Anime Cel-Shading Showcase',
      subtitle: 'Seasonal Spotlight • Ends in 5 days',
      description:
          'Bring anime characters to life with layered highlights, soft airbrush gradients, and bold ink contrast.',
      pageIndex: 0,
      daysRemaining: 5,
      accentColor: Color(0xFF7C3AED),
      badgeLabel: 'Anime Artisan',
      participantsLabel: '2.4k artists coloring',
      featuredSwatch: AppSwatch.gradient(
        name: 'Aurora Night',
        colors: [Color(0xFF1A1F4B), Color(0xFF2EC4B6), Color(0xFF80ED99)],
      ),
      milestones: [
        'Join the Anime Showcase event',
        'Color an Anime page with gradient or aura lighting',
        'Save your finished piece to your Gallery',
      ],
    ),
    ColoringEventDef(
      id: 'ev_portrait_glam',
      title: 'Portrait Studio Showcase',
      subtitle: 'Featured Challenge • Ends in 9 days',
      description:
          'Experiment with Skin Colors, Hair, Lips, and Makeup palettes—layer soft blush and highlighter with Airbrush!',
      pageIndex: 22,
      daysRemaining: 9,
      accentColor: Color(0xFFD9386A),
      badgeLabel: 'Glam Designer',
      participantsLabel: '3.1k artists coloring',
      featuredSwatch: AppSwatch.solid(
        name: 'Rosy Blush',
        color: Color(0xFFF28482),
      ),
      milestones: [
        'Join the Portrait Studio event',
        'Try at least 3 Portrait Palettes (Skin, Eyes, Makeup)',
        'Save a portrait to your Gallery',
      ],
    ),
    ColoringEventDef(
      id: 'ev_gacha_jam',
      title: 'Gacha Pastel Pop Jam',
      subtitle: 'Pastel & Texture Jam • Ends in 12 days',
      description:
          'Create a bright Gacha character look combining Candy Dream gradients and pastel ink details.',
      pageIndex: 4,
      daysRemaining: 12,
      accentColor: Color(0xFFEC4899),
      badgeLabel: 'Pastel Weaver',
      participantsLabel: '1.8k artists coloring',
      featuredSwatch: AppSwatch.gradient(
        name: 'Berry Sorbet',
        colors: [Color(0xFFFF006E), Color(0xFF8338EC), Color(0xFF3A86FF)],
      ),
      milestones: [
        'Join the Gacha Pastel jam',
        'Fill outfits with Gradient or Texture swatches',
        'Save your Gacha character to My Works',
      ],
    ),
  ];
}
