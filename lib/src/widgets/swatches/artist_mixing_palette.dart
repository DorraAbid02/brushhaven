import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../data/stories_data.dart';
import '../../engine/canvas_controller.dart';
import '../../models/coloring_models.dart';
import '../../theme/art_desk_theme.dart';
import '../workspace/story_inspo_sheet.dart';

typedef _PaintDrop = ({Color color, String name});

enum _SourceBank { studio, myColors, activeKit }

enum _MixHueCategory {
  all('All Hues'),
  primaries('Primaries'),
  reds('Reds'),
  oranges('Oranges'),
  yellows('Yellows'),
  greens('Greens'),
  blues('Blues'),
  purples('Purples'),
  pinks('Pinks'),
  earths('Earths'),
  skin('Skin'),
  neutrals('Neutrals');

  const _MixHueCategory(this.label);
  final String label;
}

class _MixToneGroup {
  const _MixToneGroup({
    required this.category,
    required this.title,
    required this.undertoneHint,
    required this.swatches,
  });

  final _MixHueCategory category;
  final String title;
  final String undertoneHint;
  final List<AppSwatch> swatches;
}

class _PaintIngredient {
  _PaintIngredient({
    required this.color,
    required this.name,
    required this.count,
    required this.anchor,
  });

  final Color color;
  final String name;
  int count;
  final Offset anchor; // normalized 0..1 inside the mixing dish
}

/// Weighted perceptual pigment mixer using Gossett-Chen cubic RYB conversion
/// so Yellow + Blue blends to natural Painter's Green, Red + Yellow to Orange, etc.
Color mixPigmentIngredients(List<({Color color, int count})> items) {
  if (items.isEmpty) return Colors.white;
  double totalWeight = 0;
  double rSum = 0;
  double ySum = 0;
  double bSum = 0;

  for (final item in items) {
    final w = item.count.clamp(1, 999).toDouble();
    final ryb = _rgbToRyb(item.color);
    rSum += ryb.$1 * w;
    ySum += ryb.$2 * w;
    bSum += ryb.$3 * w;
    totalWeight += w;
  }
  if (totalWeight <= 0) return Colors.white;
  return _rybToRgb(rSum / totalWeight, ySum / totalWeight, bSum / totalWeight);
}

// Convert sRGB [0..255] to subtractive RYB [0..1]
(double, double, double) _rgbToRyb(Color color) {
  var r = color.r;
  var g = color.g;
  var b = color.b;
  final white = math.min(r, math.min(g, b));
  r -= white;
  g -= white;
  b -= white;

  final maxG = math.max(r, math.max(g, b));
  var y = math.min(r, g);
  r -= y;
  g -= y;

  if (b > 0 && g > 0) {
    b /= 2.0;
    g /= 2.0;
  }
  y += g;
  b += g;

  final maxY = math.max(r, math.max(y, b));
  if (maxY > 0) {
    final n = maxG / maxY;
    r *= n;
    y *= n;
    b *= n;
  }
  return (
    (r + white).clamp(0.0, 1.0),
    (y + white).clamp(0.0, 1.0),
    (b + white).clamp(0.0, 1.0),
  );
}

// Trilinear RYB -> sRGB conversion
Color _rybToRgb(double r, double y, double b) {
  final white = math.min(r, math.min(y, b));
  r -= white;
  y -= white;
  b -= white;

  final maxY = math.max(r, math.max(y, b));
  var g = math.min(y, b);
  y -= g;
  b -= g;

  if (b > 0 && g > 0) {
    b *= 2.0;
    g *= 2.0;
  }
  r += y;
  g += y;

  final maxG = math.max(r, math.max(g, b));
  if (maxG > 0) {
    final n = maxY / maxG;
    r *= n;
    g *= n;
    b *= n;
  }
  final outR = ((r + white).clamp(0.0, 1.0) * 255).round();
  final outG = ((g + white).clamp(0.0, 1.0) * 255).round();
  final outB = ((b + white).clamp(0.0, 1.0) * 255).round();
  return Color.fromARGB(255, outR, outG, outB);
}

Color _studioPigmentBlend(List<_PaintIngredient> ingredients) {
  if (ingredients.isEmpty) return Colors.white;
  if (ingredients.length == 1) return ingredients.first.color;
  final rybMix = mixPigmentIngredients([
    for (final ing in ingredients) (color: ing.color, count: ing.count),
  ]);
  double totalW = 0;
  double lumR = 0;
  double lumG = 0;
  double lumB = 0;
  for (final ing in ingredients) {
    final w = ing.count.toDouble();
    lumR += ing.color.r * w;
    lumG += ing.color.g * w;
    lumB += ing.color.b * w;
    totalW += w;
  }
  final linearAvg = Color.fromARGB(
    255,
    ((lumR / totalW).clamp(0.0, 1.0) * 255).round(),
    ((lumG / totalW).clamp(0.0, 1.0) * 255).round(),
    ((lumB / totalW).clamp(0.0, 1.0) * 255).round(),
  );
  return Color.lerp(rybMix, linearAvg, 0.22) ?? rybMix;
}

class ArtistMixingPaletteView extends StatefulWidget {
  const ArtistMixingPaletteView({
    super.key,
    required this.controller,
    required this.colors,
    required this.onPickCustomColor,
    required this.onCloseSheetAfterSingleAdd,
  });

  final ColoringCanvasController controller;
  final ArtDeskColors colors;
  final Future<AppSwatch?> Function(Color initialColor) onPickCustomColor;
  final VoidCallback onCloseSheetAfterSingleAdd;

  @override
  State<ArtistMixingPaletteView> createState() =>
      _ArtistMixingPaletteViewState();
}

class _ArtistMixingPaletteViewState extends State<ArtistMixingPaletteView> {
  static const List<_MixToneGroup> _studioToneGroups = [
    _MixToneGroup(
      category: _MixHueCategory.primaries,
      title: 'Core Studio Primaries',
      undertoneHint: 'Pure base pigments + warm/cool mixing anchors',
      swatches: [
        AppSwatch.solid(name: 'White', color: Color(0xFFFFFFFF)),
        AppSwatch.solid(name: 'Lemon', color: Color(0xFFFFEA00)),
        AppSwatch.solid(name: 'Cadmium', color: Color(0xFFFF3B30)),
        AppSwatch.solid(name: 'Magenta', color: Color(0xFFE60067)),
        AppSwatch.solid(name: 'Ultramarine', color: Color(0xFF1D4ED8)),
        AppSwatch.solid(name: 'Cyan', color: Color(0xFF00B4D8)),
        AppSwatch.solid(name: 'Sienna', color: Color(0xFF8D4B28)),
        AppSwatch.solid(name: 'Black', color: Color(0xFF141418)),
        AppSwatch.solid(name: 'Warm Yellow', color: Color(0xFFFFB703)),
        AppSwatch.solid(name: 'Alizarin', color: Color(0xFFB91C1C)),
        AppSwatch.solid(name: 'Phthalo Blue', color: Color(0xFF0369A1)),
        AppSwatch.solid(name: 'Viridian', color: Color(0xFF059669)),
      ],
    ),
    _MixToneGroup(
      category: _MixHueCategory.reds,
      title: 'Reds • Warm Scarlet & Coral',
      undertoneHint: 'Orange-red & sunlit coral undertones',
      swatches: [
        AppSwatch.solid(name: 'Peach Blush', color: Color(0xFFFFD6D1)),
        AppSwatch.solid(name: 'Soft Coral', color: Color(0xFFFF9B8F)),
        AppSwatch.solid(name: 'Coral Flame', color: Color(0xFFFF595E)),
        AppSwatch.solid(name: 'Vermilion', color: Color(0xFFEF4444)),
        AppSwatch.solid(name: 'Brick Rust', color: Color(0xFFB93829)),
        AppSwatch.solid(name: 'Deep Chili', color: Color(0xFF7F1D1D)),
      ],
    ),
    _MixToneGroup(
      category: _MixHueCategory.reds,
      title: 'Reds • Cool Crimson & Berry',
      undertoneHint: 'Blue-red, ruby & burgundy undertones',
      swatches: [
        AppSwatch.solid(name: 'Rose Mist', color: Color(0xFFFFE0E6)),
        AppSwatch.solid(name: 'Watermelon', color: Color(0xFFFB7185)),
        AppSwatch.solid(name: 'Crimson', color: Color(0xFFE11D48)),
        AppSwatch.solid(name: 'Ruby Velvet', color: Color(0xFFBE123C)),
        AppSwatch.solid(name: 'Cranberry', color: Color(0xFF881337)),
        AppSwatch.solid(name: 'Oxblood', color: Color(0xFF4C0519)),
      ],
    ),
    _MixToneGroup(
      category: _MixHueCategory.oranges,
      title: 'Oranges • Apricot & Tangerine',
      undertoneHint: 'Warm citrus, nectar & sunlit peach tones',
      swatches: [
        AppSwatch.solid(name: 'Cream Peach', color: Color(0xFFFFEDD5)),
        AppSwatch.solid(name: 'Soft Apricot', color: Color(0xFFFDBA74)),
        AppSwatch.solid(name: 'Mango', color: Color(0xFFFB923C)),
        AppSwatch.solid(name: 'Tangerine', color: Color(0xFFF97316)),
        AppSwatch.solid(name: 'Burnt Orange', color: Color(0xFFEA580C)),
        AppSwatch.solid(name: 'Spiced Clay', color: Color(0xFF9A3412)),
      ],
    ),
    _MixToneGroup(
      category: _MixHueCategory.oranges,
      title: 'Oranges • Copper & Terracotta',
      undertoneHint: 'Muted earthy & toasted terracotta undertones',
      swatches: [
        AppSwatch.solid(name: 'Bisque', color: Color(0xFFFDE6D8)),
        AppSwatch.solid(name: 'Desert Rose', color: Color(0xFFE09F7D)),
        AppSwatch.solid(name: 'Terracotta', color: Color(0xFFC85A32)),
        AppSwatch.solid(name: 'Copper', color: Color(0xFFB45309)),
        AppSwatch.solid(name: 'Cinnamon', color: Color(0xFF8C3B2B)),
        AppSwatch.solid(name: 'Mahogany', color: Color(0xFF5C2018)),
      ],
    ),
    _MixToneGroup(
      category: _MixHueCategory.yellows,
      title: 'Yellows • Cool Lemon & Citron',
      undertoneHint: 'Crisp green-undertone yellows',
      swatches: [
        AppSwatch.solid(name: 'Ice Lemon', color: Color(0xFFFEFCE8)),
        AppSwatch.solid(name: 'Pastel Canary', color: Color(0xFFFEF08A)),
        AppSwatch.solid(name: 'Bright Lemon', color: Color(0xFFFDE047)),
        AppSwatch.solid(name: 'Citron', color: Color(0xFFD9F99D)),
        AppSwatch.solid(name: 'Chartreuse', color: Color(0xFFAACC00)),
        AppSwatch.solid(name: 'Olive Gold', color: Color(0xFF84A92C)),
      ],
    ),
    _MixToneGroup(
      category: _MixHueCategory.yellows,
      title: 'Yellows • Warm Butter & Ochre',
      undertoneHint: 'Golden-amber & warm ochre undertones',
      swatches: [
        AppSwatch.solid(name: 'Vanilla Butter', color: Color(0xFFFFFBEB)),
        AppSwatch.solid(name: 'Daffodil', color: Color(0xFFFDE68A)),
        AppSwatch.solid(name: 'Sunflower', color: Color(0xFFFACC15)),
        AppSwatch.solid(name: 'Marigold', color: Color(0xFFF59E0B)),
        AppSwatch.solid(name: 'Yellow Ochre', color: Color(0xFFD97706)),
        AppSwatch.solid(name: 'Antique Brass', color: Color(0xFF92400E)),
      ],
    ),
    _MixToneGroup(
      category: _MixHueCategory.greens,
      title: 'Greens • Warm Sage & Olive',
      undertoneHint: 'Yellow-undertone botanical & woodland greens',
      swatches: [
        AppSwatch.solid(name: 'Lichen Mist', color: Color(0xFFECFCCB)),
        AppSwatch.solid(name: 'Pistachio', color: Color(0xFFBEF264)),
        AppSwatch.solid(name: 'Meadow Lime', color: Color(0xFF84CC16)),
        AppSwatch.solid(name: 'Sage Olive', color: Color(0xFF65A30D)),
        AppSwatch.solid(name: 'Moss Green', color: Color(0xFF4D7C0F)),
        AppSwatch.solid(name: 'Deep Olive', color: Color(0xFF365314)),
      ],
    ),
    _MixToneGroup(
      category: _MixHueCategory.greens,
      title: 'Greens • Cool Mint & Emerald',
      undertoneHint: 'Blue-undertone mint, jade & pine shades',
      swatches: [
        AppSwatch.solid(name: 'Mint Ice', color: Color(0xFFECFDF5)),
        AppSwatch.solid(name: 'Soft Mint', color: Color(0xFFA7F3D0)),
        AppSwatch.solid(name: 'Seafoam Jade', color: Color(0xFF34D399)),
        AppSwatch.solid(name: 'Emerald', color: Color(0xFF10B981)),
        AppSwatch.solid(name: 'Forest Jade', color: Color(0xFF047857)),
        AppSwatch.solid(name: 'Evergreen', color: Color(0xFF064E3B)),
      ],
    ),
    _MixToneGroup(
      category: _MixHueCategory.blues,
      title: 'Blues • Aqua & Turquoise',
      undertoneHint: 'Green-undertone coastal & lagoon blues',
      swatches: [
        AppSwatch.solid(name: 'Glacier Mist', color: Color(0xFFECFEFF)),
        AppSwatch.solid(name: 'Ice Aqua', color: Color(0xFFA5F3FC)),
        AppSwatch.solid(name: 'Turquoise', color: Color(0xFF22D3EE)),
        AppSwatch.solid(name: 'Lagoon Teal', color: Color(0xFF06B6D4)),
        AppSwatch.solid(name: 'Peacock Teal', color: Color(0xFF0D9488)),
        AppSwatch.solid(name: 'Deep Reef', color: Color(0xFF134E4A)),
      ],
    ),
    _MixToneGroup(
      category: _MixHueCategory.blues,
      title: 'Blues • Sky, Cobalt & Navy',
      undertoneHint: 'Pure & violet-undertone sky to midnight blues',
      swatches: [
        AppSwatch.solid(name: 'Baby Sky', color: Color(0xFFE0F2FE)),
        AppSwatch.solid(name: 'Powder Blue', color: Color(0xFF93C5FD)),
        AppSwatch.solid(name: 'Cerulean', color: Color(0xFF38BDF8)),
        AppSwatch.solid(name: 'Royal Cobalt', color: Color(0xFF2563EB)),
        AppSwatch.solid(name: 'Indigo', color: Color(0xFF1E3A8A)),
        AppSwatch.solid(name: 'Midnight Navy', color: Color(0xFF0F172A)),
      ],
    ),
    _MixToneGroup(
      category: _MixHueCategory.blues,
      title: 'Blues • Muted Denim & Slate',
      undertoneHint: 'Desaturated smoky & dusty slate blues',
      swatches: [
        AppSwatch.solid(name: 'Cloud Blue', color: Color(0xFFF1F5F9)),
        AppSwatch.solid(name: 'Periwinkle Mist', color: Color(0xFFBFDBFE)),
        AppSwatch.solid(name: 'Chambray', color: Color(0xFF64748B)),
        AppSwatch.solid(name: 'Denim', color: Color(0xFF3E5C76)),
        AppSwatch.solid(name: 'Storm Slate', color: Color(0xFF334155)),
        AppSwatch.solid(name: 'Charcoal Ink', color: Color(0xFF1E293B)),
      ],
    ),
    _MixToneGroup(
      category: _MixHueCategory.purples,
      title: 'Purples • Cool Lavender & Iris',
      undertoneHint: 'Blue-violet & dreamy pastel lavender tones',
      swatches: [
        AppSwatch.solid(name: 'Moon Mist', color: Color(0xFFF5F3FF)),
        AppSwatch.solid(name: 'Soft Lavender', color: Color(0xFFDDD6FE)),
        AppSwatch.solid(name: 'Periwinkle', color: Color(0xFFA78BFA)),
        AppSwatch.solid(name: 'Iris Violet', color: Color(0xFF7C3AED)),
        AppSwatch.solid(name: 'Deep Amethyst', color: Color(0xFF5B21B6)),
        AppSwatch.solid(name: 'Astral Indigo', color: Color(0xFF2E1065)),
      ],
    ),
    _MixToneGroup(
      category: _MixHueCategory.purples,
      title: 'Purples • Warm Orchid & Plum',
      undertoneHint: 'Red-violet, lilac & berry-plum undertones',
      swatches: [
        AppSwatch.solid(name: 'Lilac Dew', color: Color(0xFFFAF5FF)),
        AppSwatch.solid(name: 'Orchid Tint', color: Color(0xFFE9D5FF)),
        AppSwatch.solid(name: 'Orchid Pop', color: Color(0xFFC084FC)),
        AppSwatch.solid(name: 'Mulberry', color: Color(0xFF9333EA)),
        AppSwatch.solid(name: 'Royal Plum', color: Color(0xFF6B21A8)),
        AppSwatch.solid(name: 'Aubergine', color: Color(0xFF3B0764)),
      ],
    ),
    _MixToneGroup(
      category: _MixHueCategory.pinks,
      title: 'Pinks • Warm Blush & Rose',
      undertoneHint: 'Peach-pink, sakura & dusty rose tones',
      swatches: [
        AppSwatch.solid(name: 'Pearl Petal', color: Color(0xFFFFF1F2)),
        AppSwatch.solid(name: 'Ballet Blush', color: Color(0xFFFFCBD4)),
        AppSwatch.solid(name: 'Salmon Pink', color: Color(0xFFFF8FA3)),
        AppSwatch.solid(name: 'Garden Rose', color: Color(0xFFF43F5E)),
        AppSwatch.solid(name: 'Muted Mauve', color: Color(0xFFB56576)),
        AppSwatch.solid(name: 'Deep Rosewood', color: Color(0xFF6D2E46)),
      ],
    ),
    _MixToneGroup(
      category: _MixHueCategory.pinks,
      title: 'Pinks • Cool Berry & Fuchsia',
      undertoneHint: 'Blue-pink, bubblegum & electric fuchsia',
      swatches: [
        AppSwatch.solid(name: 'Cotton Candy', color: Color(0xFFFDF2F8)),
        AppSwatch.solid(name: 'Sakura Silk', color: Color(0xFFFBCFE8)),
        AppSwatch.solid(name: 'Bubblegum', color: Color(0xFFF472B6)),
        AppSwatch.solid(name: 'Hot Fuchsia', color: Color(0xFFEC4899)),
        AppSwatch.solid(name: 'Berry Wine', color: Color(0xFFBE185D)),
        AppSwatch.solid(name: 'Plum Noir', color: Color(0xFF500724)),
      ],
    ),
    _MixToneGroup(
      category: _MixHueCategory.earths,
      title: 'Earths • Warm Sand & Caramel',
      undertoneHint: 'Golden, ochre & warm roasted wood tones',
      swatches: [
        AppSwatch.solid(name: 'Oat Cream', color: Color(0xFFFAF3E8)),
        AppSwatch.solid(name: 'Warm Sand', color: Color(0xFFEDD5B1)),
        AppSwatch.solid(name: 'Camel', color: Color(0xFFD4A373)),
        AppSwatch.solid(name: 'Raw Sienna', color: Color(0xFFB07D3C)),
        AppSwatch.solid(name: 'Chestnut', color: Color(0xFF7F4F24)),
        AppSwatch.solid(name: 'Espresso', color: Color(0xFF3D2314)),
      ],
    ),
    _MixToneGroup(
      category: _MixHueCategory.earths,
      title: 'Earths • Cool Taupe & Umber',
      undertoneHint: 'Neutral mushroom, driftwood & cool bark tones',
      swatches: [
        AppSwatch.solid(name: 'Linen Chalk', color: Color(0xFFF5F2EB)),
        AppSwatch.solid(name: 'Warm Greige', color: Color(0xFFD6CCC2)),
        AppSwatch.solid(name: 'Mushroom', color: Color(0xFFB0A396)),
        AppSwatch.solid(name: 'Driftwood', color: Color(0xFF8A7968)),
        AppSwatch.solid(name: 'Sepia Umber', color: Color(0xFF5E503F)),
        AppSwatch.solid(name: 'Dark Bark', color: Color(0xFF2B2118)),
      ],
    ),
    _MixToneGroup(
      category: _MixHueCategory.skin,
      title: 'Skin • Cool & Rosy Undertones',
      undertoneHint: 'Porcelain pink to cool espresso skin shades',
      swatches: [
        AppSwatch.solid(name: 'Alabaster', color: Color(0xFFFFF4F0)),
        AppSwatch.solid(name: 'Porcelain Rose', color: Color(0xFFFDE2DC)),
        AppSwatch.solid(name: 'Rosy Beige', color: Color(0xFFE8B4A2)),
        AppSwatch.solid(name: 'Muted Sienna', color: Color(0xFFBA826B)),
        AppSwatch.solid(name: 'Cool Cocoa', color: Color(0xFF6F463B)),
        AppSwatch.solid(name: 'Deep Cocoa', color: Color(0xFF3A201A)),
      ],
    ),
    _MixToneGroup(
      category: _MixHueCategory.skin,
      title: 'Skin • Warm Golden & Olive Undertones',
      undertoneHint: 'Ivory peach, golden olive & warm ebony shades',
      swatches: [
        AppSwatch.solid(name: 'Warm Ivory', color: Color(0xFFFFF0E0)),
        AppSwatch.solid(name: 'Warm Peach', color: Color(0xFFF3C6A5)),
        AppSwatch.solid(name: 'Golden Olive', color: Color(0xFFE0B28D)),
        AppSwatch.solid(name: 'Caramel Tan', color: Color(0xFFC9936B)),
        AppSwatch.solid(name: 'Warm Bronze', color: Color(0xFF9C6644)),
        AppSwatch.solid(name: 'Ebony Velvet', color: Color(0xFF2D160B)),
      ],
    ),
    _MixToneGroup(
      category: _MixHueCategory.neutrals,
      title: 'Neutrals • Grays, Ink & Metallics',
      undertoneHint: 'Highlights, shadows, stone grays & metallic tones',
      swatches: [
        AppSwatch.solid(name: 'Pure White', color: Color(0xFFFFFFFF)),
        AppSwatch.solid(name: 'Silver Mist', color: Color(0xFFE2E8F0)),
        AppSwatch.solid(name: 'Cool Pewter', color: Color(0xFF94A3B8)),
        AppSwatch.solid(name: 'Slate Gray', color: Color(0xFF475569)),
        AppSwatch.solid(name: 'Champagne Gold', color: Color(0xFFFFD166)),
        AppSwatch.solid(name: 'Rose Gold', color: Color(0xFFE5989B)),
      ],
    ),
  ];

  static const List<Offset> _anchorSlots = [
    Offset(0.32, 0.38),
    Offset(0.66, 0.36),
    Offset(0.49, 0.62),
    Offset(0.28, 0.66),
    Offset(0.70, 0.65),
    Offset(0.50, 0.32),
  ];

  _SourceBank _bank = _SourceBank.studio;
  _MixHueCategory _hueCategory = _MixHueCategory.all;
  final List<_PaintIngredient> _ingredients = [];
  final List<Offset> _swirlPoints = [];
  double _mixProgress = 0.0;
  bool _isDraggingOverDish = false;

  String _toHex(Color c) {
    final rgb = c.toARGB32() & 0xFFFFFF;
    return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }

  void _addDrop(Color color, String name) {
    widget.controller.triggerHaptic();
    setState(() {
      final idx = _ingredients.indexWhere(
        (i) => i.color.toARGB32() == color.toARGB32(),
      );
      if (idx >= 0) {
        _ingredients[idx].count += 1;
      } else {
        final slot = _anchorSlots[_ingredients.length % _anchorSlots.length];
        _ingredients.add(
          _PaintIngredient(
            color: color,
            name: name,
            count: 1,
            anchor: slot,
          ),
        );
      }
      if (_ingredients.length == 1) {
        _mixProgress = 1.0;
      } else {
        _mixProgress = (_mixProgress * 0.45).clamp(0.0, 0.45);
      }
    });
  }

  void _decrementDrop(int index) {
    widget.controller.triggerHaptic();
    setState(() {
      if (_ingredients[index].count > 1) {
        _ingredients[index].count -= 1;
      } else {
        _ingredients.removeAt(index);
      }
      if (_ingredients.isEmpty) {
        _mixProgress = 0.0;
        _swirlPoints.clear();
      } else if (_ingredients.length == 1) {
        _mixProgress = 1.0;
      }
    });
  }

  void _clearDish() {
    widget.controller.triggerHaptic();
    setState(() {
      _ingredients.clear();
      _swirlPoints.clear();
      _mixProgress = 0.0;
    });
  }

  void _handleFingerMixUpdate(DragUpdateDetails details, Size dishSize) {
    if (_ingredients.isEmpty) return;
    final norm = Offset(
      (details.localPosition.dx / dishSize.width).clamp(0.05, 0.95),
      (details.localPosition.dy / dishSize.height).clamp(0.05, 0.95),
    );
    final dist = details.delta.distance;
    setState(() {
      _swirlPoints.add(norm);
      if (_swirlPoints.length > 44) {
        _swirlPoints.removeAt(0);
      }
      _mixProgress = (_mixProgress + dist / 165.0).clamp(0.0, 1.0);
    });
  }

  Future<void> _pickColorIntoBank() async {
    final initial = _ingredients.isNotEmpty
        ? _studioPigmentBlend(_ingredients)
        : widget.controller.selectedSwatch.representativeColor;
    final picked = await widget.onPickCustomColor(initial);
    if (picked != null && mounted) {
      widget.controller.addCustomAppSwatch(picked);
      setState(() {
        _bank = _SourceBank.myColors;
      });
      _addDrop(picked.representativeColor, picked.name);
    }
  }

  Future<void> _pickColorFromStoryInspo(StoryChapterDef chapter) async {
    final picked = await showInspoColorPickerDialog(
      context: context,
      chapter: chapter,
      colors: widget.colors,
    );
    if (picked != null && mounted) {
      widget.controller.addCustomAppSwatch(picked);
      setState(() {
        _bank = _SourceBank.myColors;
      });
      _addDrop(picked.representativeColor, picked.name);
    }
  }

  Future<void> _openAddToPaletteDialog(Color mixedColor) async {
    final ctrl = widget.controller;
    final colors = widget.colors;
    final targets = ctrl.availableTargetPalettes();
    final currentTitle = ctrl.activePalette.title;

    final choice = await showDialog<_MixSaveResult>(
      context: context,
      builder: (_) => _SaveMixedColorDialog(
        mixedColor: mixedColor,
        defaultHex: _toHex(mixedColor),
        currentPaletteTitle: currentTitle,
        targetPalettes: targets,
        colors: colors,
      ),
    );
    if (choice == null || !mounted) return;

    final swatch = AppSwatch.solid(
      name: choice.swatchName,
      color: mixedColor,
    );
    final updatedPalette = ctrl.addMixedSwatchToPalette(
      swatch: swatch,
      targetPaletteTitle: choice.targetPaletteTitle,
      createNewPalette: choice.createNewPalette,
      newPaletteName: choice.newPaletteName,
    );
    ctrl.triggerHaptic();

    if (choice.continuePalette) {
      setState(() {
        _ingredients.clear();
        _swirlPoints.clear();
        _mixProgress = 0.0;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
            content: Text(
              'Added ${swatch.name} to "${updatedPalette.title}" — mix your next color!',
            ),
          ),
        );
      }
    } else {
      widget.onCloseSheetAfterSingleAdd();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
            content: Text(
              'Added ${swatch.name} to "${updatedPalette.title}"!',
            ),
          ),
        );
      }
    }
  }

  List<_MixToneGroup> get _visibleStudioGroups {
    if (_hueCategory == _MixHueCategory.all) return _studioToneGroups;
    return _studioToneGroups
        .where((g) => g.category == _hueCategory)
        .toList(growable: false);
  }

  List<AppSwatch> get _flatCustomOrKitList {
    return switch (_bank) {
      _SourceBank.studio => const [],
      _SourceBank.myColors => widget.controller.customSwatches,
      _SourceBank.activeKit => widget.controller.activePalette.swatches
          .where((s) => s.kind == SwatchKind.solid)
          .toList(),
    };
  }

  Widget _buildPaintTile({
    required AppSwatch swatch,
    required int index,
    required ArtDeskColors colors,
    bool preservePrimaryKey = false,
  }) {
    final c = swatch.representativeColor;
    final dropData = (color: c, name: swatch.name);
    final countInDish = _ingredients
        .where((i) => i.color.toARGB32() == c.toARGB32())
        .fold<int>(0, (sum, i) => sum + i.count);

    final paintCircle = Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: c,
        border: Border.all(
          color: c.computeLuminance() > 0.85 ? colors.border : Colors.white,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: countInDish > 0
          ? Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 4,
                  vertical: 1,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.68),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '×$countInDish',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            )
          : null,
    );

    // LongPressDraggable lets users scroll horizontally/vertically freely without gesture stealing,
    // while tapping drops immediately and long-pressing drags into the mixing dish!
    return LongPressDraggable<_PaintDrop>(
      data: dropData,
      delay: const Duration(milliseconds: 140),
      feedback: Material(
        color: Colors.transparent,
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: c,
            border: Border.all(color: Colors.white, width: 2.5),
            boxShadow: [
              BoxShadow(
                color: c.withValues(alpha: 0.5),
                blurRadius: 12,
              ),
            ],
          ),
        ),
      ),
      childWhenDragging: Opacity(
        opacity: 0.38,
        child: paintCircle,
      ),
      child: GestureDetector(
        key: preservePrimaryKey
            ? ValueKey('mix_source_${swatch.name}_$index')
            : null,
        onTap: () => _addDrop(c, swatch.name),
        child: SizedBox(
          width: 50,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              paintCircle,
              const SizedBox(height: 3),
              Text(
                swatch.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w600,
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = widget.colors;
    final ctrl = widget.controller;
    final storyChapter = StoriesData.chapterForPageId(ctrl.currentPage.id);
    final blendedColor = _studioPigmentBlend(_ingredients);
    final hasMix = _ingredients.isNotEmpty;
    final isBlendedEnough = _ingredients.length == 1 || _mixProgress >= 0.35;
    final mixPct = (_mixProgress * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Source Bank Selector + Inspo + Pick
        Row(
          children: [
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final entry in const [
                      (_SourceBank.studio, 'Color Studio'),
                      (_SourceBank.myColors, 'My Colors'),
                      (_SourceBank.activeKit, 'Kit Colors'),
                    ])
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text(entry.$2),
                          selected: _bank == entry.$1,
                          showCheckmark: false,
                          visualDensity: VisualDensity.compact,
                          selectedColor: colors.accent.withValues(alpha: 0.16),
                          backgroundColor: colors.surfaceMuted,
                          side: BorderSide(
                            color: _bank == entry.$1
                                ? colors.accent
                                : colors.border,
                          ),
                          labelStyle: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: _bank == entry.$1
                                ? colors.accent
                                : colors.textSecondary,
                          ),
                          onSelected: (_) => setState(() => _bank = entry.$1),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 6),
            if (storyChapter != null) ...[
              InkWell(
                key: const ValueKey('btn_mix_pick_from_inspo'),
                onTap: () => _pickColorFromStoryInspo(storyChapter),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  decoration: BoxDecoration(
                    color: colors.surfaceMuted,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: colors.accent),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.image_search_rounded,
                          size: 13, color: colors.accent),
                      const SizedBox(width: 3),
                      Text(
                        'Inspo',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: colors.accent,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 5),
            ],
            InkWell(
              key: const ValueKey('btn_mix_pick_color'),
              onTap: _pickColorIntoBank,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                decoration: BoxDecoration(
                  color: colors.accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: colors.accent),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.colorize_rounded, size: 13, color: colors.accent),
                    const SizedBox(width: 4),
                    Text(
                      'Pick',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: colors.accent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // 2. Interactive Ceramic Mixing Dish (at top so you can drop & mix while browsing all hue groups below!)
        DragTarget<_PaintDrop>(
          key: const ValueKey('mix_dish_drag_target'),
          onWillAcceptWithDetails: (_) {
            setState(() => _isDraggingOverDish = true);
            return true;
          },
          onLeave: (_) => setState(() => _isDraggingOverDish = false),
          onAcceptWithDetails: (details) {
            setState(() => _isDraggingOverDish = false);
            _addDrop(details.data.color, details.data.name);
          },
          builder: (context, candidateData, rejectedData) {
            final highlighted =
                _isDraggingOverDish || candidateData.isNotEmpty;
            return Container(
              height: 122,
              decoration: BoxDecoration(
                color: colors.isDark
                    ? const Color(0xFF1D1D24)
                    : const Color(0xFFFDFBF7),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: highlighted ? colors.accent : colors.border,
                  width: highlighted ? 2.4 : 1.4,
                ),
                boxShadow: [
                  BoxShadow(
                    color: colors.shadow,
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final dishSize = Size(
                    constraints.maxWidth,
                    constraints.maxHeight,
                  );
                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      GestureDetector(
                        key: const ValueKey('mix_dish_gesture'),
                        behavior: HitTestBehavior.opaque,
                        onPanStart: (d) {
                          if (_ingredients.isEmpty) return;
                          final norm = Offset(
                            (d.localPosition.dx / dishSize.width)
                                .clamp(0.05, 0.95),
                            (d.localPosition.dy / dishSize.height)
                                .clamp(0.05, 0.95),
                          );
                          setState(() => _swirlPoints.add(norm));
                        },
                        onPanUpdate: (d) =>
                            _handleFingerMixUpdate(d, dishSize),
                        child: CustomPaint(
                          painter: _MixingDishPainter(
                            ingredients: _ingredients,
                            blendedColor: blendedColor,
                            mixProgress: _mixProgress,
                            swirlPoints: _swirlPoints,
                            isDark: colors.isDark,
                          ),
                        ),
                      ),
                      if (!hasMix)
                        IgnorePointer(
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.water_drop_outlined,
                                    size: 26,
                                    color: colors.textSecondary
                                        .withValues(alpha: 0.65),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    'Tap (or hold & drag) any color below to add drops,\nthen swirl your finger here to mix!',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: colors.textSecondary,
                                      height: 1.35,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      if (hasMix)
                        Positioned(
                          top: 8,
                          left: 10,
                          child: IgnorePointer(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: colors.surface.withValues(alpha: 0.9),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: colors.border),
                              ),
                              child: Text(
                                _ingredients.length == 1
                                    ? 'Tap another color to mix'
                                    : (_mixProgress >= 0.96
                                        ? 'Blended! (${_toHex(blendedColor)})'
                                        : 'Swirl finger to mix • $mixPct%'),
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: _mixProgress >= 0.96
                                      ? colors.accent
                                      : colors.textPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      if (hasMix)
                        Positioned(
                          top: 8,
                          right: 8,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (_ingredients.length > 1 && _mixProgress < 1.0)
                                Padding(
                                  padding: const EdgeInsets.only(right: 6),
                                  child: InkWell(
                                    key: const ValueKey('btn_mix_auto_blend'),
                                    onTap: () {
                                      ctrl.triggerHaptic();
                                      setState(() => _mixProgress = 1.0);
                                    },
                                    borderRadius: BorderRadius.circular(10),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: colors.surface
                                            .withValues(alpha: 0.92),
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(color: colors.accent),
                                      ),
                                      child: Text(
                                        'Blend',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                          color: colors.accent,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              InkWell(
                                key: const ValueKey('btn_mix_clear_dish'),
                                onTap: _clearDish,
                                borderRadius: BorderRadius.circular(10),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: colors.surface
                                        .withValues(alpha: 0.92),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: colors.border),
                                  ),
                                  child: Text(
                                    'Clear',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: colors.textSecondary,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  );
                },
              ),
            );
          },
        ),

        // 3. Dropped Ingredient Pills + Result Card
        if (hasMix) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (int i = 0; i < _ingredients.length; i++)
                Container(
                  padding: const EdgeInsets.fromLTRB(6, 3, 4, 3),
                  decoration: BoxDecoration(
                    color: colors.surfaceMuted,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: colors.border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _ingredients[i].color,
                          border: Border.all(color: colors.border),
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        '${_ingredients[i].name} ×${_ingredients[i].count}',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 4),
                      GestureDetector(
                        onTap: () => _addDrop(
                          _ingredients[i].color,
                          _ingredients[i].name,
                        ),
                        child: Icon(
                          Icons.add_circle_outline_rounded,
                          size: 15,
                          color: colors.accent,
                        ),
                      ),
                      const SizedBox(width: 2),
                      GestureDetector(
                        onTap: () => _decrementDrop(i),
                        child: Icon(
                          Icons.remove_circle_outline_rounded,
                          size: 15,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: colors.surfaceMuted,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: colors.border),
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () {
                    ctrl.selectSwatch(
                      AppSwatch.solid(
                        name: 'Mix ${_toHex(blendedColor)}',
                        color: blendedColor,
                      ),
                    );
                    ctrl.triggerHaptic();
                  },
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: blendedColor,
                      border: Border.all(color: colors.accent, width: 2),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Mixed Result • ${_toHex(blendedColor)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: colors.textPrimary,
                        ),
                      ),
                      Text(
                        'Target: ${ctrl.activePalette.title} (${ctrl.activePalette.swatches.length} colors)',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  key: const ValueKey('btn_add_mixed_to_palette'),
                  onPressed: isBlendedEnough
                      ? () => _openAddToPaletteDialog(blendedColor)
                      : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.accent,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                  ),
                  icon: const Icon(Icons.add_rounded, size: 17),
                  label: const Text(
                    'Add to Palette',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: 10),

        // 4. Easy-Scroll Grouped Color Studio (Categories, Hues, Tones & Undertones)
        if (_bank == _SourceBank.studio) ...[
          SizedBox(
            height: 34,
            child: ListView.separated(
              key: const ValueKey('mix_hue_category_bar'),
              scrollDirection: Axis.horizontal,
              itemCount: _MixHueCategory.values.length,
              separatorBuilder: (_, _) => const SizedBox(width: 6),
              itemBuilder: (_, idx) {
                final cat = _MixHueCategory.values[idx];
                final selected = _hueCategory == cat;
                return ChoiceChip(
                  key: ValueKey('mix_hue_chip_${cat.name}'),
                  label: Text(cat.label),
                  selected: selected,
                  showCheckmark: false,
                  visualDensity: VisualDensity.compact,
                  selectedColor: colors.accent.withValues(alpha: 0.16),
                  backgroundColor: colors.surfaceMuted,
                  side: BorderSide(
                    color: selected ? colors.accent : colors.border,
                  ),
                  labelStyle: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: selected ? colors.accent : colors.textSecondary,
                  ),
                  onSelected: (_) => setState(() => _hueCategory = cat),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          for (final group in _visibleStudioGroups)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              decoration: BoxDecoration(
                color: colors.surfaceMuted,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: colors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    group.title,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: colors.textPrimary,
                    ),
                  ),
                  Text(
                    group.undertoneHint,
                    style: TextStyle(
                      fontSize: 10,
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (int i = 0; i < group.swatches.length; i++)
                        _buildPaintTile(
                          swatch: group.swatches[i],
                          index: i,
                          colors: colors,
                          preservePrimaryKey:
                              group.category == _MixHueCategory.primaries,
                        ),
                    ],
                  ),
                ],
              ),
            ),
        ] else ...[
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: colors.surfaceMuted,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: colors.border),
            ),
            child: _flatCustomOrKitList.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Text(
                      'No solid colors here yet — switch to Color Studio or tap Pick',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11,
                        color: colors.textSecondary,
                      ),
                    ),
                  )
                : Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (int i = 0; i < _flatCustomOrKitList.length; i++)
                        _buildPaintTile(
                          swatch: _flatCustomOrKitList[i],
                          index: i,
                          colors: colors,
                        ),
                    ],
                  ),
          ),
        ],

        // 5. Live Active Palette Preview Strip
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: Text(
                'Building: ${ctrl.activePalette.title}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: colors.textPrimary,
                ),
              ),
            ),
            Text(
              '${ctrl.activePalette.swatches.length} swatches',
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 30,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: ctrl.activePalette.swatches.length,
            separatorBuilder: (_, _) => const SizedBox(width: 6),
            itemBuilder: (_, idx) {
              final sw = ctrl.activePalette.swatches[idx];
              return GestureDetector(
                onTap: () => ctrl.selectSwatch(sw),
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: sw.representativeColor,
                    border: Border.all(color: colors.border),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _MixingDishPainter extends CustomPainter {
  const _MixingDishPainter({
    required this.ingredients,
    required this.blendedColor,
    required this.mixProgress,
    required this.swirlPoints,
    required this.isDark,
  });

  final List<_PaintIngredient> ingredients;
  final Color blendedColor;
  final double mixProgress;
  final List<Offset> swirlPoints;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);

    final wellPaint = Paint()
      ..color = (isDark ? Colors.white : Colors.black).withValues(alpha: 0.04)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    canvas.drawOval(
      Rect.fromCenter(
        center: center,
        width: size.width * 0.86,
        height: size.height * 0.84,
      ),
      wellPaint,
    );

    if (ingredients.isEmpty) return;

    if (mixProgress > 0.08) {
      final poolR = math.min(size.width, size.height) *
          (0.22 + 0.24 * mixProgress);
      final poolPaint = Paint()
        ..color = blendedColor.withValues(alpha: (0.25 + 0.75 * mixProgress))
        ..maskFilter = mixProgress < 0.92
            ? const MaskFilter.blur(BlurStyle.normal, 10)
            : null;
      canvas.drawCircle(center, poolR, poolPaint);
    }

    if (mixProgress < 0.98) {
      final unmixedOpacity = (1.0 - mixProgress * 0.88).clamp(0.0, 1.0);
      for (final ing in ingredients) {
        final start = Offset(
          ing.anchor.dx * size.width,
          ing.anchor.dy * size.height,
        );
        final pos = Offset.lerp(start, center, mixProgress * 0.75)!;
        final radius = (18.0 + (ing.count - 1) * 4.5).clamp(18.0, 34.0);
        final paint = Paint()
          ..color = (Color.lerp(ing.color, blendedColor, mixProgress * 0.6) ??
                  ing.color)
              .withValues(alpha: unmixedOpacity);
        canvas.drawCircle(pos, radius, paint);

        canvas.drawCircle(
          pos.translate(-radius * 0.28, -radius * 0.28),
          radius * 0.22,
          Paint()..color = Colors.white.withValues(alpha: 0.32 * unmixedOpacity),
        );
      }
    }

    if (swirlPoints.length >= 2 && mixProgress < 0.98) {
      for (int i = 1; i < swirlPoints.length; i++) {
        final p1 = Offset(
          swirlPoints[i - 1].dx * size.width,
          swirlPoints[i - 1].dy * size.height,
        );
        final p2 = Offset(
          swirlPoints[i].dx * size.width,
          swirlPoints[i].dy * size.height,
        );
        final swatchColor = ingredients[i % ingredients.length].color;
        final ribbonColor =
            Color.lerp(swatchColor, blendedColor, mixProgress) ?? blendedColor;
        canvas.drawLine(
          p1,
          p2,
          Paint()
            ..color = ribbonColor.withValues(alpha: 0.72)
            ..strokeCap = StrokeCap.round
            ..strokeWidth = 14.0,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _MixingDishPainter oldDelegate) => true;
}

class _MixSaveResult {
  const _MixSaveResult({
    required this.swatchName,
    required this.targetPaletteTitle,
    required this.createNewPalette,
    required this.newPaletteName,
    required this.continuePalette,
  });

  final String swatchName;
  final String targetPaletteTitle;
  final bool createNewPalette;
  final String newPaletteName;
  final bool continuePalette;
}

class _SaveMixedColorDialog extends StatefulWidget {
  const _SaveMixedColorDialog({
    required this.mixedColor,
    required this.defaultHex,
    required this.currentPaletteTitle,
    required this.targetPalettes,
    required this.colors,
  });

  final Color mixedColor;
  final String defaultHex;
  final String currentPaletteTitle;
  final List<SwatchPalette> targetPalettes;
  final ArtDeskColors colors;

  @override
  State<_SaveMixedColorDialog> createState() => _SaveMixedColorDialogState();
}

class _SaveMixedColorDialogState extends State<_SaveMixedColorDialog> {
  late TextEditingController _swatchNameCtrl;
  late TextEditingController _newPaletteCtrl;
  int _mode = 0; // 0 = Current Palette, 1 = Another Palette, 2 = New Palette
  late String _selectedOtherTitle;

  @override
  void initState() {
    super.initState();
    _swatchNameCtrl =
        TextEditingController(text: 'Mix ${widget.defaultHex.substring(1)}');
    _newPaletteCtrl = TextEditingController(text: 'My Mixed Palette');
    final others = widget.targetPalettes
        .where((p) => p.title != widget.currentPaletteTitle)
        .toList();
    _selectedOtherTitle =
        others.isNotEmpty ? others.first.title : 'Custom Studio';
  }

  @override
  void dispose() {
    _swatchNameCtrl.dispose();
    _newPaletteCtrl.dispose();
    super.dispose();
  }

  void _submit(bool continuePalette) {
    final name = _swatchNameCtrl.text.trim().isEmpty
        ? 'Mix ${widget.defaultHex.substring(1)}'
        : _swatchNameCtrl.text.trim();
    Navigator.pop(
      context,
      _MixSaveResult(
        swatchName: name,
        targetPaletteTitle: _mode == 1
            ? _selectedOtherTitle
            : widget.currentPaletteTitle,
        createNewPalette: _mode == 2,
        newPaletteName: _newPaletteCtrl.text.trim(),
        continuePalette: continuePalette,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = widget.colors;
    final otherPalettes = widget.targetPalettes
        .where((p) => p.title != widget.currentPaletteTitle)
        .toList();

    return AlertDialog(
      backgroundColor: colors.surface,
      title: Text(
        'Save Mixed Color',
        style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.w800),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.mixedColor,
                    border: Border.all(color: colors.border, width: 1.5),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _swatchNameCtrl,
                    style: TextStyle(fontSize: 13, color: colors.textPrimary),
                    decoration: InputDecoration(
                      labelText: 'Color Name',
                      isDense: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              'Add to which palette?',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  label: Text('Current: ${widget.currentPaletteTitle}'),
                  selected: _mode == 0,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _mode = 0),
                ),
                ChoiceChip(
                  label: const Text('Another Palette'),
                  selected: _mode == 1,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _mode = 1),
                ),
                ChoiceChip(
                  label: const Text('+ New Palette'),
                  selected: _mode == 2,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _mode = 2),
                ),
              ],
            ),
            if (_mode == 1 && otherPalettes.isNotEmpty) ...[
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: _selectedOtherTitle,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: 'Choose Palette',
                  isDense: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                items: [
                  for (final pal in otherPalettes)
                    DropdownMenuItem(
                      value: pal.title,
                      child: Text(
                        '${pal.title} (${pal.swatches.length})',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _selectedOtherTitle = v);
                },
              ),
            ],
            if (_mode == 2) ...[
              const SizedBox(height: 10),
              TextField(
                controller: _newPaletteCtrl,
                style: TextStyle(fontSize: 13, color: colors.textPrimary),
                decoration: InputDecoration(
                  labelText: 'New Palette Name',
                  isDense: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 14),
            Text(
              'Continue mixing more colors for this palette, or paint with just this color now:',
              style: TextStyle(fontSize: 11.5, color: colors.textSecondary),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        OutlinedButton(
          key: const ValueKey('btn_mix_continue_palette'),
          onPressed: () => _submit(true),
          child: const Text('Continue Palette'),
        ),
        FilledButton(
          key: const ValueKey('btn_mix_single_done'),
          onPressed: () => _submit(false),
          style: FilledButton.styleFrom(backgroundColor: colors.accent),
          child: const Text('Use This Color'),
        ),
      ],
    );
  }
}
