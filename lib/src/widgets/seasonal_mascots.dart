import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../l10n/app_strings.dart';
import '../theme/app_theme.dart';
import '../theme/seasonal_atmosphere.dart';

/// Custom vector-illustrated hero banner card showcasing the active calendar season mascot.
class SeasonalMascotHeroCard extends StatelessWidget {
  const SeasonalMascotHeroCard({
    super.key,
    required this.atmosphere,
    required this.colors,
    required this.onStartFeatured,
    this.isProUnlocked = false,
    this.onUnlockPro,
  });

  final SeasonalAtmosphereProvider atmosphere;
  final AppThemeColors colors;
  final VoidCallback onStartFeatured;
  final bool isProUnlocked;
  final VoidCallback? onUnlockPro;

  @override
  Widget build(BuildContext context) {
    final season = atmosphere.season;
    final bannerBg = switch (season) {
      AppSeason.winter => colors.isDark
          ? const [Color(0xFF0F172A), Color(0xFF1E293B), Color(0xFF172554)]
          : const [Color(0xFFE0F2FE), Color(0xFFF5F3FF), Color(0xFFECFEFF)],
      AppSeason.spring => colors.isDark
          ? const [Color(0xFF500724), Color(0xFF1F2937), Color(0xFF064E3B)]
          : const [Color(0xFFFDF2F8), Color(0xFFFFFBEB), Color(0xFFECFDF5)],
      AppSeason.summer => colors.isDark
          ? const [Color(0xFF451A03), Color(0xFF1E293B), Color(0xFF083344)]
          : const [Color(0xFFFEF3C7), Color(0xFFFFF7ED), Color(0xFFE0F7FA)],
      AppSeason.fall => colors.isDark
          ? const [Color(0xFF431407), Color(0xFF292524), Color(0xFF1C1917)]
          : const [Color(0xFFFFEDD5), Color(0xFFFEF3C7), Color(0xFFFAF5FF)],
    };

    return Container(
      key: ValueKey('seasonal_hero_${season.name}'),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: bannerBg,
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: season.primaryAccent
              .withValues(alpha: colors.isDark ? 0.34 : 0.22),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: colors.shadow,
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(27),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _HeroBackdropPainter(
                  season: season,
                  accent: season.primaryAccent,
                  isDark: colors.isDark,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Editorial Hero Header + Snowman / Mascot Illustration
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: season.primaryAccent.withValues(
                                  alpha: colors.isDark ? 0.24 : 0.13,
                                ),
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.auto_awesome_rounded,
                                    size: 11.5,
                                    color: season.primaryAccent,
                                  ),
                                  const SizedBox(width: 5),
                                  Flexible(
                                    child: Text(
                                      season == AppSeason.winter
                                          ? AppStrings.current.heroWhatsNewTitle
                                          : season.editionLabel,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        color: season.primaryAccent,
                                        letterSpacing: 0.1,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              season.featuredTitle,
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w900,
                                color: colors.textPrimary,
                                height: 1.1,
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              season == AppSeason.winter
                                  ? 'Holiday story packs, printable cards & chat stickers for calm, joyful art.'
                                  : season.featuredSubtitle,
                              style: TextStyle(
                                fontSize: 11.4,
                                color: colors.textSecondary,
                                height: 1.28,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 96,
                        height: 100,
                        child: Stack(
                          clipBehavior: Clip.none,
                          alignment: Alignment.center,
                          children: [
                            Container(
                              width: 92,
                              height: 92,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [
                                    season.primaryAccent.withValues(
                                      alpha: colors.isDark ? 0.34 : 0.24,
                                    ),
                                    Colors.white.withValues(
                                      alpha: colors.isDark ? 0.08 : 0.72,
                                    ),
                                    season.primaryAccent.withValues(alpha: 0.0),
                                  ],
                                ),
                              ),
                            ),
                            if (season == AppSeason.winter) ...[
                              Image.asset(
                                'assets/stickers/christmas_colored/snowman.png',
                                fit: BoxFit.contain,
                                cacheWidth: 360,
                                filterQuality: FilterQuality.medium,
                              ),
                              Positioned(
                                right: -2,
                                bottom: 2,
                                child: Transform.rotate(
                                  angle: 0.16,
                                  child: Image.asset(
                                    'assets/stickers/christmas_colored/jingle_bell.png',
                                    width: 28,
                                    height: 28,
                                    cacheWidth: 100,
                                  ),
                                ),
                              ),
                            ] else
                              CustomPaint(
                                size: const Size(92, 92),
                                painter: _SeasonalMascotPainter(season: season),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  if (season == AppSeason.winter) ...[
                    const SizedBox(height: 9),
                    Container(
                      height: 1,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            season.primaryAccent.withValues(alpha: 0.28),
                            season.primaryAccent.withValues(alpha: 0.04),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    _HeroBulletRow(
                      icon: Icons.auto_stories_rounded,
                      color: const Color(0xFFD62839),
                      lead: AppStrings.current.heroChristmasStoryLead,
                      body: AppStrings.current.heroChristmasStoryBody,
                      textColor: colors.textPrimary,
                      mutedColor: colors.textSecondary,
                      isDark: colors.isDark,
                    ),
                    const SizedBox(height: 5),
                    _HeroBulletRow(
                      icon: Icons.card_giftcard_rounded,
                      color: const Color(0xFF059669),
                      lead: AppStrings.current.heroChristmasCardsLead,
                      body: AppStrings.current.heroChristmasCardsBody,
                      textColor: colors.textPrimary,
                      mutedColor: colors.textSecondary,
                      isDark: colors.isDark,
                    ),
                    const SizedBox(height: 5),
                    _HeroBulletRow(
                      icon: Icons.sticky_note_2_rounded,
                      color: season.primaryAccent,
                      lead: AppStrings.current.heroChristmasStickersLead,
                      body: AppStrings.current.heroChristmasStickersBody,
                      textColor: colors.textPrimary,
                      mutedColor: colors.textSecondary,
                      isDark: colors.isDark,
                    ),
                    const SizedBox(height: 5),
                    _HeroBulletRow(
                      icon: Icons.workspace_premium_rounded,
                      color: const Color(0xFFD97706),
                      lead: AppStrings.current.heroUnlockWayLead,
                      body: AppStrings.current.heroUnlockWayBody,
                      textColor: colors.textPrimary,
                      mutedColor: colors.textSecondary,
                      isDark: colors.isDark,
                    ),
                  ],

                  const SizedBox(height: 11),
                  Row(
                    children: [
                      Expanded(
                        child: Material(
                          color: season.primaryAccent,
                          elevation: 2,
                          shadowColor:
                              season.primaryAccent.withValues(alpha: 0.40),
                          borderRadius: BorderRadius.circular(14),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            key: const ValueKey('btn_try_separate_tools'),
                            onTap: onStartFeatured,
                            child: SizedBox(
                              height: 44,
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 10),
                                child: Center(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.shopping_bag_rounded,
                                          size: 16,
                                          color: Colors.white,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          AppStrings
                                              .current.heroBtnPurchaseTools,
                                          maxLines: 1,
                                          softWrap: false,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (isProUnlocked || onUnlockPro != null) ...[
                        const SizedBox(width: 10),
                        Expanded(
                          child: Material(
                            color: isProUnlocked
                                ? const Color(0xFF059669)
                                : (colors.isDark
                                    ? Colors.white
                                    : const Color(0xFF0F172A)),
                            borderRadius: BorderRadius.circular(14),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              key: const ValueKey('btn_hero_get_pro'),
                              onTap: isProUnlocked ? null : onUnlockPro,
                              child: SizedBox(
                                height: 44,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                  ),
                                  child: Center(
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            isProUnlocked
                                                ? Icons.verified_rounded
                                                : Icons
                                                    .workspace_premium_rounded,
                                            size: 16,
                                            color: isProUnlocked
                                                ? Colors.white
                                                : (colors.isDark
                                                    ? const Color(0xFF0F172A)
                                                    : const Color(0xFFFBBF24)),
                                          ),
                                          const SizedBox(width: 5),
                                          Text(
                                            isProUnlocked
                                                ? AppStrings
                                                    .current.heroBtnProActive
                                                : AppStrings
                                                    .current.heroBtnGetPro,
                                            maxLines: 1,
                                            softWrap: false,
                                            style: TextStyle(
                                              color: isProUnlocked
                                                  ? Colors.white
                                                  : (colors.isDark
                                                      ? const Color(0xFF0F172A)
                                                      : Colors.white),
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroBulletRow extends StatelessWidget {
  const _HeroBulletRow({
    required this.icon,
    required this.color,
    required this.lead,
    required this.body,
    required this.textColor,
    required this.mutedColor,
    required this.isDark,
  });

  final IconData icon;
  final Color color;
  final String lead;
  final String body;
  final Color textColor;
  final Color mutedColor;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: color.withValues(alpha: isDark ? 0.24 : 0.14),
            borderRadius: BorderRadius.circular(7),
          ),
          alignment: Alignment.center,
          child: Icon(icon, size: 13.5, color: color),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 1.5),
            child: RichText(
              text: TextSpan(
                style: TextStyle(
                  fontSize: 10.8,
                  height: 1.28,
                  color: mutedColor,
                ),
                children: [
                  TextSpan(
                    text: lead,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: textColor,
                    ),
                  ),
                  TextSpan(text: body),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _HeroBackdropPainter extends CustomPainter {
  const _HeroBackdropPainter({
    required this.season,
    required this.accent,
    required this.isDark,
  });

  final AppSeason season;
  final Color accent;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    // Flowing artistic gouache brush ribbon across the upper right
    final brushPaint = Paint()
      ..color = accent.withValues(alpha: isDark ? 0.13 : 0.08)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 34;

    final ribbon = Path()
      ..moveTo(size.width * 0.42, -14)
      ..cubicTo(
        size.width * 0.65,
        size.height * 0.24,
        size.width * 0.88,
        size.height * 0.08,
        size.width + 24,
        size.height * 0.44,
      );
    canvas.drawPath(ribbon, brushPaint);

    // Secondary soft pigment wash orb bottom-left
    canvas.drawCircle(
      Offset(-14, size.height * 0.72),
      84,
      Paint()
        ..color = (season == AppSeason.winter
                ? const Color(0xFFEC4899)
                : accent)
            .withValues(alpha: isDark ? 0.08 : 0.05),
    );

    // Delicate studio confetti / frost sparkles
    final dotPaint = Paint()
      ..color = Colors.white.withValues(alpha: isDark ? 0.16 : 0.65);
    for (final pt in [
      Offset(size.width * 0.16, size.height * 0.22),
      Offset(size.width * 0.56, size.height * 0.16),
      Offset(size.width * 0.88, size.height * 0.12),
      Offset(size.width * 0.92, size.height * 0.58),
    ]) {
      canvas.drawCircle(pt, 3.2, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _HeroBackdropPainter oldDelegate) =>
      oldDelegate.season != season ||
      oldDelegate.accent != accent ||
      oldDelegate.isDark != isDark;
}

class _SeasonalMascotPainter extends CustomPainter {
  const _SeasonalMascotPainter({required this.season});
  final AppSeason season;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    final scale = math.min(size.width / 130, size.height / 145);
    canvas.translate(
      (size.width - 130 * scale) / 2,
      (size.height - 145 * scale) / 2,
    );
    canvas.scale(scale, scale);

    switch (season) {
      case AppSeason.winter:
        _paintWinterSnowmanScene(canvas);
        break;
      case AppSeason.spring:
        _paintSpringSakuraBunny(canvas);
        break;
      case AppSeason.summer:
        _paintSummerSunAndStarfish(canvas);
        break;
      case AppSeason.fall:
        _paintFallFoxAndPumpkin(canvas);
        break;
    }

    canvas.restore();
  }

  void _paintWinterSnowmanScene(Canvas canvas) {
    // Ground snowdrift
    canvas.drawOval(
      const Rect.fromLTWH(4, 114, 122, 28),
      Paint()..color = const Color(0xFFBFDBFE).withValues(alpha: 0.7),
    );

    // Frosted Pine Trees behind snowman
    void paintPine(double cx, double topY, double h, Color color) {
      final tree = Path()
        ..moveTo(cx, topY)
        ..lineTo(cx + h * 0.42, topY + h * 0.55)
        ..lineTo(cx + h * 0.16, topY + h * 0.55)
        ..lineTo(cx + h * 0.52, topY + h)
        ..lineTo(cx - h * 0.52, topY + h)
        ..lineTo(cx - h * 0.16, topY + h * 0.55)
        ..lineTo(cx - h * 0.42, topY + h * 0.55)
        ..close();
      canvas.drawPath(tree, Paint()..color = color);
      // Frost cap on tip
      final frost = Path()
        ..moveTo(cx, topY)
        ..lineTo(cx + h * 0.18, topY + h * 0.24)
        ..quadraticBezierTo(cx, topY + h * 0.29, cx - h * 0.18, topY + h * 0.24)
        ..close();
      canvas.drawPath(frost, Paint()..color = Colors.white.withValues(alpha: 0.9));
    }

    paintPine(24, 48, 70, const Color(0xFF1D4ED8).withValues(alpha: 0.35));
    paintPine(106, 56, 62, const Color(0xFF2563EB).withValues(alpha: 0.3));

    final snowStroke = Paint()
      ..color = const Color(0xFF60A5FA)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    // Snowman body + head
    const bottomCenter = Offset(66, 102);
    const midCenter = Offset(66, 70);
    const headCenter = Offset(66, 44);

    canvas.drawCircle(bottomCenter, 24, Paint()..color = Colors.white);
    canvas.drawCircle(bottomCenter, 24, snowStroke);

    canvas.drawCircle(midCenter, 18, Paint()..color = Colors.white);
    canvas.drawCircle(midCenter, 18, snowStroke);

    // Twig arms
    final twig = Paint()
      ..color = const Color(0xFF78350F)
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(50, 68), const Offset(30, 56), twig);
    canvas.drawLine(const Offset(36, 60), const Offset(32, 51), twig);
    canvas.drawLine(const Offset(82, 68), const Offset(101, 55), twig);
    canvas.drawLine(const Offset(95, 59), const Offset(99, 50), twig);

    canvas.drawCircle(headCenter, 14, Paint()..color = Colors.white);
    canvas.drawCircle(headCenter, 14, snowStroke);

    // Crimson Scarf with flowing tails
    final scarf = Paint()..color = const Color(0xFFDC2626);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(51, 54, 30, 8),
        const Radius.circular(4),
      ),
      scarf,
    );
    final tail = Path()
      ..moveTo(70, 60)
      ..lineTo(80, 77)
      ..lineTo(72, 79)
      ..lineTo(64, 61)
      ..close();
    canvas.drawPath(tail, scarf);
    // Scarf white stripe
    canvas.drawLine(
      const Offset(55, 58),
      const Offset(77, 58),
      Paint()
        ..color = const Color(0xFFFEE2E2)
        ..strokeWidth = 1.6,
    );

    // Charcoal Top Hat
    final hat = Paint()..color = const Color(0xFF1E293B);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(47, 29, 38, 5),
        const Radius.circular(2.5),
      ),
      hat,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(54, 12, 24, 18),
        const Radius.circular(4),
      ),
      hat,
    );
    canvas.drawRect(const Rect.fromLTWH(54, 25, 24, 4), scarf);

    // Eyes, Carrot Nose & Coal Buttons
    final coal = Paint()..color = const Color(0xFF0F172A);
    canvas.drawCircle(const Offset(61, 41), 1.8, coal);
    canvas.drawCircle(const Offset(71, 41), 1.8, coal);
    final carrot = Path()
      ..moveTo(66, 44)
      ..lineTo(76, 46.5)
      ..lineTo(66, 48.5)
      ..close();
    canvas.drawPath(carrot, Paint()..color = const Color(0xFFF97316));
    canvas.drawCircle(const Offset(66, 70), 2.1, coal);
    canvas.drawCircle(const Offset(66, 78), 2.1, coal);
    canvas.drawCircle(const Offset(66, 98), 2.1, coal);
  }

  void _paintSpringSakuraBunny(Canvas canvas) {
    // Meadow mound
    canvas.drawOval(
      const Rect.fromLTWH(10, 110, 110, 26),
      Paint()..color = const Color(0xFF10B981).withValues(alpha: 0.28),
    );

    // Blooming Sakura branch overhead
    final branch = Paint()
      ..color = const Color(0xFF78350F)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawPath(
      Path()
        ..moveTo(10, 24)
        ..quadraticBezierTo(58, 14, 115, 34),
      branch,
    );
    for (final c in const [
      Offset(28, 22),
      Offset(54, 18),
      Offset(84, 22),
      Offset(105, 32),
    ]) {
      for (var i = 0; i < 5; i++) {
        final a = i * math.pi * 2 / 5;
        canvas.drawCircle(
          Offset(c.dx + math.cos(a) * 5.5, c.dy + math.sin(a) * 5.5),
          4.5,
          Paint()..color = const Color(0xFFF472B6),
        );
      }
      canvas.drawCircle(c, 2.6, Paint()..color = const Color(0xFFFDE047));
    }

    // Woodland Bunny
    final fur = Paint()..color = const Color(0xFFFFFBF7);
    final innerEar = Paint()..color = const Color(0xFFFBCFE8);
    final outline = Paint()
      ..color = const Color(0xFFDB2777).withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;

    // Ears
    canvas.drawOval(const Rect.fromLTWH(49, 34, 11, 28), fur);
    canvas.drawOval(const Rect.fromLTWH(51.5, 39, 6, 18), innerEar);
    canvas.drawOval(const Rect.fromLTWH(68, 34, 11, 28), fur);
    canvas.drawOval(const Rect.fromLTWH(70.5, 39, 6, 18), innerEar);

    // Body + Tail + Head
    canvas.drawCircle(const Offset(88, 108), 8, fur);
    canvas.drawOval(const Rect.fromLTWH(44, 78, 42, 42), fur);
    canvas.drawOval(const Rect.fromLTWH(44, 78, 42, 42), outline);
    canvas.drawCircle(const Offset(64, 69), 18, fur);
    canvas.drawCircle(const Offset(64, 69), 18, outline);

    // Face
    final dark = Paint()..color = const Color(0xFF1F2937);
    canvas.drawCircle(const Offset(58, 67), 2.1, dark);
    canvas.drawCircle(const Offset(70, 67), 2.1, dark);
    canvas.drawCircle(
      const Offset(64, 72),
      2.6,
      Paint()..color = const Color(0xFFEC4899),
    );
  }

  void _paintSummerSunAndStarfish(Canvas canvas) {
    // Sun rays + glowing orb
    const sunCenter = Offset(72, 44);
    final rayPaint = Paint()
      ..color = const Color(0xFFF59E0B)
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 10; i++) {
      final a = i * math.pi * 2 / 10;
      canvas.drawLine(
        Offset(sunCenter.dx + math.cos(a) * 24, sunCenter.dy + math.sin(a) * 24),
        Offset(sunCenter.dx + math.cos(a) * 32, sunCenter.dy + math.sin(a) * 32),
        rayPaint,
      );
    }
    canvas.drawCircle(
      sunCenter,
      20,
      Paint()..color = const Color(0xFFFBBF24),
    );

    // Turquoise Waves
    final wave1 = Path()
      ..moveTo(6, 95)
      ..quadraticBezierTo(34, 80, 64, 94)
      ..quadraticBezierTo(94, 108, 124, 90)
      ..lineTo(124, 132)
      ..lineTo(6, 132)
      ..close();
    canvas.drawPath(wave1, Paint()..color = const Color(0xFF06B6D4));

    final sand = Path()
      ..moveTo(6, 114)
      ..quadraticBezierTo(65, 102, 124, 116)
      ..lineTo(124, 134)
      ..lineTo(6, 134)
      ..close();
    canvas.drawPath(sand, Paint()..color = const Color(0xFFFDE68A));

    // Cute Coral Starfish
    const sc = Offset(82, 116);
    final star = Path();
    for (var i = 0; i < 10; i++) {
      final r = i.isEven ? 16.0 : 7.0;
      final a = -math.pi / 2 + i * math.pi / 5;
      final pt = Offset(sc.dx + math.cos(a) * r, sc.dy + math.sin(a) * r);
      if (i == 0) {
        star.moveTo(pt.dx, pt.dy);
      } else {
        star.lineTo(pt.dx, pt.dy);
      }
    }
    star.close();
    canvas.drawPath(star, Paint()..color = const Color(0xFFF97316));
  }

  void _paintFallFoxAndPumpkin(Canvas canvas) {
    // Leaf pile base
    canvas.drawOval(
      const Rect.fromLTWH(8, 110, 114, 24),
      Paint()..color = const Color(0xFFD97736).withValues(alpha: 0.25),
    );

    // Ribbed Pumpkin on right
    final pumpkin = Paint()..color = const Color(0xFFEA580C);
    canvas.drawOval(const Rect.fromLTWH(78, 86, 36, 32), pumpkin);
    canvas.drawOval(
      const Rect.fromLTWH(86, 86, 20, 32),
      Paint()
        ..color = const Color(0xFF9A3412)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(93, 77, 6, 11),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFF78350F),
    );

    // Curled Autumn Fox
    final foxOrange = Paint()..color = const Color(0xFFD97736);
    final cream = Paint()..color = const Color(0xFFFFFBEB);
    // Fluffy curled tail
    canvas.drawOval(const Rect.fromLTWH(16, 84, 58, 36), foxOrange);
    canvas.drawOval(const Rect.fromLTWH(18, 96, 18, 16), cream);

    // Ears & Head
    canvas.drawPath(
      Path()
        ..moveTo(42, 68)
        ..lineTo(36, 48)
        ..lineTo(54, 60)
        ..close(),
      foxOrange,
    );
    canvas.drawPath(
      Path()
        ..moveTo(64, 60)
        ..lineTo(74, 48)
        ..lineTo(76, 68)
        ..close(),
      foxOrange,
    );
    canvas.drawOval(const Rect.fromLTWH(38, 56, 38, 30), foxOrange);
    canvas.drawOval(const Rect.fromLTWH(44, 72, 26, 14), cream);
    canvas.drawCircle(
      const Offset(57, 81),
      2.6,
      Paint()..color = const Color(0xFF1C1917),
    );
    // Sleeping eyes
    final eye = Paint()
      ..color = const Color(0xFF1C1917)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(const Rect.fromLTWH(45, 65, 8, 6), 0.2, math.pi - 0.4, false, eye);
    canvas.drawArc(const Rect.fromLTWH(61, 65, 8, 6), 0.2, math.pi - 0.4, false, eye);
  }

  @override
  bool shouldRepaint(covariant _SeasonalMascotPainter oldDelegate) =>
      oldDelegate.season != season;
}
