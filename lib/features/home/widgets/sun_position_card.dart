import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/widgets/glass_card.dart';

class SunPositionCard extends StatelessWidget {
  final String sunriseText;
  final String sunsetText;
  final String countdownText;
  final double progress; // 0.0 -> 1.0 (left->right for Sun, right->left for Moon)
  final bool isDay;

  const SunPositionCard({
    super.key,
    required this.sunriseText,
    required this.sunsetText,
    required this.countdownText,
    required this.progress,
    required this.isDay,
  });

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final secondary = Theme.of(context).colorScheme.secondary;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textMuted = isDark ? Colors.white60 : const Color(0xFF475569);

    return GlassCard(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      borderRadius: 26,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top Row: Theme-synced countdown pill
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: accent.withOpacity(isDark ? 0.16 : 0.12),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: accent.withOpacity(0.28),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isDay
                        ? Icons.wb_twilight_rounded
                        : Icons.nights_stay_rounded,
                    size: 14,
                    color: accent,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    countdownText,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: textPrimary,
                      letterSpacing: -0.1,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Animated Sun / Moon Arc
          SizedBox(
            height: 92,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(end: progress.clamp(0.0, 1.0)),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeInOutCubic,
              builder: (context, animatedProgress, _) {
                return CustomPaint(
                  painter: _SunMoonArcPainter(
                    progress: animatedProgress,
                    isDay: isDay,
                    isDark: isDark,
                    accent: accent,
                    secondary: secondary,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 6),

          // Sunrise / Sunset Labels
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.wb_twilight_rounded,
                    size: 18,
                    color: accent,
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Sunrise',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: textMuted,
                        ),
                      ),
                      Text(
                        sunriseText,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: textPrimary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Sunset',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: textMuted,
                        ),
                      ),
                      Text(
                        sunsetText,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    Icons.wb_sunny_outlined,
                    size: 18,
                    color: secondary,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SunMoonArcPainter extends CustomPainter {
  final double progress;
  final bool isDay;
  final bool isDark;
  final Color accent;
  final Color secondary;

  _SunMoonArcPainter({
    required this.progress,
    required this.isDay,
    required this.isDark,
    required this.accent,
    required this.secondary,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final horizonY = h * 0.62;
    final arcAmplitude = h * 0.48;

    // 1. Dashed horizon baseline
    final dashPaint = Paint()
      ..color = isDark
          ? Colors.white.withOpacity(0.18)
          : const Color(0xFF475569).withOpacity(0.22)
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;

    const dashWidth = 4.0;
    const dashSpace = 6.0;
    double startX = 0;
    while (startX < w) {
      canvas.drawLine(
        Offset(startX, horizonY),
        Offset(math.min(startX + dashWidth, w), horizonY),
        dashPaint,
      );
      startX += dashWidth + dashSpace;
    }

    // Smooth wave curve point generator:
    // t = 0.0 (left/sunrise) -> t = 1.0 (right/sunset)
    Offset pointAt(double t) {
      final x = t * w;
      final y = horizonY - math.sin(t * math.pi) * arcAmplitude;
      return Offset(x, y);
    }

    // 2. Full background arc path
    final fullPath = Path();
    for (int i = 0; i <= 60; i++) {
      final p = pointAt(i / 60);
      if (i == 0) {
        fullPath.moveTo(p.dx, p.dy);
      } else {
        fullPath.lineTo(p.dx, p.dy);
      }
    }

    canvas.drawPath(
      fullPath,
      Paint()
        ..color = isDark
            ? Colors.white.withOpacity(0.12)
            : const Color(0xFF475569).withOpacity(0.14)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round,
    );

    // 3. Active Theme-Synced Progress Arc
    // Day: left (0.0) -> progress
    // Night: right (1.0) -> (1.0 - progress)
    final indicatorT = isDay ? progress : (1.0 - progress);
    final activeStart = isDay ? 0.0 : indicatorT;
    final activeEnd = isDay ? indicatorT : 1.0;

    final activePath = Path();
    final fillPath = Path();
    const steps = 48;
    for (int i = 0; i <= steps; i++) {
      final t = activeStart + (activeEnd - activeStart) * (i / steps);
      final p = pointAt(t);
      if (i == 0) {
        activePath.moveTo(p.dx, p.dy);
        fillPath.moveTo(p.dx, horizonY);
        fillPath.lineTo(p.dx, p.dy);
      } else {
        activePath.lineTo(p.dx, p.dy);
        fillPath.lineTo(p.dx, p.dy);
      }
    }
    final endFillPoint = pointAt(activeEnd);
    fillPath.lineTo(endFillPoint.dx, horizonY);
    fillPath.close();

    // Soft theme gradient fill under the active arc
    final fillGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        accent.withOpacity(isDark ? 0.24 : 0.20),
        secondary.withOpacity(0.02),
      ],
    ).createShader(Rect.fromLTWH(0, 0, w, horizonY));

    canvas.drawPath(fillPath, Paint()..shader = fillGradient);

    // Theme gradient stroke
    final strokeGradient = LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: isDay ? [accent, secondary] : [secondary, accent],
    ).createShader(Rect.fromLTWH(0, 0, w, h));

    canvas.drawPath(
      activePath,
      Paint()
        ..shader = strokeGradient
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round,
    );

    // 4. Glowing Sun / Moon Indicator
    final pos = pointAt(indicatorT);

    // Outer ambient glow
    canvas.drawCircle(
      pos,
      15,
      Paint()
        ..color = (isDay ? accent : secondary).withOpacity(isDark ? 0.34 : 0.28)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );

    if (isDay) {
      // Sun ring + bright core
      canvas.drawCircle(pos, 7.2, Paint()..color = accent);
      canvas.drawCircle(
        pos,
        3.6,
        Paint()..color = Colors.white.withOpacity(0.95),
      );
    } else {
      // Crescent Moon indicator
      canvas.drawCircle(pos, 7.8, Paint()..color = secondary);
      final cutoutCenter = Offset(pos.dx - 3.0, pos.dy - 2.2);
      canvas.drawCircle(
        cutoutCenter,
        6.2,
        Paint()
          ..color = isDark ? const Color(0xFF1A1622) : const Color(0xFFFDF7FA),
      );
      canvas.drawCircle(
        pos,
        7.8,
        Paint()
          ..color = Colors.white.withOpacity(0.35)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SunMoonArcPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.isDay != isDay ||
        oldDelegate.isDark != isDark ||
        oldDelegate.accent != accent ||
        oldDelegate.secondary != secondary;
  }
}
