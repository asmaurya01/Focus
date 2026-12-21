import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:shared_preferences/shared_preferences.dart';
import 'hourglass_timer.dart';

/// Swipeable Clock Card holding all 6 minimalist watch presets.
/// Zero pagination dots on the card to keep it clean alongside the Weather card.
class SwipeableClockCard extends StatefulWidget {
  final Color accentColor;
  final bool isDark;
  final bool demoHourglass;

  const SwipeableClockCard({
    super.key,
    required this.accentColor,
    required this.isDark,
    this.demoHourglass = false,
  });

  @override
  State<SwipeableClockCard> createState() => _SwipeableClockCardState();
}

class _SwipeableClockCardState extends State<SwipeableClockCard> {
  static const String _prefKey = 'focus_clock_preset_index';
  PageController? _pageController;
  Timer? _timer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadSavedPreset();
    // Smooth 100ms tick for sweeping analog hands and orbit dots
    _timer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (mounted) {
        setState(() => _now = DateTime.now());
      }
    });
  }

  Future<void> _loadSavedPreset() async {
    final prefs = await SharedPreferences.getInstance();
    final savedIndex = prefs.getInt(_prefKey) ?? 0;
    if (!mounted) return;
    setState(() {
      _pageController = PageController(initialPage: savedIndex.clamp(0, 5));
    });
  }

  Future<void> _savePreset(int index) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_prefKey, index);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textColor = widget.isDark ? Colors.white : const Color(0xFF0F172A);
    final subColor = widget.isDark
        ? Colors.white.withValues(alpha: 0.65)
        : const Color(0xFF475569);
    final controller = _pageController;

    return SizedBox(
      // Keeps consistent height with your Weather Card
      height: 184,
      child: controller == null
          ? _buildPreset0(textColor, subColor)
          : PageView(
              controller: controller,
              onPageChanged: _savePreset,
              physics: const BouncingScrollPhysics(),
              children: [
                _buildPreset0(textColor, subColor), // Stacked + Hourglass
                _buildAnalogPreset(textColor, subColor, AnalogStyle.classic),
                _buildAnalogPreset(textColor, subColor, AnalogStyle.roman),
                _buildOrbitPreset(textColor, subColor),
                _buildFlipPreset(textColor, subColor),
                _buildSecondsRingPreset(textColor, subColor),
              ],
            ),
    );
  }

  // ---------------------------------------------------------------------------
  // PRESET 0: Stacked Oxanium Time + Optically Aligned Hourglass (Default)
  // ---------------------------------------------------------------------------
  Widget _buildPreset0(Color textColor, Color subColor) {
    final hh = DateFormat('HH').format(_now);
    final mm = DateFormat('mm').format(_now);
    final dateStr = DateFormat('EEE, d MMM yyyy').format(_now);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Unchanged Oxanium stacked time
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hh,
                    style: GoogleFonts.oxanium(
                      fontSize: 58,
                      fontWeight: FontWeight.w800,
                      height: 0.88,
                      color: textColor,
                    ),
                  ),
                  Text(
                    mm,
                    style: GoogleFonts.oxanium(
                      fontSize: 58,
                      fontWeight: FontWeight.w800,
                      height: 0.88,
                      color: textColor,
                    ),
                  ),
                ],
              ),
              // 78x36 Hourglass inside 100x100 box so 180° flip never clips
              SizedBox(
                width: 72,
                height: 100,
                child: OverflowBox(
                  maxWidth: 100,
                  maxHeight: 100,
                  child: HourglassTimer(
                    accentColor: widget.accentColor,
                    isDark: widget.isDark,
                    canvasSize: 100,
                    glassHeight: 78,
                    glassWidth: 36,
                    demoMode: widget.demoHourglass,
                  ),
                ),
              ),
            ],
          ),
        ),
        Text(
          dateStr,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
            color: subColor,
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // PRESET 1 & 2: Classic Luxury Analog & Roman Minimal Analog
  // ---------------------------------------------------------------------------
  Widget _buildAnalogPreset(
    Color textColor,
    Color subColor,
    AnalogStyle style,
  ) {
    final dateStr = DateFormat('EEE, d MMM').format(_now);
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Center(
            child: AspectRatio(
              aspectRatio: 1,
              child: CustomPaint(
                painter: _AnalogClockPainter(
                  time: _now,
                  accentColor: widget.accentColor,
                  isDark: widget.isDark,
                  style: style,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          dateStr,
          style: TextStyle(fontSize: 12, color: subColor, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // PRESET 3: Concentric Orbit Analog
  // ---------------------------------------------------------------------------
  Widget _buildOrbitPreset(Color textColor, Color subColor) {
    final dateStr = DateFormat('HH:mm • EEE').format(_now);
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Center(
            child: AspectRatio(
              aspectRatio: 1,
              child: CustomPaint(
                painter: _OrbitClockPainter(
                  time: _now,
                  accentColor: widget.accentColor,
                  isDark: widget.isDark,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          dateStr,
          style: TextStyle(fontSize: 12, color: subColor, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // PRESET 4: Retro Flip Clock
  // ---------------------------------------------------------------------------
  Widget _buildFlipPreset(Color textColor, Color subColor) {
    final hh = DateFormat('HH').format(_now);
    final mm = DateFormat('mm').format(_now);
    final dateStr = DateFormat('EEE, d MMM yyyy').format(_now);

    Widget buildTile(String value) {
      return Container(
        width: 62,
        height: 76,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: widget.isDark
              ? Colors.white.withValues(alpha: 0.08)
              : Colors.black.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: widget.isDark
                ? Colors.white.withValues(alpha: 0.14)
                : Colors.black.withValues(alpha: 0.10),
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Text(
              value,
              style: GoogleFonts.oxanium(
                fontSize: 38,
                fontWeight: FontWeight.w700,
                color: textColor,
              ),
            ),
            // Center split hinge line
            Container(
              height: 1.2,
              color: widget.isDark
                  ? Colors.black.withValues(alpha: 0.45)
                  : Colors.white.withValues(alpha: 0.70),
            ),
          ],
        ),
      );
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              buildTile(hh),
              const SizedBox(width: 8),
              buildTile(mm),
            ],
          ),
        ),
        Text(
          dateStr,
          style: TextStyle(fontSize: 12.5, color: subColor, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // PRESET 5: Circular Seconds Ring
  // ---------------------------------------------------------------------------
  Widget _buildSecondsRingPreset(Color textColor, Color subColor) {
    final hhmm = DateFormat('HH:mm').format(_now);
    final dateStr = DateFormat('EEE, d MMM').format(_now);
    final secProgress = (_now.second * 1000 + _now.millisecond) / 60000.0;

    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Center(
            child: AspectRatio(
              aspectRatio: 1,
              child: CustomPaint(
                painter: _SecondsRingPainter(
                  progress: secProgress,
                  accentColor: widget.accentColor,
                  isDark: widget.isDark,
                ),
                child: Center(
                  child: Text(
                    hhmm,
                    style: GoogleFonts.oxanium(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: textColor,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          dateStr,
          style: TextStyle(fontSize: 12, color: subColor, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}

// =============================================================================
// CUSTOM PAINTERS
// =============================================================================

enum AnalogStyle { classic, roman }

class _AnalogClockPainter extends CustomPainter {
  final DateTime time;
  final Color accentColor;
  final bool isDark;
  final AnalogStyle style;

  _AnalogClockPainter({
    required this.time,
    required this.accentColor,
    required this.isDark,
    required this.style,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 4;

    // Outer glass bezel
    final bgPaint = Paint()
      ..color = isDark
          ? Colors.white.withValues(alpha: 0.05)
          : Colors.black.withValues(alpha: 0.04);
    final borderPaint = Paint()
      ..color = isDark
          ? Colors.white.withValues(alpha: 0.20)
          : Colors.black.withValues(alpha: 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    canvas.drawCircle(center, radius, bgPaint);
    canvas.drawCircle(center, radius, borderPaint);

    // Markers
    if (style == AnalogStyle.classic) {
      for (int i = 0; i < 12; i++) {
        final angle = (i * 30 - 90) * math.pi / 180;
        final isMain = i % 3 == 0;
        final innerR = radius - (isMain ? 12 : 7);
        final outerR = radius - 4;
        final p1 = Offset(center.dx + math.cos(angle) * innerR, center.dy + math.sin(angle) * innerR);
        final p2 = Offset(center.dx + math.cos(angle) * outerR, center.dy + math.sin(angle) * outerR);
        canvas.drawLine(
          p1,
          p2,
          Paint()
            ..color = isMain
                ? accentColor
                : (isDark ? Colors.white54 : Colors.black45)
            ..strokeWidth = isMain ? 2.2 : 1.2
            ..strokeCap = StrokeCap.round,
        );
      }
    } else {
      // Roman numerals XII, III, VI, IX
      const romans = {0: 'XII', 3: 'III', 6: 'VI', 9: 'IX'};
      romans.forEach((hour, label) {
        final angle = (hour * 30 - 90) * math.pi / 180;
        final r = radius - 14;
        final tp = TextPainter(
          text: TextSpan(
            text: label,
            style: TextStyle(
              color: isDark ? Colors.white70 : Colors.black87,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(
          canvas,
          Offset(
            center.dx + math.cos(angle) * r - tp.width / 2,
            center.dy + math.sin(angle) * r - tp.height / 2,
          ),
        );
      });
    }

    // Angles
    final sec = time.second + time.millisecond / 1000.0;
    final min = time.minute + sec / 60.0;
    final hr = (time.hour % 12) + min / 60.0;

    void drawHand(double angleDeg, double length, double width, Color color) {
      final a = (angleDeg - 90) * math.pi / 180;
      canvas.drawLine(
        center,
        Offset(center.dx + math.cos(a) * length, center.dy + math.sin(a) * length),
        Paint()
          ..color = color
          ..strokeWidth = width
          ..strokeCap = StrokeCap.round,
      );
    }

    final handColor = isDark ? Colors.white : const Color(0xFF0F172A);
    drawHand(hr * 30, radius * 0.50, 3.0, handColor);
    drawHand(min * 6, radius * 0.72, 2.0, handColor);
    drawHand(sec * 6, radius * 0.80, 1.3, accentColor);

    // Center jewel pin
    canvas.drawCircle(center, 3.2, Paint()..color = accentColor);
    canvas.drawCircle(center, 1.4, Paint()..color = isDark ? Colors.black : Colors.white);
  }

  @override
  bool shouldRepaint(covariant _AnalogClockPainter oldDelegate) => true;
}

class _OrbitClockPainter extends CustomPainter {
  final DateTime time;
  final Color accentColor;
  final bool isDark;

  _OrbitClockPainter({
    required this.time,
    required this.accentColor,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxR = math.min(size.width, size.height) / 2 - 6;

    final trackPaint = Paint()
      ..color = isDark
          ? Colors.white.withValues(alpha: 0.14)
          : Colors.black.withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    final rSec = maxR;
    final rMin = maxR * 0.70;
    final rHr = maxR * 0.42;

    canvas.drawCircle(center, rSec, trackPaint);
    canvas.drawCircle(center, rMin, trackPaint);
    canvas.drawCircle(center, rHr, trackPaint);

    final sec = (time.second + time.millisecond / 1000.0) / 60.0;
    final min = (time.minute + sec) / 60.0;
    final hr = ((time.hour % 12) + min) / 12.0;

    void drawDot(double r, double progress, double dotR, Color color) {
      final a = progress * 2 * math.pi - math.pi / 2;
      final pos = Offset(center.dx + math.cos(a) * r, center.dy + math.sin(a) * r);
      canvas.drawCircle(
        pos,
        dotR + 3,
        Paint()
          ..color = color.withValues(alpha: 0.28)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
      canvas.drawCircle(pos, dotR, Paint()..color = color);
    }

    drawDot(rSec, sec, 3.8, accentColor);
    drawDot(rMin, min, 4.6, isDark ? Colors.white : const Color(0xFF0F172A));
    drawDot(rHr, hr, 5.4, accentColor.withValues(alpha: 0.85));
  }

  @override
  bool shouldRepaint(covariant _OrbitClockPainter oldDelegate) => true;
}

class _SecondsRingPainter extends CustomPainter {
  final double progress;
  final Color accentColor;
  final bool isDark;

  _SecondsRingPainter({
    required this.progress,
    required this.accentColor,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 6;

    // Background track
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = isDark
            ? Colors.white.withValues(alpha: 0.12)
            : Colors.black.withValues(alpha: 0.10)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.0,
    );

    // Active progress arc
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      progress * 2 * math.pi,
      false,
      Paint()
        ..color = accentColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.0
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _SecondsRingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.accentColor != accentColor;
}
