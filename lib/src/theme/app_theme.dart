import 'package:material_ui/material_ui.dart';
import 'seasonal_atmosphere.dart';

enum SurfaceTheme {
  atelierLight(
    'Atelier Light',
    'Crisp Porcelain',
    Icons.wb_sunny_outlined,
  ),
  obsidianPro(
    'Obsidian Pro',
    'Artist Dark Mode',
    Icons.dark_mode_rounded,
  ),
  softSilk(
    'Soft Silk',
    'Warm Editorial',
    Icons.auto_stories_rounded,
  );

  const SurfaceTheme(this.label, this.subtitle, this.icon);
  final String label;
  final String subtitle;
  final IconData icon;

  SurfaceTheme get next =>
      SurfaceTheme.values[(index + 1) % SurfaceTheme.values.length];

  bool get isDark => this == SurfaceTheme.obsidianPro;
}

/// Unified color palette consumed by every screen, dock, sheet, and control.
@immutable
class AppThemeColors {
  const AppThemeColors({
    required this.surfaceTheme,
    required this.season,
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    required this.accent,
    required this.secondaryAccent,
    required this.softTint,
  });

  factory AppThemeColors.from({
    required SurfaceTheme surfaceTheme,
    required AppSeason season,
  }) {
    final accent = season.primaryAccent;
    final secondaryAccent = season.secondaryAccent;
    final softTint = season.softTint;

    switch (surfaceTheme) {
      case SurfaceTheme.atelierLight:
        return AppThemeColors(
          surfaceTheme: surfaceTheme,
          season: season,
          background: const Color(0xFFFAFAFB),
          surface: const Color(0xFFFFFFFF),
          surfaceMuted: const Color(0xFFF3F4F6),
          textPrimary: const Color(0xFF18181B),
          textSecondary: const Color(0xFF71717A),
          border: const Color(0xFFE4E4E7),
          accent: accent,
          secondaryAccent: secondaryAccent,
          softTint: softTint,
        );
      case SurfaceTheme.obsidianPro:
        return AppThemeColors(
          surfaceTheme: surfaceTheme,
          season: season,
          background: const Color(0xFF111114),
          surface: const Color(0xFF1C1C21),
          surfaceMuted: const Color(0xFF25252D),
          textPrimary: const Color(0xFFF4F4F6),
          textSecondary: const Color(0xFFA1A1AA),
          border: const Color(0xFF2C2C35),
          accent: accent,
          secondaryAccent: secondaryAccent,
          softTint: accent.withValues(alpha: 0.16),
        );
      case SurfaceTheme.softSilk:
        return AppThemeColors(
          surfaceTheme: surfaceTheme,
          season: season,
          background: const Color(0xFFF7F4EF),
          surface: const Color(0xFFFFFDF9),
          surfaceMuted: const Color(0xFFEFEAE1),
          textPrimary: const Color(0xFF262320),
          textSecondary: const Color(0xFF756E65),
          border: const Color(0xFFE6DFD5),
          accent: accent,
          secondaryAccent: secondaryAccent,
          softTint: softTint,
        );
    }
  }

  final SurfaceTheme surfaceTheme;
  final AppSeason season;
  final Color background;
  final Color surface;
  final Color surfaceMuted;
  final Color textPrimary;
  final Color textSecondary;
  final Color border;
  final Color accent;
  final Color secondaryAccent;
  final Color softTint;

  bool get isDark => surfaceTheme.isDark;

  Color get shadow => Colors.black.withValues(alpha: isDark ? 0.42 : 0.06);
}

/// Shared controller coordinating the active surface theme + automatic calendar season.
class AppThemeController extends ChangeNotifier {
  AppThemeController({
    required this.atmosphere,
    SurfaceTheme initialSurface = SurfaceTheme.obsidianPro,
  }) : _surfaceTheme = initialSurface;

  final SeasonalAtmosphereProvider atmosphere;
  SurfaceTheme _surfaceTheme;

  SurfaceTheme get surfaceTheme => _surfaceTheme;
  AppSeason get season => atmosphere.season;
  AppThemeColors get colors => AppThemeColors.from(
        surfaceTheme: _surfaceTheme,
        season: atmosphere.season,
      );

  void setSurfaceTheme(SurfaceTheme next) {
    if (_surfaceTheme == next) return;
    _surfaceTheme = next;
    notifyListeners();
  }

  SurfaceTheme cycleSurfaceTheme() {
    final next = _surfaceTheme.next;
    _surfaceTheme = next;
    notifyListeners();
    return next;
  }

  ThemeData buildThemeData(SurfaceTheme targetSurface) {
    final c = AppThemeColors.from(
      surfaceTheme: targetSurface,
      season: atmosphere.season,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: c.isDark ? Brightness.dark : Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: c.accent,
        brightness: c.isDark ? Brightness.dark : Brightness.light,
        surface: c.surface,
      ),
      scaffoldBackgroundColor: c.background,
      cardColor: c.surface,
      dividerColor: c.border,
      dialogTheme: DialogThemeData(backgroundColor: c.surface),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
        },
      ),
      textTheme: const TextTheme(
        titleLarge: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.3),
        titleMedium: TextStyle(fontWeight: FontWeight.w700, letterSpacing: -0.1),
      ),
    );
  }
}
