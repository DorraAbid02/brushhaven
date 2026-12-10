import 'package:material_ui/material_ui.dart';
import 'app_theme.dart';
import 'seasonal_atmosphere.dart';

export 'app_theme.dart';
export 'seasonal_atmosphere.dart';

/// Legacy compatibility alias pointing to [AppThemeColors].
typedef ArtDeskColors = AppThemeColors;

enum PaperTextureKind {
  smooth('Smooth', Color(0xFFFFFFFF)),
  coldPress('Cold-Press', Color(0xFFFAF7F0)),
  canvasGrain('Canvas Grain', Color(0xFFF7F3EA));

  const PaperTextureKind(this.label, this.paperColor);
  final String label;
  final Color paperColor;
}

enum WorkspaceMode {
  easy('Easy'),
  studio('Studio');

  const WorkspaceMode(this.label);
  final String label;
}

enum FinishingEffectKind {
  none('None', Icons.block_rounded),
  goldenHourGlow('Golden Hour Glow', Icons.wb_twilight_rounded),
  softPaperGrain('Soft Paper Grain', Icons.grain_rounded),
  sparkleGlitter('Sparkle / Glitter', Icons.auto_awesome_rounded),
  vintageVignette('Vintage Vignette', Icons.vignette_rounded);

  const FinishingEffectKind(this.label, this.icon);
  final String label;
  final IconData icon;
}

AppThemeColors resolveDeskColors({
  required SurfaceTheme surfaceTheme,
  AppSeason? season,
}) =>
    AppThemeColors.from(
      surfaceTheme: surfaceTheme,
      season: season ?? SeasonalAtmosphereProvider.resolveCurrentSeason(),
    );
