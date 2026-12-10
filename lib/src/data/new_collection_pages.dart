import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'extra_coloring_pages.dart';

/// 16 new coloring pages spanning Pro Intricate, Cartoony, Characters, and Landscapes.
class NewCollectionArt {
  NewCollectionArt._();

  static void _begin(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 1024, size.height / 1280);
    ExtraColoringArt.drawFrame(canvas);
  }

  static void _shape(
    Canvas canvas,
    Path path, {
    bool occlude = true,
    double strokeWidth = 5.0,
  }) =>
      ExtraColoringArt.drawShape(
        canvas,
        path,
        occlude: occlude,
        strokeWidth: strokeWidth,
      );

  static Path _star(Offset c, double outerR, double innerR, int pts) {
    final path = Path();
    for (int i = 0; i < pts * 2; i++) {
      final r = i.isEven ? outerR : innerR;
      final a = -math.pi / 2 + i * math.pi / pts;
      final p = Offset(c.dx + math.cos(a) * r, c.dy + math.sin(a) * r);
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    return path..close();
  }

  static Path _gear(Offset c, double outerR, double innerR, int teeth) {
    final path = Path();
    final step = math.pi * 2 / (teeth * 2);
    for (int i = 0; i < teeth * 2; i++) {
      final r1 = i.isEven ? outerR : innerR;
      final a1 = i * step;
      final a2 = a1 + step * 0.85;
      final p1 = Offset(c.dx + math.cos(a1) * r1, c.dy + math.sin(a1) * r1);
      final p2 = Offset(c.dx + math.cos(a2) * r1, c.dy + math.sin(a2) * r1);
      if (i == 0) {
        path.moveTo(p1.dx, p1.dy);
      } else {
        path.lineTo(p1.dx, p1.dy);
      }
      path.lineTo(p2.dx, p2.dy);
    }
    return path..close();
  }

  static void _drawGearWheel(
    Canvas canvas,
    Offset c,
    double outerR,
    double innerR,
    double holeR,
    int teeth,
  ) {
    _shape(canvas, _gear(c, outerR, innerR, teeth), strokeWidth: 4.4);
    _shape(
      canvas,
      Path()..addOval(Rect.fromCircle(center: c, radius: holeR)),
      strokeWidth: 4.0,
    );
  }

  static void _drawFlower(
    Canvas canvas,
    Offset c,
    double petalR,
    double petalDist,
    int petals,
  ) {
    for (int i = 0; i < petals; i++) {
      final a = i * (math.pi * 2 / petals);
      final pc = Offset(
        c.dx + math.cos(a) * petalDist,
        c.dy + math.sin(a) * petalDist,
      );
      _shape(
        canvas,
        Path()..addOval(Rect.fromCircle(center: pc, radius: petalR)),
        strokeWidth: 4.0,
      );
    }
    _shape(
      canvas,
      Path()..addOval(Rect.fromCircle(center: c, radius: petalR * 0.72)),
      strokeWidth: 4.0,
    );
  }

  static void _drawCloud(Canvas canvas, Offset c, double w) {
    final r = w * 0.2;
    final p = Path()
      ..moveTo(c.dx - w * 0.42, c.dy + r * 0.55)
      ..cubicTo(
        c.dx - w * 0.56,
        c.dy + r * 0.55,
        c.dx - w * 0.56,
        c.dy - r * 0.55,
        c.dx - w * 0.25,
        c.dy - r * 0.45,
      )
      ..cubicTo(
        c.dx - w * 0.18,
        c.dy - r * 1.45,
        c.dx + w * 0.18,
        c.dy - r * 1.45,
        c.dx + w * 0.24,
        c.dy - r * 0.45,
      )
      ..cubicTo(
        c.dx + w * 0.56,
        c.dy - r * 0.55,
        c.dx + w * 0.56,
        c.dy + r * 0.55,
        c.dx + w * 0.42,
        c.dy + r * 0.55,
      )
      ..close();
    _shape(canvas, p, strokeWidth: 4.2);
  }

  static void _drawPineTree(Canvas canvas, double cx, double topY, double s) {
    _shape(
      canvas,
      Path()..addRect(Rect.fromLTWH(cx - 12 * s, topY + 185 * s, 24 * s, 60 * s)),
      strokeWidth: 4.2,
    );
    for (int t = 0; t < 3; t++) {
      final y = topY + t * 55 * s;
      final w = (48 + t * 24) * s;
      _shape(
        canvas,
        Path()
          ..moveTo(cx, y)
          ..lineTo(cx - w, y + 84 * s)
          ..lineTo(cx + w, y + 84 * s)
          ..close(),
        strokeWidth: 4.2,
      );
    }
  }

  // ---------------------------------------------------------------------------
  // 1. PRO: CELESTIAL SUN & MOON ASTROLABE
  // ---------------------------------------------------------------------------
  static void drawCelestialAstrolabe(Canvas canvas, Size size) {
    _begin(canvas, size);
    const center = Offset(512, 640);

    // Corner filigree arches & stars
    for (final corner in const [
      Offset(120, 130),
      Offset(904, 130),
      Offset(120, 1150),
      Offset(904, 1150),
    ]) {
      _shape(canvas, Path()..addOval(Rect.fromCircle(center: corner, radius: 66)), strokeWidth: 4.0);
      _shape(canvas, _star(corner, 46, 18, 8), strokeWidth: 3.6);
    }

    // Outer astrolabe ring + 24 segmented zodiac cells
    _shape(canvas, Path()..addOval(Rect.fromCircle(center: center, radius: 430)), strokeWidth: 5.0);
    _shape(canvas, Path()..addOval(Rect.fromCircle(center: center, radius: 365)), strokeWidth: 4.6);
    for (int i = 0; i < 24; i++) {
      final a = i * math.pi / 12;
      final p1 = Offset(center.dx + math.cos(a) * 365, center.dy + math.sin(a) * 365);
      final p2 = Offset(center.dx + math.cos(a) * 430, center.dy + math.sin(a) * 430);
      canvas.drawLine(p1, p2, ExtraColoringArt.inkStroke(3.8));
      final midA = a + math.pi / 24;
      final dotC = Offset(center.dx + math.cos(midA) * 397, center.dy + math.sin(midA) * 397);
      _shape(
        canvas,
        i.isEven
            ? (Path()..addOval(Rect.fromCircle(center: dotC, radius: 13)))
            : _star(dotC, 16, 7, 4),
        strokeWidth: 3.2,
      );
    }

    // 16 wavy & straight alternating sun rays inside ring
    _shape(canvas, Path()..addOval(Rect.fromCircle(center: center, radius: 345)), strokeWidth: 4.2);
    for (int i = 0; i < 16; i++) {
      final a = i * math.pi / 8;
      final halfSpan = 0.14;
      final tipR = i.isEven ? 342.0 : 300.0;
      final ray = Path()
        ..moveTo(center.dx + math.cos(a - halfSpan) * 195, center.dy + math.sin(a - halfSpan) * 195)
        ..lineTo(center.dx + math.cos(a) * tipR, center.dy + math.sin(a) * tipR)
        ..lineTo(center.dx + math.cos(a + halfSpan) * 195, center.dy + math.sin(a + halfSpan) * 195)
        ..close();
      _shape(canvas, ray, strokeWidth: 4.0);
    }

    // Compass diamond arms
    for (int i = 0; i < 4; i++) {
      final a = i * math.pi / 2;
      final diamond = Path()
        ..moveTo(center.dx + math.cos(a) * 468, center.dy + math.sin(a) * 468)
        ..lineTo(center.dx + math.cos(a + 0.18) * 340, center.dy + math.sin(a + 0.18) * 340)
        ..lineTo(center.dx + math.cos(a) * 310, center.dy + math.sin(a) * 310)
        ..lineTo(center.dx + math.cos(a - 0.18) * 340, center.dy + math.sin(a - 0.18) * 340)
        ..close();
      _shape(canvas, diamond, strokeWidth: 4.2);
    }

    // Center Sun & Crescent Moon Medallion
    _shape(canvas, Path()..addOval(Rect.fromCircle(center: center, radius: 195)), strokeWidth: 5.0);
    _shape(canvas, Path()..addOval(Rect.fromCircle(center: center, radius: 175)), strokeWidth: 4.0);

    // Sun half (right) & Crescent Moon half (left)
    final sunHalf = Path()
      ..moveTo(512, 465)
      ..arcToPoint(const Offset(512, 815), radius: const Radius.circular(175), clockwise: true)
      ..quadraticBezierTo(568, 700, 512, 640)
      ..quadraticBezierTo(458, 580, 512, 465)
      ..close();
    _shape(canvas, sunHalf, strokeWidth: 4.4);

    // Decorative planets & clouds orbiting outer corners
    for (final p in const [
      Offset(260, 210),
      Offset(764, 210),
      Offset(260, 1070),
      Offset(764, 1070),
    ]) {
      _shape(canvas, Path()..addOval(Rect.fromCircle(center: p, radius: 34)), strokeWidth: 4.0);
      _shape(
        canvas,
        Path()..addOval(Rect.fromCenter(center: p, width: 110, height: 24)),
        occlude: false,
        strokeWidth: 3.4,
      );
    }
    canvas.restore();
  }

  // ---------------------------------------------------------------------------
  // 2. PRO: STEAMPUNK CLOCKWORK OWL
  // ---------------------------------------------------------------------------
  static void drawClockworkOwl(Canvas canvas, Size size) {
    _begin(canvas, size);

    // Gothic clock-tower arched frame behind owl
    final arch = Path()
      ..moveTo(110, 1140)
      ..lineTo(110, 440)
      ..arcToPoint(const Offset(914, 440), radius: const Radius.circular(402))
      ..lineTo(914, 1140)
      ..close();
    _shape(canvas, arch, strokeWidth: 4.6);

    // Giant clock face halo behind head
    _shape(canvas, Path()..addOval(Rect.fromCircle(center: const Offset(512, 430), radius: 295)), strokeWidth: 4.4);
    for (int i = 0; i < 12; i++) {
      final a = i * math.pi / 6;
      final p1 = Offset(512 + math.cos(a) * 245, 430 + math.sin(a) * 245);
      final p2 = Offset(512 + math.cos(a) * 295, 430 + math.sin(a) * 295);
      canvas.drawLine(p1, p2, ExtraColoringArt.inkStroke(4.0));
    }

    // Background corner gears
    _drawGearWheel(canvas, const Offset(195, 250), 74, 58, 22, 10);
    _drawGearWheel(canvas, const Offset(829, 250), 74, 58, 22, 10);

    // Perch branch + hanging key
    _shape(
      canvas,
      Path()
        ..addRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(130, 995, 764, 46),
            const Radius.circular(23),
          ),
        ),
      strokeWidth: 5.0,
    );
    _drawGearWheel(canvas, const Offset(790, 1095), 42, 32, 12, 8);
    _shape(canvas, Path()..addRect(const Rect.fromLTWH(782, 1040, 16, 42)), strokeWidth: 3.8);

    // Tail feathers
    for (int t = -2; t <= 2; t++) {
      final x = 512 + t * 44.0;
      _shape(
        canvas,
        Path()
          ..moveTo(x - 24, 960)
          ..lineTo(x, 1175)
          ..lineTo(x + 24, 960)
          ..close(),
        strokeWidth: 4.4,
      );
    }

    // Folded mechanical wings (left & right with layered feather plates)
    for (final dir in const [-1.0, 1.0]) {
      final wing = Path()
        ..moveTo(512 + dir * 135, 535)
        ..cubicTo(
          512 + dir * 320,
          560,
          512 + dir * 330,
          870,
          512 + dir * 175,
          985,
        )
        ..quadraticBezierTo(512 + dir * 125, 810, 512 + dir * 135, 535)
        ..close();
      _shape(canvas, wing, strokeWidth: 5.0);

      for (int row = 0; row < 4; row++) {
        final y = 620.0 + row * 78;
        final plate = Path()
          ..moveTo(512 + dir * 155, y)
          ..quadraticBezierTo(512 + dir * 270, y + 20, 512 + dir * (245 - row * 15), y + 66)
          ..quadraticBezierTo(512 + dir * 195, y + 68, 512 + dir * 155, y + 40)
          ..close();
        _shape(canvas, plate, strokeWidth: 4.0);
      }
    }

    // Owl Torso
    _shape(
      canvas,
      Path()..addOval(Rect.fromCenter(center: Offset(512, 745), width: 340, height: 470)),
      strokeWidth: 5.2,
    );

    // Chest mechanical plate & interlocking gears
    _shape(
      canvas,
      Path()..addOval(Rect.fromCenter(center: Offset(512, 735), width: 250, height: 310)),
      strokeWidth: 4.4,
    );
    _drawGearWheel(canvas, const Offset(472, 685), 54, 42, 16, 10);
    _drawGearWheel(canvas, const Offset(562, 745), 46, 36, 13, 8);
    _drawGearWheel(canvas, const Offset(480, 815), 38, 29, 10, 8);

    // Owl Head + Tufted Ears
    _shape(
      canvas,
      Path()
        ..moveTo(328, 350)
        ..lineTo(286, 200)
        ..quadraticBezierTo(385, 250, 445, 285)
        ..quadraticBezierTo(512, 265, 579, 285)
        ..quadraticBezierTo(639, 250, 738, 200)
        ..lineTo(696, 350)
        ..cubicTo(745, 465, 650, 565, 512, 565)
        ..cubicTo(374, 565, 279, 465, 328, 350)
        ..close(),
      strokeWidth: 5.2,
    );

    // Brass Goggles & Eyes
    for (final ex in const [425.0, 599.0]) {
      _shape(canvas, Path()..addOval(Rect.fromCircle(center: Offset(ex, 412), radius: 84)), strokeWidth: 5.0);
      _shape(canvas, Path()..addOval(Rect.fromCircle(center: Offset(ex, 412), radius: 64)), strokeWidth: 4.2);
      _shape(canvas, Path()..addOval(Rect.fromCircle(center: Offset(ex, 412), radius: 34)), strokeWidth: 4.0);
    }
    _shape(canvas, Path()..addRect(const Rect.fromLTWH(492, 396, 40, 26)), strokeWidth: 4.0);

    // Beak
    _shape(
      canvas,
      Path()
        ..moveTo(476, 468)
        ..lineTo(548, 468)
        ..lineTo(512, 540)
        ..close(),
      strokeWidth: 4.6,
    );

    // Talons gripping branch
    for (final tx in const [405.0, 445.0, 579.0, 619.0]) {
      _shape(
        canvas,
        Path()..addOval(Rect.fromCenter(center: Offset(tx, 995), width: 32, height: 52)),
        strokeWidth: 4.2,
      );
    }
    canvas.restore();
  }

  // ---------------------------------------------------------------------------
  // 3. PRO: JAPANESE PAGODA & KOI BRIDGE
  // ---------------------------------------------------------------------------
  static void drawPagodaKoiGarden(Canvas canvas, Size size) {
    _begin(canvas, size);

    // Sun & Mount Fuji peak
    _shape(canvas, Path()..addOval(Rect.fromCircle(center: const Offset(230, 225), radius: 88)), strokeWidth: 4.4);
    _shape(
      canvas,
      Path()
        ..moveTo(20, 690)
        ..lineTo(240, 410)
        ..lineTo(395, 410)
        ..lineTo(660, 690)
        ..close(),
      strokeWidth: 4.6,
    );
    _shape(
      canvas,
      Path()
        ..moveTo(240, 410)
        ..lineTo(395, 410)
        ..lineTo(445, 470)
        ..quadraticBezierTo(370, 495, 320, 465)
        ..quadraticBezierTo(260, 495, 195, 470)
        ..close(),
      strokeWidth: 3.8,
    );

    // 3-Tier Japanese Pagoda (right background)
    _shape(canvas, Path()..addRect(const Rect.fromLTWH(715, 118, 16, 78)), strokeWidth: 4.2);
    for (int tier = 0; tier < 3; tier++) {
      final topY = 190.0 + tier * 150;
      final bw = 170.0 + tier * 48;
      final rw = bw + 95.0;
      _shape(
        canvas,
        Path()..addRect(Rect.fromLTWH(723 - bw / 2, topY + 62, bw, 92)),
        strokeWidth: 4.6,
      );
      _shape(
        canvas,
        Path()
          ..moveTo(723, topY)
          ..quadraticBezierTo(723 - rw * 0.25, topY + 45, 723 - rw / 2, topY + 58)
          ..quadraticBezierTo(723 - rw * 0.45, topY + 84, 723 - bw * 0.54, topY + 72)
          ..lineTo(723 + bw * 0.54, topY + 72)
          ..quadraticBezierTo(723 + rw * 0.45, topY + 84, 723 + rw / 2, topY + 58)
          ..quadraticBezierTo(723 + rw * 0.25, topY + 45, 723, topY)
          ..close(),
        strokeWidth: 4.8,
      );
    }

    // Garden hill & Koi pond shoreline
    _shape(
      canvas,
      Path()
        ..moveTo(20, 680)
        ..quadraticBezierTo(310, 620, 620, 675)
        ..quadraticBezierTo(820, 635, 1004, 675)
        ..lineTo(1004, 1260)
        ..lineTo(20, 1260)
        ..close(),
      strokeWidth: 4.8,
    );

    // Pond basin
    _shape(
      canvas,
      Path()..addOval(const Rect.fromLTWH(60, 815, 904, 415)),
      strokeWidth: 4.8,
    );

    // Arched Wooden Drum Bridge across middle
    _shape(
      canvas,
      Path()
        ..moveTo(90, 855)
        ..quadraticBezierTo(512, 650, 934, 855)
        ..lineTo(934, 925)
        ..quadraticBezierTo(512, 725, 90, 925)
        ..close(),
      strokeWidth: 5.0,
    );
    // Bridge posts & railings
    for (int i = 0; i <= 6; i++) {
      final t = i / 6.0;
      final x = 115 + t * 794;
      final y = 845 - math.sin(t * math.pi) * 115;
      _shape(canvas, Path()..addRect(Rect.fromLTWH(x - 8, y - 55, 16, 62)), strokeWidth: 3.8);
      _shape(canvas, Path()..addOval(Rect.fromCircle(center: Offset(x, y - 62), radius: 13)), strokeWidth: 3.6);
    }

    // Swimming Koi Fish in pond
    void drawKoi(Offset head, double dir) {
      final body = Path()
        ..moveTo(head.dx, head.dy)
        ..quadraticBezierTo(head.dx + dir * 70, head.dy - 58, head.dx + dir * 165, head.dy - 12)
        ..lineTo(head.dx + dir * 215, head.dy - 48)
        ..quadraticBezierTo(head.dx + dir * 195, head.dy, head.dx + dir * 215, head.dy + 48)
        ..lineTo(head.dx + dir * 165, head.dy + 12)
        ..quadraticBezierTo(head.dx + dir * 70, head.dy + 58, head.dx, head.dy)
        ..close();
      _shape(canvas, body, strokeWidth: 4.4);
      _shape(
        canvas,
        Path()..addOval(Rect.fromCircle(center: Offset(head.dx + dir * 26, head.dy - 8), radius: 7)),
        strokeWidth: 3.2,
      );
    }

    drawKoi(const Offset(240, 1045), 1);
    drawKoi(const Offset(780, 1085), -1);

    // Lily pads & lotus blooms
    for (final pad in const [Offset(495, 1015), Offset(560, 1145), Offset(185, 1145)]) {
      _shape(canvas, Path()..addOval(Rect.fromCenter(center: pad, width: 120, height: 68)), strokeWidth: 4.0);
    }
    _drawFlower(canvas, const Offset(495, 990), 16, 22, 6);

    // Overhanging cherry blossom branch top left
    _shape(
      canvas,
      Path()
        ..moveTo(20, 130)
        ..quadraticBezierTo(190, 190, 340, 145)
        ..lineTo(350, 175)
        ..quadraticBezierTo(185, 220, 20, 175)
        ..close(),
      strokeWidth: 4.4,
    );
    _drawFlower(canvas, const Offset(115, 120), 16, 22, 5);
    _drawFlower(canvas, const Offset(230, 178), 18, 25, 5);
    _drawFlower(canvas, const Offset(350, 148), 15, 20, 5);

    canvas.restore();
  }

  // ---------------------------------------------------------------------------
  // 4. PRO: BAROQUE EMPRESS & FILIGREE CROWN
  // ---------------------------------------------------------------------------
  static void drawBaroqueEmpress(Canvas canvas, Size size) {
    _begin(canvas, size);

    // Stained-glass arch backdrop
    final arch = Path()
      ..moveTo(110, 1255)
      ..lineTo(110, 470)
      ..arcToPoint(const Offset(914, 470), radius: const Radius.circular(402))
      ..lineTo(914, 1255)
      ..close();
    _shape(canvas, arch, strokeWidth: 5.0);

    // Radial halo pane dividers
    for (int i = -3; i <= 3; i++) {
      final a = -math.pi / 2 + i * 0.34;
      canvas.drawLine(
        const Offset(512, 470),
        Offset(512 + math.cos(a) * 395, 470 + math.sin(a) * 395),
        ExtraColoringArt.inkStroke(3.8),
      );
    }

    // Flowing curly Victorian hair mass
    _shape(
      canvas,
      Path()
        ..moveTo(265, 450)
        ..cubicTo(155, 620, 185, 900, 240, 1140)
        ..lineTo(784, 1140)
        ..cubicTo(839, 900, 869, 620, 759, 450)
        ..cubicTo(710, 260, 314, 260, 265, 450)
        ..close(),
      strokeWidth: 5.0,
    );

    // Gown & Puffed Lace Collar
    _shape(
      canvas,
      Path()
        ..moveTo(175, 1255)
        ..cubicTo(200, 1020, 325, 950, 425, 935)
        ..lineTo(599, 935)
        ..cubicTo(699, 950, 824, 1020, 849, 1255)
        ..close(),
      strokeWidth: 5.0,
    );

    // Ornate scalloped collar petals
    for (int i = -3; i <= 3; i++) {
      final a = math.pi / 2 + i * 0.24;
      final cx = 512 + math.cos(a) * 145;
      final cy = 890 + math.sin(a) * 95;
      _shape(
        canvas,
        Path()..addOval(Rect.fromCenter(center: Offset(cx, cy), width: 64, height: 84)),
        strokeWidth: 4.0,
      );
    }

    // Neck & Brooch
    _shape(
      canvas,
      Path()
        ..moveTo(445, 735)
        ..lineTo(442, 950)
        ..quadraticBezierTo(512, 1020, 582, 950)
        ..lineTo(579, 735)
        ..close(),
      strokeWidth: 4.8,
    );
    _shape(
      canvas,
      Path()..addOval(Rect.fromCenter(center: Offset(512, 1045), width: 68, height: 86)),
      strokeWidth: 4.6,
    );

    // Face
    _shape(
      canvas,
      Path()
        ..moveTo(350, 480)
        ..cubicTo(345, 640, 398, 790, 512, 815)
        ..cubicTo(626, 790, 679, 640, 674, 480)
        ..cubicTo(670, 345, 354, 345, 350, 480)
        ..close(),
      strokeWidth: 5.0,
    );

    // Hair parted bangs
    _shape(
      canvas,
      Path()
        ..moveTo(512, 335)
        ..quadraticBezierTo(405, 340, 348, 490)
        ..quadraticBezierTo(438, 450, 512, 395)
        ..close(),
      strokeWidth: 4.4,
    );
    _shape(
      canvas,
      Path()
        ..moveTo(512, 335)
        ..quadraticBezierTo(619, 340, 676, 490)
        ..quadraticBezierTo(586, 450, 512, 395)
        ..close(),
      strokeWidth: 4.4,
    );

    // Jeweled Royal Tiara Crown
    _shape(
      canvas,
      Path()
        ..moveTo(342, 368)
        ..lineTo(318, 235)
        ..lineTo(402, 285)
        ..lineTo(448, 175)
        ..lineTo(512, 245)
        ..lineTo(576, 175)
        ..lineTo(622, 285)
        ..lineTo(706, 235)
        ..lineTo(682, 368)
        ..quadraticBezierTo(512, 332, 342, 368)
        ..close(),
      strokeWidth: 4.8,
    );
    for (final gem in const [Offset(512, 285), Offset(418, 305), Offset(606, 305)]) {
      _shape(canvas, Path()..addOval(Rect.fromCircle(center: gem, radius: 18)), strokeWidth: 3.8);
    }

    // Expressive eyes & lips
    for (final ex in const [440.0, 584.0]) {
      _shape(
        canvas,
        Path()..addOval(Rect.fromCenter(center: Offset(ex, 550), width: 64, height: 38)),
        strokeWidth: 4.0,
      );
      _shape(
        canvas,
        Path()..addOval(Rect.fromCircle(center: Offset(ex, 550), radius: 15)),
        strokeWidth: 3.6,
      );
    }
    _shape(
      canvas,
      Path()
        ..moveTo(465, 695)
        ..quadraticBezierTo(512, 670, 559, 695)
        ..quadraticBezierTo(512, 740, 465, 695)
        ..close(),
      strokeWidth: 4.0,
    );

    // Framing Baroque Roses
    _drawFlower(canvas, const Offset(195, 1110), 28, 42, 6);
    _drawFlower(canvas, const Offset(829, 1110), 28, 42, 6);
    canvas.restore();
  }

  // ---------------------------------------------------------------------------
  // 5. CARTOONY: SKATEBOARD DINO BUDDY
  // ---------------------------------------------------------------------------
  static void drawSkateboardDino(Canvas canvas, Size size) {
    _begin(canvas, size);

    _drawCloud(canvas, const Offset(220, 180), 220);
    _drawCloud(canvas, const Offset(815, 225), 200);
    _shape(canvas, _star(const Offset(185, 420), 42, 18, 5), strokeWidth: 4.2);
    _shape(canvas, _star(const Offset(840, 490), 38, 16, 5), strokeWidth: 4.2);

    // Ground road
    _shape(
      canvas,
      Path()
        ..moveTo(20, 1020)
        ..quadraticBezierTo(512, 985, 1004, 1020)
        ..lineTo(1004, 1260)
        ..lineTo(20, 1260)
        ..close(),
      strokeWidth: 5.0,
    );

    // Tilted Skateboard Deck & Wheels
    _shape(
      canvas,
      Path()
        ..addRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(200, 935, 624, 48),
            const Radius.circular(24),
          ),
        ),
      strokeWidth: 5.2,
    );
    for (final wx in const [315.0, 710.0]) {
      _shape(canvas, Path()..addOval(Rect.fromCircle(center: Offset(wx, 1008), radius: 44)), strokeWidth: 5.0);
      _shape(canvas, Path()..addOval(Rect.fromCircle(center: Offset(wx, 1008), radius: 18)), strokeWidth: 4.0);
    }

    // Back Tail + Back Spikes
    _shape(
      canvas,
      Path()
        ..moveTo(350, 680)
        ..quadraticBezierTo(155, 700, 120, 560)
        ..quadraticBezierTo(185, 625, 360, 795)
        ..close(),
      strokeWidth: 5.2,
    );
    for (final s in const [Offset(330, 505), Offset(285, 595), Offset(225, 650)]) {
      _shape(
        canvas,
        Path()
          ..moveTo(s.dx, s.dy)
          ..lineTo(s.dx - 55, s.dy - 15)
          ..lineTo(s.dx - 15, s.dy + 45)
          ..close(),
        strokeWidth: 4.4,
      );
    }

    // Chunky Sneakers on Deck
    for (final fx in const [345.0, 555.0]) {
      _shape(
        canvas,
        Path()
          ..addRRect(
            RRect.fromRectAndCorners(
              Rect.fromLTWH(fx, 865, 130, 72),
              topLeft: const Radius.circular(20),
              topRight: const Radius.circular(42),
            ),
          ),
        strokeWidth: 5.0,
      );
      _shape(
        canvas,
        Path()..addRect(Rect.fromLTWH(fx, 915, 130, 22)),
        strokeWidth: 4.2,
      );
    }

    // Dino Hoodie Body & Front Pocket
    _shape(
      canvas,
      Path()..addOval(Rect.fromCenter(center: Offset(505, 685), width: 320, height: 375)),
      strokeWidth: 5.4,
    );
    _shape(
      canvas,
      Path()
        ..addRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(415, 720, 180, 95),
            const Radius.circular(24),
          ),
        ),
      strokeWidth: 4.2,
    );
    _shape(canvas, _star(const Offset(505, 635), 44, 20, 5), strokeWidth: 4.0);

    // Cute Stubby Dino Arms
    _shape(
      canvas,
      Path()
        ..addRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(620, 595, 135, 64),
            const Radius.circular(32),
          ),
        ),
      strokeWidth: 5.0,
    );
    _shape(
      canvas,
      Path()
        ..addRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(270, 595, 115, 62),
            const Radius.circular(31),
          ),
        ),
      strokeWidth: 5.0,
    );

    // Big Expressive Cartoon Dino Head
    _shape(
      canvas,
      Path()
        ..moveTo(355, 420)
        ..cubicTo(340, 225, 595, 195, 735, 295)
        ..cubicTo(820, 355, 815, 480, 685, 505)
        ..quadraticBezierTo(525, 545, 385, 515)
        ..close(),
      strokeWidth: 5.4,
    );

    // Backwards Baseball Cap
    _shape(
      canvas,
      Path()
        ..moveTo(380, 285)
        ..arcToPoint(const Offset(625, 265), radius: const Radius.circular(135), clockwise: true)
        ..close(),
      strokeWidth: 4.8,
    );
    _shape(
      canvas,
      Path()
        ..addRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(265, 255, 145, 38),
            const Radius.circular(19),
          ),
        ),
      strokeWidth: 4.6,
    );

    // Happy Cartoon Eyes & Grin
    for (final ex in const [530.0, 630.0]) {
      _shape(canvas, Path()..addOval(Rect.fromCircle(center: Offset(ex, 355), radius: 34)), strokeWidth: 4.6);
      _shape(canvas, Path()..addOval(Rect.fromCircle(center: Offset(ex + 6, 355), radius: 15)), strokeWidth: 4.0);
    }
    _shape(
      canvas,
      Path()
        ..moveTo(575, 440)
        ..quadraticBezierTo(655, 485, 730, 445)
        ..quadraticBezierTo(655, 460, 575, 440)
        ..close(),
      strokeWidth: 4.4,
    );
    canvas.restore();
  }

  // ---------------------------------------------------------------------------
  // 6. CARTOONY: ASTRO KITTY BUBBLE HELMET
  // ---------------------------------------------------------------------------
  static void drawAstroKitty(Canvas canvas, Size size) {
    _begin(canvas, size);

    // Ringed Planet & Crescent Moon
    _shape(canvas, Path()..addOval(Rect.fromCircle(center: const Offset(200, 230), radius: 75)), strokeWidth: 4.6);
    _shape(
      canvas,
      Path()..addOval(Rect.fromCenter(center: Offset(200, 230), width: 220, height: 44)),
      occlude: false,
      strokeWidth: 4.4,
    );
    for (final s in const [Offset(825, 200), Offset(165, 890), Offset(835, 920)]) {
      _shape(canvas, _star(s, 42, 18, 5), strokeWidth: 4.2);
    }

    // Floating Fish Rocket (top right)
    _shape(
      canvas,
      Path()
        ..moveTo(740, 395)
        ..quadraticBezierTo(855, 315, 915, 405)
        ..quadraticBezierTo(855, 495, 740, 415)
        ..lineTo(685, 455)
        ..lineTo(705, 405)
        ..lineTo(685, 355)
        ..close(),
      strokeWidth: 4.6,
    );

    // Puffy Space Boots & Legs
    for (final lx in const [370.0, 545.0]) {
      _shape(
        canvas,
        Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(lx, 865, 110, 155), const Radius.circular(42))),
        strokeWidth: 5.2,
      );
    }

    // Space Suit Torso & Chest Control Pad
    _shape(
      canvas,
      Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(345, 595, 334, 310), const Radius.circular(95))),
      strokeWidth: 5.4,
    );
    _shape(
      canvas,
      Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(425, 675, 174, 125), const Radius.circular(24))),
      strokeWidth: 4.4,
    );
    for (final bx in const [465.0, 512.0, 559.0]) {
      _shape(canvas, Path()..addOval(Rect.fromCircle(center: Offset(bx, 735), radius: 16)), strokeWidth: 3.8);
    }

    // Floating Puffy Arms
    _shape(
      canvas,
      Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(215, 625, 155, 86), const Radius.circular(43))),
      strokeWidth: 5.0,
    );
    _shape(
      canvas,
      Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(654, 625, 155, 86), const Radius.circular(43))),
      strokeWidth: 5.0,
    );

    // Big Glass Bubble Helmet
    _shape(canvas, Path()..addOval(Rect.fromCircle(center: const Offset(512, 415), radius: 225)), strokeWidth: 5.4);
    _shape(
      canvas,
      Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(365, 590, 294, 48), const Radius.circular(24))),
      strokeWidth: 4.8,
    );

    // Kitty Ears & Round Chubby Face inside Helmet
    for (final dir in const [-1.0, 1.0]) {
      _shape(
        canvas,
        Path()
          ..moveTo(512 + dir * 65, 310)
          ..lineTo(512 + dir * 135, 220)
          ..lineTo(512 + dir * 145, 355)
          ..close(),
        strokeWidth: 4.8,
      );
    }
    _shape(
      canvas,
      Path()..addOval(Rect.fromCenter(center: Offset(512, 430), width: 295, height: 245)),
      strokeWidth: 5.0,
    );

    // Big Sparkle Cat Eyes, Button Nose & Whiskers
    for (final ex in const [445.0, 579.0]) {
      _shape(canvas, Path()..addOval(Rect.fromCircle(center: Offset(ex, 415), radius: 30)), strokeWidth: 4.2);
      _shape(canvas, Path()..addOval(Rect.fromCircle(center: Offset(ex - 8, 405), radius: 10)), strokeWidth: 3.4);
    }
    _shape(canvas, Path()..addOval(Rect.fromCenter(center: Offset(512, 448), width: 28, height: 20)), strokeWidth: 4.0);
    canvas.restore();
  }

  // ---------------------------------------------------------------------------
  // 7. CARTOONY: BOBA FROGGY ON LILY PAD
  // ---------------------------------------------------------------------------
  static void drawBobaFroggy(Canvas canvas, Size size) {
    _begin(canvas, size);

    // Pond Ripples & Reeds
    _shape(canvas, Path()..addOval(const Rect.fromLTWH(75, 770, 874, 390)), strokeWidth: 4.8);
    _shape(canvas, Path()..addOval(const Rect.fromLTWH(160, 815, 704, 290)), strokeWidth: 4.8);
    _drawFlower(canvas, const Offset(195, 890), 22, 32, 6);
    _drawFlower(canvas, const Offset(830, 910), 22, 32, 6);
    _drawCloud(canvas, const Offset(230, 195), 210);
    _drawCloud(canvas, const Offset(790, 210), 200);

    // Oversized Boba Cup beside Froggy
    _shape(canvas, Path()..addRect(const Rect.fromLTWH(715, 420, 28, 195)), strokeWidth: 4.4);
    _shape(
      canvas,
      Path()
        ..moveTo(645, 585)
        ..lineTo(815, 585)
        ..lineTo(790, 865)
        ..lineTo(670, 865)
        ..close(),
      strokeWidth: 5.0,
    );
    _shape(
      canvas,
      Path()..addOval(Rect.fromCenter(center: Offset(730, 585), width: 190, height: 64)),
      strokeWidth: 4.6,
    );
    for (final b in const [
      Offset(695, 825),
      Offset(730, 830),
      Offset(765, 825),
      Offset(712, 795),
      Offset(748, 795),
    ]) {
      _shape(canvas, Path()..addOval(Rect.fromCircle(center: b, radius: 15)), strokeWidth: 3.6);
    }

    // Chubby Froggy Body & Cream Belly
    _shape(
      canvas,
      Path()..addOval(Rect.fromCenter(center: Offset(445, 725), width: 390, height: 325)),
      strokeWidth: 5.4,
    );
    _shape(
      canvas,
      Path()..addOval(Rect.fromCenter(center: Offset(445, 765), width: 255, height: 215)),
      strokeWidth: 4.4,
    );

    // Frog Head + Big Bulging Eye Bumps
    _shape(
      canvas,
      Path()..addOval(Rect.fromCenter(center: Offset(445, 505), width: 395, height: 255)),
      strokeWidth: 5.4,
    );
    for (final ex in const [345.0, 545.0]) {
      _shape(canvas, Path()..addOval(Rect.fromCircle(center: Offset(ex, 365), radius: 74)), strokeWidth: 5.2);
      _shape(canvas, Path()..addOval(Rect.fromCircle(center: Offset(ex, 365), radius: 42)), strokeWidth: 4.4);
    }
    // Cute French Beret on Froggy's head!
    _shape(
      canvas,
      Path()..addOval(Rect.fromCenter(center: Offset(450, 290), width: 185, height: 78)),
      strokeWidth: 4.6,
    );
    _shape(canvas, Path()..addRect(const Rect.fromLTWH(442, 230, 16, 30)), strokeWidth: 4.0);

    // Rosy Cheeks & Wide Happy Smile
    for (final cx in const [325.0, 565.0]) {
      _shape(canvas, Path()..addOval(Rect.fromCircle(center: Offset(cx, 510), radius: 28)), strokeWidth: 3.6);
    }
    canvas.drawArc(
      Rect.fromCenter(center: Offset(445, 505), width: 170, height: 95),
      0.15,
      math.pi - 0.3,
      false,
      ExtraColoringArt.inkStroke(4.6),
    );
    canvas.restore();
  }

  // ---------------------------------------------------------------------------
  // 8. CARTOONY: CHIBI MONSTER ROCK STAR
  // ---------------------------------------------------------------------------
  static void drawMonsterRockStar(Canvas canvas, Size size) {
    _begin(canvas, size);

    // Stage floor + Amp speaker behind
    _shape(canvas, Path()..addRect(const Rect.fromLTWH(20, 995, 984, 265)), strokeWidth: 5.0);
    _shape(
      canvas,
      Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(105, 675, 200, 320), const Radius.circular(22))),
      strokeWidth: 4.8,
    );
    _shape(canvas, Path()..addOval(Rect.fromCircle(center: const Offset(205, 795), radius: 64)), strokeWidth: 4.2);
    _shape(canvas, Path()..addOval(Rect.fromCircle(center: const Offset(205, 920), radius: 42)), strokeWidth: 4.0);

    // Floating stars & lightning
    _shape(canvas, _star(const Offset(185, 225), 48, 22, 5), strokeWidth: 4.2);
    _shape(canvas, _star(const Offset(840, 210), 48, 22, 5), strokeWidth: 4.2);
    _shape(canvas, _star(const Offset(860, 520), 34, 15, 4), strokeWidth: 4.0);

    // Monster Horns
    for (final dir in const [-1.0, 1.0]) {
      _shape(
        canvas,
        Path()
          ..moveTo(525 + dir * 85, 315)
          ..quadraticBezierTo(525 + dir * 185, 235, 525 + dir * 145, 165)
          ..quadraticBezierTo(525 + dir * 110, 240, 525 + dir * 40, 290)
          ..close(),
        strokeWidth: 5.0,
      );
    }

    // Monster Chubby Legs & Sneakers
    for (final lx in const [405.0, 565.0]) {
      _shape(
        canvas,
        Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(lx, 885, 95, 115), const Radius.circular(30))),
        strokeWidth: 5.2,
      );
    }

    // Round Fuzzy Monster Torso/Head
    _shape(
      canvas,
      Path()..addOval(Rect.fromCenter(center: Offset(525, 605), width: 390, height: 615)),
      strokeWidth: 5.4,
    );

    // Cool Star Sunglasses!
    _shape(canvas, _star(const Offset(450, 425), 76, 38, 5), strokeWidth: 4.6);
    _shape(canvas, _star(const Offset(600, 425), 76, 38, 5), strokeWidth: 4.6);
    _shape(canvas, Path()..addRect(const Rect.fromLTWH(498, 412, 54, 16)), strokeWidth: 4.0);

    // Big Tooth Smile
    _shape(
      canvas,
      Path()
        ..moveTo(415, 525)
        ..quadraticBezierTo(525, 615, 635, 525)
        ..quadraticBezierTo(525, 550, 415, 525)
        ..close(),
      strokeWidth: 4.6,
    );

    // Star-Shaped Electric Guitar held diagonally!
    _shape(canvas, Path()..addRect(const Rect.fromLTWH(645, 555, 230, 32)), strokeWidth: 4.6);
    _shape(canvas, _star(const Offset(535, 735), 185, 92, 5), strokeWidth: 5.2);
    _shape(canvas, Path()..addOval(Rect.fromCircle(center: const Offset(535, 735), radius: 52)), strokeWidth: 4.4);
    canvas.restore();
  }

  // ---------------------------------------------------------------------------
  // 9. CHARACTERS: COZY STARLIGHT WITCH
  // ---------------------------------------------------------------------------
  static void drawForestWitch(Canvas canvas, Size size) {
    _begin(canvas, size);

    // Crescent Moon & Stars
    _shape(
      canvas,
      Path()
        ..moveTo(835, 145)
        ..arcToPoint(const Offset(835, 315), radius: const Radius.circular(85), clockwise: false)
        ..arcToPoint(const Offset(835, 145), radius: const Radius.circular(62), clockwise: true)
        ..close(),
      strokeWidth: 4.4,
    );
    _shape(canvas, _star(const Offset(185, 210), 36, 15, 5), strokeWidth: 4.0);

    // Wooden Staff & Hanging Lantern
    _shape(canvas, Path()..addRect(const Rect.fromLTWH(165, 345, 26, 865)), strokeWidth: 4.8);
    _shape(
      canvas,
      Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(118, 465, 120, 165), const Radius.circular(24))),
      strokeWidth: 4.6,
    );
    _shape(canvas, Path()..addOval(Rect.fromCircle(center: const Offset(178, 548), radius: 34)), strokeWidth: 4.0);

    // Flowing Wavy Witch Hair & Cloak
    _shape(
      canvas,
      Path()
        ..moveTo(355, 455)
        ..cubicTo(255, 620, 275, 825, 225, 1085)
        ..lineTo(800, 1085)
        ..cubicTo(750, 825, 770, 620, 670, 455)
        ..close(),
      strokeWidth: 5.0,
    );

    // Layered Witch Dress & Starry Apron
    _shape(
      canvas,
      Path()
        ..moveTo(255, 1255)
        ..cubicTo(285, 965, 385, 855, 512, 855)
        ..cubicTo(640, 855, 740, 965, 770, 1255)
        ..close(),
      strokeWidth: 5.0,
    );
    _shape(canvas, _star(const Offset(512, 1065), 62, 28, 5), strokeWidth: 4.2);

    // Cape Collar & Neck
    _shape(
      canvas,
      Path()
        ..moveTo(355, 845)
        ..lineTo(512, 955)
        ..lineTo(670, 845)
        ..quadraticBezierTo(512, 795, 355, 845)
        ..close(),
      strokeWidth: 4.6,
    );
    _shape(canvas, Path()..addRect(const Rect.fromLTWH(462, 720, 100, 125)), strokeWidth: 4.6);

    // Face
    _shape(
      canvas,
      Path()..addOval(Rect.fromCenter(center: Offset(512, 595), width: 265, height: 300)),
      strokeWidth: 5.0,
    );
    for (final ex in const [455.0, 569.0]) {
      _shape(canvas, Path()..addOval(Rect.fromCircle(center: Offset(ex, 585), radius: 24)), strokeWidth: 4.0);
    }
    canvas.drawArc(
      Rect.fromCenter(center: Offset(512, 650), width: 76, height: 38),
      0.15,
      math.pi - 0.3,
      false,
      ExtraColoringArt.inkStroke(4.0),
    );

    // Wide-Brimmed Witch Hat + Buckle Band
    _shape(
      canvas,
      Path()..addOval(Rect.fromCenter(center: Offset(512, 475), width: 575, height: 135)),
      strokeWidth: 5.2,
    );
    _shape(
      canvas,
      Path()
        ..moveTo(370, 465)
        ..quadraticBezierTo(445, 225, 590, 130)
        ..quadraticBezierTo(625, 255, 654, 465)
        ..quadraticBezierTo(512, 495, 370, 465)
        ..close(),
      strokeWidth: 5.2,
    );
    _shape(
      canvas,
      Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(472, 398, 80, 68), const Radius.circular(10))),
      strokeWidth: 4.4,
    );

    // Cute Familiar Cat sitting bottom right
    _shape(
      canvas,
      Path()..addOval(Rect.fromCenter(center: Offset(830, 1095), width: 155, height: 195)),
      strokeWidth: 4.8,
    );
    _shape(canvas, Path()..addOval(Rect.fromCircle(center: const Offset(830, 955), radius: 74)), strokeWidth: 4.8);
    _shape(
      canvas,
      Path()
        ..moveTo(768, 910)
        ..lineTo(760, 828)
        ..lineTo(816, 886)
        ..close(),
      strokeWidth: 4.4,
    );
    _shape(
      canvas,
      Path()
        ..moveTo(892, 910)
        ..lineTo(900, 828)
        ..lineTo(844, 886)
        ..close(),
      strokeWidth: 4.4,
    );
    canvas.restore();
  }

  // ---------------------------------------------------------------------------
  // 10. CHARACTERS (PRO): CYBERPUNK NEON HERO
  // ---------------------------------------------------------------------------
  static void drawCyberSkaterHero(Canvas canvas, Size size) {
    _begin(canvas, size);

    // Futuristic Neon City Skyline Panels Behind
    for (int i = 0; i < 6; i++) {
      final x = 45.0 + i * 160;
      final h = (i.isEven ? 420.0 : 540.0);
      _shape(canvas, Path()..addRect(Rect.fromLTWH(x, 1260 - h - 420, 135, h)), strokeWidth: 4.0);
      for (int w = 0; w < 3; w++) {
        _shape(canvas, Path()..addRect(Rect.fromLTWH(x + 25, 1260 - h - 380 + w * 65, 85, 32)), strokeWidth: 3.4);
      }
    }

    // Large Octagonal Cyber Halo Frame
    _shape(
      canvas,
      Path()..addOval(Rect.fromCircle(center: const Offset(512, 480), radius: 330)),
      strokeWidth: 4.8,
    );

    // High-Collar Bomber Jacket & Patches
    _shape(
      canvas,
      Path()
        ..moveTo(155, 1255)
        ..lineTo(205, 920)
        ..lineTo(355, 845)
        ..lineTo(669, 845)
        ..lineTo(819, 920)
        ..lineTo(869, 1255)
        ..close(),
      strokeWidth: 5.2,
    );
    // Jacket Zip Center + Stripe Panels
    _shape(canvas, Path()..addRect(const Rect.fromLTWH(494, 865, 36, 390)), strokeWidth: 4.2);
    _shape(canvas, Path()..addRect(const Rect.fromLTWH(255, 985, 175, 58)), strokeWidth: 4.0);
    _shape(canvas, _star(const Offset(715, 1025), 52, 22, 5), strokeWidth: 4.0);

    // Upright Cyber Collar
    _shape(
      canvas,
      Path()
        ..moveTo(350, 865)
        ..lineTo(325, 705)
        ..lineTo(699, 705)
        ..lineTo(674, 865)
        ..close(),
      strokeWidth: 5.0,
    );

    // Neck & Jawline
    _shape(canvas, Path()..addRect(const Rect.fromLTWH(448, 635, 128, 120)), strokeWidth: 4.8);
    _shape(
      canvas,
      Path()
        ..moveTo(368, 430)
        ..lineTo(378, 600)
        ..lineTo(448, 695)
        ..lineTo(576, 695)
        ..lineTo(646, 600)
        ..lineTo(656, 430)
        ..close(),
      strokeWidth: 5.2,
    );

    // Spiky Anime-Cyber Hair
    _shape(
      canvas,
      Path()
        ..moveTo(340, 445)
        ..lineTo(295, 295)
        ..lineTo(395, 325)
        ..lineTo(445, 185)
        ..lineTo(525, 285)
        ..lineTo(615, 195)
        ..lineTo(640, 320)
        ..lineTo(745, 290)
        ..lineTo(685, 445)
        ..quadraticBezierTo(512, 395, 340, 445)
        ..close(),
      strokeWidth: 5.2,
    );

    // Over-Ear Headphones
    for (final hx in const [328.0, 696.0]) {
      _shape(
        canvas,
        Path()..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(hx, 505), width: 68, height: 145), const Radius.circular(32))),
        strokeWidth: 4.8,
      );
    }

    // Glowing Futuristic Visor Sunglasses
    _shape(
      canvas,
      Path()
        ..moveTo(372, 470)
        ..lineTo(652, 470)
        ..lineTo(632, 548)
        ..lineTo(545, 548)
        ..lineTo(512, 522)
        ..lineTo(479, 548)
        ..lineTo(392, 548)
        ..close(),
      strokeWidth: 4.8,
    );
    canvas.restore();
  }

  // ---------------------------------------------------------------------------
  // 11. CHARACTERS: SKYSHIP PIRATE CAPTAIN
  // ---------------------------------------------------------------------------
  static void drawPirateCaptain(Canvas canvas, Size size) {
    _begin(canvas, size);

    // Ship Helm Wheel Behind Captain
    const wheelCenter = Offset(512, 595);
    _shape(canvas, Path()..addOval(Rect.fromCircle(center: wheelCenter, radius: 345)), strokeWidth: 5.0);
    _shape(canvas, Path()..addOval(Rect.fromCircle(center: wheelCenter, radius: 285)), strokeWidth: 4.4);
    for (int i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      canvas.drawLine(
        wheelCenter,
        Offset(wheelCenter.dx + math.cos(a) * 395, wheelCenter.dy + math.sin(a) * 395),
        ExtraColoringArt.inkStroke(10),
      );
    }

    // Captain's Coat & Golden Sash
    _shape(
      canvas,
      Path()
        ..moveTo(195, 1255)
        ..cubicTo(225, 965, 345, 865, 512, 865)
        ..cubicTo(679, 865, 799, 965, 829, 1255)
        ..close(),
      strokeWidth: 5.2,
    );
    // Coat Lapels & Striped Shirt Center
    _shape(
      canvas,
      Path()
        ..moveTo(415, 865)
        ..lineTo(512, 1140)
        ..lineTo(609, 865)
        ..close(),
      strokeWidth: 4.6,
    );
    _shape(
      canvas,
      Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(275, 1125, 474, 82), const Radius.circular(18))),
      strokeWidth: 4.8,
    );
    _shape(
      canvas,
      Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(462, 1110, 100, 112), const Radius.circular(16))),
      strokeWidth: 4.8,
    );

    // Face & Bearded Chin
    _shape(
      canvas,
      Path()..addOval(Rect.fromCenter(center: Offset(512, 605), width: 270, height: 310)),
      strokeWidth: 5.2,
    );
    // Eye Patch + Good Eye
    _shape(canvas, Path()..addOval(Rect.fromCircle(center: const Offset(448, 575), radius: 34)), strokeWidth: 4.8);
    _shape(canvas, Path()..addOval(Rect.fromCircle(center: const Offset(576, 575), radius: 24)), strokeWidth: 4.2);

    // Tricorn Pirate Hat & Feather Plume
    _shape(
      canvas,
      Path()
        ..moveTo(215, 465)
        ..quadraticBezierTo(512, 155, 809, 465)
        ..quadraticBezierTo(655, 505, 512, 435)
        ..quadraticBezierTo(369, 505, 215, 465)
        ..close(),
      strokeWidth: 5.4,
    );
    _shape(canvas, _star(const Offset(512, 345), 42, 18, 5), strokeWidth: 4.0);

    // Shoulder Parrot on Left!
    _shape(canvas, Path()..addOval(Rect.fromCenter(center: Offset(230, 815), width: 120, height: 185)), strokeWidth: 4.6);
    _shape(canvas, Path()..addOval(Rect.fromCircle(center: const Offset(235, 700), radius: 58)), strokeWidth: 4.6);
    _shape(
      canvas,
      Path()
        ..moveTo(278, 692)
        ..lineTo(328, 712)
        ..lineTo(278, 735)
        ..close(),
      strokeWidth: 4.2,
    );
    canvas.restore();
  }

  // ---------------------------------------------------------------------------
  // 12. CHARACTERS: WOODLAND BLOSSOM FAIRY
  // ---------------------------------------------------------------------------
  static void drawWoodlandFairy(Canvas canvas, Size size) {
    _begin(canvas, size);

    // Stained-Glass Butterfly Wings (4 symmetrical wings!)
    for (final dir in const [-1.0, 1.0]) {
      _shape(
        canvas,
        Path()
          ..moveTo(512 + dir * 45, 560)
          ..cubicTo(512 + dir * 425, 220, 512 + dir * 455, 625, 512 + dir * 70, 675)
          ..close(),
        strokeWidth: 5.0,
      );
      _shape(
        canvas,
        Path()
          ..moveTo(512 + dir * 60, 685)
          ..cubicTo(512 + dir * 375, 735, 512 + dir * 285, 1025, 512 + dir * 45, 815)
          ..close(),
        strokeWidth: 5.0,
      );
      _shape(
        canvas,
        Path()..addOval(Rect.fromCircle(center: Offset(512 + dir * 265, 515), radius: 46)),
        strokeWidth: 4.0,
      );
    }

    // Fairy Petal Skirt & Bodice
    _shape(
      canvas,
      Path()
        ..moveTo(395, 795)
        ..lineTo(255, 1165)
        ..quadraticBezierTo(385, 1095, 512, 1185)
        ..quadraticBezierTo(639, 1095, 769, 1165)
        ..lineTo(629, 795)
        ..close(),
      strokeWidth: 5.0,
    );
    _shape(
      canvas,
      Path()
        ..moveTo(430, 620)
        ..lineTo(395, 795)
        ..lineTo(629, 795)
        ..lineTo(594, 620)
        ..close(),
      strokeWidth: 4.8,
    );

    // Head, Hair Bun & Flower Crown
    _shape(canvas, Path()..addOval(Rect.fromCircle(center: const Offset(512, 265), radius: 75)), strokeWidth: 4.8);
    _shape(canvas, Path()..addOval(Rect.fromCenter(center: Offset(512, 435), width: 225, height: 255)), strokeWidth: 5.0);
    _drawFlower(canvas, const Offset(432, 325), 16, 22, 5);
    _drawFlower(canvas, const Offset(512, 310), 18, 25, 5);
    _drawFlower(canvas, const Offset(592, 325), 16, 22, 5);

    // Sparkling Star Wand
    _shape(canvas, Path()..addRect(const Rect.fromLTWH(805, 415, 18, 390)), strokeWidth: 4.2);
    _shape(canvas, _star(const Offset(814, 375), 68, 30, 5), strokeWidth: 4.4);
    canvas.restore();
  }

  // ---------------------------------------------------------------------------
  // 13. LANDSCAPES: SWISS ALPS & PINE VALLEY
  // ---------------------------------------------------------------------------
  static void drawAlpineValley(Canvas canvas, Size size) {
    _begin(canvas, size);

    // Radiant Sun & Clouds
    _shape(canvas, Path()..addOval(Rect.fromCircle(center: const Offset(512, 195), radius: 82)), strokeWidth: 4.6);
    _drawCloud(canvas, const Offset(215, 225), 220);
    _drawCloud(canvas, const Offset(805, 245), 210);

    // Towering Snow-Capped Alpine Peaks
    _shape(
      canvas,
      Path()
        ..moveTo(20, 690)
        ..lineTo(250, 290)
        ..lineTo(445, 560)
        ..lineTo(590, 255)
        ..lineTo(790, 540)
        ..lineTo(895, 355)
        ..lineTo(1004, 610)
        ..lineTo(1004, 810)
        ..lineTo(20, 810)
        ..close(),
      strokeWidth: 5.0,
    );
    // Snow caps
    _shape(
      canvas,
      Path()
        ..moveTo(250, 290)
        ..lineTo(165, 440)
        ..quadraticBezierTo(250, 465, 335, 425)
        ..close(),
      strokeWidth: 4.0,
    );
    _shape(
      canvas,
      Path()
        ..moveTo(590, 255)
        ..lineTo(495, 435)
        ..quadraticBezierTo(590, 470, 685, 425)
        ..close(),
      strokeWidth: 4.0,
    );

    // Rolling Meadow Hills
    _shape(
      canvas,
      Path()
        ..moveTo(20, 725)
        ..quadraticBezierTo(340, 650, 640, 765)
        ..quadraticBezierTo(840, 835, 1004, 710)
        ..lineTo(1004, 1260)
        ..lineTo(20, 1260)
        ..close(),
      strokeWidth: 4.8,
    );

    // Winding Alpine River
    _shape(
      canvas,
      Path()
        ..moveTo(465, 735)
        ..cubicTo(310, 875, 735, 995, 425, 1260)
        ..lineTo(655, 1260)
        ..cubicTo(860, 1015, 455, 895, 545, 735)
        ..close(),
      strokeWidth: 4.6,
    );

    // Pine Forest Trees & Flowers
    _drawPineTree(canvas, 130, 565, 1.05);
    _drawPineTree(canvas, 255, 625, 0.85);
    _drawPineTree(canvas, 885, 560, 1.1);
    _drawPineTree(canvas, 775, 650, 0.82);
    _drawFlower(canvas, const Offset(190, 1095), 18, 24, 5);
    _drawFlower(canvas, const Offset(835, 1125), 18, 24, 5);
    canvas.restore();
  }

  // ---------------------------------------------------------------------------
  // 14. LANDSCAPES: ROLLING TUSCANY HILLS & VILLA
  // ---------------------------------------------------------------------------
  static void drawTuscanyHills(Canvas canvas, Size size) {
    _begin(canvas, size);

    // Large Setting Sun + Sunbeam Rings
    _shape(canvas, Path()..addOval(Rect.fromCircle(center: const Offset(230, 225), radius: 130)), strokeWidth: 4.0);
    _shape(canvas, Path()..addOval(Rect.fromCircle(center: const Offset(230, 225), radius: 85)), strokeWidth: 4.8);
    _drawCloud(canvas, const Offset(695, 210), 255);

    // Back Rolling Hills
    _shape(
      canvas,
      Path()
        ..moveTo(20, 620)
        ..quadraticBezierTo(340, 495, 680, 595)
        ..quadraticBezierTo(860, 650, 1004, 560)
        ..lineTo(1004, 1260)
        ..lineTo(20, 1260)
        ..close(),
      strokeWidth: 4.8,
    );

    // Terraced Villa Hilltop (right)
    _shape(canvas, Path()..addRect(const Rect.fromLTWH(595, 445, 255, 165)), strokeWidth: 4.8);
    _shape(
      canvas,
      Path()
        ..moveTo(565, 445)
        ..lineTo(722, 345)
        ..lineTo(880, 445)
        ..close(),
      strokeWidth: 5.0,
    );
    _shape(
      canvas,
      Path()
        ..addRRect(
          RRect.fromRectAndCorners(
            const Rect.fromLTWH(690, 515, 64, 95),
            topLeft: const Radius.circular(32),
            topRight: const Radius.circular(32),
          ),
        ),
      strokeWidth: 4.2,
    );

    // Foreground Ploughed Vineyard Rows & Winding Cypress Lane
    _shape(
      canvas,
      Path()
        ..moveTo(20, 775)
        ..quadraticBezierTo(512, 665, 1004, 805)
        ..lineTo(1004, 1260)
        ..lineTo(20, 1260)
        ..close(),
      strokeWidth: 4.8,
    );
    _shape(
      canvas,
      Path()
        ..moveTo(645, 725)
        ..quadraticBezierTo(445, 920, 320, 1260)
        ..lineTo(545, 1260)
        ..quadraticBezierTo(605, 945, 705, 735)
        ..close(),
      strokeWidth: 4.6,
    );

    // Tall Flame-Shaped Tuscan Cypress Trees!
    void drawCypress(double cx, double bottomY, double h) {
      _shape(canvas, Path()..addRect(Rect.fromLTWH(cx - 10, bottomY - 45, 20, 45)), strokeWidth: 4.0);
      _shape(
        canvas,
        Path()
          ..moveTo(cx, bottomY - h)
          ..cubicTo(cx - 42, bottomY - h * 0.55, cx - 38, bottomY - 45, cx, bottomY - 38)
          ..cubicTo(cx + 38, bottomY - 45, cx + 42, bottomY - h * 0.55, cx, bottomY - h)
          ..close(),
        strokeWidth: 4.6,
      );
    }

    drawCypress(165, 815, 290);
    drawCypress(255, 845, 240);
    drawCypress(885, 840, 290);
    drawCypress(795, 875, 235);
    canvas.restore();
  }

  // ---------------------------------------------------------------------------
  // 15. LANDSCAPES: MEDITERRANEAN CLIFFSIDE COVE
  // ---------------------------------------------------------------------------
  static void drawCoastalCliffs(Canvas canvas, Size size) {
    _begin(canvas, size);

    _shape(canvas, Path()..addOval(Rect.fromCircle(center: const Offset(795, 195), radius: 75)), strokeWidth: 4.6);
    _drawCloud(canvas, const Offset(270, 195), 255);

    // Ocean Horizon & Waves
    _shape(canvas, Path()..addRect(const Rect.fromLTWH(20, 685, 984, 575)), strokeWidth: 4.8);

    // Dramatic Cliff Mass on Left
    _shape(
      canvas,
      Path()
        ..moveTo(20, 420)
        ..lineTo(445, 515)
        ..lineTo(520, 765)
        ..lineTo(395, 1020)
        ..lineTo(20, 1140)
        ..close(),
      strokeWidth: 5.0,
    );

    // Terraced Santorini Houses & Blue Domes on Cliff!
    _shape(canvas, Path()..addRect(const Rect.fromLTWH(95, 315, 155, 145)), strokeWidth: 4.6);
    _shape(
      canvas,
      Path()
        ..moveTo(95, 315)
        ..arcToPoint(const Offset(250, 315), radius: const Radius.circular(78))
        ..close(),
      strokeWidth: 4.6,
    );
    _shape(canvas, Path()..addRect(const Rect.fromLTWH(255, 375, 145, 130)), strokeWidth: 4.6);
    _shape(
      canvas,
      Path()
        ..moveTo(255, 375)
        ..arcToPoint(const Offset(400, 375), radius: const Radius.circular(72))
        ..close(),
      strokeWidth: 4.6,
    );

    // Moored Sailboat on Cove
    _shape(
      canvas,
      Path()
        ..moveTo(575, 865)
        ..lineTo(865, 865)
        ..lineTo(815, 945)
        ..lineTo(625, 945)
        ..close(),
      strokeWidth: 4.8,
    );
    _shape(canvas, Path()..addRect(const Rect.fromLTWH(710, 565, 18, 300)), strokeWidth: 4.2);
    _shape(
      canvas,
      Path()
        ..moveTo(728, 575)
        ..lineTo(875, 840)
        ..lineTo(728, 840)
        ..close(),
      strokeWidth: 4.6,
    );
    _shape(
      canvas,
      Path()
        ..moveTo(710, 610)
        ..lineTo(595, 840)
        ..lineTo(710, 840)
        ..close(),
      strokeWidth: 4.6,
    );
    canvas.restore();
  }

  // ---------------------------------------------------------------------------
  // 16. LANDSCAPES (PRO): RED ROCK CANYON & SAGUARO DUSK
  // ---------------------------------------------------------------------------
  static void drawDesertCanyonDusk(Canvas canvas, Size size) {
    _begin(canvas, size);

    // Layered Sunset Sky Bands & Crescent Moon
    _shape(canvas, Path()..addOval(Rect.fromCircle(center: const Offset(512, 315), radius: 118)), strokeWidth: 4.8);
    _drawCloud(canvas, const Offset(230, 215), 220);
    _drawCloud(canvas, const Offset(795, 225), 210);

    // Left Mesa Butte
    _shape(
      canvas,
      Path()
        ..moveTo(20, 480)
        ..lineTo(295, 480)
        ..lineTo(385, 690)
        ..lineTo(20, 690)
        ..close(),
      strokeWidth: 5.0,
    );
    // Natural Red Rock Arch on Right
    _shape(
      canvas,
      Path()
        ..moveTo(595, 690)
        ..cubicTo(625, 410, 955, 410, 1004, 690)
        ..close(),
      strokeWidth: 5.0,
    );
    _shape(
      canvas,
      Path()
        ..moveTo(690, 690)
        ..cubicTo(715, 535, 885, 535, 915, 690)
        ..close(),
      strokeWidth: 4.8,
    );

    // Canyon Floor & Winding River Gorge
    _shape(canvas, Path()..addRect(const Rect.fromLTWH(20, 690, 984, 570)), strokeWidth: 4.8);
    _shape(
      canvas,
      Path()
        ..moveTo(435, 690)
        ..cubicTo(310, 855, 690, 985, 405, 1260)
        ..lineTo(625, 1260)
        ..cubicTo(815, 995, 460, 865, 535, 690)
        ..close(),
      strokeWidth: 4.8,
    );

    // Tall Ribbed Saguaro Cactus (Left & Right)
    void drawSaguaro(double cx, double bottomY, double scale) {
      _shape(
        canvas,
        Path()
          ..addRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(cx - 28 * scale, bottomY - 355 * scale, 56 * scale, 355 * scale),
              Radius.circular(28 * scale),
            ),
          ),
        strokeWidth: 4.8,
      );
      _shape(
        canvas,
        Path()
          ..addRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(cx - 105 * scale, bottomY - 265 * scale, 82 * scale, 42 * scale),
              Radius.circular(20 * scale),
            ),
          ),
        strokeWidth: 4.4,
      );
      _shape(
        canvas,
        Path()
          ..addRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(cx - 105 * scale, bottomY - 330 * scale, 42 * scale, 102 * scale),
              Radius.circular(20 * scale),
            ),
          ),
        strokeWidth: 4.4,
      );
      _shape(
        canvas,
        Path()
          ..addRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(cx + 22 * scale, bottomY - 220 * scale, 82 * scale, 42 * scale),
              Radius.circular(20 * scale),
            ),
          ),
        strokeWidth: 4.4,
      );
      _shape(
        canvas,
        Path()
          ..addRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(cx + 62 * scale, bottomY - 295 * scale, 42 * scale, 112 * scale),
              Radius.circular(20 * scale),
            ),
          ),
        strokeWidth: 4.4,
      );
    }

    drawSaguaro(195, 1185, 1.0);
    drawSaguaro(845, 1165, 0.85);
    canvas.restore();
  }
}
