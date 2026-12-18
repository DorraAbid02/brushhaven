import 'package:material_ui/material_ui.dart';

/// Automatic calendar-driven season enum.
enum AppSeason {
  winter(
    label: 'Winter',
    editionLabel: 'Winter Edition',
    primaryAccent: Color(0xFF3B82F6),
    secondaryAccent: Color(0xFF60A5FA),
    softTint: Color(0xFFE0F2FE),
    icon: Icons.ac_unit_rounded,
    featuredPageId: 'sticker_xmas_top_hat_snowman',
    featuredTitle: 'Cozy Snowman & Pines',
    featuredSubtitle: 'Frosted pinewoods, crimson scarf & twinkling winter night',
    ctaLabel: 'Color Winter Special',
    swatchKitName: 'Winter Frost',
  ),
  spring(
    label: 'Spring',
    editionLabel: 'Spring Edition',
    primaryAccent: Color(0xFFEC4899),
    secondaryAccent: Color(0xFF10B981),
    softTint: Color(0xFFFCE7F3),
    icon: Icons.local_florist_rounded,
    featuredPageId: 'sticker_spring_tulip_bunny',
    featuredTitle: 'Sakura Bunny Garden',
    featuredSubtitle: 'Woodland bunny resting beneath blooming cherry blossoms',
    ctaLabel: 'Color Spring Special',
    swatchKitName: 'Spring Blossom',
  ),
  summer(
    label: 'Summer',
    editionLabel: 'Summer Edition',
    primaryAccent: Color(0xFFF59E0B),
    secondaryAccent: Color(0xFF06B6D4),
    softTint: Color(0xFFFEF3C7),
    icon: Icons.wb_sunny_rounded,
    featuredPageId: 'sticker_summer_sunglasses_sun',
    featuredTitle: 'Mediterranean Sun & Shells',
    featuredSubtitle: 'Radiant solstice sun, coastal waves & treasures of the shore',
    ctaLabel: 'Color Summer Special',
    swatchKitName: 'Summer Riviera',
  ),
  fall(
    label: 'Fall',
    editionLabel: 'Autumn Edition',
    primaryAccent: Color(0xFFD97736),
    secondaryAccent: Color(0xFFB45309),
    softTint: Color(0xFFFFEDD5),
    icon: Icons.eco_rounded,
    featuredPageId: 'sticker_fall_scarf_fox',
    featuredTitle: 'Cozy Autumn Fox',
    featuredSubtitle: 'Curled woodland fox, spiced pumpkin & drifting maple leaves',
    ctaLabel: 'Color Autumn Special',
    swatchKitName: 'Autumn Harvest',
  );

  const AppSeason({
    required this.label,
    required this.editionLabel,
    required this.primaryAccent,
    required this.secondaryAccent,
    required this.softTint,
    required this.icon,
    required this.featuredPageId,
    required this.featuredTitle,
    required this.featuredSubtitle,
    required this.ctaLabel,
    required this.swatchKitName,
  });

  final String label;
  final String editionLabel;
  final Color primaryAccent;
  final Color secondaryAccent;
  final Color softTint;
  final IconData icon;
  final String featuredPageId;
  final String featuredTitle;
  final String featuredSubtitle;
  final String ctaLabel;
  final String swatchKitName;

  static AppSeason fromMonth(int month) {
    if (month == 12 || month == 1 || month == 2) return AppSeason.winter;
    if (month >= 3 && month <= 5) return AppSeason.spring;
    if (month >= 6 && month <= 8) return AppSeason.summer;
    return AppSeason.fall;
  }
}

/// Developer-only override (never exposed in the UI). Keep null in production.
const AppSeason? _debugSeasonOverride = null;

/// Provides calendar-driven seasonal atmosphere tokens across all screens.
class SeasonalAtmosphereProvider extends ChangeNotifier {
  SeasonalAtmosphereProvider({DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;

  static const List<String> _monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static AppSeason resolveCurrentSeason([DateTime? now]) {
    if (_debugSeasonOverride != null) return _debugSeasonOverride!;
    final dt = now ?? DateTime.now();
    return AppSeason.fromMonth(dt.month);
  }

  AppSeason get season {
    if (_debugSeasonOverride != null) return _debugSeasonOverride!;
    return AppSeason.fromMonth(_clock().month);
  }

  String get currentMonthName {
    final m = (_clock().month - 1).clamp(0, 11);
    return _monthNames[m];
  }

  String get editionBadgeText => '${season.editionLabel} • $currentMonthName';

  Color get primaryAccent => season.primaryAccent;
  Color get secondaryAccent => season.secondaryAccent;
  Color get softTint => season.softTint;
}
