import 'package:material_ui/material_ui.dart';
import '../models/app_models.dart';
import '../models/coloring_models.dart';

class EventsAndChallengesData {
  EventsAndChallengesData._();

  static const List<DailyChallengeDef> dailyChallenges = [
    DailyChallengeDef(
      id: 'dc_golden_portrait',
      title: 'Golden Hour Portrait',
      prompt:
          'Blend warm caramel or porcelain skin tones with Sunset Glow hair highlights and soft rosy blush.',
      pageIndex: 0,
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
      id: 'dc_lagoon_breeze',
      title: 'Lagoon Sunset Escape',
      prompt:
          'Tap-fill the ocean waves with Tropical Lagoon gradient and accent the umbrella with Summer Coral.',
      pageIndex: 1,
      recommendedTool: BrushTool.fillBucket,
      rewardBadge: 'Sunseeker',
      suggestedSwatches: [
        AppSwatch.gradient(
          name: 'Tropical Lagoon',
          colors: [Color(0xFF00B4D8), Color(0xFF48CAE4), Color(0xFFADE8F4)],
        ),
        AppSwatch.solid(name: 'Warm Sand', color: Color(0xFFEDD5B1)),
        AppSwatch.solid(name: 'Coral Reef', color: Color(0xFFFF6B6B)),
        AppSwatch.solid(name: 'Palm Frond', color: Color(0xFF4F772D)),
        AppSwatch.gradient(
          name: 'Sunset Glow',
          colors: [Color(0xFFFF5F6D), Color(0xFFFFC371), Color(0xFFFFE29F)],
        ),
      ],
    ),
    DailyChallengeDef(
      id: 'dc_aurora_mandala',
      title: 'Aurora Prism Mandala',
      prompt:
          'Alternate Peacock Prism gradients and Glitter or Neon Glow accents across the lotus petals.',
      pageIndex: 2,
      recommendedTool: BrushTool.glitter,
      rewardBadge: 'Mandala Master',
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
      id: 'dc_harvest_cabin',
      title: 'Cozy Harvest Evening',
      prompt:
          'Color the cabin roof with Warm Umber, pumpkins with Pumpkin Spice, and add Wet Wash twilight sky.',
      pageIndex: 3,
      recommendedTool: BrushTool.wetWash,
      rewardBadge: 'Cozy Crafter',
      suggestedSwatches: [
        AppSwatch.solid(name: 'Pumpkin Spice', color: Color(0xFFD95D39)),
        AppSwatch.solid(name: 'Maple Crimson', color: Color(0xFF9E2A2B)),
        AppSwatch.solid(name: 'Ochre Gold', color: Color(0xFFE09F3E)),
        AppSwatch.solid(name: 'Umber', color: Color(0xFF7F5539)),
        AppSwatch.gradient(
          name: 'Twilight Mist',
          colors: [Color(0xFF2B2D42), Color(0xFF7B2CBF), Color(0xFFFF9EBB)],
        ),
      ],
    ),
    DailyChallengeDef(
      id: 'dc_spring_butterfly',
      title: 'Stained-Glass Butterfly',
      prompt:
          'Fill the wing cells with Berry Sorbet & Candy Dream gradients, then add Polka Dots to the blossoms.',
      pageIndex: 4,
      recommendedTool: BrushTool.fillBucket,
      rewardBadge: 'Garden Dreamer',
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

  static DailyChallengeDef get todaysChallenge {
    final now = DateTime.now();
    final dayOfYear = now.difference(DateTime(now.year, 1, 1)).inDays;
    return dailyChallenges[dayOfYear % dailyChallenges.length];
  }

  static const List<ColoringEventDef> events = [
    ColoringEventDef(
      id: 'ev_winter_frost',
      title: 'Winter Frost & Cozy Cabin',
      subtitle: 'Seasonal Spotlight • Ends in 5 days',
      description:
          'Transform the Autumn Cabin into a snowy winter retreat using Frost Blue, Glacier Ice, and cozy glowing windows.',
      pageIndex: 3,
      daysRemaining: 5,
      accentColor: Color(0xFF0284C7),
      badgeLabel: 'Winter Artisan',
      participantsLabel: '2.4k artists coloring',
      featuredSwatch: AppSwatch.gradient(
        name: 'Aurora Night',
        colors: [Color(0xFF1A1F4B), Color(0xFF2EC4B6), Color(0xFF80ED99)],
      ),
      milestones: [
        'Join the Winter Frost event',
        'Color the Cabin page with Winter or Twilight palettes',
        'Save your finished piece to your Gallery',
      ],
    ),
    ColoringEventDef(
      id: 'ev_portrait_glam',
      title: 'Portrait Studio Showcase',
      subtitle: 'Featured Challenge • Ends in 9 days',
      description:
          'Experiment with Skin Colors, Hair, Lips, and Makeup palettes—layer soft blush and highlighter with Airbrush!',
      pageIndex: 0,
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
      id: 'ev_mandala_prism',
      title: 'Botanical Mandala Prism',
      subtitle: 'Texture & Gradient Jam • Ends in 12 days',
      description:
          'Create a hypnotic mandala combining multi-stop Atmospheric gradients with Terrazzo and Canvas Weave textures.',
      pageIndex: 2,
      daysRemaining: 12,
      accentColor: Color(0xFF7C3AED),
      badgeLabel: 'Prism Weaver',
      participantsLabel: '1.8k artists coloring',
      featuredSwatch: AppSwatch.gradient(
        name: 'Berry Sorbet',
        colors: [Color(0xFFFF006E), Color(0xFF8338EC), Color(0xFF3A86FF)],
      ),
      milestones: [
        'Join the Mandala Prism jam',
        'Fill rings with both Gradient and Texture swatches',
        'Add Neon Glow or Glitter finishing touches',
      ],
    ),
    ColoringEventDef(
      id: 'ev_tropical_escape',
      title: 'Summer Reef & Butterfly',
      subtitle: 'Weekend Festival • Ends in 3 days',
      description:
          'Celebrate vibrant Summer & Spring hues with the Tropical Beach or Butterfly & Flowers pages.',
      pageIndex: 1,
      daysRemaining: 3,
      accentColor: Color(0xFF0D9488),
      badgeLabel: 'Island Painter',
      participantsLabel: '1.5k artists coloring',
      featuredSwatch: AppSwatch.gradient(
        name: 'Tropical Lagoon',
        colors: [Color(0xFF00B4D8), Color(0xFF48CAE4), Color(0xFFADE8F4)],
      ),
      milestones: [
        'Join the Island Festival',
        'Paint sky & ocean with Wet Wash or Lagoon Gradient',
        'Save your sunny artwork to the Gallery',
      ],
    ),
  ];
}
