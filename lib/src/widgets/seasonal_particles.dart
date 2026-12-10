import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../theme/seasonal_atmosphere.dart';

class _ParticleSpec {
  const _ParticleSpec({
    required this.xFrac,
    required this.yPhase,
    required this.speed,
    required this.size,
    required this.swayAmp,
    required this.swayFreq,
    required this.rotationOffset,
    required this.toneIndex,
  });

  final double xFrac;
  final double yPhase;
  final double speed;
  final double size;
  final double swayAmp;
  final double swayFreq;
  final double rotationOffset;
  final int toneIndex;
}

/// Non-blocking live seasonal particle overlay (`IgnorePointer`).
class SeasonalParticlesOverlay extends StatefulWidget {
  const SeasonalParticlesOverlay({
    super.key,
    required this.season,
    this.isDark = false,
    this.density = 24,
    this.paused = false,
    this.ultraSubtle = false,
  });

  final AppSeason season;
  final bool isDark;
  final int density;
  final bool paused;
  final bool ultraSubtle;

  @override
  State<SeasonalParticlesOverlay> createState() =>
      _SeasonalParticlesOverlayState();
}

class _SeasonalParticlesOverlayState extends State<SeasonalParticlesOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late List<_ParticleSpec> _specs;

  @override
  void initState() {
    super.initState();
    _specs = _buildSpecs(widget.density);
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    );
    if (!widget.paused) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant SeasonalParticlesOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.density != widget.density) {
      _specs = _buildSpecs(widget.density);
    }
    if (widget.paused && _controller.isAnimating) {
      _controller.stop();
    } else if (!widget.paused && !_controller.isAnimating) {
      _controller.repeat();
    }
  }

  List<_ParticleSpec> _buildSpecs(int count) {
    final rng = math.Random(202612);
    return List.generate(count, (i) {
      return _ParticleSpec(
        xFrac: rng.nextDouble(),
        yPhase: rng.nextDouble(),
        speed: 0.65 + rng.nextDouble() * 0.85,
        size: 3.5 + rng.nextDouble() * 6.5,
        swayAmp: 8.0 + rng.nextDouble() * 18.0,
        swayFreq: 1.0 + rng.nextDouble() * 2.2,
        rotationOffset: rng.nextDouble() * math.pi * 2,
        toneIndex: i % 3,
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (_, _) => CustomPaint(
            size: Size.infinite,
            painter: _ParticlesPainter(
              season: widget.season,
              isDark: widget.isDark,
              ultraSubtle: widget.ultraSubtle,
              progress: _controller.value,
              specs: _specs,
            ),
          ),
        ),
      ),
    );
  }
}

class _ParticlesPainter extends CustomPainter {
  const _ParticlesPainter({
    required this.season,
    required this.isDark,
    required this.ultraSubtle,
    required this.progress,
    required this.specs,
  });

  final AppSeason season;
  final bool isDark;
  final bool ultraSubtle;
  final double progress;
  final List<_ParticleSpec> specs;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final alphaFactor = ultraSubtle ? 0.25 : (isDark ? 0.55 : 0.7);

    for (final p in specs) {
      final rawT = (p.yPhase + progress * p.speed) % 1.0;
      final y = season == AppSeason.summer
          ? size.height * (1.05 - rawT * 1.15)
          : size.height * (-0.06 + rawT * 1.12);
      final x = p.xFrac * size.width +
          math.sin((rawT * math.pi * 2 * p.swayFreq) + p.rotationOffset) *
              p.swayAmp;
      final angle = p.rotationOffset + rawT * math.pi * 3.0;

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(angle);

      switch (season) {
        case AppSeason.winter:
          final snowColor = switch (p.toneIndex) {
            0 => isDark
                ? Colors.white.withValues(alpha: 0.55 * alphaFactor)
                : const Color(0xFF93C5FD).withValues(alpha: 0.72 * alphaFactor),
            1 => isDark
                ? const Color(0xFFE0F2FE).withValues(alpha: 0.5 * alphaFactor)
                : const Color(0xFF60A5FA).withValues(alpha: 0.65 * alphaFactor),
            _ => isDark
                ? const Color(0xFFBFDBFE).withValues(alpha: 0.45 * alphaFactor)
                : const Color(0xFFFFFFFF).withValues(alpha: 0.9 * alphaFactor),
          };
          final stroke = Paint()
            ..color = snowColor
            ..strokeWidth = 1.25
            ..strokeCap = StrokeCap.round;
          if (p.size > 6.5) {
            for (var arm = 0; arm < 3; arm++) {
              final a = arm * math.pi / 3;
              final dx = math.cos(a) * p.size * 0.72;
              final dy = math.sin(a) * p.size * 0.72;
              canvas.drawLine(Offset(-dx, -dy), Offset(dx, dy), stroke);
            }
          } else {
            canvas.drawCircle(
              Offset.zero,
              p.size * 0.42,
              Paint()..color = snowColor,
            );
          }
          break;

        case AppSeason.spring:
          final petalColor = switch (p.toneIndex) {
            0 => const Color(0xFFFBCFE8).withValues(alpha: 0.72 * alphaFactor),
            1 => const Color(0xFFEC4899).withValues(alpha: 0.44 * alphaFactor),
            _ => const Color(0xFFA7F3D0).withValues(alpha: 0.52 * alphaFactor),
          };
          final path = Path()
            ..moveTo(0, -p.size * 0.75)
            ..quadraticBezierTo(p.size * 0.65, -p.size * 0.2, 0, p.size * 0.75)
            ..quadraticBezierTo(-p.size * 0.55, -p.size * 0.15, 0, -p.size * 0.75)
            ..close();
          canvas.drawPath(path, Paint()..color = petalColor);
          break;

        case AppSeason.summer:
          final moteColor = switch (p.toneIndex) {
            0 => const Color(0xFFFCD34D).withValues(alpha: 0.58 * alphaFactor),
            1 => const Color(0xFFF59E0B).withValues(alpha: 0.42 * alphaFactor),
            _ => const Color(0xFF22D3EE).withValues(alpha: 0.36 * alphaFactor),
          };
          canvas.drawCircle(
            Offset.zero,
            p.size * 0.6,
            Paint()..color = moteColor.withValues(alpha: 0.22 * alphaFactor),
          );
          canvas.drawCircle(
            Offset.zero,
            p.size * 0.28,
            Paint()..color = moteColor,
          );
          break;

        case AppSeason.fall:
          final leafColor = switch (p.toneIndex) {
            0 => const Color(0xFFD97736).withValues(alpha: 0.58 * alphaFactor),
            1 => const Color(0xFFF59E0B).withValues(alpha: 0.52 * alphaFactor),
            _ => const Color(0xFFB45309).withValues(alpha: 0.48 * alphaFactor),
          };
          final r = p.size * 0.75;
          final leaf = Path()
            ..moveTo(0, -r)
            ..lineTo(r * 0.3, -r * 0.3)
            ..lineTo(r * 0.95, -r * 0.2)
            ..lineTo(r * 0.45, r * 0.25)
            ..lineTo(r * 0.7, r * 0.85)
            ..lineTo(0, r * 0.5)
            ..lineTo(-r * 0.7, r * 0.85)
            ..lineTo(-r * 0.45, r * 0.25)
            ..lineTo(-r * 0.95, -r * 0.2)
            ..lineTo(-r * 0.3, -r * 0.3)
            ..close();
          canvas.drawPath(leaf, Paint()..color = leafColor);
          break;
      }

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ParticlesPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.season != season ||
      oldDelegate.isDark != isDark ||
      oldDelegate.ultraSubtle != ultraSubtle;
}
