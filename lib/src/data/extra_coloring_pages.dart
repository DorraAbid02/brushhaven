import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

/// Shared drawing helpers and extra illustrated coloring pages across all categories.
class ExtraColoringArt {
  ExtraColoringArt._();

  static final Paint _whiteFill = Paint()
    ..color = Colors.white
    ..style = PaintingStyle.fill;

  static Paint inkStroke([double width = 5.2]) => Paint()
    ..color = Colors.black
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  static void drawShape(
    Canvas canvas,
    Path path, {
    bool occlude = true,
    double strokeWidth = 5.2,
  }) {
    if (occlude) {
      canvas.drawPath(path, _whiteFill);
    }
    canvas.drawPath(path, inkStroke(strokeWidth));
  }

  static void drawFrame(Canvas canvas) {
    canvas.drawRect(const Rect.fromLTWH(0, 0, 1024, 1280), _whiteFill);
    final border = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(20, 20, 984, 1240),
          const Radius.circular(18),
        ),
      );
    canvas.drawPath(border, inkStroke(6.0));
  }

  static void _begin(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 1024, size.height / 1280);
    drawFrame(canvas);
  }

  // ---------------------------------------------------------------------------
  // WINTER SEASON (Current Season: December!)
  // ---------------------------------------------------------------------------

  static void drawSnowyVillage(Canvas canvas, Size size) {
    _begin(canvas, size);

    // Moon + stars
    drawShape(
      canvas,
      Path()..addOval(Rect.fromCircle(center: const Offset(820, 185), radius: 66)),
    );
    for (final s in const [
      Offset(180, 160),
      Offset(340, 230),
      Offset(560, 150),
      Offset(660, 260),
    ]) {
      drawShape(canvas, _starPath(s, 26, 11, 5), strokeWidth: 3.8);
    }

    // Snowy hills
    drawShape(
      canvas,
      Path()
        ..moveTo(20, 790)
        ..quadraticBezierTo(300, 660, 580, 760)
        ..quadraticBezierTo(820, 840, 1004, 710)
        ..lineTo(1004, 1260)
        ..lineTo(20, 1260)
        ..close(),
    );
    drawShape(
      canvas,
      Path()
        ..moveTo(20, 960)
        ..quadraticBezierTo(512, 895, 1004, 960)
        ..lineTo(1004, 1260)
        ..lineTo(20, 1260)
        ..close(),
    );

    // Snow-capped pines
    void drawSnowPine(double cx, double topY, double scale) {
      drawShape(
        canvas,
        Path()..addRect(Rect.fromLTWH(cx - 18 * scale, topY + 260 * scale, 36 * scale, 95 * scale)),
      );
      for (int t = 0; t < 3; t++) {
        final y = topY + t * 80 * scale;
        final w = (65 + t * 32) * scale;
        drawShape(
          canvas,
          Path()
            ..moveTo(cx, y)
            ..lineTo(cx - w, y + 115 * scale)
            ..lineTo(cx + w, y + 115 * scale)
            ..close(),
        );
        // Snow cap on tip
        drawShape(
          canvas,
          Path()
            ..moveTo(cx, y)
            ..lineTo(cx - w * 0.45, y + 52 * scale)
            ..quadraticBezierTo(cx, y + 66 * scale, cx + w * 0.45, y + 52 * scale)
            ..close(),
          strokeWidth: 3.8,
        );
      }
    }

    drawSnowPine(185, 450, 1.0);
    drawSnowPine(845, 470, 0.95);

    // Cozy Snowy Cottage
    drawShape(canvas, Path()..addRect(const Rect.fromLTWH(340, 650, 344, 270)));
    drawShape(canvas, Path()..addRect(const Rect.fromLTWH(585, 455, 58, 120)));
    // Thick snow roof
    drawShape(
      canvas,
      Path()
        ..moveTo(512, 430)
        ..lineTo(295, 655)
        ..quadraticBezierTo(340, 685, 385, 650)
        ..lineTo(512, 515)
        ..lineTo(639, 650)
        ..quadraticBezierTo(684, 685, 729, 655)
        ..close(),
    );
    // Warm door & windows
    drawShape(
      canvas,
      Path()
        ..addRRect(RRect.fromRectAndCorners(
          const Rect.fromLTWH(470, 760, 84, 160),
          topLeft: const Radius.circular(42),
          topRight: const Radius.circular(42),
        )),
    );
    drawShape(canvas, Path()..addRect(const Rect.fromLTWH(375, 710, 70, 82)));
    drawShape(canvas, Path()..addRect(const Rect.fromLTWH(580, 710, 70, 82)));

    // Falling snow circles
    for (final f in const [
      Offset(260, 340),
      Offset(450, 290),
      Offset(700, 370),
      Offset(120, 410),
      Offset(910, 320),
    ]) {
      drawShape(canvas, Path()..addOval(Rect.fromCircle(center: f, radius: 18)), strokeWidth: 3.6);
    }

    canvas.restore();
  }

  static void drawCozySnowman(Canvas canvas, Size size) {
    _begin(canvas, size);

    // Snowy ground
    drawShape(
      canvas,
      Path()
        ..moveTo(20, 1020)
        ..quadraticBezierTo(512, 955, 1004, 1020)
        ..lineTo(1004, 1260)
        ..lineTo(20, 1260)
        ..close(),
    );

    // Snowman balls (bottom -> mid -> head)
    drawShape(
      canvas,
      Path()..addOval(Rect.fromCircle(center: const Offset(512, 875), radius: 195)),
    );
    drawShape(
      canvas,
      Path()..addOval(Rect.fromCircle(center: const Offset(512, 585), radius: 145)),
    );
    drawShape(
      canvas,
      Path()..addOval(Rect.fromCircle(center: const Offset(512, 365), radius: 108)),
    );

    // Scarf
    drawShape(
      canvas,
      Path()
        ..addRRect(RRect.fromRectAndRadius(
          const Rect.fromLTWH(395, 445, 234, 48),
          const Radius.circular(20),
        )),
    );
    drawShape(
      canvas,
      Path()
        ..moveTo(555, 485)
        ..lineTo(625, 645)
        ..lineTo(560, 665)
        ..lineTo(510, 490)
        ..close(),
    );

    // Top Hat
    drawShape(
      canvas,
      Path()
        ..addRRect(RRect.fromRectAndRadius(
          const Rect.fromLTWH(372, 252, 280, 34),
          const Radius.circular(14),
        )),
    );
    drawShape(canvas, Path()..addRect(const Rect.fromLTWH(422, 120, 180, 134)));
    drawShape(canvas, Path()..addRect(const Rect.fromLTWH(422, 215, 180, 38)));

    // Eyes, Carrot Nose & Buttons
    drawShape(canvas, Path()..addOval(Rect.fromCircle(center: const Offset(472, 342), radius: 14)));
    drawShape(canvas, Path()..addOval(Rect.fromCircle(center: const Offset(552, 342), radius: 14)));
    drawShape(
      canvas,
      Path()
        ..moveTo(512, 362)
        ..lineTo(615, 382)
        ..lineTo(512, 398)
        ..close(),
    );
    for (final y in [560.0, 625.0, 795.0, 875.0]) {
      drawShape(canvas, Path()..addOval(Rect.fromCircle(center: Offset(512, y), radius: 18)));
    }

    // Stick arms
    drawShape(
      canvas,
      Path()
        ..moveTo(368, 565)
        ..lineTo(220, 490)
        ..lineTo(232, 470)
        ..lineTo(376, 540)
        ..close(),
    );
    drawShape(
      canvas,
      Path()
        ..moveTo(656, 565)
        ..lineTo(804, 490)
        ..lineTo(792, 470)
        ..lineTo(648, 540)
        ..close(),
    );

    canvas.restore();
  }

  static void drawFrostySnowflake(Canvas canvas, Size size) {
    _begin(canvas, size);
    const c = Offset(512, 540);

    // 6-fold geometric snowflake crystal
    for (int i = 0; i < 6; i++) {
      final a = i * math.pi / 3;
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(a);
      drawShape(
        canvas,
        Path()
          ..moveTo(-18, -50)
          ..lineTo(-18, -320)
          ..lineTo(0, -370)
          ..lineTo(18, -320)
          ..lineTo(18, -50)
          ..close(),
      );
      for (final y in [-170.0, -260.0]) {
        drawShape(
          canvas,
          Path()
            ..moveTo(18, y)
            ..lineTo(95, y - 65)
            ..lineTo(115, y - 48)
            ..lineTo(18, y + 26)
            ..close(),
          strokeWidth: 4.2,
        );
        drawShape(
          canvas,
          Path()
            ..moveTo(-18, y)
            ..lineTo(-95, y - 65)
            ..lineTo(-115, y - 48)
            ..lineTo(-18, y + 26)
            ..close(),
          strokeWidth: 4.2,
        );
      }
      canvas.restore();
    }

    // Hexagon center jewel
    final hex = Path();
    for (int i = 0; i < 6; i++) {
      final a = i * math.pi / 3;
      final pt = Offset(c.dx + math.cos(a) * 78, c.dy + math.sin(a) * 78);
      if (i == 0) {
        hex.moveTo(pt.dx, pt.dy);
      } else {
        hex.lineTo(pt.dx, pt.dy);
      }
    }
    hex.close();
    drawShape(canvas, hex);
    drawShape(canvas, Path()..addOval(Rect.fromCircle(center: c, radius: 34)));

    // Cozy pair of Winter Mittens at bottom
    void drawMitten(double cx, double tilt) {
      canvas.save();
      canvas.translate(cx, 1085);
      canvas.rotate(tilt);
      drawShape(
        canvas,
        Path()
          ..addRRect(RRect.fromRectAndRadius(
            const Rect.fromLTWH(-75, -110, 150, 200),
            const Radius.circular(70),
          )),
      );
      drawShape(
        canvas,
        Path()
          ..addRRect(RRect.fromRectAndRadius(
            const Rect.fromLTWH(45, -35, 65, 85),
            const Radius.circular(32),
          )),
      );
      drawShape(
        canvas,
        Path()
          ..addRRect(RRect.fromRectAndRadius(
            const Rect.fromLTWH(-85, 55, 170, 52),
            const Radius.circular(18),
          )),
      );
      canvas.restore();
    }

    drawMitten(320, -0.18);
    drawMitten(704, 0.18);

    canvas.restore();
  }

  // ---------------------------------------------------------------------------
  // PORTRAITS & NATURE & MANDALAS & COZY PLACES & FLOWERS (extras)
  // ---------------------------------------------------------------------------

  static void drawFlowerCrownPortrait(Canvas canvas, Size size) {
    _begin(canvas, size);
    drawShape(
      canvas,
      Path()..addOval(Rect.fromCenter(center: const Offset(512, 620), width: 390, height: 480)),
    );
    // Shoulders
    drawShape(
      canvas,
      Path()
        ..moveTo(220, 1260)
        ..quadraticBezierTo(290, 960, 445, 930)
        ..lineTo(579, 930)
        ..quadraticBezierTo(734, 960, 804, 1260)
        ..close(),
    );
    drawShape(canvas, Path()..addRect(const Rect.fromLTWH(452, 825, 120, 130)));
    drawShape(
      canvas,
      Path()..addOval(Rect.fromCenter(center: const Offset(512, 600), width: 320, height: 400)),
    );
    // Eyes & Lips
    for (final x in [432.0, 592.0]) {
      drawShape(canvas, Path()..addOval(Rect.fromCenter(center: Offset(x, 585), width: 76, height: 44)));
      drawShape(canvas, Path()..addOval(Rect.fromCircle(center: Offset(x, 585), radius: 18)));
    }
    drawShape(
      canvas,
      Path()
        ..moveTo(456, 705)
        ..quadraticBezierTo(512, 682, 568, 705)
        ..quadraticBezierTo(512, 748, 456, 705)
        ..close(),
    );
    // Flower crown across forehead
    for (int i = 0; i < 5; i++) {
      final cx = 342.0 + i * 85;
      final cy = 400.0 + (i - 2).abs() * 22;
      _drawBlossom(canvas, Offset(cx, cy), 34, 6);
    }
    canvas.restore();
  }

  static void drawBeaniePortrait(Canvas canvas, Size size) {
    _begin(canvas, size);
    drawShape(
      canvas,
      Path()
        ..moveTo(210, 1260)
        ..quadraticBezierTo(300, 940, 512, 940)
        ..quadraticBezierTo(724, 940, 814, 1260)
        ..close(),
    );
    drawShape(canvas, Path()..addRect(const Rect.fromLTWH(452, 830, 120, 135)));
    drawShape(
      canvas,
      Path()..addOval(Rect.fromCenter(center: const Offset(512, 620), width: 330, height: 410)),
    );
    // Knit Beanie + Pom-pom
    drawShape(canvas, Path()..addOval(Rect.fromCircle(center: const Offset(512, 225), radius: 56)));
    drawShape(
      canvas,
      Path()
        ..moveTo(322, 470)
        ..cubicTo(325, 250, 699, 250, 702, 470)
        ..close(),
    );
    drawShape(
      canvas,
      Path()
        ..addRRect(RRect.fromRectAndRadius(
          const Rect.fromLTWH(310, 445, 404, 76),
          const Radius.circular(28),
        )),
    );
    // Glasses + Smile
    drawShape(canvas, Path()..addOval(Rect.fromCircle(center: const Offset(432, 615), radius: 54)));
    drawShape(canvas, Path()..addOval(Rect.fromCircle(center: const Offset(592, 615), radius: 54)));
    drawShape(canvas, Path()..addOval(Rect.fromCircle(center: const Offset(432, 615), radius: 18)));
    drawShape(canvas, Path()..addOval(Rect.fromCircle(center: const Offset(592, 615), radius: 18)));
    drawShape(
      canvas,
      Path()
        ..moveTo(455, 735)
        ..quadraticBezierTo(512, 775, 569, 735)
        ..quadraticBezierTo(512, 755, 455, 735)
        ..close(),
    );
    canvas.restore();
  }

  static void drawMountainSunrise(Canvas canvas, Size size) {
    _begin(canvas, size);
    drawShape(canvas, Path()..addOval(Rect.fromCircle(center: const Offset(512, 410), radius: 120)));
    drawShape(
      canvas,
      Path()
        ..moveTo(20, 820)
        ..lineTo(310, 450)
        ..lineTo(540, 740)
        ..lineTo(760, 480)
        ..lineTo(1004, 820)
        ..lineTo(1004, 1260)
        ..lineTo(20, 1260)
        ..close(),
    );
    drawShape(
      canvas,
      Path()
        ..moveTo(20, 910)
        ..quadraticBezierTo(512, 850, 1004, 910)
        ..lineTo(1004, 1260)
        ..lineTo(20, 1260)
        ..close(),
    );
    drawShape(
      canvas,
      Path()
        ..moveTo(430, 880)
        ..cubicTo(360, 1020, 290, 1140, 240, 1260)
        ..lineTo(640, 1260)
        ..cubicTo(590, 1140, 560, 1020, 580, 880)
        ..close(),
    );
    canvas.restore();
  }

  static void drawWaterfallLagoon(Canvas canvas, Size size) {
    _begin(canvas, size);
    drawShape(canvas, Path()..addRect(const Rect.fromLTWH(20, 440, 984, 820)));
    drawShape(
      canvas,
      Path()
        ..moveTo(330, 440)
        ..lineTo(300, 920)
        ..lineTo(724, 920)
        ..lineTo(694, 440)
        ..close(),
    );
    for (final x in [420.0, 512.0, 604.0]) {
      canvas.drawLine(Offset(x, 455), Offset(x, 900), inkStroke(4.0));
    }
    drawShape(
      canvas,
      Path()..addOval(Rect.fromCenter(center: const Offset(512, 980), width: 760, height: 220)),
    );
    drawShape(
      canvas,
      Path()..addOval(Rect.fromCenter(center: const Offset(200, 380), width: 280, height: 190)),
    );
    drawShape(
      canvas,
      Path()..addOval(Rect.fromCenter(center: const Offset(824, 380), width: 280, height: 190)),
    );
    canvas.restore();
  }

  static void drawGeometricMandala(Canvas canvas, Size size) {
    _begin(canvas, size);
    const c = Offset(512, 640);
    for (final r in [440.0, 340.0, 240.0, 140.0, 60.0]) {
      drawShape(canvas, Path()..addOval(Rect.fromCircle(center: c, radius: r)));
    }
    for (int i = 0; i < 12; i++) {
      final a = i * math.pi / 6;
      final d = Path()
        ..moveTo(c.dx + math.cos(a) * 60, c.dy + math.sin(a) * 60)
        ..lineTo(c.dx + math.cos(a - 0.18) * 240, c.dy + math.sin(a - 0.18) * 240)
        ..lineTo(c.dx + math.cos(a) * 440, c.dy + math.sin(a) * 440)
        ..lineTo(c.dx + math.cos(a + 0.18) * 240, c.dy + math.sin(a + 0.18) * 240)
        ..close();
      drawShape(canvas, d, occlude: false, strokeWidth: 4.2);
    }
    canvas.restore();
  }

  static void drawShellMandala(Canvas canvas, Size size) {
    _begin(canvas, size);
    const c = Offset(512, 640);
    for (int ring = 0; ring < 3; ring++) {
      final r = 420.0 - ring * 115;
      final count = 16 - ring * 4;
      for (int i = 0; i < count; i++) {
        final a = i * (2 * math.pi / count);
        drawShape(
          canvas,
          Path()
            ..addOval(Rect.fromCircle(
              center: Offset(c.dx + math.cos(a) * r, c.dy + math.sin(a) * r),
              radius: 58.0 - ring * 8,
            )),
        );
      }
    }
    drawShape(canvas, Path()..addOval(Rect.fromCircle(center: c, radius: 95)));
    drawShape(canvas, _starPath(c, 75, 36, 8));
    canvas.restore();
  }

  static void drawLighthouseCove(Canvas canvas, Size size) {
    _begin(canvas, size);
    canvas.drawLine(const Offset(20, 760), const Offset(1004, 760), inkStroke(4.5));
    drawShape(
      canvas,
      Path()
        ..moveTo(20, 920)
        ..quadraticBezierTo(340, 820, 590, 1260)
        ..lineTo(20, 1260)
        ..close(),
    );
    drawShape(
      canvas,
      Path()
        ..moveTo(260, 880)
        ..lineTo(310, 380)
        ..lineTo(430, 380)
        ..lineTo(480, 880)
        ..close(),
    );
    for (final y in [510.0, 640.0, 770.0]) {
      canvas.drawLine(Offset(288, y), Offset(452, y), inkStroke(4.2));
    }
    drawShape(canvas, Path()..addRect(const Rect.fromLTWH(295, 290, 150, 90)));
    drawShape(
      canvas,
      Path()
        ..moveTo(370, 200)
        ..lineTo(280, 290)
        ..lineTo(460, 290)
        ..close(),
    );
    drawShape(canvas, Path()..addOval(Rect.fromCircle(center: const Offset(790, 250), radius: 75)));
    canvas.restore();
  }

  static void drawGreenhouse(Canvas canvas, Size size) {
    _begin(canvas, size);
    drawShape(canvas, Path()..addRect(const Rect.fromLTWH(20, 940, 984, 320)));
    drawShape(canvas, Path()..addRect(const Rect.fromLTWH(200, 520, 624, 420)));
    drawShape(
      canvas,
      Path()
        ..moveTo(512, 260)
        ..lineTo(170, 520)
        ..lineTo(854, 520)
        ..close(),
    );
    for (final x in [356.0, 512.0, 668.0]) {
      canvas.drawLine(Offset(x, 520), Offset(x, 940), inkStroke(4.2));
    }
    drawShape(canvas, Path()..addRect(const Rect.fromLTWH(442, 650, 140, 290)));
    for (final px in [280.0, 744.0]) {
      drawShape(canvas, Path()..addRect(Rect.fromLTWH(px - 42, 835, 84, 75)));
      _drawBlossom(canvas, Offset(px, 785), 32, 6);
    }
    canvas.restore();
  }

  static void drawRoseBouquet(Canvas canvas, Size size) {
    _begin(canvas, size);
    drawShape(
      canvas,
      Path()
        ..moveTo(340, 690)
        ..lineTo(430, 1160)
        ..lineTo(594, 1160)
        ..lineTo(684, 690)
        ..close(),
    );
    drawShape(
      canvas,
      Path()
        ..addRRect(RRect.fromRectAndRadius(
          const Rect.fromLTWH(410, 845, 204, 44),
          const Radius.circular(18),
        )),
    );
    for (final c in const [
      Offset(512, 410),
      Offset(350, 535),
      Offset(674, 535),
      Offset(420, 610),
      Offset(604, 610),
    ]) {
      _drawBlossom(canvas, c, 54, 7);
    }
    canvas.restore();
  }

  static void drawLotusPond(Canvas canvas, Size size) {
    _begin(canvas, size);
    drawShape(
      canvas,
      Path()..addOval(Rect.fromCenter(center: const Offset(512, 840), width: 780, height: 320)),
    );
    drawShape(
      canvas,
      Path()..addOval(Rect.fromCenter(center: const Offset(512, 780), width: 490, height: 150)),
    );
    const lc = Offset(512, 640);
    for (int i = -3; i <= 3; i++) {
      final a = -math.pi / 2 + i * 0.28;
      final tip = Offset(lc.dx + math.cos(a) * 230, lc.dy + math.sin(a) * 230);
      drawShape(
        canvas,
        Path()
          ..moveTo(lc.dx, lc.dy + 60)
          ..quadraticBezierTo(tip.dx - 55, tip.dy + 55, tip.dx, tip.dy)
          ..quadraticBezierTo(tip.dx + 55, tip.dy + 55, lc.dx, lc.dy + 60)
          ..close(),
      );
    }
    canvas.restore();
  }

  // ---------------------------------------------------------------------------
  // CUTE ANIMALS
  // ---------------------------------------------------------------------------

  static void drawSleepyFox(Canvas canvas, Size size) {
    _begin(canvas, size);
    drawShape(
      canvas,
      Path()
        ..moveTo(20, 990)
        ..quadraticBezierTo(512, 920, 1004, 990)
        ..lineTo(1004, 1260)
        ..lineTo(20, 1260)
        ..close(),
    );
    // Fluffy curled tail
    drawShape(
      canvas,
      Path()
        ..moveTo(640, 890)
        ..cubicTo(900, 860, 890, 560, 665, 620)
        ..cubicTo(590, 645, 580, 810, 640, 890)
        ..close(),
    );
    // Body
    drawShape(
      canvas,
      Path()..addOval(Rect.fromCenter(center: const Offset(500, 820), width: 410, height: 290)),
    );
    // Ears
    drawShape(
      canvas,
      Path()
        ..moveTo(310, 490)
        ..lineTo(265, 290)
        ..lineTo(420, 410)
        ..close(),
    );
    drawShape(
      canvas,
      Path()
        ..moveTo(570, 490)
        ..lineTo(615, 290)
        ..lineTo(460, 410)
        ..close(),
    );
    // Fox Head + Cheek patches
    drawShape(
      canvas,
      Path()..addOval(Rect.fromCenter(center: const Offset(440, 550), width: 320, height: 250)),
    );
    drawShape(canvas, Path()..addOval(Rect.fromCircle(center: const Offset(440, 640), radius: 22)));
    canvas.drawArc(const Rect.fromLTWH(355, 505, 58, 36), 0.1, 2.9, false, inkStroke(4.5));
    canvas.drawArc(const Rect.fromLTWH(465, 505, 58, 36), 0.1, 2.9, false, inkStroke(4.5));
    canvas.restore();
  }

  static void drawPlayfulKitten(Canvas canvas, Size size) {
    _begin(canvas, size);
    // Tail
    drawShape(
      canvas,
      Path()
        ..moveTo(650, 960)
        ..cubicTo(860, 950, 890, 690, 770, 650)
        ..cubicTo(720, 640, 740, 740, 635, 865)
        ..close(),
    );
    drawShape(
      canvas,
      Path()..addOval(Rect.fromCenter(center: const Offset(500, 865), width: 320, height: 370)),
    );
    // Collar + bell
    drawShape(
      canvas,
      Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(385, 675, 230, 42), const Radius.circular(20))),
    );
    drawShape(canvas, Path()..addOval(Rect.fromCircle(center: const Offset(500, 735), radius: 28)));
    // Ears
    drawShape(canvas, Path()..moveTo(350, 450)..lineTo(310, 240)..lineTo(465, 365)..close());
    drawShape(canvas, Path()..moveTo(650, 450)..lineTo(690, 240)..lineTo(535, 365)..close());
    // Head
    drawShape(canvas, Path()..addOval(Rect.fromCircle(center: const Offset(500, 515), radius: 175)));
    for (final x in [430.0, 570.0]) {
      drawShape(canvas, Path()..addOval(Rect.fromCircle(center: Offset(x, 495), radius: 34)));
      drawShape(canvas, Path()..addOval(Rect.fromCircle(center: Offset(x, 495), radius: 14)));
    }
    drawShape(canvas, Path()..moveTo(482, 545)..lineTo(518, 545)..lineTo(500, 570)..close());
    // Yarn ball
    drawShape(canvas, Path()..addOval(Rect.fromCircle(center: const Offset(245, 1035), radius: 85)));
    canvas.restore();
  }

  static void drawFriendlyOwl(Canvas canvas, Size size) {
    _begin(canvas, size);
    // Branch
    drawShape(canvas, Path()..addRect(const Rect.fromLTWH(20, 960, 984, 58)));
    // Wings
    drawShape(canvas, Path()..addOval(Rect.fromCenter(center: const Offset(305, 720), width: 175, height: 340)));
    drawShape(canvas, Path()..addOval(Rect.fromCenter(center: const Offset(719, 720), width: 175, height: 340)));
    // Body
    drawShape(canvas, Path()..addOval(Rect.fromCenter(center: const Offset(512, 680), width: 410, height: 540)));
    // Belly patch
    drawShape(canvas, Path()..addOval(Rect.fromCenter(center: const Offset(512, 775), width: 270, height: 290)));
    // Big owl eyes
    for (final x in [425.0, 599.0]) {
      drawShape(canvas, Path()..addOval(Rect.fromCircle(center: Offset(x, 515), radius: 78)));
      drawShape(canvas, Path()..addOval(Rect.fromCircle(center: Offset(x, 515), radius: 38)));
      drawShape(canvas, Path()..addOval(Rect.fromCircle(center: Offset(x, 515), radius: 16)));
    }
    // Beak
    drawShape(canvas, Path()..moveTo(482, 565)..lineTo(542, 565)..lineTo(512, 625)..close());
    canvas.restore();
  }

  // ---------------------------------------------------------------------------
  // OCEAN & SEA LIFE
  // ---------------------------------------------------------------------------

  static void drawCoralReefFish(Canvas canvas, Size size) {
    _begin(canvas, size);
    // Sand floor + coral branches
    drawShape(
      canvas,
      Path()
        ..moveTo(20, 1050)
        ..quadraticBezierTo(512, 980, 1004, 1050)
        ..lineTo(1004, 1260)
        ..lineTo(20, 1260)
        ..close(),
    );
    // Tail & Dorsal fin
    drawShape(canvas, Path()..moveTo(735, 620)..lineTo(915, 455)..lineTo(890, 785)..close());
    drawShape(
      canvas,
      Path()
        ..moveTo(395, 445)
        ..quadraticBezierTo(512, 295, 645, 445)
        ..close(),
    );
    // Fish body
    drawShape(canvas, Path()..addOval(Rect.fromCenter(center: const Offset(485, 620), width: 520, height: 360)));
    // Stripes
    for (final x in [410.0, 535.0, 645.0]) {
      canvas.drawLine(Offset(x, 455), Offset(x, 785), inkStroke(4.5));
    }
    drawShape(canvas, Path()..addOval(Rect.fromCircle(center: const Offset(315, 580), radius: 34)));
    drawShape(canvas, Path()..addOval(Rect.fromCircle(center: const Offset(315, 580), radius: 14)));
    // Bubbles
    for (final b in const [Offset(165, 450), Offset(135, 340), Offset(185, 240)]) {
      drawShape(canvas, Path()..addOval(Rect.fromCircle(center: b, radius: 26)));
    }
    canvas.restore();
  }

  static void drawSeaTurtle(Canvas canvas, Size size) {
    _begin(canvas, size);
    // Flippers
    drawShape(canvas, Path()..addOval(Rect.fromCenter(center: const Offset(270, 500), width: 250, height: 110)));
    drawShape(canvas, Path()..addOval(Rect.fromCenter(center: const Offset(754, 500), width: 250, height: 110)));
    drawShape(canvas, Path()..addOval(Rect.fromCenter(center: const Offset(320, 920), width: 170, height: 115)));
    drawShape(canvas, Path()..addOval(Rect.fromCenter(center: const Offset(704, 920), width: 170, height: 115)));
    // Head
    drawShape(canvas, Path()..addOval(Rect.fromCenter(center: const Offset(512, 310), width: 165, height: 210)));
    drawShape(canvas, Path()..addOval(Rect.fromCircle(center: const Offset(468, 270), radius: 18)));
    drawShape(canvas, Path()..addOval(Rect.fromCircle(center: const Offset(556, 270), radius: 18)));
    // Shell + hexagonal scutes
    drawShape(canvas, Path()..addOval(Rect.fromCenter(center: const Offset(512, 675), width: 410, height: 500)));
    drawShape(canvas, Path()..addOval(Rect.fromCenter(center: const Offset(512, 675), width: 260, height: 330)));
    canvas.drawLine(const Offset(512, 425), const Offset(512, 925), inkStroke(4.2));
    canvas.drawLine(const Offset(307, 675), const Offset(717, 675), inkStroke(4.2));
    canvas.restore();
  }

  static void drawWhaleWaves(Canvas canvas, Size size) {
    _begin(canvas, size);
    // Whale body & tail
    drawShape(canvas, Path()..moveTo(765, 620)..lineTo(935, 455)..lineTo(885, 695)..close());
    drawShape(
      canvas,
      Path()..addOval(Rect.fromCenter(center: const Offset(460, 620), width: 620, height: 350)),
    );
    drawShape(canvas, Path()..addOval(Rect.fromCircle(center: const Offset(270, 595), radius: 22)));
    // Water spout
    drawShape(
      canvas,
      Path()
        ..moveTo(410, 445)
        ..quadraticBezierTo(340, 240, 245, 290)
        ..quadraticBezierTo(345, 320, 395, 445)
        ..close(),
    );
    drawShape(
      canvas,
      Path()
        ..moveTo(435, 445)
        ..quadraticBezierTo(510, 240, 610, 290)
        ..quadraticBezierTo(515, 320, 450, 445)
        ..close(),
    );
    // Ocean waves in front
    drawShape(
      canvas,
      Path()
        ..moveTo(20, 770)
        ..quadraticBezierTo(260, 700, 512, 770)
        ..quadraticBezierTo(764, 840, 1004, 770)
        ..lineTo(1004, 1260)
        ..lineTo(20, 1260)
        ..close(),
    );
    canvas.restore();
  }

  // ---------------------------------------------------------------------------
  // SPACE & GALAXY
  // ---------------------------------------------------------------------------

  static void drawRocketPlanets(Canvas canvas, Size size) {
    _begin(canvas, size);
    // Planets & Stars
    drawShape(canvas, Path()..addOval(Rect.fromCircle(center: const Offset(205, 285), radius: 95)));
    drawShape(canvas, Path()..addOval(Rect.fromCircle(center: const Offset(825, 340), radius: 78)));
    for (final s in const [Offset(790, 180), Offset(215, 780), Offset(830, 860)]) {
      drawShape(canvas, _starPath(s, 36, 15, 5));
    }
    // Exhaust flame
    drawShape(
      canvas,
      Path()
        ..moveTo(445, 860)
        ..lineTo(512, 1110)
        ..lineTo(579, 860)
        ..close(),
    );
    // Fins
    drawShape(canvas, Path()..moveTo(395, 720)..lineTo(285, 880)..lineTo(415, 845)..close());
    drawShape(canvas, Path()..moveTo(629, 720)..lineTo(739, 880)..lineTo(609, 845)..close());
    // Rocket hull + nose + porthole
    drawShape(
      canvas,
      Path()
        ..moveTo(512, 195)
        ..cubicTo(655, 365, 655, 700, 610, 860)
        ..lineTo(414, 860)
        ..cubicTo(369, 700, 369, 365, 512, 195)
        ..close(),
    );
    canvas.drawLine(const Offset(404, 385), const Offset(620, 385), inkStroke(4.5));
    drawShape(canvas, Path()..addOval(Rect.fromCircle(center: const Offset(512, 545), radius: 74)));
    drawShape(canvas, Path()..addOval(Rect.fromCircle(center: const Offset(512, 545), radius: 44)));
    canvas.restore();
  }

  static void drawCrescentStarrySky(Canvas canvas, Size size) {
    _begin(canvas, size);
    drawShape(
      canvas,
      Path()
        ..addArc(const Rect.fromLTWH(250, 260, 520, 520), -1.1, 4.4)
        ..quadraticBezierTo(620, 560, 415, 295)
        ..close(),
    );
    for (final (pos, r) in const [
      (Offset(730, 340), 58.0),
      (Offset(230, 340), 42.0),
      (Offset(780, 740), 48.0),
      (Offset(270, 920), 55.0),
      (Offset(640, 1020), 40.0),
    ]) {
      drawShape(canvas, _starPath(pos, r, r * 0.42, 5));
    }
    canvas.restore();
  }

  static void drawRingedPlanet(Canvas canvas, Size size) {
    _begin(canvas, size);
    const c = Offset(512, 620);
    drawShape(canvas, Path()..addOval(Rect.fromCircle(center: c, radius: 225)));
    drawShape(
      canvas,
      Path()..addOval(Rect.fromCenter(center: c, width: 760, height: 185)),
      occlude: false,
    );
    drawShape(canvas, Path()..addOval(Rect.fromCircle(center: const Offset(215, 260), radius: 68)));
    drawShape(canvas, _starPath(const Offset(810, 250), 48, 20, 5));
    drawShape(canvas, _starPath(const Offset(240, 980), 48, 20, 5));
    canvas.restore();
  }

  // ---------------------------------------------------------------------------
  // FOOD & SWEET TREATS
  // ---------------------------------------------------------------------------

  static void drawCupcake(Canvas canvas, Size size) {
    _begin(canvas, size);
    // Wrapper cup
    drawShape(
      canvas,
      Path()
        ..moveTo(270, 680)
        ..lineTo(340, 1070)
        ..lineTo(684, 1070)
        ..lineTo(754, 680)
        ..close(),
    );
    for (final x in [390.0, 512.0, 634.0]) {
      canvas.drawLine(Offset(x, 690), Offset(512 + (x - 512) * 0.65, 1060), inkStroke(4.2));
    }
    // Frosting tiers
    drawShape(
      canvas,
      Path()
        ..addRRect(RRect.fromRectAndRadius(
          const Rect.fromLTWH(235, 560, 554, 130),
          const Radius.circular(65),
        )),
    );
    drawShape(
      canvas,
      Path()
        ..addRRect(RRect.fromRectAndRadius(
          const Rect.fromLTWH(295, 445, 434, 125),
          const Radius.circular(60),
        )),
    );
    drawShape(
      canvas,
      Path()
        ..addRRect(RRect.fromRectAndRadius(
          const Rect.fromLTWH(375, 345, 274, 110),
          const Radius.circular(55),
        )),
    );
    // Cherry on top
    drawShape(canvas, Path()..addOval(Rect.fromCircle(center: const Offset(512, 285), radius: 52)));
    canvas.drawLine(const Offset(512, 233), const Offset(555, 160), inkStroke(5.0));
    canvas.restore();
  }

  static void drawIceCreamCone(Canvas canvas, Size size) {
    _begin(canvas, size);
    // Waffle cone
    drawShape(
      canvas,
      Path()
        ..moveTo(325, 620)
        ..lineTo(512, 1160)
        ..lineTo(699, 620)
        ..close(),
    );
    // 3 Scoops
    drawShape(canvas, Path()..addOval(Rect.fromCircle(center: const Offset(512, 540), radius: 175)));
    drawShape(canvas, Path()..addOval(Rect.fromCircle(center: const Offset(512, 370), radius: 145)));
    drawShape(canvas, Path()..addOval(Rect.fromCircle(center: const Offset(512, 225), radius: 110)));
    drawShape(canvas, Path()..addOval(Rect.fromCircle(center: const Offset(512, 115), radius: 34)));
    canvas.restore();
  }

  static void drawBobaDonut(Canvas canvas, Size size) {
    _begin(canvas, size);
    // Straw + Boba cup
    drawShape(canvas, Path()..addRect(const Rect.fromLTWH(485, 175, 54, 240)));
    drawShape(
      canvas,
      Path()
        ..moveTo(310, 415)
        ..lineTo(365, 920)
        ..lineTo(659, 920)
        ..lineTo(714, 415)
        ..close(),
    );
    drawShape(
      canvas,
      Path()
        ..addRRect(RRect.fromRectAndRadius(
          const Rect.fromLTWH(290, 375, 444, 58),
          const Radius.circular(28),
        )),
    );
    for (final b in const [
      Offset(420, 845),
      Offset(512, 845),
      Offset(604, 845),
      Offset(465, 775),
      Offset(560, 775),
    ]) {
      drawShape(canvas, Path()..addOval(Rect.fromCircle(center: b, radius: 30)));
    }
    // Donut beside cup
    drawShape(canvas, Path()..addOval(Rect.fromCircle(center: const Offset(765, 1020), radius: 145)));
    drawShape(canvas, Path()..addOval(Rect.fromCircle(center: const Offset(765, 1020), radius: 46)));
    canvas.restore();
  }

  // ---------------------------------------------------------------------------
  // FANTASY & CASTLES
  // ---------------------------------------------------------------------------

  static void drawFairytaleCastle(Canvas canvas, Size size) {
    _begin(canvas, size);
    drawShape(canvas, Path()..addRect(const Rect.fromLTWH(20, 960, 984, 300)));
    // Left & Right Towers
    drawShape(canvas, Path()..addRect(const Rect.fromLTWH(180, 490, 145, 470)));
    drawShape(canvas, Path()..addRect(const Rect.fromLTWH(699, 490, 145, 470)));
    drawShape(canvas, Path()..moveTo(252, 290)..lineTo(155, 490)..lineTo(349, 490)..close());
    drawShape(canvas, Path()..moveTo(771, 290)..lineTo(674, 490)..lineTo(868, 490)..close());
    // Center Keep & Spire
    drawShape(canvas, Path()..addRect(const Rect.fromLTWH(325, 560, 374, 400)));
    drawShape(canvas, Path()..addRect(const Rect.fromLTWH(432, 340, 160, 220)));
    drawShape(canvas, Path()..moveTo(512, 130)..lineTo(402, 340)..lineTo(622, 340)..close());
    // Arched Gate
    drawShape(
      canvas,
      Path()
        ..addRRect(RRect.fromRectAndCorners(
          const Rect.fromLTWH(437, 730, 150, 230),
          topLeft: const Radius.circular(75),
          topRight: const Radius.circular(75),
        )),
    );
    canvas.restore();
  }

  static void drawCrystalUnicorn(Canvas canvas, Size size) {
    _begin(canvas, size);
    // Rainbow arch behind unicorn
    for (int i = 0; i < 4; i++) {
      drawShape(
        canvas,
        Path()..addArc(Rect.fromCircle(center: const Offset(512, 920), radius: 440.0 - i * 45), math.pi, math.pi),
        occlude: false,
      );
    }
    // Horn
    drawShape(canvas, Path()..moveTo(480, 385)..lineTo(545, 165)..lineTo(555, 395)..close());
    // Mane waves
    for (final y in [420.0, 515.0, 610.0]) {
      drawShape(canvas, Path()..addOval(Rect.fromCenter(center: Offset(355, y), width: 150, height: 110)));
    }
    // Neck & Head
    drawShape(
      canvas,
      Path()
        ..moveTo(355, 980)
        ..lineTo(395, 515)
        ..lineTo(605, 515)
        ..lineTo(625, 980)
        ..close(),
    );
    drawShape(
      canvas,
      Path()..addOval(Rect.fromCenter(center: const Offset(535, 510), width: 320, height: 220)),
    );
    drawShape(canvas, Path()..addOval(Rect.fromCircle(center: const Offset(535, 475), radius: 22)));
    canvas.restore();
  }

  static void drawMushroomCottage(Canvas canvas, Size size) {
    _begin(canvas, size);
    drawShape(canvas, Path()..addRect(const Rect.fromLTWH(20, 990, 984, 270)));
    // Stalk house
    drawShape(
      canvas,
      Path()
        ..moveTo(345, 620)
        ..quadraticBezierTo(325, 860, 285, 990)
        ..lineTo(739, 990)
        ..quadraticBezierTo(699, 860, 679, 620)
        ..close(),
    );
    // Mushroom cap roof
    drawShape(
      canvas,
      Path()
        ..moveTo(155, 645)
        ..cubicTo(155, 250, 869, 250, 869, 645)
        ..quadraticBezierTo(512, 695, 155, 645)
        ..close(),
    );
    // Cap spots
    for (final (pt, r) in const [
      (Offset(345, 475), 54.0),
      (Offset(535, 410), 66.0),
      (Offset(710, 505), 48.0),
      (Offset(250, 580), 34.0),
    ]) {
      drawShape(canvas, Path()..addOval(Rect.fromCircle(center: pt, radius: r)));
    }
    // Round fairy door & window
    drawShape(
      canvas,
      Path()
        ..addRRect(RRect.fromRectAndCorners(
          const Rect.fromLTWH(445, 760, 134, 230),
          topLeft: const Radius.circular(67),
          topRight: const Radius.circular(67),
        )),
    );
    drawShape(canvas, Path()..addOval(Rect.fromCircle(center: const Offset(390, 745), radius: 42)));
    canvas.restore();
  }

  // ---------------------------------------------------------------------------
  // ADDITIONAL SEASONAL FEATURED PAGES (Spring, Summer, Fall)
  // ---------------------------------------------------------------------------

  static void drawSakuraBunnyGarden(Canvas canvas, Size size) {
    _begin(canvas, size);

    // Rolling spring hill + stepping stones
    drawShape(
      canvas,
      Path()
        ..moveTo(20, 860)
        ..quadraticBezierTo(300, 770, 560, 845)
        ..quadraticBezierTo(820, 910, 1004, 810)
        ..lineTo(1004, 1260)
        ..lineTo(20, 1260)
        ..close(),
    );
    for (final r in const [
      Rect.fromLTWH(160, 1070, 150, 62),
      Rect.fromLTWH(370, 1110, 180, 68),
      Rect.fromLTWH(640, 1085, 165, 64),
    ]) {
      drawShape(canvas, Path()..addOval(r));
    }

    // Arching Sakura Branch
    drawShape(
      canvas,
      Path()
        ..moveTo(20, 290)
        ..quadraticBezierTo(280, 150, 620, 220)
        ..quadraticBezierTo(820, 260, 960, 175)
        ..quadraticBezierTo(820, 305, 600, 265)
        ..quadraticBezierTo(290, 200, 20, 345)
        ..close(),
    );

    // Cherry blossoms along the branch
    for (final c in const [
      Offset(170, 195),
      Offset(330, 165),
      Offset(490, 190),
      Offset(670, 215),
      Offset(840, 195),
      Offset(250, 285),
      Offset(560, 300),
    ]) {
      _drawBlossom(canvas, c, 44, 5);
    }

    // Woodland Bunny (ears, body, fluffy tail, face)
    drawShape(
      canvas,
      Path()..addOval(Rect.fromCircle(center: const Offset(665, 920), radius: 52)),
    );
    drawShape(
      canvas,
      Path()..addOval(const Rect.fromLTWH(400, 560, 270, 390)),
    );
    drawShape(
      canvas,
      Path()..addOval(const Rect.fromLTWH(428, 300, 66, 200)),
    );
    drawShape(
      canvas,
      Path()..addOval(const Rect.fromLTWH(446, 330, 32, 145)),
      strokeWidth: 4.0,
    );
    drawShape(
      canvas,
      Path()..addOval(const Rect.fromLTWH(532, 300, 66, 200)),
    );
    drawShape(
      canvas,
      Path()..addOval(const Rect.fromLTWH(550, 330, 32, 145)),
      strokeWidth: 4.0,
    );
    drawShape(
      canvas,
      Path()..addOval(Rect.fromCircle(center: const Offset(514, 540), radius: 132)),
    );
    drawShape(
      canvas,
      Path()..addOval(Rect.fromCircle(center: const Offset(465, 518), radius: 18)),
    );
    drawShape(
      canvas,
      Path()..addOval(Rect.fromCircle(center: const Offset(562, 518), radius: 18)),
    );
    drawShape(
      canvas,
      Path()
        ..moveTo(494, 558)
        ..lineTo(534, 558)
        ..lineTo(514, 582)
        ..close(),
    );

    // Garden tulips
    for (final bx in [165.0, 840.0]) {
      drawShape(
        canvas,
        Path()..addRect(Rect.fromLTWH(bx - 8, 760, 16, 150)),
      );
      drawShape(
        canvas,
        Path()
          ..moveTo(bx - 48, 710)
          ..quadraticBezierTo(bx, 795, bx + 48, 710)
          ..lineTo(bx + 32, 650)
          ..lineTo(bx, 682)
          ..lineTo(bx - 32, 650)
          ..close(),
      );
    }

    canvas.restore();
  }

  static void drawMediterraneanSunShells(Canvas canvas, Size size) {
    _begin(canvas, size);

    // Sunrays & patterned sun disc
    const sunC = Offset(512, 330);
    for (var i = 0; i < 12; i++) {
      final a = i * math.pi / 6;
      final tip = Offset(sunC.dx + math.cos(a) * 265, sunC.dy + math.sin(a) * 265);
      final left = Offset(
        sunC.dx + math.cos(a - 0.14) * 175,
        sunC.dy + math.sin(a - 0.14) * 175,
      );
      final right = Offset(
        sunC.dx + math.cos(a + 0.14) * 175,
        sunC.dy + math.sin(a + 0.14) * 175,
      );
      drawShape(
        canvas,
        Path()
          ..moveTo(left.dx, left.dy)
          ..lineTo(tip.dx, tip.dy)
          ..lineTo(right.dx, right.dy)
          ..close(),
      );
    }
    drawShape(canvas, Path()..addOval(Rect.fromCircle(center: sunC, radius: 155)));
    drawShape(canvas, Path()..addOval(Rect.fromCircle(center: sunC, radius: 105)));

    // Rolling coastal sea waves
    drawShape(
      canvas,
      Path()
        ..moveTo(20, 680)
        ..quadraticBezierTo(200, 620, 380, 680)
        ..quadraticBezierTo(560, 740, 740, 670)
        ..quadraticBezierTo(900, 615, 1004, 675)
        ..lineTo(1004, 1260)
        ..lineTo(20, 1260)
        ..close(),
    );
    drawShape(
      canvas,
      Path()
        ..moveTo(20, 815)
        ..quadraticBezierTo(260, 755, 512, 825)
        ..quadraticBezierTo(780, 885, 1004, 800)
        ..lineTo(1004, 1260)
        ..lineTo(20, 1260)
        ..close(),
    );
    drawShape(
      canvas,
      Path()
        ..moveTo(20, 950)
        ..quadraticBezierTo(512, 895, 1004, 950)
        ..lineTo(1004, 1260)
        ..lineTo(20, 1260)
        ..close(),
    );

    // Scallop shell on shore
    const shC = Offset(305, 1110);
    drawShape(
      canvas,
      Path()
        ..moveTo(shC.dx - 135, shC.dy + 15)
        ..quadraticBezierTo(shC.dx, shC.dy - 190, shC.dx + 135, shC.dy + 15)
        ..lineTo(shC.dx + 50, shC.dy + 75)
        ..lineTo(shC.dx - 50, shC.dy + 75)
        ..close(),
    );
    for (final dx in [-75.0, -25.0, 25.0, 75.0]) {
      canvas.drawLine(
        Offset(shC.dx, shC.dy + 65),
        Offset(shC.dx + dx * 1.45, shC.dy - 55),
        inkStroke(4.2),
      );
    }

    // Starfish on shore
    drawShape(
      canvas,
      _starPath(const Offset(730, 1090), 125, 48, 5),
    );
    drawShape(
      canvas,
      Path()..addOval(Rect.fromCircle(center: const Offset(730, 1090), radius: 22)),
    );

    canvas.restore();
  }

  static void drawCozyAutumnFox(Canvas canvas, Size size) {
    _begin(canvas, size);

    // Forest floor & fallen maple leaves
    drawShape(
      canvas,
      Path()
        ..moveTo(20, 920)
        ..quadraticBezierTo(512, 845, 1004, 920)
        ..lineTo(1004, 1260)
        ..lineTo(20, 1260)
        ..close(),
    );

    // Ribbed Harvest Pumpkin on right
    drawShape(canvas, Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(745, 650, 38, 85), const Radius.circular(14))));
    drawShape(canvas, Path()..addOval(const Rect.fromLTWH(610, 715, 310, 260)));
    drawShape(canvas, Path()..addOval(const Rect.fromLTWH(665, 715, 200, 260)));
    drawShape(canvas, Path()..addOval(const Rect.fromLTWH(720, 715, 90, 260)));

    // Curled Fox body & fluffy tail
    drawShape(
      canvas,
      Path()
        ..moveTo(140, 910)
        ..quadraticBezierTo(105, 665, 385, 680)
        ..quadraticBezierTo(620, 700, 610, 910)
        ..quadraticBezierTo(590, 1040, 340, 1030)
        ..quadraticBezierTo(160, 1020, 140, 910)
        ..close(),
    );
    // Tail cream tip
    drawShape(
      canvas,
      Path()
        ..moveTo(140, 910)
        ..quadraticBezierTo(200, 835, 290, 925)
        ..quadraticBezierTo(250, 1015, 165, 985)
        ..close(),
    );

    // Fox Ears & Head
    drawShape(
      canvas,
      Path()
        ..moveTo(265, 575)
        ..lineTo(230, 415)
        ..lineTo(355, 515)
        ..close(),
    );
    drawShape(
      canvas,
      Path()
        ..moveTo(435, 515)
        ..lineTo(555, 415)
        ..lineTo(525, 575)
        ..close(),
    );
    drawShape(
      canvas,
      Path()..addOval(const Rect.fromLTWH(245, 495, 295, 235)),
    );
    drawShape(
      canvas,
      Path()
        ..moveTo(255, 635)
        ..quadraticBezierTo(392, 615, 530, 635)
        ..quadraticBezierTo(475, 730, 392, 735)
        ..quadraticBezierTo(310, 730, 255, 635)
        ..close(),
    );
    drawShape(
      canvas,
      Path()..addOval(Rect.fromCircle(center: const Offset(392, 708), radius: 20)),
    );
    // Sleeping peaceful eye arcs
    canvas.drawArc(const Rect.fromLTWH(310, 580, 56, 36), 0.2, math.pi - 0.4, false, inkStroke(5.2));
    canvas.drawArc(const Rect.fromLTWH(422, 580, 56, 36), 0.2, math.pi - 0.4, false, inkStroke(5.2));

    // Acorns & Autumn Leaves
    drawShape(canvas, _starPath(const Offset(215, 255), 74, 34, 5));
    drawShape(canvas, _starPath(const Offset(790, 280), 82, 38, 5));
    drawShape(canvas, Path()..addOval(const Rect.fromLTWH(160, 1075, 72, 92)));
    drawShape(canvas, Path()..addOval(const Rect.fromLTWH(150, 1060, 92, 34)));

    canvas.restore();
  }

  static void _drawBlossom(
    Canvas canvas,
    Offset center,
    double petalR,
    int count,
  ) {
    for (int i = 0; i < count; i++) {
      final a = i * (2 * math.pi / count);
      final p = Offset(
        center.dx + math.cos(a) * petalR * 0.72,
        center.dy + math.sin(a) * petalR * 0.72,
      );
      drawShape(
        canvas,
        Path()..addOval(Rect.fromCircle(center: p, radius: petalR * 0.54)),
        strokeWidth: 3.8,
      );
    }
    drawShape(
      canvas,
      Path()..addOval(Rect.fromCircle(center: center, radius: petalR * 0.4)),
      strokeWidth: 4.0,
    );
  }

  static Path _starPath(Offset c, double outerR, double innerR, int points) {
    final p = Path();
    for (int i = 0; i < points * 2; i++) {
      final r = i.isEven ? outerR : innerR;
      final a = -math.pi / 2 + i * (math.pi / points);
      final pt = Offset(c.dx + math.cos(a) * r, c.dy + math.sin(a) * r);
      if (i == 0) {
        p.moveTo(pt.dx, pt.dy);
      } else {
        p.lineTo(pt.dx, pt.dy);
      }
    }
    p.close();
    return p;
  }
}
