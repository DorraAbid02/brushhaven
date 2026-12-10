import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';
import '../theme/seasonal_atmosphere.dart';

/// Custom vector-illustrated hero banner card showcasing the active calendar season mascot.
class SeasonalMascotHeroCard extends StatelessWidget {
  const SeasonalMascotHeroCard({
    super.key,
    required this.atmosphere,
    required this.colors,
    required this.onStartFeatured,
  });

  final SeasonalAtmosphereProvider atmosphere;
  final AppThemeColors colors;
  final VoidCallback onStartFeatured;

  @override
  Widget build(BuildContext context) {
    final season = atmosphere.season;
    final bannerBg = switch (season) {
      AppSeason.winter => colors.isDark
          ? const [Color(0xFF172554), Color(0xFF1E3A5F)]
          : const [Color(0xFFE0F2FE), Color(0xFFF0F9FF)],
      AppSeason.spring => colors.isDark
          ? const [Color(0xFF500724), Color(0xFF064E3B)]
          : const [Color(0xFFFDF2F8), Color(0xFFECFDF5)],
      AppSeason.summer => colors.isDark
          ? const [Color(0xFF451A03), Color(0xFF083344)]
          : const [Color(0xFFFEF3C7), Color(0xFFE0F7FA)],
      AppSeason.fall => colors.isDark
          ? const [Color(0xFF431407), Color(0xFF292524)]
          : const [Color(0xFFFFEDD5), Color(0xFFFEF3C7)],
    };

    return Container(
      key: ValueKey('seasonal_hero_${season.name}'),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: bannerBg,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: season.primaryAccent.withValues(alpha: colors.isDark ? 0.35 : 0.25),
        ),
        boxShadow: [
          BoxShadow(
            color: colors.shadow,
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(23),
        child: Stack(
          children: [
            // Subtle decorative backdrop + snowdrift cap in Winter
            Positioned.fill(
              child: CustomPaint(
                painter: _HeroBackdropPainter(
                  season: season,
                  isDark: colors.isDark,
                ),
              ),
            ),

            Padding(
              padding: EdgeInsets.fromLTRB(
                18,
                season == AppSeason.winter ? 24 : 18,
                14,
                18,
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 6,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: colors.surface.withValues(alpha: 0.88),
                            borderRadius: BorderRadius.circular(99),
                            border: Border.all(
                              color: season.primaryAccent.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                season.icon,
                                size: 13,
                                color: season.primaryAccent,
                              ),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  atmosphere.editionBadgeText,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                    color: colors.textPrimary,
                                    letterSpacing: 0.2,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          season.featuredTitle,
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: colors.textPrimary,
                            height: 1.15,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          season.featuredSubtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: colors.textSecondary,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 14),
                        FilledButton.icon(
                          key: const ValueKey('btn_color_seasonal_special'),
                          onPressed: onStartFeatured,
                          style: FilledButton.styleFrom(
                            backgroundColor: season.primaryAccent,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 11,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          icon: const Icon(Icons.brush_rounded, size: 17),
                          label: Text(
                            season.ctaLabel,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 4,
                    child: SizedBox(
                      height: 148,
                      child: CustomPaint(
                        painter: _SeasonalMascotPainter(season: season),
                      ),
                    ),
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

class _HeroBackdropPainter extends CustomPainter {
  const _HeroBackdropPainter({required this.season, required this.isDark});

  final AppSeason season;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    if (season == AppSeason.winter) {
      // Scalloped soft snowdrift cap along top edge of hero card
      final snowColor = isDark
          ? Colors.white.withValues(alpha: 0.14)
          : Colors.white.withValues(alpha: 0.92);
      final drift = Path()
        ..moveTo(0, 0)
        ..lineTo(size.width, 0)
        ..lineTo(size.width, 16);

      const scallops = 9;
      final step = size.width / scallops;
      for (var i = scallops - 1; i >= 0; i--) {
        final endX = i * step;
        final ctrlX = endX + step * 0.5;
        final ctrlY = i.isEven ? 24.0 : 10.0;
        drift.quadraticBezierTo(ctrlX, ctrlY, endX, 14);
      }
      drift.close();
      canvas.drawPath(drift, Paint()..color = snowColor);
    }
  }

  @override
  bool shouldRepaint(covariant _HeroBackdropPainter oldDelegate) =>
      oldDelegate.season != season || oldDelegate.isDark != isDark;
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
