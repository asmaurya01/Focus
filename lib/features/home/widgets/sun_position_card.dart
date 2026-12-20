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
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.wb_sunny_outlined, size: 18, color: accent),
              const SizedBox(width: 8),
              Text(
                'Sun Position',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const Spacer(),
              Text(
                '${(clampedProgress * 100).round()}% day',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: isDark ? Colors.white60 : Colors.black54,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 92,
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
                      painter: _SunArcPainter(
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
          const SizedBox(height: 10),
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
                icon: Icons.nights_stay_outlined,
                label: 'Sunset',
                time: widget.sunsetText,
                color: accent,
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

    final iconWidget = Icon(icon, size: 20, color: color);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: alignEnd
          ? [textColumn, const SizedBox(width: 8), iconWidget]
          : [iconWidget, const SizedBox(width: 8), textColumn],
    );
  }
}

class _SunArcPainter extends CustomPainter {
  final double progress;
  final double pulse;
  final Color accent;
  final bool isDark;

  _SunArcPainter({
    required this.progress,
    required this.pulse,
    required this.accent,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final horizonY = size.height * 0.78;
    final width = size.width;
    final amplitude = size.height * 0.62;

    // Dashed horizon line
    final horizonPaint = Paint()
      ..color = (isDark ? Colors.white : Colors.black).withOpacity(0.14)
      ..strokeWidth = 1.2;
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

    // Full arc path
    final fullPath = Path();
    const steps = 80;
    for (int i = 0; i <= steps; i++) {
      final t = i / steps;
      final x = t * width;
      final y = horizonY - math.sin(t * math.pi) * amplitude;
      if (i == 0) {
        fullPath.moveTo(x, y);
      } else {
        fullPath.lineTo(x, y);
      }
    }

    final trackPaint = Paint()
      ..color = accent.withOpacity(isDark ? 0.22 : 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(fullPath, trackPaint);

    // Active progress arc + soft fill
    final activePath = Path();
    final fillPath = Path()..moveTo(0, horizonY);
    final activeSteps = (steps * progress).round().clamp(1, steps);
    Offset sunPos = Offset(0, horizonY);

    for (int i = 0; i <= activeSteps; i++) {
      final t = (i / steps).clamp(0.0, progress);
      final x = t * width;
      final y = horizonY - math.sin(t * math.pi) * amplitude;
      if (i == 0) {
        activePath.moveTo(x, y);
      } else {
        activePath.lineTo(x, y);
      }
      fillPath.lineTo(x, y);
      sunPos = Offset(x, y);
    }
    fillPath.lineTo(sunPos.dx, horizonY);
    fillPath.close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          accent.withOpacity(isDark ? 0.28 : 0.24),
          accent.withOpacity(0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, width, horizonY));
    canvas.drawPath(fillPath, fillPaint);

    final activePaint = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(activePath, activePaint);

    // Animated pulsing sun glow
    final glowRadius = 11.0 + (pulse * 5.0);
    canvas.drawCircle(
      sunPos,
      glowRadius,
      Paint()..color = accent.withOpacity(0.24),
    );
    canvas.drawCircle(
      sunPos,
      6.5,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      sunPos,
      4.5,
      Paint()..color = accent,
    );
  }

  @override
  bool shouldRepaint(covariant _SunArcPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.pulse != pulse ||
        oldDelegate.accent != accent ||
        oldDelegate.isDark != isDark;
  }
}
