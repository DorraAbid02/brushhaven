import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../theme/seasonal_atmosphere.dart';
import 'extra_coloring_pages.dart';
import 'new_collection_pages.dart';
import 'stories_data.dart';

enum ColoringPageCategory {
  winter('Seasonal Spotlight', Icons.ac_unit_rounded, isSeasonal: true),
  mandalas('Mandalas', Icons.filter_vintage_rounded),
  flowers('Botanical & Floral', Icons.local_florist_rounded),
  celtic('Celtic & Sacred', Icons.all_inclusive_rounded),
  fantasy('Castles & Fantasy', Icons.castle_rounded),
  animals('Wildlife & Animals', Icons.pets_rounded),
  ocean('Ocean & Marine', Icons.water_rounded),
  portraits('Portraits', Icons.face_3_rounded),
  characters('Characters', Icons.face_retouching_natural_rounded),
  cartoon('Cartoony', Icons.sentiment_very_satisfied_rounded),
  landscapes('Landscapes', Icons.terrain_rounded),
  nature('Beaches & Nature', Icons.landscape_rounded),
  cozyPlaces('Cozy Places', Icons.cabin_rounded),
  space('Space & Galaxy', Icons.rocket_launch_rounded),
  food('Sweet Treats', Icons.cake_rounded),
  kids('Kids Collection', Icons.child_care_rounded);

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
    this.isStoryScene = false,
  });

  final String id;
  final String title;
  final String subtitle;
  final ColoringPageCategory category;
  final IconData icon;
  final void Function(Canvas canvas, Size size)? drawLineArt;
  final String? assetPath;
  final bool isPro;
  final bool isStoryScene;
}

/// Canonical logical canvas size (4:5 portrait ratio optimized for Galaxy A15).
const Size kCanvasLogicalSize = Size(1024, 1280);

class ColoringPages {
  ColoringPages._();

  static int indexById(String id) {
    final idx = all.indexWhere((p) => p.id == id);
    return idx >= 0 ? idx : 0;
  }

  static List<(int index, ColoringPageDef page)> forCategory(
    ColoringPageCategory? category,
  ) {
    final out = <(int, ColoringPageDef)>[];
    for (int i = 0; i < all.length; i++) {
      if (all[i].isStoryScene) continue;
      if (category == null || all[i].category == category) {
        out.add((i, all[i]));
      }
    }
    return out;
  }

  static List<ColoringPageDef> get libraryPages =>
      all.where((p) => !p.isStoryScene).toList(growable: false);

  static final List<ColoringPageDef> all = [
    // Indices 0..4 preserved for existing challenges & events:
    ColoringPageDef(
      id: 'portrait_girl',
      title: 'Portrait Girl',
      subtitle: 'Skin, Hair, Eyes, Lips & Makeup',
      category: ColoringPageCategory.portraits,
      icon: Icons.face_3_rounded,
      drawLineArt: _drawPortraitGirl,
    ),
    ColoringPageDef(
      id: 'tropical_beach',
      title: 'Tropical Beach',
      subtitle: 'Sun, Palms, Waves & Umbrella',
      category: ColoringPageCategory.nature,
      icon: Icons.beach_access_rounded,
      drawLineArt: _drawTropicalBeach,
    ),
    ColoringPageDef(
      id: 'botanical_mandala',
      title: 'Botanical Mandala',
      subtitle: 'Symmetrical Petals & Leaves',
      category: ColoringPageCategory.mandalas,
      icon: Icons.filter_vintage_rounded,
      drawLineArt: _drawBotanicalMandala,
    ),
    ColoringPageDef(
      id: 'autumn_cabin',
      title: 'Autumn Cabin',
      subtitle: 'Cozy Woods, Pumpkins & Leaves',
      category: ColoringPageCategory.cozyPlaces,
      icon: Icons.cabin_rounded,
      drawLineArt: _drawAutumnCabin,
    ),
    ColoringPageDef(
      id: 'butterfly_flowers',
      title: 'Butterfly & Flowers',
      subtitle: 'Wing Cells, Blossoms & Leaves',
      category: ColoringPageCategory.flowers,
      icon: Icons.local_florist_rounded,
      drawLineArt: _drawButterflyAndFlowers,
    ),

    // Intricate Downloaded CC0 / Public Domain Collection
    const ColoringPageDef(
      id: 'hd_lace_mandala',
      title: 'Intricate Lace Mandala',
      subtitle: 'Fine Symmetrical Zentangle Lace',
      category: ColoringPageCategory.mandalas,
      icon: Icons.filter_vintage_rounded,
      assetPath: 'assets/coloring_pages/lace_mandala.png',
      isPro: true,
    ),
    const ColoringPageDef(
      id: 'hd_petal_web_mandala',
      title: '32-Petal Web Mandala',
      subtitle: 'Layered Floral Cobweb Geometry',
      category: ColoringPageCategory.mandalas,
      icon: Icons.filter_vintage_rounded,
      assetPath: 'assets/coloring_pages/petal_web_mandala.png',
      isPro: true,
    ),
    const ColoringPageDef(
      id: 'hd_floral_mandala',
      title: 'Botanical Lace Mandala',
      subtitle: 'Detailed Petals & Scalloped Rings',
      category: ColoringPageCategory.mandalas,
      icon: Icons.filter_vintage_rounded,
      assetPath: 'assets/coloring_pages/floral_mandala.png',
    ),
    const ColoringPageDef(
      id: 'hd_flame_lotus_mandala',
      title: 'Flame Lotus Mandala',
      subtitle: 'Flowing Organic Petals & Orbs',
      category: ColoringPageCategory.mandalas,
      icon: Icons.filter_vintage_rounded,
      assetPath: 'assets/coloring_pages/flame_lotus_mandala.png',
    ),
    const ColoringPageDef(
      id: 'hd_sacred_ajna',
      title: 'Sacred Geometry Mandala',
      subtitle: 'Ornate Paisley & Chakra Pattern',
      category: ColoringPageCategory.mandalas,
      icon: Icons.filter_vintage_rounded,
      assetPath: 'assets/coloring_pages/sacred_ajna_mandala.png',
      isPro: true,
    ),
    const ColoringPageDef(
      id: 'hd_gothic_rose_window',
      title: 'Gothic Rose Window',
      subtitle: 'Intricate Cathedral Stained Glass',
      category: ColoringPageCategory.fantasy,
      icon: Icons.castle_rounded,
      assetPath: 'assets/coloring_pages/gothic_rose_window.png',
      isPro: true,
    ),
    const ColoringPageDef(
      id: 'hd_medieval_keep',
      title: 'Medieval Castle Keep',
      subtitle: 'Engraved Towers & Courtyard',
      category: ColoringPageCategory.fantasy,
      icon: Icons.castle_rounded,
      assetPath: 'assets/coloring_pages/medieval_keep.png',
      isPro: true,
    ),
    const ColoringPageDef(
      id: 'hd_castle_drawbridge',
      title: 'Fortress Drawbridge',
      subtitle: 'Stone Gatehouse & Knight',
      category: ColoringPageCategory.fantasy,
      icon: Icons.castle_rounded,
      assetPath: 'assets/coloring_pages/castle_drawbridge.png',
    ),
    const ColoringPageDef(
      id: 'hd_royal_crown',
      title: 'Jeweled Royal Crown',
      subtitle: 'Ornate Filigree & Gemstones',
      category: ColoringPageCategory.fantasy,
      icon: Icons.castle_rounded,
      assetPath: 'assets/coloring_pages/royal_crown.png',
    ),
    const ColoringPageDef(
      id: 'hd_detailed_rose',
      title: 'Botanical Velvet Rose',
      subtitle: 'Fine Engraved Petals & Leaves',
      category: ColoringPageCategory.flowers,
      icon: Icons.local_florist_rounded,
      assetPath: 'assets/coloring_pages/detailed_rose.png',
      isPro: true,
    ),
    const ColoringPageDef(
      id: 'hd_dogwood_botanical',
      title: 'Flowering Dogwood Plate',
      subtitle: 'Botanical Study & Blossoms',
      category: ColoringPageCategory.flowers,
      icon: Icons.local_florist_rounded,
      assetPath: 'assets/coloring_pages/dogwood_botanical.png',
    ),
    const ColoringPageDef(
      id: 'hd_larkspur_botanical',
      title: 'Larkspur Wildflower',
      subtitle: 'Delicate Botanical Line Plate',
      category: ColoringPageCategory.flowers,
      icon: Icons.local_florist_rounded,
      assetPath: 'assets/coloring_pages/larkspur_botanical.png',
    ),
    const ColoringPageDef(
      id: 'hd_woodland_owl',
      title: 'Feathered Woodland Owl',
      subtitle: 'Detailed Plumage & Branch',
      category: ColoringPageCategory.animals,
      icon: Icons.pets_rounded,
      assetPath: 'assets/coloring_pages/woodland_owl.png',
      isPro: true,
    ),
    const ColoringPageDef(
      id: 'hd_serval_wildcat',
      title: 'Spotted Serval Wildcat',
      subtitle: 'Intricate Wildlife Illustration',
      category: ColoringPageCategory.animals,
      icon: Icons.pets_rounded,
      assetPath: 'assets/coloring_pages/serval_wildcat.png',
    ),
    const ColoringPageDef(
      id: 'hd_ocean_dory_fish',
      title: 'John Dory Reef Fish',
      subtitle: 'Engraved Fins & Scales',
      category: ColoringPageCategory.ocean,
      icon: Icons.water_rounded,
      assetPath: 'assets/coloring_pages/ocean_dory_fish.png',
      isPro: true,
    ),
    const ColoringPageDef(
      id: 'hd_ocean_sculpin_fish',
      title: 'Deep Sea Sculpin',
      subtitle: 'Textured Spines & Patterned Fins',
      category: ColoringPageCategory.ocean,
      icon: Icons.water_rounded,
      assetPath: 'assets/coloring_pages/ocean_sculpin_fish.png',
    ),
    const ColoringPageDef(
      id: 'hd_ocean_seashell',
      title: 'Striped Scallop Shell',
      subtitle: 'Classic Ribbed Seashell Plate',
      category: ColoringPageCategory.ocean,
      icon: Icons.water_rounded,
      assetPath: 'assets/coloring_pages/ocean_seashell.png',
    ),
    const ColoringPageDef(
      id: 'hd_winter_crystal',
      title: 'Bentley Winter Snowflakes',
      subtitle: 'Five Intricate Ice Crystals',
      category: ColoringPageCategory.winter,
      icon: Icons.ac_unit_rounded,
      assetPath: 'assets/coloring_pages/winter_crystal.png',
      isPro: true,
    ),
    const ColoringPageDef(
      id: 'hd_celtic_square',
      title: 'Celtic Interlace Square',
      subtitle: 'Woven Ribbon Knotwork',
      category: ColoringPageCategory.celtic,
      icon: Icons.all_inclusive_rounded,
      assetPath: 'assets/coloring_pages/celtic_square_knot.png',
    ),
    const ColoringPageDef(
      id: 'hd_celtic_circle',
      title: 'Celtic Ring Knot',
      subtitle: 'Symmetrical Braided Medallion',
      category: ColoringPageCategory.celtic,
      icon: Icons.all_inclusive_rounded,
      assetPath: 'assets/coloring_pages/celtic_circle_knot.png',
    ),
    const ColoringPageDef(
      id: 'hd_celtic_leaf',
      title: 'Celtic Leaf Interlace',
      subtitle: 'Corner Leaves & Knot Frame',
      category: ColoringPageCategory.celtic,
      icon: Icons.all_inclusive_rounded,
      assetPath: 'assets/coloring_pages/celtic_leaf_knot.png',
    ),
    const ColoringPageDef(
      id: 'hd_celtic_petal',
      title: 'Celtic Petal Medallion',
      subtitle: 'Flowing Loops & Knot Cross',
      category: ColoringPageCategory.celtic,
      icon: Icons.all_inclusive_rounded,
      assetPath: 'assets/coloring_pages/celtic_petal_knot.png',
    ),

    // Winter Season (Current Season — December!)
    const ColoringPageDef(
      id: 'winter_snowy_village',
      title: 'Snowy Cottage & Pines',
      subtitle: 'Snow-capped Roof, Pines & Moon',
      category: ColoringPageCategory.winter,
      icon: Icons.ac_unit_rounded,
      drawLineArt: ExtraColoringArt.drawSnowyVillage,
    ),
    const ColoringPageDef(
      id: 'winter_snowman',
      title: 'Cozy Snowman & Pines',
      subtitle: 'Top Hat, Crimson Scarf & Frosted Pines',
      category: ColoringPageCategory.winter,
      icon: Icons.ac_unit_rounded,
      drawLineArt: ExtraColoringArt.drawCozySnowman,
    ),
    const ColoringPageDef(
      id: 'spring_sakura_bunny',
      title: 'Sakura Bunny Garden',
      subtitle: 'Woodland Bunny & Blooming Cherry Blossoms',
      category: ColoringPageCategory.winter,
      icon: Icons.local_florist_rounded,
      drawLineArt: ExtraColoringArt.drawSakuraBunnyGarden,
    ),
    const ColoringPageDef(
      id: 'summer_mediterranean_sun',
      title: 'Mediterranean Sun & Shells',
      subtitle: 'Radiant Sun, Coastal Waves & Starfish',
      category: ColoringPageCategory.winter,
      icon: Icons.wb_sunny_rounded,
      drawLineArt: ExtraColoringArt.drawMediterraneanSunShells,
    ),
    const ColoringPageDef(
      id: 'fall_autumn_fox',
      title: 'Cozy Autumn Fox',
      subtitle: 'Curled Fox, Harvest Pumpkin & Maple Leaves',
      category: ColoringPageCategory.winter,
      icon: Icons.eco_rounded,
      drawLineArt: ExtraColoringArt.drawCozyAutumnFox,
    ),
    const ColoringPageDef(
      id: 'winter_snowflake_mittens',
      title: 'Snowflake & Mittens',
      subtitle: 'Crystal Geometry & Cozy Mittens',
      category: ColoringPageCategory.winter,
      icon: Icons.ac_unit_rounded,
      drawLineArt: ExtraColoringArt.drawFrostySnowflake,
    ),

    // Portraits extras
    const ColoringPageDef(
      id: 'portrait_flower_crown',
      title: 'Boho Flower Crown',
      subtitle: 'Floral Crown & Expressive Portrait',
      category: ColoringPageCategory.portraits,
      icon: Icons.face_3_rounded,
      drawLineArt: ExtraColoringArt.drawFlowerCrownPortrait,
    ),
    const ColoringPageDef(
      id: 'portrait_beanie',
      title: 'Winter Beanie Girl',
      subtitle: 'Knit Beanie, Glasses & Sweater',
      category: ColoringPageCategory.portraits,
      icon: Icons.face_3_rounded,
      drawLineArt: ExtraColoringArt.drawBeaniePortrait,
    ),

    // Beaches & Nature extras
    const ColoringPageDef(
      id: 'nature_mountain_sunrise',
      title: 'Mountain Sunrise',
      subtitle: 'Peaks, Sun & Winding River',
      category: ColoringPageCategory.nature,
      icon: Icons.landscape_rounded,
      drawLineArt: ExtraColoringArt.drawMountainSunrise,
    ),
    const ColoringPageDef(
      id: 'nature_waterfall',
      title: 'Waterfall Lagoon',
      subtitle: 'Cascading Falls & Lush Foliage',
      category: ColoringPageCategory.nature,
      icon: Icons.landscape_rounded,
      drawLineArt: ExtraColoringArt.drawWaterfallLagoon,
    ),

    // Cozy Places extras
    const ColoringPageDef(
      id: 'cozy_lighthouse',
      title: 'Lighthouse Cove',
      subtitle: 'Coastal Beacon & Ocean Horizon',
      category: ColoringPageCategory.cozyPlaces,
      icon: Icons.cabin_rounded,
      drawLineArt: ExtraColoringArt.drawLighthouseCove,
    ),
    const ColoringPageDef(
      id: 'cozy_greenhouse',
      title: 'Garden Greenhouse',
      subtitle: 'Glass Roof & Potted Blooms',
      category: ColoringPageCategory.cozyPlaces,
      icon: Icons.cabin_rounded,
      drawLineArt: ExtraColoringArt.drawGreenhouse,
    ),

    // Space & Galaxy
    const ColoringPageDef(
      id: 'space_rocket',
      title: 'Rocket & Planets',
      subtitle: 'Blast Off Among the Stars',
      category: ColoringPageCategory.space,
      icon: Icons.rocket_launch_rounded,
      drawLineArt: ExtraColoringArt.drawRocketPlanets,
    ),
    const ColoringPageDef(
      id: 'space_crescent_sky',
      title: 'Crescent Starry Sky',
      subtitle: 'Glowing Moon & Constellations',
      category: ColoringPageCategory.space,
      icon: Icons.rocket_launch_rounded,
      drawLineArt: ExtraColoringArt.drawCrescentStarrySky,
    ),
    const ColoringPageDef(
      id: 'space_ringed_planet',
      title: 'Ringed Planet',
      subtitle: 'Saturn Rings & Orbiting Moon',
      category: ColoringPageCategory.space,
      icon: Icons.rocket_launch_rounded,
      drawLineArt: ExtraColoringArt.drawRingedPlanet,
    ),

    // Sweet Treats
    const ColoringPageDef(
      id: 'food_cupcake',
      title: 'Frosting Cupcake',
      subtitle: 'Swirled Cream & Cherry Top',
      category: ColoringPageCategory.food,
      icon: Icons.cake_rounded,
      drawLineArt: ExtraColoringArt.drawCupcake,
    ),
    const ColoringPageDef(
      id: 'food_ice_cream',
      title: 'Triple Ice Cream',
      subtitle: 'Waffle Cone & Three Scoops',
      category: ColoringPageCategory.food,
      icon: Icons.cake_rounded,
      drawLineArt: ExtraColoringArt.drawIceCreamCone,
    ),
    const ColoringPageDef(
      id: 'food_boba_donut',
      title: 'Boba Tea & Donut',
      subtitle: 'Tapioca Pearls & Glazed Ring',
      category: ColoringPageCategory.food,
      icon: Icons.cake_rounded,
      drawLineArt: ExtraColoringArt.drawBobaDonut,
    ),

    // Kids Collection (Simple, big outlines for Easy Mode!)
    const ColoringPageDef(
      id: 'kids_sleepy_fox',
      title: 'Sleepy Woodland Fox',
      subtitle: 'Easy Big Shapes • Kids Favorite',
      category: ColoringPageCategory.kids,
      icon: Icons.child_care_rounded,
      drawLineArt: ExtraColoringArt.drawSleepyFox,
    ),
    const ColoringPageDef(
      id: 'kids_kitten',
      title: 'Playful Kitten',
      subtitle: 'Bell Collar & Yarn Ball',
      category: ColoringPageCategory.kids,
      icon: Icons.child_care_rounded,
      drawLineArt: ExtraColoringArt.drawPlayfulKitten,
    ),
    const ColoringPageDef(
      id: 'kids_sea_turtle',
      title: 'Friendly Sea Turtle',
      subtitle: 'Easy Big Shell & Flippers',
      category: ColoringPageCategory.kids,
      icon: Icons.child_care_rounded,
      drawLineArt: ExtraColoringArt.drawSeaTurtle,
    ),
    const ColoringPageDef(
      id: 'kids_whale',
      title: 'Happy Whale & Waves',
      subtitle: 'Water Spout & Rolling Surf',
      category: ColoringPageCategory.kids,
      icon: Icons.child_care_rounded,
      drawLineArt: ExtraColoringArt.drawWhaleWaves,
    ),
    const ColoringPageDef(
      id: 'kids_unicorn',
      title: 'Rainbow Unicorn',
      subtitle: 'Horn, Flowing Mane & Rainbow',
      category: ColoringPageCategory.kids,
      icon: Icons.child_care_rounded,
      drawLineArt: ExtraColoringArt.drawCrystalUnicorn,
    ),
    const ColoringPageDef(
      id: 'kids_mushroom_cottage',
      title: 'Fairy Mushroom House',
      subtitle: 'Spotted Cap & Round Door',
      category: ColoringPageCategory.kids,
      icon: Icons.child_care_rounded,
      drawLineArt: ExtraColoringArt.drawMushroomCottage,
    ),

    // Pro Intricate Studio Collection
    const ColoringPageDef(
      id: 'pro_celestial_astrolabe',
      title: 'Celestial Sun & Moon Astrolabe',
      subtitle: 'Zodiac Rings, Sun Rays & Compass Stars',
      category: ColoringPageCategory.mandalas,
      icon: Icons.filter_vintage_rounded,
      drawLineArt: NewCollectionArt.drawCelestialAstrolabe,
      isPro: true,
    ),
    const ColoringPageDef(
      id: 'pro_clockwork_owl',
      title: 'Steampunk Clockwork Owl',
      subtitle: 'Mechanical Gears, Goggles & Plumes',
      category: ColoringPageCategory.fantasy,
      icon: Icons.castle_rounded,
      drawLineArt: NewCollectionArt.drawClockworkOwl,
      isPro: true,
    ),
    const ColoringPageDef(
      id: 'pro_japanese_temple_garden',
      title: 'Pagoda & Koi Garden Bridge',
      subtitle: 'Mt. Fuji, Sakura Blossoms & Koi Pond',
      category: ColoringPageCategory.landscapes,
      icon: Icons.terrain_rounded,
      drawLineArt: NewCollectionArt.drawPagodaKoiGarden,
      isPro: true,
    ),
    const ColoringPageDef(
      id: 'pro_baroque_empress',
      title: 'Empress & Filigree Crown',
      subtitle: 'Jeweled Tiara, Lace Collar & Roses',
      category: ColoringPageCategory.characters,
      icon: Icons.face_retouching_natural_rounded,
      drawLineArt: NewCollectionArt.drawBaroqueEmpress,
      isPro: true,
    ),

    // Cartoony Collection
    const ColoringPageDef(
      id: 'cartoon_dino_skateboard',
      title: 'Skateboard Dino Buddy',
      subtitle: 'Backwards Cap, Star Hoodie & Sneakers',
      category: ColoringPageCategory.cartoon,
      icon: Icons.sentiment_very_satisfied_rounded,
      drawLineArt: NewCollectionArt.drawSkateboardDino,
    ),
    const ColoringPageDef(
      id: 'cartoon_space_cat',
      title: 'Astro Kitty Bubble Helmet',
      subtitle: 'Space Kitty, Fish Rocket & Planets',
      category: ColoringPageCategory.cartoon,
      icon: Icons.sentiment_very_satisfied_rounded,
      drawLineArt: NewCollectionArt.drawAstroKitty,
    ),
    const ColoringPageDef(
      id: 'cartoon_froggy_cafe',
      title: 'Boba Froggy on Lily Pad',
      subtitle: 'Beret Frog, Bubble Tea & Lotus Blooms',
      category: ColoringPageCategory.cartoon,
      icon: Icons.sentiment_very_satisfied_rounded,
      drawLineArt: NewCollectionArt.drawBobaFroggy,
    ),
    const ColoringPageDef(
      id: 'cartoon_monster_band',
      title: 'Chibi Monster Rock Star',
      subtitle: 'Star Guitar, Sunglasses & Stage Amp',
      category: ColoringPageCategory.cartoon,
      icon: Icons.sentiment_very_satisfied_rounded,
      drawLineArt: NewCollectionArt.drawMonsterRockStar,
    ),

    // Characters Collection
    const ColoringPageDef(
      id: 'char_forest_witch',
      title: 'Cozy Starlight Witch',
      subtitle: 'Lantern Staff, Pointed Hat & Black Cat',
      category: ColoringPageCategory.characters,
      icon: Icons.face_retouching_natural_rounded,
      drawLineArt: NewCollectionArt.drawForestWitch,
    ),
    const ColoringPageDef(
      id: 'char_cyber_skater',
      title: 'Cyberpunk Neon Hero',
      subtitle: 'Visor Shades, Headphones & Neon City',
      category: ColoringPageCategory.characters,
      icon: Icons.face_retouching_natural_rounded,
      drawLineArt: NewCollectionArt.drawCyberSkaterHero,
      isPro: true,
    ),
    const ColoringPageDef(
      id: 'char_pirate_captain',
      title: 'Skyship Pirate Captain',
      subtitle: 'Tricorn Hat, Ship Helm & Parrot',
      category: ColoringPageCategory.characters,
      icon: Icons.face_retouching_natural_rounded,
      drawLineArt: NewCollectionArt.drawPirateCaptain,
    ),
    const ColoringPageDef(
      id: 'char_fairy_guardian',
      title: 'Woodland Blossom Fairy',
      subtitle: 'Butterfly Wings, Flower Crown & Wand',
      category: ColoringPageCategory.characters,
      icon: Icons.face_retouching_natural_rounded,
      drawLineArt: NewCollectionArt.drawWoodlandFairy,
    ),

    // Landscapes Collection
    const ColoringPageDef(
      id: 'land_alpine_valley',
      title: 'Swiss Alps & Pine Valley',
      subtitle: 'Snowy Peaks, Winding Stream & Pines',
      category: ColoringPageCategory.landscapes,
      icon: Icons.terrain_rounded,
      drawLineArt: NewCollectionArt.drawAlpineValley,
    ),
    const ColoringPageDef(
      id: 'land_tuscany_hills',
      title: 'Rolling Cypress & Villa Hills',
      subtitle: 'Tuscan Sun, Cypress Lane & Vineyard',
      category: ColoringPageCategory.landscapes,
      icon: Icons.terrain_rounded,
      drawLineArt: NewCollectionArt.drawTuscanyHills,
    ),
    const ColoringPageDef(
      id: 'land_coastal_cliffs',
      title: 'Mediterranean Cliffside Cove',
      subtitle: 'Domed Cliff Houses & Cove Sailboat',
      category: ColoringPageCategory.landscapes,
      icon: Icons.terrain_rounded,
      drawLineArt: NewCollectionArt.drawCoastalCliffs,
    ),
    const ColoringPageDef(
      id: 'land_desert_canyon',
      title: 'Red Rock Canyon & Saguaro Dusk',
      subtitle: 'Natural Stone Arch, Mesas & Cacti',
      category: ColoringPageCategory.landscapes,
      icon: Icons.terrain_rounded,
      drawLineArt: NewCollectionArt.drawDesertCanyonDusk,
      isPro: true,
    ),

    // Steampunk Marine Pro Gallery Collection (from pro imgs)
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
      category: ColoringPageCategory.fantasy,
      icon: Icons.castle_rounded,
      assetPath: 'assets/coloring_pages/pro_sunken_clock_tower.webp',
      isPro: true,
    ),

    // Story Chapters (opened via Storybooks & tracked cleanly in CanvasController)
    for (final book in StoriesData.all)
      for (final ch in book.chapters)
        ColoringPageDef(
          id: ch.pageId,
          title: '${book.title} • Ch.${ch.chapterNumber}',
          subtitle: ch.title,
          category: book.category,
          icon: Icons.auto_stories_rounded,
          assetPath: ch.uncoloredAssetPath,
          isStoryScene: true,
        ),
  ];

  static final Paint _whiteFill = Paint()
    ..color = Colors.white
    ..style = PaintingStyle.fill;

  static Paint _inkStroke([double width = 5.2]) => Paint()
    ..color = Colors.black
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  static void _drawShape(
    Canvas canvas,
    Path path, {
    bool occlude = true,
    double strokeWidth = 5.2,
  }) {
    if (occlude) {
      canvas.drawPath(path, _whiteFill);
    }
    canvas.drawPath(path, _inkStroke(strokeWidth));
  }

  static void _drawFrame(Canvas canvas) {
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 1024, 1280),
      _whiteFill,
    );
    final border = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(20, 20, 984, 1240),
          const Radius.circular(18),
        ),
      );
    canvas.drawPath(border, _inkStroke(6.0));
  }

  // ---------------------------------------------------------------------------
  // 1. PORTRAIT GIRL
  // ---------------------------------------------------------------------------
  static void _drawPortraitGirl(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 1024, size.height / 1280);
    _drawFrame(canvas);

    // Decorative arched backdrop behind portrait
    final arch = Path()
      ..moveTo(140, 1260)
      ..lineTo(140, 480)
      ..arcToPoint(
        const Offset(884, 480),
        radius: const Radius.circular(372),
      )
      ..lineTo(884, 1260)
      ..close();
    _drawShape(canvas, arch, strokeWidth: 4.5);

    // Halo rays / botanical backdrop leaves
    for (int i = -2; i <= 2; i++) {
      final angle = -math.pi / 2 + i * 0.28;
      final cx = 512 + math.cos(angle) * 330;
      final cy = 440 + math.sin(angle) * 300;
      final leaf = Path()
        ..moveTo(512, 440)
        ..quadraticBezierTo(
          cx - math.sin(angle) * 45,
          cy + math.cos(angle) * 45,
          512 + math.cos(angle) * 410,
          440 + math.sin(angle) * 370,
        )
        ..quadraticBezierTo(
          cx + math.sin(angle) * 45,
          cy - math.cos(angle) * 45,
          512,
          440,
        )
        ..close();
      _drawShape(canvas, leaf, strokeWidth: 4.0);
    }

    // Back flowing hair mass (left and right curtains)
    final backHair = Path()
      ..moveTo(270, 420)
      ..cubicTo(170, 560, 155, 860, 215, 1130)
      ..quadraticBezierTo(290, 1080, 340, 1140)
      ..lineTo(684, 1140)
      ..quadraticBezierTo(734, 1080, 809, 1130)
      ..cubicTo(869, 860, 854, 560, 754, 420)
      ..cubicTo(710, 210, 314, 210, 270, 420)
      ..close();
    _drawShape(canvas, backHair);

    // Hair flow divider waves (closed sections for multi-tone hair coloring)
    final leftWave = Path()
      ..moveTo(275, 450)
      ..cubicTo(210, 620, 240, 820, 215, 1130)
      ..quadraticBezierTo(270, 1100, 295, 1118)
      ..cubicTo(300, 860, 285, 670, 325, 520)
      ..close();
    _drawShape(canvas, leftWave, occlude: false, strokeWidth: 4.4);

    final rightWave = Path()
      ..moveTo(749, 450)
      ..cubicTo(814, 620, 784, 820, 809, 1130)
      ..quadraticBezierTo(754, 1100, 729, 1118)
      ..cubicTo(724, 860, 739, 670, 699, 520)
      ..close();
    _drawShape(canvas, rightWave, occlude: false, strokeWidth: 4.4);

    // Shoulders / blouse
    final blouse = Path()
      ..moveTo(190, 1260)
      ..cubicTo(205, 1045, 315, 975, 415, 955)
      ..lineTo(609, 955)
      ..cubicTo(709, 975, 819, 1045, 834, 1260)
      ..close();
    _drawShape(canvas, blouse);

    // Blouse V-neck collar lapels
    final leftCollar = Path()
      ..moveTo(415, 955)
      ..lineTo(360, 1020)
      ..lineTo(512, 1140)
      ..lineTo(465, 985)
      ..close();
    _drawShape(canvas, leftCollar);

    final rightCollar = Path()
      ..moveTo(609, 955)
      ..lineTo(664, 1020)
      ..lineTo(512, 1140)
      ..lineTo(559, 985)
      ..close();
    _drawShape(canvas, rightCollar);

    // Neck
    final neck = Path()
      ..moveTo(432, 745)
      ..lineTo(426, 955)
      ..quadraticBezierTo(512, 1055, 598, 955)
      ..lineTo(592, 745)
      ..close();
    _drawShape(canvas, neck);

    // Inner blouse V cutout (skin chest triangle)
    final chest = Path()
      ..moveTo(436, 955)
      ..lineTo(512, 1132)
      ..lineTo(588, 955)
      ..quadraticBezierTo(512, 1015, 436, 955)
      ..close();
    _drawShape(canvas, chest);

    // Ears
    final leftEar = Path()
      ..addOval(const Rect.fromLTWH(288, 535, 56, 105));
    _drawShape(canvas, leftEar);
    final rightEar = Path()
      ..addOval(const Rect.fromLTWH(680, 535, 56, 105));
    _drawShape(canvas, rightEar);

    // Drop Earrings (closed gem shapes)
    final leftEarring = Path()
      ..moveTo(312, 640)
      ..lineTo(292, 692)
      ..lineTo(312, 738)
      ..lineTo(332, 692)
      ..close();
    _drawShape(canvas, leftEarring);

    final rightEarring = Path()
      ..moveTo(712, 640)
      ..lineTo(692, 692)
      ..lineTo(712, 738)
      ..lineTo(732, 692)
      ..close();
    _drawShape(canvas, rightEarring);

    // Face contour
    final face = Path()
      ..moveTo(322, 470)
      ..cubicTo(315, 650, 375, 815, 512, 838)
      ..cubicTo(649, 815, 709, 650, 702, 470)
      ..cubicTo(695, 315, 329, 315, 322, 470)
      ..close();
    _drawShape(canvas, face);

    // Front hair bangs (two parted sweeping locks)
    final leftBang = Path()
      ..moveTo(512, 315)
      ..cubicTo(420, 320, 345, 385, 320, 495)
      ..cubicTo(290, 445, 275, 355, 320, 290)
      ..cubicTo(380, 235, 470, 235, 512, 270)
      ..close();
    _drawShape(canvas, leftBang);

    final rightBang = Path()
      ..moveTo(512, 315)
      ..cubicTo(604, 320, 679, 385, 704, 495)
      ..cubicTo(734, 445, 749, 355, 704, 290)
      ..cubicTo(644, 235, 554, 235, 512, 270)
      ..close();
    _drawShape(canvas, rightBang);

    // Hair Crown Rose & Leaves (left temple)
    void drawHairFlower(Offset center, double r) {
      for (int i = 0; i < 6; i++) {
        final a = i * math.pi / 3;
        final petal = Path()
          ..addOval(
            Rect.fromCenter(
              center: Offset(
                center.dx + math.cos(a) * r * 0.58,
                center.dy + math.sin(a) * r * 0.58,
              ),
              width: r * 0.85,
              height: r * 0.68,
            ),
          );
        _drawShape(canvas, petal, strokeWidth: 4.2);
      }
      _drawShape(
        canvas,
        Path()..addOval(Rect.fromCircle(center: center, radius: r * 0.36)),
        strokeWidth: 4.2,
      );
    }

    // Leaves near flower
    final hairLeaf1 = Path()
      ..moveTo(295, 340)
      ..quadraticBezierTo(235, 295, 220, 350)
      ..quadraticBezierTo(260, 385, 295, 340)
      ..close();
    _drawShape(canvas, hairLeaf1, strokeWidth: 4.2);
    final hairLeaf2 = Path()
      ..moveTo(335, 275)
      ..quadraticBezierTo(315, 210, 370, 225)
      ..quadraticBezierTo(380, 270, 335, 275)
      ..close();
    _drawShape(canvas, hairLeaf2, strokeWidth: 4.2);
    drawHairFlower(const Offset(320, 312), 42);
    drawHairFlower(const Offset(392, 274), 30);

    // Eyebrows (closed fillable shapes!)
    final leftBrow = Path()
      ..moveTo(360, 488)
      ..quadraticBezierTo(415, 456, 470, 482)
      ..quadraticBezierTo(415, 474, 360, 498)
      ..close();
    _drawShape(canvas, leftBrow, strokeWidth: 3.8);

    final rightBrow = Path()
      ..moveTo(664, 488)
      ..quadraticBezierTo(609, 456, 554, 482)
      ..quadraticBezierTo(609, 474, 664, 498)
      ..close();
    _drawShape(canvas, rightBrow, strokeWidth: 3.8);

    // Eyes: Upper Eyelid (for Eyeshadow!), Sclera, Iris, Pupil
    void drawEye(double cx, double cy, bool isLeft) {
      // Eyelid crease / eyeshadow band
      final eyelid = Path()
        ..moveTo(cx - 56, cy)
        ..quadraticBezierTo(cx, cy - 48, cx + 56, cy)
        ..quadraticBezierTo(cx, cy - 28, cx - 56, cy)
        ..close();
      _drawShape(canvas, eyelid, strokeWidth: 3.8);

      // Eye opening (sclera)
      final sclera = Path()
        ..moveTo(cx - 56, cy)
        ..quadraticBezierTo(cx, cy - 30, cx + 56, cy)
        ..quadraticBezierTo(cx, cy + 28, cx - 56, cy)
        ..close();
      _drawShape(canvas, sclera, strokeWidth: 4.4);

      // Iris
      final iris = Path()
        ..addOval(Rect.fromCircle(center: Offset(cx, cy), radius: 22));
      _drawShape(canvas, iris, strokeWidth: 3.8);

      // Pupil
      final pupil = Path()
        ..addOval(Rect.fromCircle(center: Offset(cx, cy), radius: 10));
      _drawShape(canvas, pupil, strokeWidth: 3.2);

      // Eyelashes accent
      final dir = isLeft ? -1.0 : 1.0;
      canvas.drawLine(
        Offset(cx + dir * 50, cy - 6),
        Offset(cx + dir * 68, cy - 20),
        _inkStroke(3.8),
      );
      canvas.drawLine(
        Offset(cx + dir * 36, cy - 14),
        Offset(cx + dir * 50, cy - 28),
        _inkStroke(3.4),
      );
    }

    drawEye(418, 545, true);
    drawEye(606, 545, false);

    // Delicate nose curve
    final nose = Path()
      ..moveTo(504, 575)
      ..quadraticBezierTo(498, 635, 488, 650)
      ..quadraticBezierTo(512, 668, 536, 650);
    canvas.drawPath(nose, _inkStroke(3.8));

    // Full expressive lips (Upper lip + Lower lip as separate closed regions!)
    final upperLip = Path()
      ..moveTo(448, 725)
      ..quadraticBezierTo(482, 695, 512, 710)
      ..quadraticBezierTo(542, 695, 576, 725)
      ..quadraticBezierTo(512, 734, 448, 725)
      ..close();
    _drawShape(canvas, upperLip, strokeWidth: 4.0);

    final lowerLip = Path()
      ..moveTo(452, 726)
      ..quadraticBezierTo(512, 735, 572, 726)
      ..quadraticBezierTo(552, 768, 512, 768)
      ..quadraticBezierTo(472, 768, 452, 726)
      ..close();
    _drawShape(canvas, lowerLip, strokeWidth: 4.0);

    // Subtle cheek blush circles (soft dotted/thin closed ovals? No, leave open or very subtle? Let's add optional delicate heart/freckle? Leaving cheeks smooth lets users use Soft Round / Airbrush Makeup Blush freely!)

    canvas.restore();
  }

  // ---------------------------------------------------------------------------
  // 2. TROPICAL BEACH
  // ---------------------------------------------------------------------------
  static void _drawTropicalBeach(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 1024, size.height / 1280);
    _drawFrame(canvas);

    // Horizon line
    canvas.drawLine(
      const Offset(20, 620),
      const Offset(1004, 620),
      _inkStroke(5.0),
    );

    // Sun + Rays
    const sunCenter = Offset(770, 235);
    for (int i = 0; i < 10; i++) {
      final a = i * (2 * math.pi / 10);
      final ray = Path()
        ..moveTo(
          sunCenter.dx + math.cos(a - 0.14) * 102,
          sunCenter.dy + math.sin(a - 0.14) * 102,
        )
        ..lineTo(
          sunCenter.dx + math.cos(a) * 155,
          sunCenter.dy + math.sin(a) * 155,
        )
        ..lineTo(
          sunCenter.dx + math.cos(a + 0.14) * 102,
          sunCenter.dy + math.sin(a + 0.14) * 102,
        )
        ..close();
      _drawShape(canvas, ray, strokeWidth: 4.2);
    }
    _drawShape(
      canvas,
      Path()..addOval(Rect.fromCircle(center: sunCenter, radius: 88)),
    );

    // Fluffy Clouds
    void drawCloud(Offset origin, double scale) {
      final p = Path()
        ..moveTo(origin.dx, origin.dy)
        ..cubicTo(
          origin.dx - 40 * scale,
          origin.dy,
          origin.dx - 45 * scale,
          origin.dy - 55 * scale,
          origin.dx + 10 * scale,
          origin.dy - 60 * scale,
        )
        ..cubicTo(
          origin.dx + 25 * scale,
          origin.dy - 110 * scale,
          origin.dx + 105 * scale,
          origin.dy - 110 * scale,
          origin.dx + 125 * scale,
          origin.dy - 65 * scale,
        )
        ..cubicTo(
          origin.dx + 175 * scale,
          origin.dy - 70 * scale,
          origin.dx + 195 * scale,
          origin.dy - 15 * scale,
          origin.dx + 165 * scale,
          origin.dy,
        )
        ..close();
      _drawShape(canvas, p, strokeWidth: 4.5);
    }

    drawCloud(const Offset(185, 220), 1.05);
    drawCloud(const Offset(450, 175), 0.82);

    // Distant Sailboat on ocean
    final boatHull = Path()
      ..moveTo(575, 595)
      ..lineTo(725, 595)
      ..lineTo(695, 635)
      ..lineTo(605, 635)
      ..close();
    _drawShape(canvas, boatHull, strokeWidth: 4.2);

    final sailMain = Path()
      ..moveTo(652, 595)
      ..lineTo(652, 465)
      ..lineTo(722, 578)
      ..lineTo(652, 578)
      ..close();
    _drawShape(canvas, sailMain, strokeWidth: 4.2);

    final sailFront = Path()
      ..moveTo(644, 580)
      ..lineTo(644, 488)
      ..lineTo(590, 580)
      ..close();
    _drawShape(canvas, sailFront, strokeWidth: 4.2);

    // Ocean Wave Bands
    final wave1 = Path()
      ..moveTo(20, 725)
      ..quadraticBezierTo(160, 685, 290, 725)
      ..quadraticBezierTo(430, 765, 570, 725)
      ..quadraticBezierTo(720, 685, 860, 725)
      ..quadraticBezierTo(940, 748, 1004, 720)
      ..lineTo(1004, 1260)
      ..lineTo(20, 1260)
      ..close();
    _drawShape(canvas, wave1);

    // Shore Foam Band & Sandy Beach
    final sand = Path()
      ..moveTo(20, 860)
      ..cubicTo(260, 815, 420, 910, 680, 875)
      ..cubicTo(830, 855, 920, 875, 1004, 845)
      ..lineTo(1004, 1260)
      ..lineTo(20, 1260)
      ..close();
    _drawShape(canvas, sand);

    final foam = Path()
      ..moveTo(20, 825)
      ..cubicTo(260, 780, 420, 875, 680, 840)
      ..cubicTo(830, 820, 920, 840, 1004, 812)
      ..lineTo(1004, 845)
      ..cubicTo(920, 875, 830, 855, 680, 875)
      ..cubicTo(420, 910, 260, 815, 20, 860)
      ..close();
    _drawShape(canvas, foam, strokeWidth: 4.2);

    // Left Island Mound & Curved Palm Tree
    final sandDune = Path()
      ..moveTo(20, 1055)
      ..quadraticBezierTo(200, 965, 390, 1260)
      ..lineTo(20, 1260)
      ..close();
    _drawShape(canvas, sandDune);

    // Palm Trunk (segmented!)
    final trunk = Path()
      ..moveTo(140, 1050)
      ..cubicTo(155, 810, 195, 595, 255, 420)
      ..lineTo(295, 428)
      ..cubicTo(245, 605, 215, 815, 215, 1060)
      ..close();
    _drawShape(canvas, trunk);

    // Trunk rings
    for (int i = 1; i <= 7; i++) {
      final t = i / 8.0;
      final y = 1050 - t * 620;
      final xLeft = 140 + t * t * 115;
      final xRight = 215 + t * t * 80;
      canvas.drawLine(
        Offset(xLeft, y),
        Offset(xRight, y + 10),
        _inkStroke(3.8),
      );
    }

    // Coconuts
    for (final c in const [Offset(252, 445), Offset(288, 452), Offset(270, 470)]) {
      _drawShape(
        canvas,
        Path()..addOval(Rect.fromCircle(center: c, radius: 22)),
        strokeWidth: 4.2,
      );
    }

    // Palm Fronds
    void drawFrond(Offset base, double angle, double length, double curve) {
      final tipX = base.dx + math.cos(angle) * length;
      final tipY = base.dy + math.sin(angle) * length + curve;
      final midX = base.dx + math.cos(angle) * length * 0.55;
      final midY = base.dy + math.sin(angle) * length * 0.45 - 28;
      final frond = Path()
        ..moveTo(base.dx, base.dy)
        ..quadraticBezierTo(midX, midY - 35, tipX, tipY)
        ..quadraticBezierTo(midX, midY + 42, base.dx, base.dy)
        ..close();
      _drawShape(canvas, frond, strokeWidth: 4.5);
    }

    const palmTop = Offset(275, 424);
    drawFrond(palmTop, -2.75, 220, 75);
    drawFrond(palmTop, -2.25, 235, 35);
    drawFrond(palmTop, -1.45, 215, 15);
    drawFrond(palmTop, -0.55, 240, 40);
    drawFrond(palmTop, 0.05, 225, 75);

    // Beach Umbrella (striped canopy + pole)
    final pole = Path()..addRect(const Rect.fromLTWH(692, 740, 16, 330));
    _drawShape(canvas, pole, strokeWidth: 4.2);

    // Umbrella panels (4 distinct closed wedges)
    const uTop = Offset(700, 615);
    final panelPoints = [
      [const Offset(530, 745), const Offset(615, 755)],
      [const Offset(615, 755), const Offset(700, 760)],
      [const Offset(700, 760), const Offset(785, 755)],
      [const Offset(785, 755), const Offset(870, 745)],
    ];
    for (int i = 0; i < panelPoints.length; i++) {
      final p = Path()
        ..moveTo(uTop.dx, uTop.dy)
        ..quadraticBezierTo(
          (uTop.dx + panelPoints[i][0].dx) * 0.5,
          uTop.dy + 28,
          panelPoints[i][0].dx,
          panelPoints[i][0].dy,
        )
        ..quadraticBezierTo(
          (panelPoints[i][0].dx + panelPoints[i][1].dx) * 0.5,
          panelPoints[i][0].dy - 14,
          panelPoints[i][1].dx,
          panelPoints[i][1].dy,
        )
        ..close();
      _drawShape(canvas, p, strokeWidth: 4.5);
    }
    _drawShape(
      canvas,
      Path()..addOval(Rect.fromCircle(center: uTop, radius: 12)),
      strokeWidth: 4.0,
    );

    // Starfish on sand
    final star = Path();
    const starC = Offset(490, 1115);
    for (int i = 0; i < 10; i++) {
      final r = i.isEven ? 64.0 : 26.0;
      final a = -math.pi / 2 + i * math.pi / 5;
      final pt = Offset(starC.dx + math.cos(a) * r, starC.dy + math.sin(a) * r);
      if (i == 0) {
        star.moveTo(pt.dx, pt.dy);
      } else {
        star.lineTo(pt.dx, pt.dy);
      }
    }
    star.close();
    _drawShape(canvas, star, strokeWidth: 4.5);

    // Beach Ball
    const ballC = Offset(825, 1085);
    _drawShape(
      canvas,
      Path()..addOval(Rect.fromCircle(center: ballC, radius: 78)),
    );
    _drawShape(
      canvas,
      Path()
        ..moveTo(ballC.dx, ballC.dy - 78)
        ..quadraticBezierTo(ballC.dx - 44, ballC.dy, ballC.dx, ballC.dy + 78)
        ..quadraticBezierTo(ballC.dx + 44, ballC.dy, ballC.dx, ballC.dy - 78)
        ..close(),
      occlude: false,
      strokeWidth: 4.0,
    );
    _drawShape(
      canvas,
      Path()..addOval(Rect.fromCircle(center: const Offset(825, 1020), radius: 16)),
      strokeWidth: 3.8,
    );

    canvas.restore();
  }

  // ---------------------------------------------------------------------------
  // 3. BOTANICAL MANDALA
  // ---------------------------------------------------------------------------
  static void _drawBotanicalMandala(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 1024, size.height / 1280);
    _drawFrame(canvas);

    const c = Offset(512, 640);

    // Corner botanical flourishes
    for (final corner in const [
      Offset(56, 56),
      Offset(968, 56),
      Offset(56, 1224),
      Offset(968, 1224),
    ]) {
      final sx = corner.dx < 512 ? 1.0 : -1.0;
      final sy = corner.dy < 640 ? 1.0 : -1.0;
      final leaf = Path()
        ..moveTo(corner.dx, corner.dy)
        ..quadraticBezierTo(
          corner.dx + sx * 120,
          corner.dy + sy * 15,
          corner.dx + sx * 135,
          corner.dy + sy * 135,
        )
        ..quadraticBezierTo(
          corner.dx + sx * 15,
          corner.dy + sy * 120,
          corner.dx,
          corner.dy,
        )
        ..close();
      _drawShape(canvas, leaf, strokeWidth: 4.5);
    }

    // Outer scalloped ring (16 arches)
    final outerCircle = Path()..addOval(Rect.fromCircle(center: c, radius: 448));
    _drawShape(canvas, outerCircle, strokeWidth: 4.5);

    for (int i = 0; i < 16; i++) {
      final a = i * (2 * math.pi / 16);
      final aNext = (i + 1) * (2 * math.pi / 16);
      final aMid = (a + aNext) * 0.5;
      final arch = Path()
        ..moveTo(c.dx + math.cos(a) * 370, c.dy + math.sin(a) * 370)
        ..quadraticBezierTo(
          c.dx + math.cos(aMid) * 448,
          c.dy + math.sin(aMid) * 448,
          c.dx + math.cos(aNext) * 370,
          c.dy + math.sin(aNext) * 370,
        )
        ..lineTo(c.dx + math.cos(aNext) * 310, c.dy + math.sin(aNext) * 310)
        ..lineTo(c.dx + math.cos(a) * 310, c.dy + math.sin(a) * 310)
        ..close();
      _drawShape(canvas, arch, strokeWidth: 4.2);

      // Bead dot inside outer arch
      _drawShape(
        canvas,
        Path()
          ..addOval(
            Rect.fromCircle(
              center: Offset(
                c.dx + math.cos(aMid) * 388,
                c.dy + math.sin(aMid) * 388,
              ),
              radius: 16,
            ),
          ),
        strokeWidth: 3.8,
      );
    }

    // 8 large pointed botanical leaves
    for (int i = 0; i < 8; i++) {
      final a = i * (2 * math.pi / 8);
      final left = a - 0.24;
      final right = a + 0.24;
      final leaf = Path()
        ..moveTo(c.dx + math.cos(a) * 210, c.dy + math.sin(a) * 210)
        ..quadraticBezierTo(
          c.dx + math.cos(left) * 295,
          c.dy + math.sin(left) * 295,
          c.dx + math.cos(a) * 345,
          c.dy + math.sin(a) * 345,
        )
        ..quadraticBezierTo(
          c.dx + math.cos(right) * 295,
          c.dy + math.sin(right) * 295,
          c.dx + math.cos(a) * 210,
          c.dy + math.sin(a) * 210,
        )
        ..close();
      _drawShape(canvas, leaf, strokeWidth: 4.5);

      // Center vein splitting leaf into 2 fillable halves!
      canvas.drawLine(
        Offset(c.dx + math.cos(a) * 210, c.dy + math.sin(a) * 210),
        Offset(c.dx + math.cos(a) * 345, c.dy + math.sin(a) * 345),
        _inkStroke(3.8),
      );
    }

    // 16 mid lotus petals
    for (int i = 0; i < 16; i++) {
      final a = i * (2 * math.pi / 16) + math.pi / 16;
      final left = a - 0.16;
      final right = a + 0.16;
      final petal = Path()
        ..moveTo(c.dx + math.cos(a) * 120, c.dy + math.sin(a) * 120)
        ..quadraticBezierTo(
          c.dx + math.cos(left) * 205,
          c.dy + math.sin(left) * 205,
          c.dx + math.cos(a) * 245,
          c.dy + math.sin(a) * 245,
        )
        ..quadraticBezierTo(
          c.dx + math.cos(right) * 205,
          c.dy + math.sin(right) * 205,
          c.dx + math.cos(a) * 120,
          c.dy + math.sin(a) * 120,
        )
        ..close();
      _drawShape(canvas, petal, strokeWidth: 4.2);
    }

    // Inner ring + 8 lotus heart petals
    _drawShape(canvas, Path()..addOval(Rect.fromCircle(center: c, radius: 138)));

    for (int i = 0; i < 8; i++) {
      final a = i * (2 * math.pi / 8);
      final left = a - 0.28;
      final right = a + 0.28;
      final innerPetal = Path()
        ..moveTo(c.dx + math.cos(a) * 44, c.dy + math.sin(a) * 44)
        ..quadraticBezierTo(
          c.dx + math.cos(left) * 105,
          c.dy + math.sin(left) * 105,
          c.dx + math.cos(a) * 134,
          c.dy + math.sin(a) * 134,
        )
        ..quadraticBezierTo(
          c.dx + math.cos(right) * 105,
          c.dy + math.sin(right) * 105,
          c.dx + math.cos(a) * 44,
          c.dy + math.sin(a) * 44,
        )
        ..close();
      _drawShape(canvas, innerPetal, strokeWidth: 4.2);
    }

    // Center jewel
    _drawShape(canvas, Path()..addOval(Rect.fromCircle(center: c, radius: 50)));
    _drawShape(canvas, Path()..addOval(Rect.fromCircle(center: c, radius: 22)));

    canvas.restore();
  }

  // ---------------------------------------------------------------------------
  // 4. AUTUMN CABIN
  // ---------------------------------------------------------------------------
  static void _drawAutumnCabin(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 1024, size.height / 1280);
    _drawFrame(canvas);

    // Crescent Moon & Clouds
    final moon = Path()
      ..addArc(const Rect.fromLTWH(760, 110, 120, 120), -0.9, 4.4)
      ..quadraticBezierTo(845, 175, 795, 125)
      ..close();
    _drawShape(canvas, moon, strokeWidth: 4.5);

    final cloud = Path()
      ..moveTo(150, 235)
      ..cubicTo(115, 235, 115, 175, 165, 170)
      ..cubicTo(185, 125, 265, 125, 285, 170)
      ..cubicTo(335, 170, 345, 235, 305, 235)
      ..close();
    _drawShape(canvas, cloud, strokeWidth: 4.5);

    // Distant Rolling Hills
    final backHill = Path()
      ..moveTo(20, 740)
      ..quadraticBezierTo(280, 610, 560, 700)
      ..quadraticBezierTo(810, 765, 1004, 650)
      ..lineTo(1004, 1260)
      ..lineTo(20, 1260)
      ..close();
    _drawShape(canvas, backHill);

    final frontGround = Path()
      ..moveTo(20, 920)
      ..quadraticBezierTo(512, 875, 1004, 920)
      ..lineTo(1004, 1260)
      ..lineTo(20, 1260)
      ..close();
    _drawShape(canvas, frontGround);

    // Winding cobblestone path
    final pathWay = Path()
      ..moveTo(465, 910)
      ..cubicTo(435, 1020, 360, 1120, 345, 1260)
      ..lineTo(575, 1260)
      ..cubicTo(560, 1120, 540, 1020, 555, 910)
      ..close();
    _drawShape(canvas, pathWay);

    // Background Pine Tree (Left)
    for (int tier = 0; tier < 3; tier++) {
      final topY = 390.0 + tier * 95;
      final halfW = 70.0 + tier * 35;
      final tree = Path()
        ..moveTo(175, topY)
        ..lineTo(175 - halfW, topY + 135)
        ..lineTo(175 + halfW, topY + 135)
        ..close();
      _drawShape(canvas, tree, strokeWidth: 4.5);
    }
    _drawShape(canvas, Path()..addRect(const Rect.fromLTWH(152, 715, 46, 175)));

    // Maple Tree (Right)
    _drawShape(canvas, Path()..addRect(const Rect.fromLTWH(822, 625, 48, 285)));
    final canopy = Path()
      ..moveTo(745, 620)
      ..cubicTo(680, 590, 690, 475, 760, 455)
      ..cubicTo(780, 365, 915, 365, 935, 455)
      ..cubicTo(995, 485, 985, 595, 925, 625)
      ..close();
    _drawShape(canvas, canopy);

    // Stone Chimney + Smoke Puffs
    _drawShape(canvas, Path()..addRect(const Rect.fromLTWH(618, 330, 74, 195)));
    for (final y in [375.0, 415.0, 455.0]) {
      canvas.drawLine(Offset(618, y), Offset(692, y), _inkStroke(3.8));
    }
    for (final puff in const [
      Rect.fromLTWH(628, 250, 56, 50),
      Rect.fromLTWH(652, 185, 68, 56),
      Rect.fromLTWH(688, 120, 78, 58),
    ]) {
      _drawShape(canvas, Path()..addOval(puff), strokeWidth: 4.0);
    }

    // Cabin Body (Log planks)
    final cabinWall = Path()..addRect(const Rect.fromLTWH(290, 600, 444, 310));
    _drawShape(canvas, cabinWall);
    for (double y = 650; y < 900; y += 52) {
      canvas.drawLine(Offset(290, y), Offset(734, y), _inkStroke(3.6));
    }

    // Gable Roof + Attic triangle
    final roof = Path()
      ..moveTo(512, 345)
      ..lineTo(240, 615)
      ..lineTo(275, 645)
      ..lineTo(512, 410)
      ..lineTo(749, 645)
      ..lineTo(784, 615)
      ..close();
    _drawShape(canvas, roof);

    final gable = Path()
      ..moveTo(512, 410)
      ..lineTo(290, 600)
      ..lineTo(734, 600)
      ..close();
    _drawShape(canvas, gable);

    // Attic round window
    _drawShape(
      canvas,
      Path()..addOval(Rect.fromCircle(center: const Offset(512, 520), radius: 40)),
    );
    canvas.drawLine(const Offset(472, 520), const Offset(552, 520), _inkStroke(3.8));
    canvas.drawLine(const Offset(512, 480), const Offset(512, 560), _inkStroke(3.8));

    // Cabin Arched Wooden Door
    final door = Path()
      ..moveTo(462, 910)
      ..lineTo(462, 735)
      ..arcToPoint(const Offset(562, 735), radius: const Radius.circular(50))
      ..lineTo(562, 910)
      ..close();
    _drawShape(canvas, door);
    _drawShape(
      canvas,
      Path()..addOval(Rect.fromCircle(center: const Offset(542, 815), radius: 8)),
      strokeWidth: 3.5,
    );

    // Cabin Left & Right Paned Windows
    void drawWindow(double x, double y) {
      _drawShape(canvas, Path()..addRect(Rect.fromLTWH(x, y, 96, 108)));
      canvas.drawLine(Offset(x + 48, y), Offset(x + 48, y + 108), _inkStroke(3.8));
      canvas.drawLine(Offset(x, y + 54), Offset(x + 96, y + 54), _inkStroke(3.8));
    }

    drawWindow(328, 695);
    drawWindow(600, 695);

    // Two Ribbed Pumpkins in foreground
    void drawPumpkin(Offset center, double w, double h) {
      final stem = Path()
        ..moveTo(center.dx - 10, center.dy - h * 0.48)
        ..quadraticBezierTo(center.dx, center.dy - h * 0.72, center.dx + 18, center.dy - h * 0.68)
        ..lineTo(center.dx + 14, center.dy - h * 0.45)
        ..close();
      _drawShape(canvas, stem, strokeWidth: 4.0);

      final body = Path()
        ..addOval(Rect.fromCenter(center: center, width: w, height: h));
      _drawShape(canvas, body);

      _drawShape(
        canvas,
        Path()
          ..addOval(Rect.fromCenter(center: center, width: w * 0.48, height: h)),
        occlude: false,
        strokeWidth: 3.8,
      );
    }

    drawPumpkin(const Offset(265, 1055), 125, 96);
    drawPumpkin(const Offset(755, 1075), 148, 110);

    // Falling Autumn Leaves
    void drawFallingLeaf(Offset c, double angle) {
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(angle);
      final leaf = Path()
        ..moveTo(0, -28)
        ..quadraticBezierTo(26, -8, 18, 18)
        ..quadraticBezierTo(0, 32, 0, 32)
        ..quadraticBezierTo(0, 32, -18, 18)
        ..quadraticBezierTo(-26, -8, 0, -28)
        ..close();
      _drawShape(canvas, leaf, strokeWidth: 3.8);
      canvas.restore();
    }

    drawFallingLeaf(const Offset(675, 760), 0.4);
    drawFallingLeaf(const Offset(875, 735), -0.5);
    drawFallingLeaf(const Offset(680, 995), 0.8);
    drawFallingLeaf(const Offset(165, 965), -0.4);

    canvas.restore();
  }

  // ---------------------------------------------------------------------------
  // 5. BUTTERFLY & FLOWERS
  // ---------------------------------------------------------------------------
  static void _drawButterflyAndFlowers(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 1024, size.height / 1280);
    _drawFrame(canvas);

    // Background Blossoms & Leaves (Bottom and top corners)
    void drawFlower(Offset center, double petalRadius, int count, double centerRadius) {
      for (int i = 0; i < count; i++) {
        final a = i * (2 * math.pi / count);
        final px = center.dx + math.cos(a) * (centerRadius + petalRadius * 0.65);
        final py = center.dy + math.sin(a) * (centerRadius + petalRadius * 0.65);
        canvas.save();
        canvas.translate(px, py);
        canvas.rotate(a);
        final petal = Path()
          ..addOval(
            Rect.fromCenter(
              center: Offset.zero,
              width: petalRadius * 1.45,
              height: petalRadius * 0.92,
            ),
          );
        _drawShape(canvas, petal, strokeWidth: 4.2);
        canvas.restore();
      }
      _drawShape(
        canvas,
        Path()..addOval(Rect.fromCircle(center: center, radius: centerRadius)),
        strokeWidth: 4.5,
      );
    }

    // Stems & Leaves for bottom flowers
    final stemLeft = Path()
      ..moveTo(220, 960)
      ..quadraticBezierTo(255, 1110, 235, 1260)
      ..lineTo(260, 1260)
      ..quadraticBezierTo(280, 1110, 245, 960)
      ..close();
    _drawShape(canvas, stemLeft, strokeWidth: 4.2);

    final stemMid = Path()
      ..moveTo(500, 1020)
      ..lineTo(500, 1260)
      ..lineTo(524, 1260)
      ..lineTo(524, 1020)
      ..close();
    _drawShape(canvas, stemMid, strokeWidth: 4.2);

    final stemRight = Path()
      ..moveTo(780, 960)
      ..quadraticBezierTo(745, 1110, 765, 1260)
      ..lineTo(790, 1260)
      ..quadraticBezierTo(770, 1110, 805, 960)
      ..close();
    _drawShape(canvas, stemRight, strokeWidth: 4.2);

    // Leaves along stems
    void drawLeaf(Offset base, double angle, double len) {
      canvas.save();
      canvas.translate(base.dx, base.dy);
      canvas.rotate(angle);
      final leaf = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(len * 0.5, -len * 0.35, len, 0)
        ..quadraticBezierTo(len * 0.5, len * 0.35, 0, 0)
        ..close();
      _drawShape(canvas, leaf, strokeWidth: 4.2);
      canvas.restore();
    }

    drawLeaf(const Offset(260, 1120), -0.45, 120);
    drawLeaf(const Offset(500, 1160), -2.6, 110);
    drawLeaf(const Offset(770, 1120), -2.65, 120);

    // Bottom 3 main flowers + 2 top corner accent flowers
    drawFlower(const Offset(232, 950), 58, 8, 34);
    drawFlower(const Offset(512, 1020), 64, 10, 38);
    drawFlower(const Offset(792, 950), 58, 8, 34);
    drawFlower(const Offset(165, 195), 42, 7, 26);
    drawFlower(const Offset(855, 205), 42, 7, 26);

    // Central Symmetrical Butterfly
    const bc = Offset(512, 480);

    void drawButterflyWingSide(double sx) {
      // Forewing (upper large wing)
      final forewing = Path()
        ..moveTo(bc.dx + sx * 22, bc.dy - 55)
        ..cubicTo(
          bc.dx + sx * 190,
          bc.dy - 260,
          bc.dx + sx * 425,
          bc.dy - 220,
          bc.dx + sx * 410,
          bc.dy - 45,
        )
        ..cubicTo(
          bc.dx + sx * 395,
          bc.dy + 65,
          bc.dx + sx * 185,
          bc.dy + 55,
          bc.dx + sx * 22,
          bc.dy + 15,
        )
        ..close();
      _drawShape(canvas, forewing);

      // Forewing stained-glass cells
      final cell1 = Path()
        ..moveTo(bc.dx + sx * 70, bc.dy - 65)
        ..quadraticBezierTo(bc.dx + sx * 210, bc.dy - 195, bc.dx + sx * 340, bc.dy - 140)
        ..quadraticBezierTo(bc.dx + sx * 255, bc.dy - 55, bc.dx + sx * 70, bc.dy - 45)
        ..close();
      _drawShape(canvas, cell1, occlude: false, strokeWidth: 4.2);

      final cell2 = Path()
        ..moveTo(bc.dx + sx * 75, bc.dy - 15)
        ..quadraticBezierTo(bc.dx + sx * 235, bc.dy - 25, bc.dx + sx * 355, bc.dy - 10)
        ..quadraticBezierTo(bc.dx + sx * 270, bc.dy + 40, bc.dx + sx * 75, bc.dy + 10)
        ..close();
      _drawShape(canvas, cell2, occlude: false, strokeWidth: 4.2);

      // Forewing tip spots
      _drawShape(
        canvas,
        Path()
          ..addOval(
            Rect.fromCircle(
              center: Offset(bc.dx + sx * 365, bc.dy - 95),
              radius: 22,
            ),
          ),
        strokeWidth: 4.0,
      );

      // Hindwing (lower scalloped wing)
      final hindwing = Path()
        ..moveTo(bc.dx + sx * 22, bc.dy + 15)
        ..cubicTo(
          bc.dx + sx * 225,
          bc.dy + 25,
          bc.dx + sx * 335,
          bc.dy + 160,
          bc.dx + sx * 235,
          bc.dy + 265,
        )
        ..cubicTo(
          bc.dx + sx * 155,
          bc.dy + 325,
          bc.dx + sx * 45,
          bc.dy + 245,
          bc.dx + sx * 20,
          bc.dy + 115,
        )
        ..close();
      _drawShape(canvas, hindwing);

      // Hindwing teardrop & eye spot
      final tear = Path()
        ..moveTo(bc.dx + sx * 65, bc.dy + 65)
        ..quadraticBezierTo(bc.dx + sx * 215, bc.dy + 95, bc.dx + sx * 190, bc.dy + 205)
        ..quadraticBezierTo(bc.dx + sx * 95, bc.dy + 195, bc.dx + sx * 65, bc.dy + 65)
        ..close();
      _drawShape(canvas, tear, occlude: false, strokeWidth: 4.2);

      _drawShape(
        canvas,
        Path()
          ..addOval(
            Rect.fromCircle(
              center: Offset(bc.dx + sx * 225, bc.dy + 180),
              radius: 28,
            ),
          ),
        strokeWidth: 4.0,
      );
    }

    drawButterflyWingSide(-1);
    drawButterflyWingSide(1);

    // Butterfly Body, Head & Antennae
    final thorax = Path()
      ..addOval(Rect.fromCenter(center: const Offset(512, 435), width: 48, height: 95));
    _drawShape(canvas, thorax);

    final abdomen = Path()
      ..addOval(Rect.fromCenter(center: const Offset(512, 575), width: 42, height: 195));
    _drawShape(canvas, abdomen);

    // Abdomen segments
    for (double y = 515; y <= 635; y += 30) {
      canvas.drawLine(Offset(493, y), Offset(531, y), _inkStroke(3.5));
    }

    // Head
    _drawShape(
      canvas,
      Path()..addOval(Rect.fromCircle(center: const Offset(512, 365), radius: 28)),
    );

    // Antennae + curled bulbs
    final antL = Path()
      ..moveTo(500, 342)
      ..quadraticBezierTo(455, 240, 405, 225);
    canvas.drawPath(antL, _inkStroke(4.5));
    _drawShape(
      canvas,
      Path()..addOval(Rect.fromCircle(center: const Offset(402, 225), radius: 12)),
      strokeWidth: 4.0,
    );

    final antR = Path()
      ..moveTo(524, 342)
      ..quadraticBezierTo(569, 240, 619, 225);
    canvas.drawPath(antR, _inkStroke(4.5));
    _drawShape(
      canvas,
      Path()..addOval(Rect.fromCircle(center: const Offset(622, 225), radius: 12)),
      strokeWidth: 4.0,
    );

    canvas.restore();
  }
}
