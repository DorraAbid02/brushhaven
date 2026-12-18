import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';
import 'brush_haven_logo.dart';

/// Silky 60/120fps animated artistic startup loader with theme-matched backdrop
/// curves, rotating pigment halo, and floating BrushHaven emblem.
class ArtisticSplashLoader extends StatefulWidget {
  const ArtisticSplashLoader({
    super.key,
    required this.colors,
  });

  final AppThemeColors colors;

  @override
  State<ArtisticSplashLoader> createState() => _ArtisticSplashLoaderState();
}

class _ArtisticSplashLoaderState extends State<ArtisticSplashLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _enterAnim;

  static const _pigments = <Color>[
    Color(0xFFFF5E7E),
    Color(0xFFF59E0B),
    Color(0xFF10B981),
    Color(0xFF3B82F6),
    Color(0xFF8B5CF6),
  ];

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..repeat();
    _enterAnim = CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0.0, 0.14, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = widget.colors;
    return Scaffold(
      key: const ValueKey('screen_artistic_loader'),
      backgroundColor: colors.background,
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        color: colors.background,
        child: Stack(
          children: [
            Positioned.fill(
              child: RepaintBoundary(
                child: AnimatedBuilder(
                  animation: _ctrl,
                  builder: (_, _) => CustomPaint(
                    painter: _ArtisticBackdropSweepPainter(
                      progress: _ctrl.value,
                      accent: colors.accent,
                      isDark: colors.isDark,
                    ),
                  ),
                ),
              ),
            ),
            Center(
              child: AnimatedBuilder(
                animation: _enterAnim,
                builder: (_, child) {
                  final enter = _enterAnim.value.clamp(0.0, 1.0);
                  return Opacity(
                    opacity: 0.35 + 0.65 * enter,
                    child: Transform.scale(
                      scale: 0.92 + 0.08 * enter,
                      child: child,
                    ),
                  );
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    RepaintBoundary(
                      child: AnimatedBuilder(
                        animation: _ctrl,
                        builder: (_, child) {
                          final angle = _ctrl.value * math.pi * 2;
                          final wave = math.sin(angle * 2);
                          final breath = 1.0 + 0.032 * wave;
                          final dy = -3.0 * wave;
                          return SizedBox(
                            width: 172,
                            height: 172,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                // Soft rotating pigment ring halo (no expensive per-frame blur)
                                Transform.rotate(
                                  angle: angle,
                                  child: Container(
                                    width: 140,
                                    height: 140,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: SweepGradient(
                                        colors: [
                                          for (final p in _pigments)
                                            p.withValues(
                                              alpha: colors.isDark ? 0.32 : 0.22,
                                            ),
                                          _pigments.first.withValues(
                                            alpha: colors.isDark ? 0.32 : 0.22,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                // Orbiting watercolor droplets with translucent aura ring
                                for (int i = 0; i < _pigments.length; i++)
                                  Transform.translate(
                                    offset: Offset(
                                      math.cos(angle + i * (math.pi * 2 / 5)) *
                                          70,
                                      math.sin(angle + i * (math.pi * 2 / 5)) *
                                          70,
                                    ),
                                    child: Container(
                                      width: i.isEven ? 15 : 12,
                                      height: i.isEven ? 15 : 12,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: _pigments[i]
                                            .withValues(alpha: 0.22),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Container(
                                        width: i.isEven ? 9 : 7,
                                        height: i.isEven ? 9 : 7,
                                        decoration: BoxDecoration(
                                          color: _pigments[i],
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ),
                                  ),
                                // Breathing floating BrushHaven logo emblem
                                Transform.translate(
                                  offset: Offset(0, dy),
                                  child: Transform.scale(
                                    scale: breath,
                                    child: child,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                        child: BrushHavenBadge(
                          size: 92,
                          borderColor: colors.accent.withValues(alpha: 0.28),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'BrushHaven',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.6,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Artistic Coloring Atelier',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: colors.textSecondary,
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Smooth pigment wave dots
                    RepaintBoundary(
                      child: AnimatedBuilder(
                        animation: _ctrl,
                        builder: (_, _) {
                          return Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (int i = 0; i < _pigments.length; i++)
                                Builder(
                                  builder: (_) {
                                    final phase =
                                        (_ctrl.value * 3 - i * 0.14) % 1.0;
                                    final lift = -5.5 *
                                        math.max(0.0, math.sin(phase * math.pi));
                                    final scale = 0.88 +
                                        0.28 *
                                            math.max(
                                              0.0,
                                              math.sin(phase * math.pi),
                                            );
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 5,
                                      ),
                                      child: Transform.translate(
                                        offset: Offset(0, lift),
                                        child: Transform.scale(
                                          scale: scale,
                                          child: Container(
                                            width: 8.5,
                                            height: 8.5,
                                            decoration: BoxDecoration(
                                              color: _pigments[i],
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ArtisticBackdropSweepPainter extends CustomPainter {
  const _ArtisticBackdropSweepPainter({
    required this.progress,
    required this.accent,
    required this.isDark,
  });

  final double progress;
  final Color accent;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final shift = math.sin(progress * math.pi * 2) * 14.0;

    final sweepPaint = Paint()
      ..color = accent.withValues(alpha: isDark ? 0.12 : 0.08)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 40;

    final arcTop = Path()
      ..moveTo(-24, size.height * 0.24 + shift)
      ..cubicTo(
        size.width * 0.34,
        size.height * 0.08 - shift,
        size.width * 0.72,
        size.height * 0.32 + shift,
        size.width + 28,
        size.height * 0.15 - shift,
      );
    canvas.drawPath(arcTop, sweepPaint);

    final warmPaint = Paint()
      ..color = const Color(0xFFEC4899).withValues(alpha: isDark ? 0.09 : 0.06)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 32;

    final arcBottom = Path()
      ..moveTo(-20, size.height * 0.84 - shift)
      ..cubicTo(
        size.width * 0.38,
        size.height * 0.70 + shift,
        size.width * 0.68,
        size.height * 0.90 - shift,
        size.width + 24,
        size.height * 0.76 + shift,
      );
    canvas.drawPath(arcBottom, warmPaint);
  }

  @override
  bool shouldRepaint(covariant _ArtisticBackdropSweepPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.accent != accent ||
      oldDelegate.isDark != isDark;
}
