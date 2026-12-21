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
  final VoidCallback? onLongPress;

  const SunPositionCard({
    super.key,
    required this.sunriseText,
    required this.sunsetText,
    required this.countdownText,
    required this.progress,
    required this.isDay,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final secondary = Theme.of(context).colorScheme.secondary;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textMuted = isDark ? Colors.white60 : const Color(0xFF475569);

    return GestureDetector(
      onLongPress: onLongPress,
      child: GlassCard(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
        borderRadius: 26,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top Row: Left Pill + Right 3-Dot Placeholder
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Pill (Sunset in... / Sunrise in...)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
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
                        size: 13.5,
                        color: accent,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        countdownText,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: textPrimary,
                          letterSpacing: -0.1,
                        ),
                      ),
                    ],
                  ),
                ),

                // 3 Dots Placeholder
                Row(
                  children: List.generate(
                    3,
                    (i) => Container(
                      width: 5,
                      height: 5,
                      margin: const EdgeInsets.only(left: 4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i == 0 ? accent : textMuted.withOpacity(0.35),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Butter-Smooth Cosine Wave Arc (no kink!)
            SizedBox(
              height: 88,
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(end: progress.clamp(0.0, 1.0)),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeInOutCubic,
                builder: (context, animatedProgress, _) {
                  return CustomPaint(
                    painter: _SunWavePainter(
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
            const SizedBox(height: 10),

            // Bottom Row: Sunrise | Sunset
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
                            fontSize: 13.5,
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
                            fontSize: 13.5,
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
      ),
    );
  }
}

class _SunWavePainter extends CustomPainter {
  final double progress;
  final bool isDay;
  final bool isDark;
  final Color accent;
  final Color secondary;

  _SunWavePainter({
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
    final midY = h * 0.62;      // Balanced horizon line
    final amplitude = h * 0.32; // Same amplitude up & down = 100% smooth curve

    // 1. Dashed horizon baseline
    final dashPaint = Paint()
      ..color = isDark
          ? Colors.white.withOpacity(0.18)
          : const Color(0xFF475569).withOpacity(0.22)
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;

    const dashWidth = 4.0;
    const dashSpace = 6.0;
    double x = 0;
    while (x < w) {
      canvas.drawLine(
        Offset(x, midY),
        Offset(math.min(x + dashWidth, w), midY),
        dashPaint,
      );
      x += dashWidth + dashSpace;
    }

    // Pure smooth cosine wave:
    // t = 0.25 -> exact Sunrise crossing (py == midY)
    // t = 0.50 -> exact Noon peak
    // t = 0.75 -> exact Sunset crossing (py == midY)
    Offset pointAt(double t) {
      final px = t * w;
      final py = midY - (-math.cos(t * 2 * math.pi)) * amplitude;
      return Offset(px, py);
    }

    // 2. Full wave path
    final fullPath = Path();
    for (int i = 0; i <= 100; i++) {
      final p = pointAt(i / 100);
      if (i == 0) {
        fullPath.moveTo(p.dx, p.dy);
      } else {
        fullPath.lineTo(p.dx, p.dy);
      }
    }

    // Soft theme glow fill under the daytime arc
    final bgFillPath = Path()..moveTo(0.25 * w, midY);
    for (int i = 25; i <= 75; i++) {
      final p = pointAt(i / 100);
      bgFillPath.lineTo(p.dx, p.dy);
    }
    bgFillPath.lineTo(0.75 * w, midY);
    bgFillPath.close();

    canvas.drawPath(
      bgFillPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            accent.withOpacity(isDark ? 0.16 : 0.12),
            Colors.transparent,
          ],
        ).createShader(Rect.fromLTWH(0, midY - amplitude, w, amplitude)),
    );

    // Theme-synced wave stroke
    canvas.drawPath(
      fullPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            accent.withOpacity(0.18),
            accent.withOpacity(0.85),
            secondary.withOpacity(0.85),
            secondary.withOpacity(0.18),
          ],
        ).createShader(Rect.fromLTWH(0, 0, w, h))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round,
    );

    // 3. Indicator position (exact crossing at Sunrise & Sunset)
    // Day: Sun moves left -> right ABOVE horizon (0.25 -> 0.75)
    // Night: Moon moves right -> left ABOVE horizon (0.75 -> 0.25)
    final indicatorT = isDay
        ? (0.25 + progress * 0.50)
        : (0.75 - progress * 0.50);
    final pos = pointAt(indicatorT);

    // Outer ambient glow
    canvas.drawCircle(
      pos,
      14,
      Paint()
        ..color = (isDay ? accent : secondary).withOpacity(isDark ? 0.35 : 0.28)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );

    if (isDay) {
      // Glowing Sun dot
      canvas.drawCircle(pos, 7.2, Paint()..color = accent);
      canvas.drawCircle(pos, 4.0, Paint()..color = Colors.white);
    } else {
      // Glowing Crescent Moon dot
      canvas.drawCircle(pos, 7.6, Paint()..color = secondary);
      final cutoutCenter = Offset(pos.dx - 2.8, pos.dy - 2.0);
      canvas.drawCircle(
        cutoutCenter,
        5.8,
        Paint()
          ..color = isDark ? const Color(0xFF141824) : const Color(0xFFFDF7FA),
      );
      canvas.drawCircle(
        pos,
        7.6,
        Paint()
          ..color = Colors.white.withOpacity(0.35)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SunWavePainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.isDay != isDay ||
        oldDelegate.isDark != isDark ||
        oldDelegate.accent != accent ||
        oldDelegate.secondary != secondary;
  }
}
