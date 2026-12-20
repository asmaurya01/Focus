import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/widgets/glass_card.dart';

class SunPositionCard extends StatefulWidget {
  final String sunriseText;
  final String sunsetText;
  final double progress; // 0.0 (sunrise) to 1.0 (sunset)

  const SunPositionCard({
    super.key,
    required this.sunriseText,
    required this.sunsetText,
    required this.progress,
  });

  @override
  State<SunPositionCard> createState() => _SunPositionCardState();
}

class _SunPositionCardState extends State<SunPositionCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = Theme.of(context).colorScheme.primary;
    final clampedProgress = widget.progress.clamp(0.0, 1.0);

    return GlassCard(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 98,
            width: double.infinity,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: clampedProgress),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOutCubic,
              builder: (context, animatedProgress, _) {
                return AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, __) {
                    return CustomPaint(
                      painter: _SunWavePainter(
                        progress: animatedProgress,
                        pulse: _pulseController.value,
                        accent: accent,
                        isDark: isDark,
                      ),
                    );
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _TimeBadge(
                icon: Icons.wb_twilight_rounded,
                label: 'Sunrise',
                time: widget.sunriseText,
                color: accent,
                alignEnd: false,
              ),
              _TimeBadge(
                icon: Icons.wb_sunny_outlined,
                label: 'Sunset',
                time: widget.sunsetText,
                color: const Color(0xFFEF6C57),
                alignEnd: true,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TimeBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final String time;
  final Color color;
  final bool alignEnd;

  const _TimeBadge({
    required this.icon,
    required this.label,
    required this.time,
    required this.color,
    required this.alignEnd,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColumn = Column(
      crossAxisAlignment:
          alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: isDark ? Colors.white60 : Colors.black54,
                fontSize: 11.5,
              ),
        ),
        Text(
          time,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
      ],
    );

    final iconWidget = Icon(icon, size: 22, color: color);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: alignEnd
          ? [textColumn, const SizedBox(width: 8), iconWidget]
          : [iconWidget, const SizedBox(width: 8), textColumn],
    );
  }
}

class _SunWavePainter extends CustomPainter {
  final double progress;
  final double pulse;
  final Color accent;
  final bool isDark;

  _SunWavePainter({
    required this.progress,
    required this.pulse,
    required this.accent,
    required this.isDark,
  });

  // Smooth S-curve: dips below horizon at ends, rises smoothly in center
  double _waveY(double t, double horizonY, double amplitude) {
    // cos from -pi to +pi gives -1 at ends, +1 at center
    final v = -math.cos(t * 2 * math.pi); // range -1 .. +1
    return horizonY - (v * amplitude);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final horizonY = size.height * 0.64;
    final width = size.width;
    final amplitude = size.height * 0.34;

    // Dashed horizon line
    final horizonPaint = Paint()
      ..color = accent.withOpacity(isDark ? 0.28 : 0.26)
      ..strokeWidth = 1.4;
    const dashWidth = 5.0;
    const dashSpace = 5.0;
    double startX = 0;
    while (startX < width) {
      canvas.drawLine(
        Offset(startX, horizonY),
        Offset(math.min(startX + dashWidth, width), horizonY),
        horizonPaint,
      );
      startX += dashWidth + dashSpace;
    }

    // Build full S-wave path
    final fullPath = Path();
    const steps = 100;
    for (int i = 0; i <= steps; i++) {
      final t = i / steps;
      final x = t * width;
      final y = _waveY(t, horizonY, amplitude);
      if (i == 0) {
        fullPath.moveTo(x, y);
      } else {
        fullPath.lineTo(x, y);
      }
    }

    // Subtle full wave line
    final trackPaint = Paint()
      ..color = accent.withOpacity(isDark ? 0.30 : 0.38)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(fullPath, trackPaint);

    // Fill only the day portion (above horizon: t from 0.25 to 0.75)
    final fillPath = Path();
    bool started = false;
    for (int i = 0; i <= steps; i++) {
      final t = i / steps;
      if (t < 0.25 || t > 0.75) continue;
      final x = t * width;
      final y = _waveY(t, horizonY, amplitude);
      if (!started) {
        fillPath.moveTo(x, horizonY);
        started = true;
      }
      fillPath.lineTo(x, y);
    }
    if (started) {
      fillPath.lineTo(0.75 * width, horizonY);
      fillPath.close();
      final fillPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            accent.withOpacity(isDark ? 0.34 : 0.28),
            accent.withOpacity(0.02),
          ],
        ).createShader(Rect.fromLTWH(0, horizonY - amplitude, width, amplitude));
      canvas.drawPath(fillPath, fillPaint);
    }

    // Map sunrise(0)->sunset(1) to the upper crest t = 0.25..0.75
    final sunT = 0.25 + (progress * 0.50);
    final sunPos = Offset(sunT * width, _waveY(sunT, horizonY, amplitude));

    // Active line from sunrise (0.25) to current sun position
    final activePath = Path();
    for (int i = 0; i <= steps; i++) {
      final t = i / steps;
      if (t < 0.25 || t > sunT) continue;
      final x = t * width;
      final y = _waveY(t, horizonY, amplitude);
      if (activePath.getBounds().isEmpty) {
        activePath.moveTo(x, y);
      } else {
        activePath.lineTo(x, y);
      }
    }
    canvas.drawPath(
      activePath,
      Paint()
        ..color = accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round,
    );

    // Glowing Sun dot
    final glowRadius = 12.0 + (pulse * 4.5);
    canvas.drawCircle(
      sunPos,
      glowRadius,
      Paint()..color = accent.withOpacity(0.24),
    );
    canvas.drawCircle(
      sunPos,
      8.0,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      sunPos,
      5.8,
      Paint()..color = accent,
    );
  }

  @override
  bool shouldRepaint(covariant _SunWavePainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.pulse != pulse ||
        oldDelegate.accent != accent ||
        oldDelegate.isDark != isDark;
  }
}
