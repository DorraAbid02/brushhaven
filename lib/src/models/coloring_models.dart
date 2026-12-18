import 'dart:typed_data';
import 'dart:ui' as ui show Image;
import 'package:material_ui/material_ui.dart';
import '../engine/flood_fill_engine.dart';

/// Selectable brush tip geometries whose orientation responds to the Angle slider.
enum BrushTipShape {
  round('Round', Icons.circle),
  chisel('Chisel', Icons.horizontal_rule_rounded),
  oval('Oval', Icons.egg_outlined),
  square('Square', Icons.crop_square_rounded),
  calligraphy('Nib', Icons.history_edu_rounded),
  star('Star', Icons.star_rounded);

  const BrushTipShape(this.label, this.icon);
  final String label;
  final IconData icon;
}

/// Top-level brush categories in the bottom toolbox dock.
enum BrushCategory {
  basic('Basic', Icons.auto_fix_normal_rounded),
  markers('Markers', Icons.border_color_rounded),
  crayons('Crayons', Icons.create_rounded),
  pastels('Pastels', Icons.grain_rounded),
  brushes('Brushes', Icons.brush_rounded),
  oil('Oil', Icons.palette_rounded),
  watercolor('Watercolor', Icons.water_drop_rounded),
  sketch('Sketch', Icons.edit_rounded),
  blending('Blending', Icons.blur_linear_rounded),
  effects('Effects', Icons.auto_awesome_rounded),
  textures('Textures', Icons.texture_rounded);

  const BrushCategory(this.label, this.icon);
  final String label;
  final IconData icon;
}

/// Complete toolset across all 9 categories.
enum BrushTool {
  // Basic (5)
  fillBucket(
    category: BrushCategory.basic,
    label: 'Fill Bucket',
    icon: Icons.format_color_fill_rounded,
    isPointTool: true,
  ),
  pen(
    category: BrushCategory.basic,
    label: 'Pen',
    icon: Icons.create_rounded,
  ),
  calligraphyPen(
    category: BrushCategory.basic,
    label: 'Calligraphy',
    icon: Icons.history_edu_rounded,
  ),
  eraser(
    category: BrushCategory.basic,
    label: 'Eraser',
    icon: Icons.cleaning_services_rounded,
  ),
  eyedropper(
    category: BrushCategory.basic,
    label: 'Eyedropper',
    icon: Icons.colorize_rounded,
    isPointTool: true,
  ),

  // Markers (6)
  chiselMarker(
    category: BrushCategory.markers,
    label: 'Chisel Marker',
    icon: Icons.border_color_rounded,
  ),
  alcoholMarker(
    category: BrushCategory.markers,
    label: 'Alcohol Marker',
    icon: Icons.edit_note_rounded,
  ),
  brushPen(
    category: BrushCategory.markers,
    label: 'Brush Pen',
    icon: Icons.draw_rounded,
  ),
  fineLiner(
    category: BrushCategory.markers,
    label: 'Fine Liner',
    icon: Icons.drive_file_rename_outline_rounded,
  ),
  highlighter(
    category: BrushCategory.markers,
    label: 'Highlighter',
    icon: Icons.highlight_rounded,
    isPro: true,
  ),
  paintMarker(
    category: BrushCategory.markers,
    label: 'Paint Marker',
    icon: Icons.format_paint_rounded,
    isPro: true,
  ),

  // Crayons (4)
  waxCrayon(
    category: BrushCategory.crayons,
    label: 'Wax Crayon',
    icon: Icons.create_rounded,
  ),
  jumboCrayon(
    category: BrushCategory.crayons,
    label: 'Jumbo Crayon',
    icon: Icons.edit_rounded,
  ),
  twistCrayon(
    category: BrushCategory.crayons,
    label: 'Twist Crayon',
    icon: Icons.draw_rounded,
    isPro: true,
  ),
  waterCrayon(
    category: BrushCategory.crayons,
    label: 'Neocolor Crayon',
    icon: Icons.water_drop_outlined,
    isPro: true,
  ),

  // Pastels (5)
  softPastel(
    category: BrushCategory.pastels,
    label: 'Soft Pastel',
    icon: Icons.cloud_queue_rounded,
  ),
  oilPastel(
    category: BrushCategory.pastels,
    label: 'Oil Pastel',
    icon: Icons.palette_outlined,
  ),
  chalkStick(
    category: BrushCategory.pastels,
    label: 'Chalk Stick',
    icon: Icons.crop_7_5_rounded,
    isPro: true,
  ),
  pastelScumble(
    category: BrushCategory.pastels,
    label: 'Dry Scumble',
    icon: Icons.grain_rounded,
    isPro: true,
  ),
  velvetPastel(
    category: BrushCategory.pastels,
    label: 'Velvet Pastel',
    icon: Icons.blur_on_rounded,
    isPro: true,
  ),

  // Brushes (6)
  softRound(
    category: BrushCategory.brushes,
    label: 'Soft Round',
    icon: Icons.blur_on_rounded,
  ),
  hardRound(
    category: BrushCategory.brushes,
    label: 'Hard Round',
    icon: Icons.circle,
  ),
  flatShader(
    category: BrushCategory.brushes,
    label: 'Flat Shader',
    icon: Icons.rectangle_rounded,
    isPro: true,
  ),
  airbrush(
    category: BrushCategory.brushes,
    label: 'Airbrush',
    icon: Icons.grain_rounded,
    isPro: true,
  ),
  dryBrush(
    category: BrushCategory.brushes,
    label: 'Dry Brush',
    icon: Icons.brush_rounded,
    isPro: true,
  ),
  inkWash(
    category: BrushCategory.brushes,
    label: 'Ink Wash',
    icon: Icons.waves_rounded,
  ),

  // Oil Brushes (5)
  thickOil(
    category: BrushCategory.oil,
    label: 'Thick Oil',
    icon: Icons.brush_outlined,
  ),
  paletteKnife(
    category: BrushCategory.oil,
    label: 'Palette Knife',
    icon: Icons.carpenter_rounded,
    isPro: true,
  ),
  impasto(
    category: BrushCategory.oil,
    label: 'Impasto',
    icon: Icons.layers_rounded,
    isPro: true,
  ),
  bristleFan(
    category: BrushCategory.oil,
    label: 'Bristle Fan',
    icon: Icons.air_rounded,
    isPro: true,
  ),
  oilGlaze(
    category: BrushCategory.oil,
    label: 'Oil Glaze',
    icon: Icons.opacity_rounded,
    isPro: true,
  ),

  // Watercolor Brushes (5)
  wetWash(
    category: BrushCategory.watercolor,
    label: 'Wet Wash',
    icon: Icons.water_rounded,
  ),
  softBloom(
    category: BrushCategory.watercolor,
    label: 'Soft Bloom',
    icon: Icons.flare_rounded,
    isPro: true,
  ),
  splatter(
    category: BrushCategory.watercolor,
    label: 'Splatter',
    icon: Icons.scatter_plot_rounded,
    isPro: true,
  ),
  watercolorEdge(
    category: BrushCategory.watercolor,
    label: 'Edge Bleed',
    icon: Icons.water_drop_outlined,
    isPro: true,
  ),
  saltTexture(
    category: BrushCategory.watercolor,
    label: 'Salt Grain',
    icon: Icons.auto_fix_high_rounded,
    isPro: true,
  ),

  // Sketch Brushes (5)
  graphitePencil(
    category: BrushCategory.sketch,
    label: 'Graphite Pencil',
    icon: Icons.mode_edit_outline_rounded,
  ),
  charcoal(
    category: BrushCategory.sketch,
    label: 'Charcoal',
    icon: Icons.gesture_rounded,
  ),
  hatching(
    category: BrushCategory.sketch,
    label: 'Hatching',
    icon: Icons.line_style_rounded,
    isPro: true,
  ),
  coloredPencil(
    category: BrushCategory.sketch,
    label: 'Colored Pencil',
    icon: Icons.edit_rounded,
    isPro: true,
  ),
  conteCrayon(
    category: BrushCategory.sketch,
    label: 'Conté Crayon',
    icon: Icons.format_shapes_rounded,
    isPro: true,
  ),

  // Blending Tools (5)
  softBlender(
    category: BrushCategory.blending,
    label: 'Soft Blender',
    icon: Icons.blur_linear_rounded,
  ),
  smudgeFinger(
    category: BrushCategory.blending,
    label: 'Smudge Finger',
    icon: Icons.touch_app_rounded,
  ),
  waterBlender(
    category: BrushCategory.blending,
    label: 'Water Blend',
    icon: Icons.water_drop_rounded,
    isPro: true,
  ),
  colorMixer(
    category: BrushCategory.blending,
    label: 'Color Mixer',
    icon: Icons.blender_rounded,
    isPro: true,
  ),
  glowSoftener(
    category: BrushCategory.blending,
    label: 'Edge Softener',
    icon: Icons.gradient_rounded,
    isPro: true,
  ),

  // Effects (6)
  neonGlow(
    category: BrushCategory.effects,
    label: 'Neon Glow',
    icon: Icons.bolt_rounded,
  ),
  glitter(
    category: BrushCategory.effects,
    label: 'Glitter',
    icon: Icons.star_rounded,
    isPro: true,
  ),
  rainbow(
    category: BrushCategory.effects,
    label: 'Rainbow',
    icon: Icons.looks_rounded,
    isPro: true,
  ),
  sparkleStars(
    category: BrushCategory.effects,
    label: 'Sparkle Stars',
    icon: Icons.auto_awesome_rounded,
    isPro: true,
  ),
  confetti(
    category: BrushCategory.effects,
    label: 'Confetti',
    icon: Icons.celebration_rounded,
    isPro: true,
  ),
  prismShimmer(
    category: BrushCategory.effects,
    label: 'Prism Ribbon',
    icon: Icons.filter_tilt_shift_rounded,
    isPro: true,
  ),

  // Textures (5)
  canvasWeave(
    category: BrushCategory.textures,
    label: 'Canvas Weave',
    icon: Icons.grid_4x4_rounded,
    isPro: true,
  ),
  stipple(
    category: BrushCategory.textures,
    label: 'Stipple',
    icon: Icons.blur_circular_rounded,
    isPro: true,
  ),
  stripes(
    category: BrushCategory.textures,
    label: 'Stripes',
    icon: Icons.view_stream_rounded,
    isPro: true,
  ),
  polkaBrush(
    category: BrushCategory.textures,
    label: 'Polka Dots',
    icon: Icons.workspaces_rounded,
    isPro: true,
  ),
  crosshatchBrush(
    category: BrushCategory.textures,
    label: 'Crosshatch',
    icon: Icons.tag_rounded,
    isPro: true,
  );

  const BrushTool({
    required this.category,
    required this.label,
    required this.icon,
    this.isPointTool = false,
    this.isPro = false,
  });

  final BrushCategory category;
  final String label;
  final IconData icon;
  final bool isPointTool;
  final bool isPro;

  bool get isBlendTool => category == BrushCategory.blending;
  String get purchaseKey => 'brush_$name';

  static List<BrushTool> forCategory(BrushCategory category) =>
      values.where((t) => t.category == category).toList(growable: false);
}

/// Paid creative studio features (€0.25/mo each separately, or all included in €4.00/mo subscription).
enum StudioFeature {
  textures(
    storageKey: 'feature_textures',
    label: 'Textures & Paper Grain',
    subtitle: 'Unlock textured fills, pattern swatches & specialty paper grains.',
    icon: Icons.texture_rounded,
  ),
  gradient(
    storageKey: 'feature_gradient',
    label: 'Gradient Swatches & Fills',
    subtitle: 'Unlock multi-stop gradient color blends & luminous gradient fills.',
    icon: Icons.gradient_rounded,
  ),
  mix(
    storageKey: 'feature_mix',
    label: 'Artist Paint Mixer (Mix)',
    subtitle: 'Unlock interactive pigment swirling, hue groups & custom mixed palettes.',
    icon: Icons.palette_rounded,
  );

  const StudioFeature({
    required this.storageKey,
    required this.label,
    required this.subtitle,
    required this.icon,
  });

  final String storageKey;
  final String label;
  final String subtitle;
  final IconData icon;
  static const String priceLabel = '€0.25/mo';
}

enum SwatchKind { solid, gradient, texture }

enum TexturePatternKind {
  canvasWeave,
  linen,
  polkaDots,
  diagonalStripes,
  crosshatch,
  terrazzo,
}

/// Unified color/gradient/texture swatch used by both Tap-to-Fill and Brushes.
@immutable
class AppSwatch {
  const AppSwatch.solid({
    required this.name,
    required Color color,
  })  : kind = SwatchKind.solid,
        colors = const [],
        stops = null,
        begin = Alignment.topLeft,
        end = Alignment.bottomRight,
        textureKind = null,
        primaryColor = color,
        secondaryColor = color;

  const AppSwatch.gradient({
    required this.name,
    required this.colors,
    this.stops,
    this.begin = Alignment.topLeft,
    this.end = Alignment.bottomRight,
  })  : kind = SwatchKind.gradient,
        textureKind = null,
        primaryColor = Colors.transparent,
        secondaryColor = Colors.transparent;

  const AppSwatch.texture({
    required this.name,
    required TexturePatternKind this.textureKind,
    required Color foreground,
    required Color background,
  })  : kind = SwatchKind.texture,
        colors = const [],
        stops = null,
        begin = Alignment.topLeft,
        end = Alignment.bottomRight,
        primaryColor = foreground,
        secondaryColor = background;

  final String name;
  final SwatchKind kind;
  final List<Color> colors;
  final List<double>? stops;
  final Alignment begin;
  final Alignment end;
  final TexturePatternKind? textureKind;
  final Color primaryColor;
  final Color secondaryColor;

  Color get representativeColor => switch (kind) {
        SwatchKind.solid => primaryColor,
        SwatchKind.gradient => colors.isNotEmpty ? colors.first : Colors.blue,
        SwatchKind.texture => primaryColor,
      };

  Color sampleAt(double t) {
    if (kind == SwatchKind.solid) return primaryColor;
    if (kind == SwatchKind.texture) {
      return t < 0.5 ? primaryColor : secondaryColor;
    }
    if (colors.isEmpty) return Colors.blue;
    if (colors.length == 1) return colors.first;
    final clamped = t.clamp(0.0, 1.0);
    final scaled = clamped * (colors.length - 1);
    final idx = scaled.floor().clamp(0, colors.length - 2);
    final frac = scaled - idx;
    return Color.lerp(colors[idx], colors[idx + 1], frac) ?? colors[idx];
  }

  Gradient? toGradient() {
    if (kind != SwatchKind.gradient || colors.length < 2) return null;
    return LinearGradient(
      colors: colors,
      stops: stops,
      begin: begin,
      end: end,
    );
  }

  /// Returns a darkened (`shift < 0` toward black) or lightened (`shift > 0` toward white) copy of this swatch.
  AppSwatch shadedBy(double shift) {
    if (shift.abs() < 0.01) return this;
    final t = shift.abs().clamp(0.0, 1.0);
    final target = shift < 0 ? Colors.black : Colors.white;
    Color adjust(Color c) => Color.lerp(c, target, t) ?? c;

    final pct = (shift * 100).round();
    final labelSuffix = pct > 0 ? ' (+$pct%)' : ' ($pct%)';

    return switch (kind) {
      SwatchKind.solid => AppSwatch.solid(
          name: '$name$labelSuffix',
          color: adjust(primaryColor),
        ),
      SwatchKind.gradient => AppSwatch.gradient(
          name: '$name$labelSuffix',
          colors: colors.map(adjust).toList(growable: false),
          stops: stops,
          begin: begin,
          end: end,
        ),
      SwatchKind.texture => AppSwatch.texture(
          name: '$name$labelSuffix',
          textureKind: textureKind ?? TexturePatternKind.canvasWeave,
          foreground: adjust(primaryColor),
          background: adjust(secondaryColor),
        ),
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! AppSwatch) return false;
    if (kind != other.kind || name != other.name) return false;
    if (kind == SwatchKind.solid) return primaryColor == other.primaryColor;
    if (kind == SwatchKind.texture) {
      return textureKind == other.textureKind &&
          primaryColor == other.primaryColor &&
          secondaryColor == other.secondaryColor;
    }
    if (colors.length != other.colors.length) return false;
    for (int i = 0; i < colors.length; i++) {
      if (colors[i] != other.colors[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode =>
      Object.hash(kind, name, primaryColor, secondaryColor, textureKind);
}

@immutable
class SwatchPalette {
  const SwatchPalette({
    required this.title,
    required this.swatches,
  });

  final String title;
  final List<AppSwatch> swatches;
}

enum SwatchHubCategory {
  custom('Custom', Icons.tune_rounded),
  plain('Plain', Icons.circle),
  gradient('Gradient', Icons.gradient_rounded),
  texture('Texture', Icons.texture_rounded),
  seasons('Themes / Seasons', Icons.wb_sunny_rounded),
  portrait('Portrait', Icons.face_retouching_natural_rounded),
  nature('Nature & Basics', Icons.landscape_rounded);

  const SwatchHubCategory(this.label, this.icon);
  final String label;
  final IconData icon;
}

enum SymmetryMode {
  off('Off', Icons.grain_rounded),
  mirrorH('Mirror', Icons.flip_rounded),
  mirrorV('Vertical', Icons.swap_vert_rounded),
  quadrant('4-Way', Icons.grid_view_rounded),
  mandala8('Mandala', Icons.filter_vintage_rounded);

  const SymmetryMode(this.label, this.icon);
  final String label;
  final IconData icon;
}

class SymmetryGeometry {
  const SymmetryGeometry._();

  static List<Offset> mirrorPoints(
    Offset p,
    Size canvasSize,
    SymmetryMode mode,
  ) {
    if (mode == SymmetryMode.off) return [p];
    final cx = canvasSize.width * 0.5;
    final cy = canvasSize.height * 0.5;
    final dx = p.dx - cx;
    final dy = p.dy - cy;

    return switch (mode) {
      SymmetryMode.off => [p],
      SymmetryMode.mirrorH => [p, Offset(cx - dx, p.dy)],
      SymmetryMode.mirrorV => [p, Offset(p.dx, cy - dy)],
      SymmetryMode.quadrant => [
          p,
          Offset(cx - dx, p.dy),
          Offset(p.dx, cy - dy),
          Offset(cx - dx, cy - dy),
        ],
      SymmetryMode.mandala8 => [
          p,
          Offset(cx - dx, p.dy),
          Offset(p.dx, cy - dy),
          Offset(cx - dx, cy - dy),
          Offset(cx + dy, cy + dx),
          Offset(cx - dy, cy + dx),
          Offset(cx + dy, cy - dx),
          Offset(cx - dy, cy - dx),
        ],
    };
  }

  /// Expands one stroke into its symmetrical branches (index 0 is the primary stroke).
  static List<List<Offset>> expandPoints(
    List<Offset> points,
    Size canvasSize,
    SymmetryMode mode,
  ) {
    if (mode == SymmetryMode.off || points.isEmpty) return [points];
    final firstSet = mirrorPoints(points.first, canvasSize, mode);
    final branchCount = firstSet.length;
    final branches = List<List<Offset>>.generate(branchCount, (_) => <Offset>[]);
    for (final pt in points) {
      final transformed = mirrorPoints(pt, canvasSize, mode);
      for (int i = 0; i < branchCount; i++) {
        branches[i].add(transformed[i]);
      }
    }
    return branches;
  }
}

class StrokeData {
  StrokeData({
    required this.tool,
    required this.swatch,
    required this.size,
    required this.opacity,
    required this.seed,
    this.tipShape = BrushTipShape.round,
    this.angleDeg = 35.0,
    this.symmetryMode = SymmetryMode.off,
    this.clipMask,
    this.symmetryClipMasks = const [],
    this.blendSourcePixels,
    this.blendWidth = 1024,
    this.blendHeight = 1280,
    this.paperColor = Colors.white,
    List<Offset>? points,
  }) : points = points ?? <Offset>[];

  final BrushTool tool;
  final AppSwatch swatch;
  final double size;
  final double opacity;
  final int seed;
  final BrushTipShape tipShape;
  final double angleDeg;
  final SymmetryMode symmetryMode;
  FloodFillResult? clipMask;
  List<FloodFillResult?> symmetryClipMasks;
  final Uint8List? blendSourcePixels;
  final int blendWidth;
  final int blendHeight;
  final Color paperColor;
  final List<Offset> points;

  StrokeData copyWithPoints(
    List<Offset> branchPoints, {
    FloodFillResult? overrideMask,
  }) =>
      StrokeData(
        tool: tool,
        swatch: swatch,
        size: size,
        opacity: opacity,
        seed: seed,
        tipShape: tipShape,
        angleDeg: angleDeg,
        symmetryMode: SymmetryMode.off,
        clipMask: overrideMask,
        blendSourcePixels: blendSourcePixels,
        blendWidth: blendWidth,
        blendHeight: blendHeight,
        paperColor: paperColor,
        points: branchPoints,
      );
}

/// Selectable physical & digital paper formats when launching Open Canvas Studio.
enum CanvasPreset {
  openCanvas('Open Canvas', '4:5 Studio', Size(1024, 1280), Icons.crop_portrait_rounded),
  a4('A4', 'Portrait Paper', Size(1024, 1448), Icons.description_rounded),
  a3('A3', 'Large Poster', Size(1080, 1528), Icons.art_track_rounded),
  postcard('Postcard', '3:2 Landscape', Size(1350, 900), Icons.markunread_mailbox_rounded),
  square('Square', '1:1 Card', Size(1080, 1080), Icons.crop_square_rounded);

  const CanvasPreset(this.label, this.subtitle, this.logicalSize, this.icon);
  final String label;
  final String subtitle;
  final Size logicalSize;
  final IconData icon;
}

/// Interactive die-cut sticker stamped onto an Open Canvas (movable, scalable, rotatable, clipped to canvas).
class PlacedSticker {
  PlacedSticker({
    required this.id,
    required this.assetPath,
    required this.label,
    required this.position,
    required this.size,
    required this.angleDeg,
    this.image,
  });

  final String id;
  final String assetPath;
  final String label;
  final Offset position;
  final double size;
  final double angleDeg;
  final dynamic image; // ui.Image stored dynamically to keep pure model imports light

  bool get isCardAsset => assetPath.startsWith('assets/cards/');

  /// Preserves natural image aspect ratio so portrait cards render unstretched alongside square stickers.
  Size get logicalDimensions {
    final img = image;
    if (img is ui.Image && img.width > 0 && img.height > 0) {
      final aspect = img.width / img.height;
      return aspect >= 1.0
          ? Size(size, size / aspect)
          : Size(size * aspect, size);
    }
    return Size.square(size);
  }

  PlacedSticker copyWith({
    Offset? position,
    double? size,
    double? angleDeg,
  }) =>
      PlacedSticker(
        id: id,
        assetPath: assetPath,
        label: label,
        position: position ?? this.position,
        size: size ?? this.size,
        angleDeg: angleDeg ?? this.angleDeg,
        image: image,
      );
}
