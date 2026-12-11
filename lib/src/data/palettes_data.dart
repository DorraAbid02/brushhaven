import 'package:material_ui/material_ui.dart';
import '../models/coloring_models.dart';
import '../theme/seasonal_atmosphere.dart';
import 'coloring_pages.dart';
import 'stories_data.dart';

enum SwatchCategoryFilter {
  basics('Basics'),
  skin('Skin'),
  eyes('Eyes'),
  hair('Hair'),
  lips('Lips'),
  makeup('Makeup'),
  sky('Sky'),
  beach('Beach'),
  seasonal('Seasonal'),
  pastels('Pastels'),
  neon('Neon'),
  earth('Earth'),
  jewels('Jewels'),
  botanical('Botanical'),
  retro('Retro'),
  cartoon('Cartoony'),
  landscapes('Landscapes'),
  metallics('Metallics');

  const SwatchCategoryFilter(this.label);
  final String label;
}

@immutable
class HarmonyRamp {
  const HarmonyRamp({
    required this.title,
    required this.swatches,
  });

  final String title;
  final List<AppSwatch> swatches; // 5 stops: Highlight -> Base -> Midtone -> Shadow -> Deep Shadow
}

@immutable
class ComboSection {
  const ComboSection({
    required this.title,
    required this.subtitle,
    required this.palettes,
  });

  final String title;
  final String subtitle;
  final List<SwatchPalette> palettes;
}

/// Complete curated palette catalog with 18 categories, 5-tone harmony ramps,
/// multi-hue color combinations, atmospheric gradients, and tactile textures.
class PalettesData {
  PalettesData._();

  static const List<String> rampLabels = [
    'Highlight',
    'Base',
    'Midtone',
    'Shadow',
    'Deep',
  ];

  static const AppSwatch defaultSwatch = AppSwatch.solid(
    name: 'Coral Red',
    color: Color(0xFFFF595E),
  );

  static const List<AppSwatch> initialCustomSwatches = [
    AppSwatch.solid(name: 'Studio Berry', color: Color(0xFFD9386A)),
    AppSwatch.solid(name: 'Ocean Teal', color: Color(0xFF1A939E)),
    AppSwatch.solid(name: 'Marigold', color: Color(0xFFF6AE2D)),
    AppSwatch.solid(name: 'Soft Lavender', color: Color(0xFFB39CD0)),
  ];

  static const Map<SwatchCategoryFilter, List<HarmonyRamp>> plainHarmonyRamps = {
    SwatchCategoryFilter.basics: [
      HarmonyRamp(
        title: 'Vivid Crimson & Coral',
        swatches: [
          AppSwatch.solid(name: 'Blush Highlight', color: Color(0xFFFFB3B6)),
          AppSwatch.solid(name: 'Coral Base', color: Color(0xFFFF595E)),
          AppSwatch.solid(name: 'Crimson Mid', color: Color(0xFFE63946)),
          AppSwatch.solid(name: 'Ruby Shadow', color: Color(0xFFA4161A)),
          AppSwatch.solid(name: 'Garnet Deep', color: Color(0xFF660708)),
        ],
      ),
      HarmonyRamp(
        title: 'Studio Neutrals & Ink',
        swatches: [
          AppSwatch.solid(name: 'Pure White', color: Color(0xFFFFFFFF)),
          AppSwatch.solid(name: 'Warm Cream', color: Color(0xFFF5F1E8)),
          AppSwatch.solid(name: 'Cool Slate', color: Color(0xFF8D99AE)),
          AppSwatch.solid(name: 'Charcoal', color: Color(0xFF3D405B)),
          AppSwatch.solid(name: 'Pure Black', color: Color(0xFF141418)),
        ],
      ),
      HarmonyRamp(
        title: 'Cobalt & Electric Indigo',
        swatches: [
          AppSwatch.solid(name: 'Powder Blue', color: Color(0xFFDBEAFE)),
          AppSwatch.solid(name: 'Azure Pop', color: Color(0xFF60A5FA)),
          AppSwatch.solid(name: 'Royal Cobalt', color: Color(0xFF2563EB)),
          AppSwatch.solid(name: 'Indigo Shadow', color: Color(0xFF1E3A8A)),
          AppSwatch.solid(name: 'Abyss Navy', color: Color(0xFF0F172A)),
        ],
      ),
      HarmonyRamp(
        title: 'Sunflower & Warm Ochre',
        swatches: [
          AppSwatch.solid(name: 'Butter Glow', color: Color(0xFFFEF9C3)),
          AppSwatch.solid(name: 'Lemon Zest', color: Color(0xFFFDE047)),
          AppSwatch.solid(name: 'Marigold', color: Color(0xFFF59E0B)),
          AppSwatch.solid(name: 'Spiced Amber', color: Color(0xFFD97706)),
          AppSwatch.solid(name: 'Burnt Ochre', color: Color(0xFF78350F)),
        ],
      ),
      HarmonyRamp(
        title: 'Emerald & Botanical',
        swatches: [
          AppSwatch.solid(name: 'Mint Glow', color: Color(0xFFD8F3DC)),
          AppSwatch.solid(name: 'Meadow Base', color: Color(0xFF74C69D)),
          AppSwatch.solid(name: 'Emerald Mid', color: Color(0xFF40916C)),
          AppSwatch.solid(name: 'Forest Shadow', color: Color(0xFF2D6A4F)),
          AppSwatch.solid(name: 'Pine Deep', color: Color(0xFF1B4332)),
        ],
      ),
      HarmonyRamp(
        title: 'Warm Monochrome & Sepia',
        swatches: [
          AppSwatch.solid(name: 'Parchment Tint', color: Color(0xFFFAF3E8)),
          AppSwatch.solid(name: 'Warm Greige', color: Color(0xFFD6CCC2)),
          AppSwatch.solid(name: 'Taupe Mid', color: Color(0xFF9C8D7E)),
          AppSwatch.solid(name: 'Sepia Ink', color: Color(0xFF5E503F)),
          AppSwatch.solid(name: 'Espresso Charcoal', color: Color(0xFF2B2118)),
        ],
      ),
    ],
    SwatchCategoryFilter.skin: [
      HarmonyRamp(
        title: 'Porcelain & Ivory Ramp',
        swatches: [
          AppSwatch.solid(name: 'Porcelain Glow', color: Color(0xFFFFF0E8)),
          AppSwatch.solid(name: 'Fair Ivory', color: Color(0xFFFDE2D6)),
          AppSwatch.solid(name: 'Warm Peach', color: Color(0xFFF3C6A5)),
          AppSwatch.solid(name: 'Soft Rose Tan', color: Color(0xFFD99B78)),
          AppSwatch.solid(name: 'Warm Umber', color: Color(0xFFA46B49)),
        ],
      ),
      HarmonyRamp(
        title: 'Golden Olive & Caramel Ramp',
        swatches: [
          AppSwatch.solid(name: 'Honey Highlight', color: Color(0xFFF7D5B4)),
          AppSwatch.solid(name: 'Golden Olive', color: Color(0xFFE0B28D)),
          AppSwatch.solid(name: 'Caramel Mid', color: Color(0xFFC9936B)),
          AppSwatch.solid(name: 'Bronze Shadow', color: Color(0xFF9C6644)),
          AppSwatch.solid(name: 'Espresso Deep', color: Color(0xFF593420)),
        ],
      ),
      HarmonyRamp(
        title: 'Rich Chestnut & Deep Ebony',
        swatches: [
          AppSwatch.solid(name: 'Warm Amber Glow', color: Color(0xFFD49E76)),
          AppSwatch.solid(name: 'Sienna Base', color: Color(0xFFA66B46)),
          AppSwatch.solid(name: 'Rich Mahogany', color: Color(0xFF7D482A)),
          AppSwatch.solid(name: 'Deep Cocoa', color: Color(0xFF4F2B17)),
          AppSwatch.solid(name: 'Ebony Velvet', color: Color(0xFF2D160B)),
        ],
      ),
      HarmonyRamp(
        title: 'Fantasy Moon & Pastel Character',
        swatches: [
          AppSwatch.solid(name: 'Moonbeam Mist', color: Color(0xFFF4F0FF)),
          AppSwatch.solid(name: 'Lilac Blush', color: Color(0xFFE2D4F8)),
          AppSwatch.solid(name: 'Fairy Rose', color: Color(0xFFF5CADC)),
          AppSwatch.solid(name: 'Dusk Violet', color: Color(0xFFB398C8)),
          AppSwatch.solid(name: 'Shadow Indigo', color: Color(0xFF6A538B)),
        ],
      ),
    ],
    SwatchCategoryFilter.eyes: [
      HarmonyRamp(
        title: 'Sapphire & Ocean Iris',
        swatches: [
          AppSwatch.solid(name: 'Ice Catchlight', color: Color(0xFFCAF0F8)),
          AppSwatch.solid(name: 'Sky Blue', color: Color(0xFF61A5C2)),
          AppSwatch.solid(name: 'Ocean Iris', color: Color(0xFF2A6F97)),
          AppSwatch.solid(name: 'Deep Cobalt', color: Color(0xFF01497C)),
          AppSwatch.solid(name: 'Midnight Pupil', color: Color(0xFF012A4A)),
        ],
      ),
      HarmonyRamp(
        title: 'Hazel & Emerald Iris',
        swatches: [
          AppSwatch.solid(name: 'Golden Fleck', color: Color(0xFFE9C46A)),
          AppSwatch.solid(name: 'Hazel Amber', color: Color(0xFFB07D3C)),
          AppSwatch.solid(name: 'Moss Green', color: Color(0xFF52796F)),
          AppSwatch.solid(name: 'Warm Chestnut', color: Color(0xFF5C3A21)),
          AppSwatch.solid(name: 'Deep Bark', color: Color(0xFF2F1D10)),
        ],
      ),
      HarmonyRamp(
        title: 'Amethyst & Starry Violet Iris',
        swatches: [
          AppSwatch.solid(name: 'Crystal Spark', color: Color(0xFFF3E8FF)),
          AppSwatch.solid(name: 'Orchid Light', color: Color(0xFFD8B4FE)),
          AppSwatch.solid(name: 'Royal Violet', color: Color(0xFF9333EA)),
          AppSwatch.solid(name: 'Plum Iris', color: Color(0xFF581C87)),
          AppSwatch.solid(name: 'Obsidian Rim', color: Color(0xFF2E1065)),
        ],
      ),
      HarmonyRamp(
        title: 'Warm Amber & Honey Topaz',
        swatches: [
          AppSwatch.solid(name: 'Sunlit Rim', color: Color(0xFFFEF3C7)),
          AppSwatch.solid(name: 'Amber Gold', color: Color(0xFFF59E0B)),
          AppSwatch.solid(name: 'Copper Honey', color: Color(0xFFB45309)),
          AppSwatch.solid(name: 'Espresso Ring', color: Color(0xFF6C3412)),
          AppSwatch.solid(name: 'Dark Pupil', color: Color(0xFF2B1406)),
        ],
      ),
    ],
    SwatchCategoryFilter.hair: [
      HarmonyRamp(
        title: 'Honey & Strawberry Blonde',
        swatches: [
          AppSwatch.solid(name: 'Platinum Shine', color: Color(0xFFFFF5D6)),
          AppSwatch.solid(name: 'Honey Blonde', color: Color(0xFFE6C27A)),
          AppSwatch.solid(name: 'Golden Copper', color: Color(0xFFC87A3E)),
          AppSwatch.solid(name: 'Auburn Shadow', color: Color(0xFF8B3A24)),
          AppSwatch.solid(name: 'Chestnut Deep', color: Color(0xFF542215)),
        ],
      ),
      HarmonyRamp(
        title: 'Espresso & Raven Locks',
        swatches: [
          AppSwatch.solid(name: 'Warm Sheen', color: Color(0xFFA47551)),
          AppSwatch.solid(name: 'Milk Chocolate', color: Color(0xFF6F422B)),
          AppSwatch.solid(name: 'Dark Roast', color: Color(0xFF432818)),
          AppSwatch.solid(name: 'Espresso', color: Color(0xFF291B15)),
          AppSwatch.solid(name: 'Raven Black', color: Color(0xFF141112)),
        ],
      ),
      HarmonyRamp(
        title: 'Copper Ginger & Flame',
        swatches: [
          AppSwatch.solid(name: 'Apricot Gleam', color: Color(0xFFFFD8BE)),
          AppSwatch.solid(name: 'Ginger Flame', color: Color(0xFFEA7317)),
          AppSwatch.solid(name: 'Rust Copper', color: Color(0xFFC85A32)),
          AppSwatch.solid(name: 'Deep Auburn', color: Color(0xFF7D2918)),
          AppSwatch.solid(name: 'Mahogany Shadow', color: Color(0xFF45140C)),
        ],
      ),
      HarmonyRamp(
        title: 'Pastel Rose & Lilac Dye',
        swatches: [
          AppSwatch.solid(name: 'Pearl Highlight', color: Color(0xFFFFF0F6)),
          AppSwatch.solid(name: 'Sakura Silk', color: Color(0xFFFFB3D9)),
          AppSwatch.solid(name: 'Bubblegum Rose', color: Color(0xFFEC4899)),
          AppSwatch.solid(name: 'Muted Orchid', color: Color(0xFF9D4EDD)),
          AppSwatch.solid(name: 'Plum Root', color: Color(0xFF4C1D95)),
        ],
      ),
      HarmonyRamp(
        title: 'Midnight Blue & Teal Ombre',
        swatches: [
          AppSwatch.solid(name: 'Frost Mint Tip', color: Color(0xFFA7F3D0)),
          AppSwatch.solid(name: 'Mermaid Teal', color: Color(0xFF14B8A6)),
          AppSwatch.solid(name: 'Cobalt Strand', color: Color(0xFF1D4ED8)),
          AppSwatch.solid(name: 'Midnight Root', color: Color(0xFF1E1B4B)),
          AppSwatch.solid(name: 'Ink Black', color: Color(0xFF090D16)),
        ],
      ),
    ],
    SwatchCategoryFilter.lips: [
      HarmonyRamp(
        title: 'Rosewood & Berry Kiss',
        swatches: [
          AppSwatch.solid(name: 'Lip Gloss', color: Color(0xFFFFCAD4)),
          AppSwatch.solid(name: 'Nude Rose', color: Color(0xFFD4898B)),
          AppSwatch.solid(name: 'Coral Velvet', color: Color(0xFFE86A6A)),
          AppSwatch.solid(name: 'Berry Wine', color: Color(0xFF8E244D)),
          AppSwatch.solid(name: 'Plum Noir', color: Color(0xFF590D22)),
        ],
      ),
      HarmonyRamp(
        title: 'Peach Nude & Terracotta',
        swatches: [
          AppSwatch.solid(name: 'Silk Balm', color: Color(0xFFFFE5D9)),
          AppSwatch.solid(name: 'Peach Nude', color: Color(0xFFF4B393)),
          AppSwatch.solid(name: 'Cinnamon Rose', color: Color(0xFFCC7357)),
          AppSwatch.solid(name: 'Brick Satin', color: Color(0xFF9B3D2C)),
          AppSwatch.solid(name: 'Cocoa Liner', color: Color(0xFF5C2018)),
        ],
      ),
      HarmonyRamp(
        title: 'Classic Ruby & Crimson',
        swatches: [
          AppSwatch.solid(name: 'Soft Shine', color: Color(0xFFFFCCD5)),
          AppSwatch.solid(name: 'Poppy Red', color: Color(0xFFFF4D6D)),
          AppSwatch.solid(name: 'Velvet Ruby', color: Color(0xFFC9184A)),
          AppSwatch.solid(name: 'Burgundy Crest', color: Color(0xFF800F2F)),
          AppSwatch.solid(name: 'Black Cherry', color: Color(0xFF450920)),
        ],
      ),
    ],
    SwatchCategoryFilter.makeup: [
      HarmonyRamp(
        title: 'Blush, Highlight & Contour',
        swatches: [
          AppSwatch.solid(name: 'Champagne Glow', color: Color(0xFFFFF1D6)),
          AppSwatch.solid(name: 'Rosy Blush', color: Color(0xFFF28482)),
          AppSwatch.solid(name: 'Peach Shimmer', color: Color(0xFFF6BD96)),
          AppSwatch.solid(name: 'Soft Contour', color: Color(0xFFA47551)),
          AppSwatch.solid(name: 'Smoky Plum', color: Color(0xFF6D4C6D)),
        ],
      ),
      HarmonyRamp(
        title: 'Rose Gold & Sunset Editorial',
        swatches: [
          AppSwatch.solid(name: 'Pearl Dew', color: Color(0xFFFFF5EB)),
          AppSwatch.solid(name: 'Rose Shimmer', color: Color(0xFFF7C5CC)),
          AppSwatch.solid(name: 'Copper Foil', color: Color(0xFFD98A6C)),
          AppSwatch.solid(name: 'Sienna Crease', color: Color(0xFFA8543F)),
          AppSwatch.solid(name: 'Espresso Wing', color: Color(0xFF3E2723)),
        ],
      ),
      HarmonyRamp(
        title: 'Frosted Lilac & Celestial',
        swatches: [
          AppSwatch.solid(name: 'Stardust Ice', color: Color(0xFFF5F3FF)),
          AppSwatch.solid(name: 'Lavender Tint', color: Color(0xFFDCC6FF)),
          AppSwatch.solid(name: 'Berry Flush', color: Color(0xFFDB2777)),
          AppSwatch.solid(name: 'Violet Smoke', color: Color(0xFF7E22CE)),
          AppSwatch.solid(name: 'Noir Kohl', color: Color(0xFF1F1630)),
        ],
      ),
    ],
    SwatchCategoryFilter.sky: [
      HarmonyRamp(
        title: 'Daylight to Starry Dusk',
        swatches: [
          AppSwatch.solid(name: 'Cloud White', color: Color(0xFFF8FAFC)),
          AppSwatch.solid(name: 'Morning Mist', color: Color(0xFFCBE8F8)),
          AppSwatch.solid(name: 'Clear Azure', color: Color(0xFF4CC9F0)),
          AppSwatch.solid(name: 'Cerulean', color: Color(0xFF3A86FF)),
          AppSwatch.solid(name: 'Starry Indigo', color: Color(0xFF1D2D50)),
        ],
      ),
      HarmonyRamp(
        title: 'Golden Sunset & Coral Clouds',
        swatches: [
          AppSwatch.solid(name: 'Sunbeam Cream', color: Color(0xFFFFF7D6)),
          AppSwatch.solid(name: 'Apricot Horizon', color: Color(0xFFFFB775)),
          AppSwatch.solid(name: 'Coral Cloud', color: Color(0xFFFF6B6B)),
          AppSwatch.solid(name: 'Dusk Violet', color: Color(0xFF7B2CBF)),
          AppSwatch.solid(name: 'Twilight Navy', color: Color(0xFF240046)),
        ],
      ),
      HarmonyRamp(
        title: 'Aurora Borealis Night',
        swatches: [
          AppSwatch.solid(name: 'Ice Starlight', color: Color(0xFFD8FFF0)),
          AppSwatch.solid(name: 'Aurora Mint', color: Color(0xFF4ADE80)),
          AppSwatch.solid(name: 'Arctic Teal', color: Color(0xFF0D9488)),
          AppSwatch.solid(name: 'Cosmic Indigo', color: Color(0xFF312E81)),
          AppSwatch.solid(name: 'Deep Space', color: Color(0xFF090D16)),
        ],
      ),
      HarmonyRamp(
        title: 'Cotton Candy Dawn',
        swatches: [
          AppSwatch.solid(name: 'Blush Mist', color: Color(0xFFFFF0F6)),
          AppSwatch.solid(name: 'Rose Dawn', color: Color(0xFFFFAFCC)),
          AppSwatch.solid(name: 'Periwinkle Sky', color: Color(0xFFA2D2FF)),
          AppSwatch.solid(name: 'Soft Iris', color: Color(0xFF818CF8)),
          AppSwatch.solid(name: 'Evening Slate', color: Color(0xFF3730A3)),
        ],
      ),
    ],
    SwatchCategoryFilter.beach: [
      HarmonyRamp(
        title: 'Sand & Turquoise Shallows',
        swatches: [
          AppSwatch.solid(name: 'Warm Sand', color: Color(0xFFEDD5B1)),
          AppSwatch.solid(name: 'Seafoam', color: Color(0xFF98F5E1)),
          AppSwatch.solid(name: 'Lagoon Aqua', color: Color(0xFF00B4D8)),
          AppSwatch.solid(name: 'Deep Reef', color: Color(0xFF005F73)),
          AppSwatch.solid(name: 'Driftwood', color: Color(0xFF7F5539)),
        ],
      ),
      HarmonyRamp(
        title: 'Coral Reef & Anemone',
        swatches: [
          AppSwatch.solid(name: 'Pearl Shell', color: Color(0xFFFFF1E6)),
          AppSwatch.solid(name: 'Starfish Peach', color: Color(0xFFFF9F76)),
          AppSwatch.solid(name: 'Reef Coral', color: Color(0xFFFF5A5F)),
          AppSwatch.solid(name: 'Sea Kelp', color: Color(0xFF2A9D8F)),
          AppSwatch.solid(name: 'Trench Teal', color: Color(0xFF144552)),
        ],
      ),
      HarmonyRamp(
        title: 'Boardwalk & Sunset Palm',
        swatches: [
          AppSwatch.solid(name: 'Cream Dune', color: Color(0xFFFDF0D5)),
          AppSwatch.solid(name: 'Sun Umbrella', color: Color(0xFFF77F00)),
          AppSwatch.solid(name: 'Palm Frond', color: Color(0xFF588157)),
          AppSwatch.solid(name: 'Aegean Wave', color: Color(0xFF1D4ED8)),
          AppSwatch.solid(name: 'Pier Plank', color: Color(0xFF5C4033)),
        ],
      ),
    ],
    SwatchCategoryFilter.seasonal: [
      HarmonyRamp(
        title: 'Winter Chalet & Evergreen',
        swatches: [
          AppSwatch.solid(name: 'Snow Highlight', color: Color(0xFFF0F9FF)),
          AppSwatch.solid(name: 'Glacier Ice', color: Color(0xFFBAE6FD)),
          AppSwatch.solid(name: 'Winter Blue', color: Color(0xFF3B82F6)),
          AppSwatch.solid(name: 'Evergreen Pine', color: Color(0xFF1B4332)),
          AppSwatch.solid(name: 'Cranberry Deep', color: Color(0xFF9F1239)),
        ],
      ),
      HarmonyRamp(
        title: 'Spring Sakura & Meadow',
        swatches: [
          AppSwatch.solid(name: 'Petal Mist', color: Color(0xFFFFF1F2)),
          AppSwatch.solid(name: 'Blossom Pink', color: Color(0xFFFBCFE8)),
          AppSwatch.solid(name: 'Sakura Rose', color: Color(0xFFEC4899)),
          AppSwatch.solid(name: 'Sprout Sage', color: Color(0xFF34D399)),
          AppSwatch.solid(name: 'Mossy Stem', color: Color(0xFF065F46)),
        ],
      ),
      HarmonyRamp(
        title: 'Summer Citrus & Reef',
        swatches: [
          AppSwatch.solid(name: 'Sunlit Lemon', color: Color(0xFFFFEA00)),
          AppSwatch.solid(name: 'Mango Punch', color: Color(0xFFFFB703)),
          AppSwatch.solid(name: 'Coral Reef', color: Color(0xFFFF6B6B)),
          AppSwatch.solid(name: 'Flamingo Pop', color: Color(0xFFFF4D8D)),
          AppSwatch.solid(name: 'Poolside Teal', color: Color(0xFF0077B6)),
        ],
      ),
      HarmonyRamp(
        title: 'Autumn Harvest Ramp',
        swatches: [
          AppSwatch.solid(name: 'Harvest Wheat', color: Color(0xFFFFF3B0)),
          AppSwatch.solid(name: 'Ochre Gold', color: Color(0xFFE09F3E)),
          AppSwatch.solid(name: 'Pumpkin Spice', color: Color(0xFFD95D39)),
          AppSwatch.solid(name: 'Maple Crimson', color: Color(0xFF9E2A2B)),
          AppSwatch.solid(name: 'Chestnut Bark', color: Color(0xFF540B0E)),
        ],
      ),
    ],
    SwatchCategoryFilter.pastels: [
      HarmonyRamp(
        title: 'French Macaron Patisserie',
        swatches: [
          AppSwatch.solid(name: 'Vanilla Icing', color: Color(0xFFFFF9F0)),
          AppSwatch.solid(name: 'Rose Macaron', color: Color(0xFFFFB5C2)),
          AppSwatch.solid(name: 'Pistachio Mint', color: Color(0xFFBEE3DB)),
          AppSwatch.solid(name: 'Lavender Cream', color: Color(0xFFD4C1EC)),
          AppSwatch.solid(name: 'Caramel Biscuit', color: Color(0xFFDDB892)),
        ],
      ),
      HarmonyRamp(
        title: 'Cloud Dream & Baby Sky',
        swatches: [
          AppSwatch.solid(name: 'Milk Mist', color: Color(0xFFF8FAFC)),
          AppSwatch.solid(name: 'Baby Sky', color: Color(0xFFBAE6FD)),
          AppSwatch.solid(name: 'Periwinkle', color: Color(0xFFC4B5FD)),
          AppSwatch.solid(name: 'Peach Milk', color: Color(0xFFFED7AA)),
          AppSwatch.solid(name: 'Soft Cocoa', color: Color(0xFFA88E7A)),
        ],
      ),
      HarmonyRamp(
        title: 'Strawberry & Matcha Latte',
        swatches: [
          AppSwatch.solid(name: 'Oat Foam', color: Color(0xFFFCF6EC)),
          AppSwatch.solid(name: 'Strawberry Foam', color: Color(0xFFFFCAD4)),
          AppSwatch.solid(name: 'Matcha Cream', color: Color(0xFFB7E4C7)),
          AppSwatch.solid(name: 'Blush Berry', color: Color(0xFFF48FB1)),
          AppSwatch.solid(name: 'Roasted Tea', color: Color(0xFF7F5539)),
        ],
      ),
    ],
    SwatchCategoryFilter.neon: [
      HarmonyRamp(
        title: 'Cyber Magenta & Laser',
        swatches: [
          AppSwatch.solid(name: 'Neon Highlight', color: Color(0xFFFFD6FF)),
          AppSwatch.solid(name: 'Cyber Pink', color: Color(0xFFFF2A85)),
          AppSwatch.solid(name: 'Electric Violet', color: Color(0xFF9D4EDD)),
          AppSwatch.solid(name: 'Arcade Indigo', color: Color(0xFF4338CA)),
          AppSwatch.solid(name: 'Night Grid', color: Color(0xFF0F0A26)),
        ],
      ),
      HarmonyRamp(
        title: 'Electric Volt & Arcade Cyan',
        swatches: [
          AppSwatch.solid(name: 'Ice Laser', color: Color(0xFFE0FFFF)),
          AppSwatch.solid(name: 'Neon Cyan', color: Color(0xFF00F5D4)),
          AppSwatch.solid(name: 'Volt Lime', color: Color(0xFFAACC00)),
          AppSwatch.solid(name: 'Deep Teal', color: Color(0xFF0466C8)),
          AppSwatch.solid(name: 'Cyber Black', color: Color(0xFF0A1128)),
        ],
      ),
      HarmonyRamp(
        title: 'Plasma Tangerine & Lava',
        swatches: [
          AppSwatch.solid(name: 'Solar Flare', color: Color(0xFFFFF000)),
          AppSwatch.solid(name: 'Neon Orange', color: Color(0xFFFF6D00)),
          AppSwatch.solid(name: 'Hot Coral', color: Color(0xFFFF0054)),
          AppSwatch.solid(name: 'Plum Shadow', color: Color(0xFF590D22)),
          AppSwatch.solid(name: 'Obsidian', color: Color(0xFF1A0B16)),
        ],
      ),
    ],
    SwatchCategoryFilter.earth: [
      HarmonyRamp(
        title: 'Canyon Terracotta & Clay',
        swatches: [
          AppSwatch.solid(name: 'Sandstone Dust', color: Color(0xFFF6E7D8)),
          AppSwatch.solid(name: 'Desert Clay', color: Color(0xFFE09F7D)),
          AppSwatch.solid(name: 'Terracotta', color: Color(0xFFC85A32)),
          AppSwatch.solid(name: 'Red Canyon', color: Color(0xFF8C3B2B)),
          AppSwatch.solid(name: 'Basalt Shadow', color: Color(0xFF3E2723)),
        ],
      ),
      HarmonyRamp(
        title: 'Mossy Woodland & Bark',
        swatches: [
          AppSwatch.solid(name: 'Lichen Mist', color: Color(0xFFE9EDC9)),
          AppSwatch.solid(name: 'Sage Olive', color: Color(0xFFA3B18A)),
          AppSwatch.solid(name: 'Woodland Moss', color: Color(0xFF588157)),
          AppSwatch.solid(name: 'Cedar Bark', color: Color(0xFF6F4E37)),
          AppSwatch.solid(name: 'Forest Deep', color: Color(0xFF283618)),
        ],
      ),
      HarmonyRamp(
        title: 'Volcanic Slate & Granite',
        swatches: [
          AppSwatch.solid(name: 'Chalk Pebble', color: Color(0xFFEDF2F4)),
          AppSwatch.solid(name: 'River Stone', color: Color(0xFFADB5BD)),
          AppSwatch.solid(name: 'Blue Granite', color: Color(0xFF6C757D)),
          AppSwatch.solid(name: 'Basalt Slate', color: Color(0xFF343A40)),
          AppSwatch.solid(name: 'Obsidian Ink', color: Color(0xFF161A1D)),
        ],
      ),
    ],
    SwatchCategoryFilter.jewels: [
      HarmonyRamp(
        title: 'Royal Sapphire & Topaz',
        swatches: [
          AppSwatch.solid(name: 'Diamond Spark', color: Color(0xFFE0F2FE)),
          AppSwatch.solid(name: 'Sky Sapphire', color: Color(0xFF38BDF8)),
          AppSwatch.solid(name: 'Royal Jewel', color: Color(0xFF1D4ED8)),
          AppSwatch.solid(name: 'Velvet Indigo', color: Color(0xFF1E1B4B)),
          AppSwatch.solid(name: 'Imperial Gold', color: Color(0xFFF59E0B)),
        ],
      ),
      HarmonyRamp(
        title: 'Emerald & Peacock Jade',
        swatches: [
          AppSwatch.solid(name: 'Beryl Mist', color: Color(0xFFD1FAE5)),
          AppSwatch.solid(name: 'Jade Glow', color: Color(0xFF34D399)),
          AppSwatch.solid(name: 'Imperial Emerald', color: Color(0xFF059669)),
          AppSwatch.solid(name: 'Malachite', color: Color(0xFF064E3B)),
          AppSwatch.solid(name: 'Peacock Deep', color: Color(0xFF042F2E)),
        ],
      ),
      HarmonyRamp(
        title: 'Ruby Garnet & Amethyst',
        swatches: [
          AppSwatch.solid(name: 'Rose Quartz', color: Color(0xFFFCE7F3)),
          AppSwatch.solid(name: 'Amethyst', color: Color(0xFFA855F7)),
          AppSwatch.solid(name: 'Crimson Ruby', color: Color(0xFFE11D48)),
          AppSwatch.solid(name: 'Garnet Velvet', color: Color(0xFF881337)),
          AppSwatch.solid(name: 'Deep Plum', color: Color(0xFF3B0764)),
        ],
      ),
    ],
    SwatchCategoryFilter.botanical: [
      HarmonyRamp(
        title: 'Peony & Tea Rose Garden',
        swatches: [
          AppSwatch.solid(name: 'Ivory Petal', color: Color(0xFFFFF5F7)),
          AppSwatch.solid(name: 'Soft Peony', color: Color(0xFFFBB6CE)),
          AppSwatch.solid(name: 'Garden Rose', color: Color(0xFFF43F5E)),
          AppSwatch.solid(name: 'Crimson Bloom', color: Color(0xFFBE123C)),
          AppSwatch.solid(name: 'Stem Leaf', color: Color(0xFF3F6212)),
        ],
      ),
      HarmonyRamp(
        title: 'Tropical Monstera & Hibiscus',
        swatches: [
          AppSwatch.solid(name: 'Lime Frond', color: Color(0xFFBEF264)),
          AppSwatch.solid(name: 'Monstera Leaf', color: Color(0xFF22C55E)),
          AppSwatch.solid(name: 'Jungle Canopy', color: Color(0xFF15803D)),
          AppSwatch.solid(name: 'Hibiscus Red', color: Color(0xFFFF4D6D)),
          AppSwatch.solid(name: 'Pollen Gold', color: Color(0xFFFACC15)),
        ],
      ),
      HarmonyRamp(
        title: 'Wildflower & Lavender Field',
        swatches: [
          AppSwatch.solid(name: 'Daisy Cream', color: Color(0xFFFEFCE8)),
          AppSwatch.solid(name: 'Buttercup', color: Color(0xFFFDE047)),
          AppSwatch.solid(name: 'Cornflower', color: Color(0xFF60A5FA)),
          AppSwatch.solid(name: 'Wild Lavender', color: Color(0xFF8B5CF6)),
          AppSwatch.solid(name: 'Meadow Stem', color: Color(0xFF4D7C0F)),
        ],
      ),
    ],
    SwatchCategoryFilter.retro: [
      HarmonyRamp(
        title: '70s Mustard & Avocado',
        swatches: [
          AppSwatch.solid(name: 'Retro Cream', color: Color(0xFFFDF4DC)),
          AppSwatch.solid(name: 'Mustard Gold', color: Color(0xFFE09F3E)),
          AppSwatch.solid(name: 'Burnt Tangerine', color: Color(0xFFD95D39)),
          AppSwatch.solid(name: 'Avocado Olive', color: Color(0xFF606C38)),
          AppSwatch.solid(name: 'Walnut Brown', color: Color(0xFF542E1B)),
        ],
      ),
      HarmonyRamp(
        title: 'Vintage Diner & Polaroid',
        swatches: [
          AppSwatch.solid(name: 'Milkshake', color: Color(0xFFFFF8F0)),
          AppSwatch.solid(name: 'Diner Mint', color: Color(0xFF7AE582)),
          AppSwatch.solid(name: 'Turquoise Caddy', color: Color(0xFF00A6FB)),
          AppSwatch.solid(name: 'Cherry Soda', color: Color(0xFFD90429)),
          AppSwatch.solid(name: 'Vinyl Navy', color: Color(0xFF1D3557)),
        ],
      ),
      HarmonyRamp(
        title: 'Art Deco Gold & Emerald',
        swatches: [
          AppSwatch.solid(name: 'Champagne Silk', color: Color(0xFFF9F1DC)),
          AppSwatch.solid(name: 'Gilded Brass', color: Color(0xFFD4AF37)),
          AppSwatch.solid(name: 'Peacock Teal', color: Color(0xFF0F766E)),
          AppSwatch.solid(name: 'Burgundy Velvet', color: Color(0xFF7F1D1D)),
          AppSwatch.solid(name: 'Tuxedo Black', color: Color(0xFF18181B)),
        ],
      ),
    ],
    SwatchCategoryFilter.cartoon: [
      HarmonyRamp(
        title: 'Comic Hero Primary Pop',
        swatches: [
          AppSwatch.solid(name: 'Zap Yellow', color: Color(0xFFFFE600)),
          AppSwatch.solid(name: 'Hero Red', color: Color(0xFFFF2E3B)),
          AppSwatch.solid(name: 'Comic Blue', color: Color(0xFF1A73E8)),
          AppSwatch.solid(name: 'Slime Green', color: Color(0xFF39D353)),
          AppSwatch.solid(name: 'Outline Ink', color: Color(0xFF1E1E24)),
        ],
      ),
      HarmonyRamp(
        title: 'Kawaii Candy Pop',
        swatches: [
          AppSwatch.solid(name: 'Marshmallow', color: Color(0xFFFFF5FA)),
          AppSwatch.solid(name: 'Bubblegum', color: Color(0xFFFF6EB4)),
          AppSwatch.solid(name: 'Sky Bubble', color: Color(0xFF56CCF2)),
          AppSwatch.solid(name: 'Lemon Drop', color: Color(0xFFFFEB5B)),
          AppSwatch.solid(name: 'Grape Soda', color: Color(0xFF8B5CF6)),
        ],
      ),
      HarmonyRamp(
        title: 'Cozy Storybook Adventure',
        swatches: [
          AppSwatch.solid(name: 'Cloud Puff', color: Color(0xFFFFFBEB)),
          AppSwatch.solid(name: 'Dino Mint', color: Color(0xFF52B788)),
          AppSwatch.solid(name: 'Fox Orange', color: Color(0xFFF97316)),
          AppSwatch.solid(name: 'Berry Cap', color: Color(0xFFEF4444)),
          AppSwatch.solid(name: 'Denim Blue', color: Color(0xFF2563EB)),
        ],
      ),
    ],
    SwatchCategoryFilter.landscapes: [
      HarmonyRamp(
        title: 'Alpine Peaks & Pine Valley',
        swatches: [
          AppSwatch.solid(name: 'Glacier Snow', color: Color(0xFFF1F5F9)),
          AppSwatch.solid(name: 'Alpine Sky', color: Color(0xFF7DD3FC)),
          AppSwatch.solid(name: 'Mountain Slate', color: Color(0xFF64748B)),
          AppSwatch.solid(name: 'Spruce Pine', color: Color(0xFF15803D)),
          AppSwatch.solid(name: 'Valley Shadow', color: Color(0xFF1E293B)),
        ],
      ),
      HarmonyRamp(
        title: 'Golden Tuscany & Villa',
        swatches: [
          AppSwatch.solid(name: 'Sunlit Limestone', color: Color(0xFFFEF3C7)),
          AppSwatch.solid(name: 'Wheat Field', color: Color(0xFFEAB308)),
          AppSwatch.solid(name: 'Terracotta Roof', color: Color(0xFFC2410C)),
          AppSwatch.solid(name: 'Olive Cypress', color: Color(0xFF3F6212)),
          AppSwatch.solid(name: 'Timber Beam', color: Color(0xFF5C3A21)),
        ],
      ),
      HarmonyRamp(
        title: 'Desert Canyon Dusk',
        swatches: [
          AppSwatch.solid(name: 'Apricot Glow', color: Color(0xFFFED7AA)),
          AppSwatch.solid(name: 'Sandstone Gold', color: Color(0xFFF59E0B)),
          AppSwatch.solid(name: 'Red Rock', color: Color(0xFFDC2626)),
          AppSwatch.solid(name: 'Saguaro Sage', color: Color(0xFF4D7C0F)),
          AppSwatch.solid(name: 'Dusk Indigo', color: Color(0xFF312E81)),
        ],
      ),
    ],
    SwatchCategoryFilter.metallics: [
      HarmonyRamp(
        title: '24K Gold Leaf & Brass',
        swatches: [
          AppSwatch.solid(name: 'Gold Specular', color: Color(0xFFFFF8D6)),
          AppSwatch.solid(name: 'Bright Gold', color: Color(0xFFFFD166)),
          AppSwatch.solid(name: 'Antique Brass', color: Color(0xFFD4AF37)),
          AppSwatch.solid(name: 'Burnished Bronze', color: Color(0xFF9E7B23)),
          AppSwatch.solid(name: 'Dark Umber Metal', color: Color(0xFF4B370D)),
        ],
      ),
      HarmonyRamp(
        title: 'Brushed Silver & Steel',
        swatches: [
          AppSwatch.solid(name: 'Chrome Shine', color: Color(0xFFF8FAFC)),
          AppSwatch.solid(name: 'Silver Foil', color: Color(0xFFCBD5E1)),
          AppSwatch.solid(name: 'Cool Pewter', color: Color(0xFF94A3B8)),
          AppSwatch.solid(name: 'Gunmetal', color: Color(0xFF475569)),
          AppSwatch.solid(name: 'Forged Iron', color: Color(0xFF1E293B)),
        ],
      ),
      HarmonyRamp(
        title: 'Rose Copper & Champagne',
        swatches: [
          AppSwatch.solid(name: 'Champagne Tint', color: Color(0xFFFFF1E6)),
          AppSwatch.solid(name: 'Rose Gold', color: Color(0xFFE5989B)),
          AppSwatch.solid(name: 'Penny Copper', color: Color(0xFFB5654D)),
          AppSwatch.solid(name: 'Oxidized Bronze', color: Color(0xFF6D4C3D)),
          AppSwatch.solid(name: 'Deep Espresso', color: Color(0xFF36211A)),
        ],
      ),
    ],
  };

  /// Multi-hue curated 5-color combinations displayed in the Swatches `Combos` tab.
  static const List<ComboSection> curatedComboSections = [
    ComboSection(
      title: 'Character & Portrait Combos',
      subtitle: 'Balanced skin, outfit, hair & highlight harmonies',
      palettes: [
        SwatchPalette(
          title: 'Starlight Witch',
          swatches: [
            AppSwatch.solid(name: 'Candlelight', color: Color(0xFFFFE066)),
            AppSwatch.solid(name: 'Moon Ivory', color: Color(0xFFF7D5B4)),
            AppSwatch.solid(name: 'Potion Violet', color: Color(0xFF7B2CBF)),
            AppSwatch.solid(name: 'Forest Cloak', color: Color(0xFF2D6A4F)),
            AppSwatch.solid(name: 'Midnight Hat', color: Color(0xFF1B192E)),
          ],
        ),
        SwatchPalette(
          title: 'Cyberpunk Neon Hero',
          swatches: [
            AppSwatch.solid(name: 'Holo Cyan', color: Color(0xFF00F5D4)),
            AppSwatch.solid(name: 'Laser Pink', color: Color(0xFFFF2A85)),
            AppSwatch.solid(name: 'Volt Jacket', color: Color(0xFFFACC15)),
            AppSwatch.solid(name: 'Warm Tan', color: Color(0xFFE0B28D)),
            AppSwatch.solid(name: 'Night Grid', color: Color(0xFF111827)),
          ],
        ),
        SwatchPalette(
          title: 'Baroque Empress',
          swatches: [
            AppSwatch.solid(name: 'Porcelain', color: Color(0xFFFDE2D6)),
            AppSwatch.solid(name: 'Crown Gold', color: Color(0xFFD4AF37)),
            AppSwatch.solid(name: 'Velvet Crimson', color: Color(0xFF9F1239)),
            AppSwatch.solid(name: 'Emerald Gem', color: Color(0xFF059669)),
            AppSwatch.solid(name: 'Chestnut Curls', color: Color(0xFF542215)),
          ],
        ),
        SwatchPalette(
          title: 'Skyship Pirate',
          swatches: [
            AppSwatch.solid(name: 'Brass Compass', color: Color(0xFFF59E0B)),
            AppSwatch.solid(name: 'Scarlet Sash', color: Color(0xFFDC2626)),
            AppSwatch.solid(name: 'Ocean Coat', color: Color(0xFF1D4ED8)),
            AppSwatch.solid(name: 'Suntan', color: Color(0xFFC9936B)),
            AppSwatch.solid(name: 'Oak Deck', color: Color(0xFF5C3A21)),
          ],
        ),
      ],
    ),
    ComboSection(
      title: 'Cartoony & Cute Combos',
      subtitle: 'Punchy comic, dino & kawaii sticker palettes',
      palettes: [
        SwatchPalette(
          title: 'Skateboard Dino Pop',
          swatches: [
            AppSwatch.solid(name: 'Lime Dino', color: Color(0xFF4ADE80)),
            AppSwatch.solid(name: 'Hoodie Red', color: Color(0xFFFF4D6D)),
            AppSwatch.solid(name: 'Zap Gold', color: Color(0xFFFFD166)),
            AppSwatch.solid(name: 'Sky Cap', color: Color(0xFF38BDF8)),
            AppSwatch.solid(name: 'Skate Navy', color: Color(0xFF1E293B)),
          ],
        ),
        SwatchPalette(
          title: 'Kawaii Boba Froggy',
          swatches: [
            AppSwatch.solid(name: 'Frog Mint', color: Color(0xFF86EFAC)),
            AppSwatch.solid(name: 'Lily Rose', color: Color(0xFFFF85A1)),
            AppSwatch.solid(name: 'Taro Milk', color: Color(0xFFD8B4FE)),
            AppSwatch.solid(name: 'Pond Aqua', color: Color(0xFF22D3EE)),
            AppSwatch.solid(name: 'Boba Pearl', color: Color(0xFF451A03)),
          ],
        ),
        SwatchPalette(
          title: 'Astro Kitty Orbit',
          swatches: [
            AppSwatch.solid(name: 'Cream Kitty', color: Color(0xFFFFF8E7)),
            AppSwatch.solid(name: 'Bubble Pink', color: Color(0xFFF472B6)),
            AppSwatch.solid(name: 'Star Gold', color: Color(0xFFFBBF24)),
            AppSwatch.solid(name: 'Nebula Purple', color: Color(0xFF6D28D9)),
            AppSwatch.solid(name: 'Space Ink', color: Color(0xFF0F172A)),
          ],
        ),
        SwatchPalette(
          title: 'Monster Rock Band',
          swatches: [
            AppSwatch.solid(name: 'Monster Teal', color: Color(0xFF2EC4B6)),
            AppSwatch.solid(name: 'Electric Lime', color: Color(0xFFAACC00)),
            AppSwatch.solid(name: 'Guitar Flame', color: Color(0xFFFF595E)),
            AppSwatch.solid(name: 'Stage Violet', color: Color(0xFF7209B7)),
            AppSwatch.solid(name: 'Amp Charcoal', color: Color(0xFF2B2D42)),
          ],
        ),
      ],
    ),
    ComboSection(
      title: 'Scenic Landscape Combos',
      subtitle: 'Sky, mountains, foliage, water & sunlight blends',
      palettes: [
        SwatchPalette(
          title: 'Pagoda & Koi Garden',
          swatches: [
            AppSwatch.solid(name: 'Sakura Pink', color: Color(0xFFF9A8D4)),
            AppSwatch.solid(name: 'Pagoda Vermilion', color: Color(0xFFDC2626)),
            AppSwatch.solid(name: 'Koi Orange', color: Color(0xFFF97316)),
            AppSwatch.solid(name: 'Jade Pond', color: Color(0xFF0D9488)),
            AppSwatch.solid(name: 'Slate Tile', color: Color(0xFF334155)),
          ],
        ),
        SwatchPalette(
          title: 'Swiss Alpine Meadow',
          swatches: [
            AppSwatch.solid(name: 'Snow Peak', color: Color(0xFFF8FAFC)),
            AppSwatch.solid(name: 'Glacier Sky', color: Color(0xFF38BDF8)),
            AppSwatch.solid(name: 'Meadow Flower', color: Color(0xFFFACC15)),
            AppSwatch.solid(name: 'Pine Ridge', color: Color(0xFF166534)),
            AppSwatch.solid(name: 'Granite Cliff', color: Color(0xFF475569)),
          ],
        ),
        SwatchPalette(
          title: 'Tuscany Golden Hour',
          swatches: [
            AppSwatch.solid(name: 'Sunlit Sky', color: Color(0xFFFDE68A)),
            AppSwatch.solid(name: 'Warm Villa', color: Color(0xFFF5EBE0)),
            AppSwatch.solid(name: 'Terracotta', color: Color(0xFFD97736)),
            AppSwatch.solid(name: 'Olive Grove', color: Color(0xFF65A30D)),
            AppSwatch.solid(name: 'Cypress Deep', color: Color(0xFF1A4314)),
          ],
        ),
        SwatchPalette(
          title: 'Mediterranean Cliffside',
          swatches: [
            AppSwatch.solid(name: 'Whitewash', color: Color(0xFFFFFFFF)),
            AppSwatch.solid(name: 'Aegean Blue', color: Color(0xFF0284C7)),
            AppSwatch.solid(name: 'Turquoise Cove', color: Color(0xFF06B6D4)),
            AppSwatch.solid(name: 'Bougainvillea', color: Color(0xFFDB2777)),
            AppSwatch.solid(name: 'Sunbaked Rock', color: Color(0xFFB45309)),
          ],
        ),
      ],
    ),
    ComboSection(
      title: 'Pro Studio Master Combos',
      subtitle: 'Editorial high-contrast combinations for intricate art',
      palettes: [
        SwatchPalette(
          title: 'Celestial Astrolabe',
          swatches: [
            AppSwatch.solid(name: 'Sun Gold', color: Color(0xFFFBBF24)),
            AppSwatch.solid(name: 'Moon Ivory', color: Color(0xFFFEF3C7)),
            AppSwatch.solid(name: 'Zodiac Teal', color: Color(0xFF14B8A6)),
            AppSwatch.solid(name: 'Astral Indigo', color: Color(0xFF312E81)),
            AppSwatch.solid(name: 'Night Velvet', color: Color(0xFF0F172A)),
          ],
        ),
        SwatchPalette(
          title: 'Steampunk Clockwork',
          swatches: [
            AppSwatch.solid(name: 'Polished Brass', color: Color(0xFFEAB308)),
            AppSwatch.solid(name: 'Copper Gear', color: Color(0xFFC85A32)),
            AppSwatch.solid(name: 'Patina Verdigris', color: Color(0xFF2EC4B6)),
            AppSwatch.solid(name: 'Leather Strap', color: Color(0xFF78350F)),
            AppSwatch.solid(name: 'Oil Iron', color: Color(0xFF1E293B)),
          ],
        ),
        SwatchPalette(
          title: 'Stained Glass Cathedral',
          swatches: [
            AppSwatch.solid(name: 'Amber Glow', color: Color(0xFFF59E0B)),
            AppSwatch.solid(name: 'Ruby Pane', color: Color(0xFFE11D48)),
            AppSwatch.solid(name: 'Cobalt Pane', color: Color(0xFF2563EB)),
            AppSwatch.solid(name: 'Emerald Pane', color: Color(0xFF10B981)),
            AppSwatch.solid(name: 'Lead Frame', color: Color(0xFF1F2937)),
          ],
        ),
        SwatchPalette(
          title: 'Sakura & Matcha Atelier',
          swatches: [
            AppSwatch.solid(name: 'Silk Cream', color: Color(0xFFFFF8EE)),
            AppSwatch.solid(name: 'Blossom Pink', color: Color(0xFFF472B6)),
            AppSwatch.solid(name: 'Matcha Green', color: Color(0xFF65A30D)),
            AppSwatch.solid(name: 'Coral Koi', color: Color(0xFFFB7185)),
            AppSwatch.solid(name: 'Sumi Ink', color: Color(0xFF18181B)),
          ],
        ),
      ],
    ),
  ];

  static HarmonyRamp seasonalKitFor(AppSeason season) {
    return switch (season) {
      AppSeason.winter => const HarmonyRamp(
          title: 'Winter Frost (Active Season)',
          swatches: [
            AppSwatch.solid(name: 'Ice Cyan Mist', color: Color(0xFFE0F2FE)),
            AppSwatch.solid(name: 'Glacier Ice', color: Color(0xFF93C5FD)),
            AppSwatch.solid(name: 'Frost Blue', color: Color(0xFF3B82F6)),
            AppSwatch.solid(name: 'Pine Shadow', color: Color(0xFF1E3A8A)),
            AppSwatch.solid(name: 'Crimson Scarf', color: Color(0xFFDC2626)),
          ],
        ),
      AppSeason.spring => const HarmonyRamp(
          title: 'Spring Blossom (Active Season)',
          swatches: [
            AppSwatch.solid(name: 'Petal Mist', color: Color(0xFFFDF2F8)),
            AppSwatch.solid(name: 'Sakura Pink', color: Color(0xFFF9A8D4)),
            AppSwatch.solid(name: 'Sakura Rose', color: Color(0xFFEC4899)),
            AppSwatch.solid(name: 'Botanical Sage', color: Color(0xFF10B981)),
            AppSwatch.solid(name: 'Deep Fern', color: Color(0xFF065F46)),
          ],
        ),
      AppSeason.summer => const HarmonyRamp(
          title: 'Summer Riviera (Active Season)',
          swatches: [
            AppSwatch.solid(name: 'Sunlit Cream', color: Color(0xFFFEF3C7)),
            AppSwatch.solid(name: 'Sun Gold', color: Color(0xFFF59E0B)),
            AppSwatch.solid(name: 'Turquoise Sea', color: Color(0xFF06B6D4)),
            AppSwatch.solid(name: 'Terracotta Star', color: Color(0xFFEA580C)),
            AppSwatch.solid(name: 'Deep Aegean', color: Color(0xFF0E7490)),
          ],
        ),
      AppSeason.fall => const HarmonyRamp(
          title: 'Autumn Harvest (Active Season)',
          swatches: [
            AppSwatch.solid(name: 'Creamy Wheat', color: Color(0xFFFEF3C7)),
            AppSwatch.solid(name: 'Spiced Amber', color: Color(0xFFF59E0B)),
            AppSwatch.solid(name: 'Warm Terracotta', color: Color(0xFFD97736)),
            AppSwatch.solid(name: 'Harvest Rust', color: Color(0xFFB45309)),
            AppSwatch.solid(name: 'Espresso Bark', color: Color(0xFF451A03)),
          ],
        ),
    };
  }

  static SwatchPalette suggestedPaletteForPage(
    ColoringPageDef page,
    AppSeason activeSeason,
  ) {
    if (page.isStoryScene) {
      final chapter = StoriesData.chapterForPageId(page.id);
      if (chapter != null) {
        return SwatchPalette(
          title: 'Inspo • Ch.${chapter.chapterNumber}',
          swatches: chapter.inspoColors,
        );
      }
    }
    return switch (page.category) {
      ColoringPageCategory.winter => SwatchPalette(
          title: '${activeSeason.label} Edition Palette',
          swatches: seasonalKitFor(activeSeason).swatches,
        ),
      ColoringPageCategory.portraits => const SwatchPalette(
          title: 'Portrait Atelier Palette',
          swatches: [
            AppSwatch.solid(name: 'Warm Peach', color: Color(0xFFF3C6A5)),
            AppSwatch.solid(name: 'Honey Tan', color: Color(0xFFC9936B)),
            AppSwatch.solid(name: 'Rosy Blush', color: Color(0xFFF28482)),
            AppSwatch.solid(name: 'Copper Ginger', color: Color(0xFFC85A32)),
            AppSwatch.solid(name: 'Berry Lip', color: Color(0xFF9E2A52)),
          ],
        ),
      ColoringPageCategory.characters => const SwatchPalette(
          title: 'Character Studio Palette',
          swatches: [
            AppSwatch.solid(name: 'Fair Ivory', color: Color(0xFFFDE2D6)),
            AppSwatch.solid(name: 'Potion Violet', color: Color(0xFF7B2CBF)),
            AppSwatch.solid(name: 'Hero Red', color: Color(0xFFFF4D6D)),
            AppSwatch.solid(name: 'Antique Brass', color: Color(0xFFD4AF37)),
            AppSwatch.solid(name: 'Midnight Cloak', color: Color(0xFF1E1B4B)),
          ],
        ),
      ColoringPageCategory.cartoon => const SwatchPalette(
          title: 'Cartoony Pop Palette',
          swatches: [
            AppSwatch.solid(name: 'Zap Yellow', color: Color(0xFFFFE600)),
            AppSwatch.solid(name: 'Bubblegum', color: Color(0xFFFF6EB4)),
            AppSwatch.solid(name: 'Sky Bubble', color: Color(0xFF38BDF8)),
            AppSwatch.solid(name: 'Dino Mint', color: Color(0xFF4ADE80)),
            AppSwatch.solid(name: 'Berry Pop', color: Color(0xFFE63946)),
          ],
        ),
      ColoringPageCategory.landscapes => const SwatchPalette(
          title: 'Scenic Landscape Palette',
          swatches: [
            AppSwatch.solid(name: 'Glacier Sky', color: Color(0xFF7DD3FC)),
            AppSwatch.solid(name: 'Sunlit Gold', color: Color(0xFFF59E0B)),
            AppSwatch.solid(name: 'Terracotta', color: Color(0xFFD97736)),
            AppSwatch.solid(name: 'Spruce Pine', color: Color(0xFF2D6A4F)),
            AppSwatch.solid(name: 'Slate Ridge', color: Color(0xFF475569)),
          ],
        ),
      ColoringPageCategory.mandalas ||
      ColoringPageCategory.celtic =>
        const SwatchPalette(
          title: 'Mandala Jewel Harmonies',
          swatches: [
            AppSwatch.solid(name: 'Midnight Indigo', color: Color(0xFF1D3557)),
            AppSwatch.solid(name: 'Royal Violet', color: Color(0xFF6A4C93)),
            AppSwatch.solid(name: 'Lagoon Cyan', color: Color(0xFF00B4D8)),
            AppSwatch.solid(name: 'Emerald Sage', color: Color(0xFF2EC4B6)),
            AppSwatch.solid(name: 'Amber Gold', color: Color(0xFFF6AE2D)),
          ],
        ),
      ColoringPageCategory.ocean ||
      ColoringPageCategory.nature =>
        const SwatchPalette(
          title: 'Coastal & Sky Palette',
          swatches: [
            AppSwatch.solid(name: 'Cloud Mist', color: Color(0xFFE0F7FA)),
            AppSwatch.solid(name: 'Turquoise Bay', color: Color(0xFF00B4D8)),
            AppSwatch.solid(name: 'Ocean Cobalt', color: Color(0xFF1D4ED8)),
            AppSwatch.solid(name: 'Warm Sand', color: Color(0xFFEDD5B1)),
            AppSwatch.solid(name: 'Palm Leaf', color: Color(0xFF4F772D)),
          ],
        ),
      ColoringPageCategory.flowers ||
      ColoringPageCategory.kids =>
        const SwatchPalette(
          title: 'Botanical & Story Palette',
          swatches: [
            AppSwatch.solid(name: 'Petal Pink', color: Color(0xFFFFB3C6)),
            AppSwatch.solid(name: 'Coral Pop', color: Color(0xFFFF595E)),
            AppSwatch.solid(name: 'Sunburst', color: Color(0xFFFFCA3A)),
            AppSwatch.solid(name: 'Meadow Mint', color: Color(0xFF74C69D)),
            AppSwatch.solid(name: 'Soft Lavender', color: Color(0xFFB39CD0)),
          ],
        ),
      ColoringPageCategory.cozyPlaces ||
      ColoringPageCategory.animals =>
        const SwatchPalette(
          title: 'Woodland Hearth Palette',
          swatches: [
            AppSwatch.solid(name: 'Creamy Oat', color: Color(0xFFF5EBE0)),
            AppSwatch.solid(name: 'Ochre Gold', color: Color(0xFFE09F3E)),
            AppSwatch.solid(name: 'Terracotta', color: Color(0xFFD97736)),
            AppSwatch.solid(name: 'Forest Moss', color: Color(0xFF4F772D)),
            AppSwatch.solid(name: 'Warm Umber', color: Color(0xFF6F4E37)),
          ],
        ),
      ColoringPageCategory.fantasy ||
      ColoringPageCategory.space =>
        const SwatchPalette(
          title: 'Starlight Kingdom Palette',
          swatches: [
            AppSwatch.solid(name: 'Starlight Glow', color: Color(0xFFFFE66D)),
            AppSwatch.solid(name: 'Rose Gold', color: Color(0xFFF48FB1)),
            AppSwatch.solid(name: 'Cosmic Teal', color: Color(0xFF2EC4B6)),
            AppSwatch.solid(name: 'Amethyst', color: Color(0xFF7B2CBF)),
            AppSwatch.solid(name: 'Galactic Navy', color: Color(0xFF1A1F4B)),
          ],
        ),
      ColoringPageCategory.food => const SwatchPalette(
          title: 'Patisserie Pastel Palette',
          swatches: [
            AppSwatch.solid(name: 'Whipped Cream', color: Color(0xFFFFF8EE)),
            AppSwatch.solid(name: 'Strawberry', color: Color(0xFFFF6B8B)),
            AppSwatch.solid(name: 'Lemon Glaze', color: Color(0xFFFFE066)),
            AppSwatch.solid(name: 'Mint Gelato', color: Color(0xFF95D5B2)),
            AppSwatch.solid(name: 'Rich Cocoa', color: Color(0xFF6F4E37)),
          ],
        ),
    };
  }

  static List<HarmonyRamp> plainRampsFor(
    SwatchCategoryFilter category, [
    AppSeason? activeSeason,
  ]) {
    final base = plainHarmonyRamps[category] ?? const <HarmonyRamp>[];
    if (category != SwatchCategoryFilter.seasonal) return base;
    final season = activeSeason ?? SeasonalAtmosphereProvider.resolveCurrentSeason();
    final primaryKit = seasonalKitFor(season);
    return [primaryKit, ...base];
  }

  static Map<SwatchHubCategory, List<SwatchPalette>> get catalog => {
        SwatchHubCategory.plain: _plainPalettes,
        SwatchHubCategory.gradient: _gradientPalettes,
        SwatchHubCategory.texture: _texturePalettes,
        SwatchHubCategory.seasons: _seasonPalettes,
        SwatchHubCategory.portrait: _portraitPalettes,
        SwatchHubCategory.nature: _naturePalettes,
      };

  static List<SwatchPalette> get gradientPalettes => _gradientPalettes;
  static List<SwatchPalette> get texturePalettes => _texturePalettes;

  static const List<SwatchPalette> _plainPalettes = [
    SwatchPalette(
      title: 'Vivid Solids',
      swatches: [
        AppSwatch.solid(name: 'Crimson Red', color: Color(0xFFE63946)),
        AppSwatch.solid(name: 'Tangerine', color: Color(0xFFFF6B35)),
        AppSwatch.solid(name: 'Sunburst Yellow', color: Color(0xFFFFCA3A)),
        AppSwatch.solid(name: 'Meadow Green', color: Color(0xFF8AC926)),
        AppSwatch.solid(name: 'Emerald', color: Color(0xFF1982C4)),
        AppSwatch.solid(name: 'Cobalt Blue', color: Color(0xFF26547C)),
        AppSwatch.solid(name: 'Royal Violet', color: Color(0xFF6A4C93)),
        AppSwatch.solid(name: 'Magenta Pop', color: Color(0xFFFF2A85)),
        AppSwatch.solid(name: 'Electric Cyan', color: Color(0xFF00BBF9)),
        AppSwatch.solid(name: 'Lime Spark', color: Color(0xFF38B000)),
      ],
    ),
    SwatchPalette(
      title: 'Soft Pastels',
      swatches: [
        AppSwatch.solid(name: 'Blush Pink', color: Color(0xFFFFC8DD)),
        AppSwatch.solid(name: 'Peach Cream', color: Color(0xFFFFD6BA)),
        AppSwatch.solid(name: 'Buttercream', color: Color(0xFFFFF3B0)),
        AppSwatch.solid(name: 'Mint Mist', color: Color(0xFFCDEAC0)),
        AppSwatch.solid(name: 'Baby Sky', color: Color(0xFFBDE0FE)),
        AppSwatch.solid(name: 'Periwinkle', color: Color(0xFFCDB4DB)),
      ],
    ),
  ];

  static const List<SwatchPalette> _gradientPalettes = [
    SwatchPalette(
      title: 'Atmospheric Skies',
      swatches: [
        AppSwatch.gradient(
          name: 'Sunset Glow',
          colors: [Color(0xFFFF5F6D), Color(0xFFFFC371), Color(0xFFFFE29F)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        AppSwatch.gradient(
          name: 'Dawn Horizon',
          colors: [Color(0xFF5C6BC0), Color(0xFFF48FB1), Color(0xFFFFE082)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        AppSwatch.gradient(
          name: 'Tropical Lagoon',
          colors: [Color(0xFF00B4D8), Color(0xFF48CAE4), Color(0xFFADE8F4)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        AppSwatch.gradient(
          name: 'Aurora Night',
          colors: [Color(0xFF1A1F4B), Color(0xFF2EC4B6), Color(0xFF80ED99)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        AppSwatch.gradient(
          name: 'Golden Hour',
          colors: [Color(0xFFF77F00), Color(0xFFFCBF49), Color(0xFFEAE2B7)],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        AppSwatch.gradient(
          name: 'Twilight Mist',
          colors: [Color(0xFF2B2D42), Color(0xFF7B2CBF), Color(0xFFFF9EBB)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        AppSwatch.gradient(
          name: 'Alpine Frost',
          colors: [Color(0xFF1E3A8A), Color(0xFF60A5FA), Color(0xFFF0F9FF)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        AppSwatch.gradient(
          name: 'Desert Canyon',
          colors: [Color(0xFF7C2D12), Color(0xFFEA580C), Color(0xFFFDE68A)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ],
    ),
    SwatchPalette(
      title: 'Artistic & Fantasy',
      swatches: [
        AppSwatch.gradient(
          name: 'Berry Sorbet',
          colors: [Color(0xFFFF006E), Color(0xFF8338EC), Color(0xFF3A86FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        AppSwatch.gradient(
          name: 'Peacock Prism',
          colors: [Color(0xFF0F4C5C), Color(0xFF1B998B), Color(0xFFC5D86D)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        AppSwatch.gradient(
          name: 'Citrus Pop',
          colors: [Color(0xFFFF4D6D), Color(0xFFFF9E00), Color(0xFFFFEA00)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        AppSwatch.gradient(
          name: 'Candy Dream',
          colors: [Color(0xFFFFAFCC), Color(0xFFBDE0FE), Color(0xFFCDB4DB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        AppSwatch.gradient(
          name: 'Forest Emerald',
          colors: [Color(0xFF1B4332), Color(0xFF40916C), Color(0xFF95D5B2)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        AppSwatch.gradient(
          name: 'Cosmic Nebula',
          colors: [Color(0xFF0F172A), Color(0xFF7B2CBF), Color(0xFF00F5D4)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ],
    ),
    SwatchPalette(
      title: 'Portrait, Hair & Glow',
      swatches: [
        AppSwatch.gradient(
          name: 'Peach Silk',
          colors: [Color(0xFFFFF0E8), Color(0xFFF3C6A5), Color(0xFFC9936B)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        AppSwatch.gradient(
          name: 'Berry Lip Ombre',
          colors: [Color(0xFF590D22), Color(0xFFE63946), Color(0xFFFFCAD4)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        AppSwatch.gradient(
          name: 'Copper Hair Sheen',
          colors: [Color(0xFF7D2918), Color(0xFFEA7317), Color(0xFFFFD8BE)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        AppSwatch.gradient(
          name: 'Pastel Unicorn Mane',
          colors: [Color(0xFFFF85A1), Color(0xFFC4B5FD), Color(0xFF67E8F9)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
      ],
    ),
    SwatchPalette(
      title: 'Metallics & Iridescent',
      swatches: [
        AppSwatch.gradient(
          name: '24K Liquid Gold',
          colors: [Color(0xFF9E7B23), Color(0xFFFFD166), Color(0xFFFFF8D6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        AppSwatch.gradient(
          name: 'Rose Gold',
          colors: [Color(0xFFB76E79), Color(0xFFF7C5CC), Color(0xFFFFE5D9)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        AppSwatch.gradient(
          name: 'Brushed Silver',
          colors: [Color(0xFF475569), Color(0xFFCBD5E1), Color(0xFFF8FAFC)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        AppSwatch.gradient(
          name: 'Holographic Opal',
          colors: [Color(0xFFFDE68A), Color(0xFFA7F3D0), Color(0xFFDDD6FE)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ],
    ),
    SwatchPalette(
      title: 'Neon & Cyber',
      swatches: [
        AppSwatch.gradient(
          name: 'Synthwave Laser',
          colors: [Color(0xFFFF007F), Color(0xFF7B2CBF), Color(0xFF00F5D4)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        AppSwatch.gradient(
          name: 'Toxic Slime',
          colors: [Color(0xFFD9F99D), Color(0xFF4ADE80), Color(0xFF0D9488)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        AppSwatch.gradient(
          name: 'Electric Flame',
          colors: [Color(0xFFFFEA00), Color(0xFFFF6D00), Color(0xFFFF0054)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        AppSwatch.gradient(
          name: 'UV Plasma',
          colors: [Color(0xFF38BDF8), Color(0xFF8B5CF6), Color(0xFFEC4899)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
      ],
    ),
  ];

  static const List<SwatchPalette> _texturePalettes = [
    SwatchPalette(
      title: 'Paper, Linen & Weave',
      swatches: [
        AppSwatch.texture(
          name: 'Watercolor Paper',
          textureKind: TexturePatternKind.canvasWeave,
          foreground: Color(0xFFE5DFD2),
          background: Color(0xFFFAF7F0),
        ),
        AppSwatch.texture(
          name: 'Cream Canvas',
          textureKind: TexturePatternKind.canvasWeave,
          foreground: Color(0xFFD5C4A1),
          background: Color(0xFFF7F1E3),
        ),
        AppSwatch.texture(
          name: 'Sage Linen',
          textureKind: TexturePatternKind.linen,
          foreground: Color(0xFF6B8E78),
          background: Color(0xFFDCE7DF),
        ),
        AppSwatch.texture(
          name: 'Denim Linen',
          textureKind: TexturePatternKind.linen,
          foreground: Color(0xFF3E5C76),
          background: Color(0xFF9BB1C9),
        ),
        AppSwatch.texture(
          name: 'Blush Cotton',
          textureKind: TexturePatternKind.linen,
          foreground: Color(0xFFE5989B),
          background: Color(0xFFFFF0F3),
        ),
        AppSwatch.texture(
          name: 'Charcoal Sketch',
          textureKind: TexturePatternKind.canvasWeave,
          foreground: Color(0xFF4B5563),
          background: Color(0xFFE5E7EB),
        ),
      ],
    ),
    SwatchPalette(
      title: 'Glitter, Foil & Polka',
      swatches: [
        AppSwatch.texture(
          name: 'Gold Metallic Foil',
          textureKind: TexturePatternKind.terrazzo,
          foreground: Color(0xFFD4AF37),
          background: Color(0xFFFFF4CC),
        ),
        AppSwatch.texture(
          name: 'Silver Star Foil',
          textureKind: TexturePatternKind.terrazzo,
          foreground: Color(0xFF94A3B8),
          background: Color(0xFFF1F5F9),
        ),
        AppSwatch.texture(
          name: 'Berry Glitter',
          textureKind: TexturePatternKind.polkaDots,
          foreground: Color(0xFFFF3366),
          background: Color(0xFFFFE5EC),
        ),
        AppSwatch.texture(
          name: 'Rose Gold Confetti',
          textureKind: TexturePatternKind.polkaDots,
          foreground: Color(0xFFB76E79),
          background: Color(0xFFFFF1EB),
        ),
        AppSwatch.texture(
          name: 'Pastel Grain',
          textureKind: TexturePatternKind.terrazzo,
          foreground: Color(0xFFA06CD5),
          background: Color(0xFFF3E8FF),
        ),
        AppSwatch.texture(
          name: 'Mint Polka Pop',
          textureKind: TexturePatternKind.polkaDots,
          foreground: Color(0xFF10B981),
          background: Color(0xFFECFDF5),
        ),
      ],
    ),
    SwatchPalette(
      title: 'Crosshatch & Terrazzo',
      swatches: [
        AppSwatch.texture(
          name: 'Sepia Crosshatch',
          textureKind: TexturePatternKind.crosshatch,
          foreground: Color(0xFF6F4E37),
          background: Color(0xFFF5EBE0),
        ),
        AppSwatch.texture(
          name: 'Charcoal Mesh',
          textureKind: TexturePatternKind.crosshatch,
          foreground: Color(0xFF2B2D42),
          background: Color(0xFFEDF2F4),
        ),
        AppSwatch.texture(
          name: 'Indigo Ink Hatch',
          textureKind: TexturePatternKind.crosshatch,
          foreground: Color(0xFF312E81),
          background: Color(0xFFE0E7FF),
        ),
        AppSwatch.texture(
          name: 'Mediterranean Terrazzo',
          textureKind: TexturePatternKind.terrazzo,
          foreground: Color(0xFFD96B43),
          background: Color(0xFFFDF8F0),
        ),
        AppSwatch.texture(
          name: 'Sage Terrazzo',
          textureKind: TexturePatternKind.terrazzo,
          foreground: Color(0xFF4F772D),
          background: Color(0xFFF1F7ED),
        ),
        AppSwatch.texture(
          name: 'Ocean Pebble',
          textureKind: TexturePatternKind.terrazzo,
          foreground: Color(0xFF0284C7),
          background: Color(0xFFE0F2FE),
        ),
      ],
    ),
    SwatchPalette(
      title: 'Comic, Candy & Stripes',
      swatches: [
        AppSwatch.texture(
          name: 'Candy Stripes',
          textureKind: TexturePatternKind.diagonalStripes,
          foreground: Color(0xFFE63946),
          background: Color(0xFFFFF1F2),
        ),
        AppSwatch.texture(
          name: 'Bumblebee Stripes',
          textureKind: TexturePatternKind.diagonalStripes,
          foreground: Color(0xFF1F2937),
          background: Color(0xFFFDE047),
        ),
        AppSwatch.texture(
          name: 'Sky Cabana Stripes',
          textureKind: TexturePatternKind.diagonalStripes,
          foreground: Color(0xFF0284C7),
          background: Color(0xFFF0F9FF),
        ),
        AppSwatch.texture(
          name: 'Pop Art Dots',
          textureKind: TexturePatternKind.polkaDots,
          foreground: Color(0xFF2563EB),
          background: Color(0xFFFEF08A),
        ),
        AppSwatch.texture(
          name: 'Forest Plaid Weave',
          textureKind: TexturePatternKind.crosshatch,
          foreground: Color(0xFF166534),
          background: Color(0xFFDCFCE7),
        ),
      ],
    ),
  ];

  static const List<SwatchPalette> _seasonPalettes = [
    SwatchPalette(
      title: 'Winter',
      swatches: [
        AppSwatch.solid(name: 'Glacier Ice', color: Color(0xFFCAF0F8)),
        AppSwatch.solid(name: 'Winter Blue', color: Color(0xFF3B82F6)),
        AppSwatch.solid(name: 'Evergreen', color: Color(0xFF1B4332)),
        AppSwatch.solid(name: 'Cranberry Berry', color: Color(0xFFA4133C)),
      ],
    ),
  ];

  static const List<SwatchPalette> _portraitPalettes = [
    SwatchPalette(
      title: 'Skin & Portrait',
      swatches: [
        AppSwatch.solid(name: 'Fair Porcelain', color: Color(0xFFFDE2D6)),
        AppSwatch.solid(name: 'Light Peach', color: Color(0xFFF3C6A5)),
        AppSwatch.solid(name: 'Honey Tan', color: Color(0xFFC9936B)),
        AppSwatch.solid(name: 'Rich Chestnut', color: Color(0xFF855132)),
      ],
    ),
  ];

  static const List<SwatchPalette> _naturePalettes = [
    SwatchPalette(
      title: 'Sky & Beach',
      swatches: [
        AppSwatch.solid(name: 'Clear Azure', color: Color(0xFF4CC9F0)),
        AppSwatch.solid(name: 'Warm Sand', color: Color(0xFFEDD5B1)),
        AppSwatch.solid(name: 'Turquoise Shallows', color: Color(0xFF00B4D8)),
        AppSwatch.solid(name: 'Palm Frond', color: Color(0xFF4F772D)),
      ],
    ),
  ];
}
