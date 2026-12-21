import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';

/// A sleek, minimalist, real-time 60-second physics Hourglass (Sand Timer)
/// that aligns optically flush with stacked Oxanium clock digits.
class HourglassTimer extends StatefulWidget {
  /// Accent color for the sand, neck glow, and end-caps (syncs with app theme).
  final Color accentColor;

  /// Whether the app is currently in dark mode.
  final bool isDark;

  /// Outer square canvas size to guarantee zero clipping during 180° flip.
  final double canvasSize;

  /// Visual height of the hourglass body inside the canvas.
  final double glassHeight;

  /// Visual width of the hourglass bulbs.
  final double glassWidth;

  /// Set to true if you want a fast 10s demo loop while testing.
  final bool demoMode;

  const HourglassTimer({
    super.key,
    required this.accentColor,
    required this.isDark,
    this.canvasSize = 100.0,
    this.glassHeight = 78.0,
    this.glassWidth = 36.0,
    this.demoMode = false,
  });

  @override
  State<HourglassTimer> createState() => _HourglassTimerState();
}

class _HourglassTimerState extends State<HourglassTimer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flipController;
  late final Animation<double> _flipCurve;

  Timer? _tickTimer;
  double _progress = 0.0; // 0.0 = top full, 1.0 = bottom full
  int _lastMinute = -1;
  bool _isFlipping = false;
  double _streamPhase = 0.0;

  // Lightweight particle offsets for falling grains
  final List<_SandGrain> _grains = List.generate(
    14,
    (i) => _SandGrain(
      t: i / 14.0,
      xOffset: (math.sin(i * 12.9898) * 0.5),
      speed: 0.85 + ((i * 37) % 10) * 0.04,
      radius: 0.85 + ((i * 17) % 5) * 0.14,
    ),
  );

  // Demo loop tracking
  DateTime _demoStart = DateTime.now();

  @override
  void initState() {
    super.initState();
    _lastMinute = DateTime.now().minute;

    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _flipCurve = CurvedAnimation(
      parent: _flipController,
      curve: Curves.easeInOutCubic,
    );

    _flipController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        // Atomic reset in the exact same frame so gravity always flows downward
        setState(() {
          _isFlipping = false;
          _progress = 0.0;
          _flipController.value = 0.0;
          if (widget.demoMode) {
            _demoStart = DateTime.now();
          }
        });
      }
    });

    // ~60 FPS tick for smooth falling grains and real-time drain
    _tickTimer = Timer.periodic(const Duration(milliseconds: 16), (_) {
      if (!mounted) return;
      _onTick();
    });
  }

  void _onTick() {
    final now = DateTime.now();

    if (!_isFlipping) {
      double nextProgress;
      bool shouldFlip = false;

      if (widget.demoMode) {
        final elapsedMs = now.difference(_demoStart).inMilliseconds;
        nextProgress = (elapsedMs / 10000.0).clamp(0.0, 1.0);
        if (elapsedMs >= 10000) {
          shouldFlip = true;
        }
      } else {
        // Real-time 60-second clock sync
        if (_lastMinute != -1 && now.minute != _lastMinute) {
          _lastMinute = now.minute;
          shouldFlip = true;
          nextProgress = 1.0;
        } else {
          _lastMinute = now.minute;
          nextProgress = ((now.second * 1000 + now.millisecond) / 60000.0)
              .clamp(0.0, 1.0);
        }
      }

      if (shouldFlip) {
        setState(() {
          _isFlipping = true;
          _progress = 1.0;
        });
        _flipController.forward(from: 0.0);
        return;
      }

      setState(() {
        _progress = nextProgress;
        _streamPhase += 0.04;
        for (final g in _grains) {
          g.t += 0.028 * g.speed;
          if (g.t > 1.0) g.t -= 1.0;
        }
      });
    } else {
      // Repaint during flip animation
      setState(() {});
    }
  }

  @override
  void dispose() {
    _tickTimer?.cancel();
    _flipController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = _isFlipping ? _flipCurve.value : 0.0;
    final angle = t * math.pi; // 0° -> 180°
    // Slight scale dip (1.0 -> 0.92 -> 1.0) adds natural physical weight during flip
    final scale = 1.0 - (0.08 * math.sin(t * math.pi));
    // Smooth stream fade out during flip, fade back in on start
    final streamOpacity = _isFlipping
        ? 0.0
        : (_progress < 0.03 ? (_progress / 0.03) : (_progress > 0.97 ? ((1.0 - _progress) / 0.03) : 1.0));

    return SizedBox(
      width: widget.canvasSize,
      height: widget.canvasSize,
      child: Center(
        child: Transform.rotate(
          angle: angle,
          child: Transform.scale(
            scale: scale,
            child: CustomPaint(
              size: Size(widget.glassWidth + 16, widget.glassHeight + 16),
              painter: _HourglassPainter(
                progress: _progress,
                streamOpacity: streamOpacity,
                streamPhase: _streamPhase,
                grains: _grains,
                accentColor: widget.accentColor,
                isDark: widget.isDark,
                glassHeight: widget.glassHeight,
                glassWidth: widget.glassWidth,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SandGrain {
  double t;
  final double xOffset;
  final double speed;
  final double radius;

  _SandGrain({
    required this.t,
    required this.xOffset,
    required this.speed,
    required this.radius,
  });
}

class _HourglassPainter extends CustomPainter {
  final double progress;
  final double streamOpacity;
  final double streamPhase;
  final List<_SandGrain> grains;
  final Color accentColor;
  final bool isDark;
  final double glassHeight;
  final double glassWidth;

  _HourglassPainter({
    required this.progress,
    required this.streamOpacity,
    required this.streamPhase,
    required this.grains,
    required this.accentColor,
    required this.isDark,
    required this.glassHeight,
    required this.glassWidth,
  });

  Path _buildBulbPath(double cx, double cy, double halfW, double halfH, double neckW) {
    final path = Path();
    // Top bulb outline (clockwise from top-left)
    path.moveTo(cx - halfW, cy - halfH);
    path.lineTo(cx + halfW, cy - halfH);
    path.cubicTo(
      cx + halfW, cy - halfH * 0.42,
      cx + neckW * 2.2, cy - halfH * 0.16,
      cx + neckW, cy,
    );
    // Bottom bulb outline
    path.cubicTo(
      cx + neckW * 2.2, cy + halfH * 0.16,
      cx + halfW, cy + halfH * 0.42,
      cx + halfW, cy + halfH,
    );
    path.lineTo(cx - halfW, cy + halfH);
    path.cubicTo(
      cx - halfW, cy + halfH * 0.42,
      cx - neckW * 2.2, cy + halfH * 0.16,
      cx - neckW, cy,
    );
    path.cubicTo(
      cx - neckW * 2.2, cy - halfH * 0.16,
      cx - halfW, cy - halfH * 0.42,
      cx - halfW, cy - halfH,
    );
    path.close();
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final halfW = glassWidth / 2;
    final capH = 4.0;
    final halfH = (glassHeight / 2) - capH;
    final neckW = 1.6;

    final bulbPath = _buildBulbPath(cx, cy, halfW, halfH, neckW);

    // 1. Subtle glass fill
    final glassBg = Paint()
      ..color = isDark
          ? Colors.white.withValues(alpha: 0.05)
          : Colors.black.withValues(alpha: 0.04)
      ..style = PaintingStyle.fill;
    canvas.drawPath(bulbPath, glassBg);

    // 2. Clip inside the glass bulb for sand & falling stream
    canvas.save();
    canvas.clipPath(bulbPath);

    final sandPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          accentColor.withValues(alpha: 0.95),
          Color.lerp(accentColor, isDark ? Colors.black : Colors.white, 0.20)!,
        ],
      ).createShader(Rect.fromLTRB(cx - halfW, cy - halfH, cx + halfW, cy + halfH));

    // --- Top Bulb Sand (with concave funnel dip) ---
    final remain = (1.0 - progress).clamp(0.0, 1.0);
    if (remain > 0.01) {
      final fillTopY = cy - (halfH * math.pow(remain, 0.65).toDouble());
      final funnelDepth = (progress > 0.04 && remain > 0.06)
          ? (math.min(6.0, (cy - fillTopY) * 0.45) * math.sin(remain * math.pi))
          : 0.0;

      final topSand = Path()
        ..moveTo(cx - halfW - 2, fillTopY)
        ..quadraticBezierTo(cx, fillTopY + funnelDepth * 2.0, cx + halfW + 2, fillTopY)
        ..lineTo(cx + halfW + 2, cy + 1)
        ..lineTo(cx - halfW - 2, cy + 1)
        ..close();
      canvas.drawPath(topSand, sandPaint);
    }

    // --- Bottom Bulb Sand (conical mound / pile growth) ---
    final pileProgress = progress.clamp(0.0, 1.0);
    if (pileProgress > 0.01) {
      final baseBottomY = cy + halfH;
      final moundHeight = halfH * 0.86 * math.pow(pileProgress, 0.72).toDouble();
      final peakY = baseBottomY - moundHeight;
      final coneBoost = math.sin(pileProgress * math.pi) * 4.2;

      final bottomSand = Path()
        ..moveTo(cx - halfW - 2, baseBottomY + 2)
        ..lineTo(cx - halfW - 2, peakY + coneBoost)
        ..quadraticBezierTo(cx, peakY - coneBoost * 0.7, cx + halfW + 2, peakY + coneBoost)
        ..lineTo(cx + halfW + 2, baseBottomY + 2)
        ..close();
      canvas.drawPath(bottomSand, sandPaint);
    }

    // --- Falling Stream & Gravity Grains ---
    if (streamOpacity > 0.01) {
      final targetY = cy + halfH - (halfH * 0.86 * math.pow(pileProgress, 0.72).toDouble());
      final streamPaint = Paint()
        ..color = accentColor.withValues(alpha: 0.85 * streamOpacity)
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round;

      canvas.drawLine(Offset(cx, cy), Offset(cx, math.max(cy + 2, targetY)), streamPaint);

      final grainPaint = Paint()
        ..color = accentColor.withValues(alpha: 0.92 * streamOpacity)
        ..style = PaintingStyle.fill;

      final dropDist = math.max(2.0, targetY - cy);
      for (final g in grains) {
        // Gravity acceleration (t^1.6)
        final gy = cy + math.pow(g.t, 1.6).toDouble() * dropDist;
        final gx = cx + g.xOffset * (1.2 + g.t * 1.6);
        canvas.drawCircle(Offset(gx, gy), g.radius, grainPaint);
      }
    }

    // Restore clip
    canvas.restore();

    // 3. Soft pinched neck glow
    final glowPaint = Paint()
      ..color = accentColor.withValues(alpha: isDark ? 0.35 : 0.25)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
    canvas.drawCircle(Offset(cx, cy), 4.0, glowPaint);

    // 4. Glass outline + sleek left specular reflection
    final outlinePaint = Paint()
      ..color = isDark
          ? Colors.white.withValues(alpha: 0.32)
          : Colors.black.withValues(alpha: 0.24)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;
    canvas.drawPath(bulbPath, outlinePaint);

    final highlightPaint = Paint()
      ..color = Colors.white.withValues(alpha: isDark ? 0.26 : 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..strokeCap = StrokeCap.round;
    final highlightPath = Path()
      ..moveTo(cx - halfW * 0.72, cy - halfH * 0.78)
      ..quadraticBezierTo(cx - halfW * 0.76, cy - halfH * 0.45, cx - neckW * 2.2, cy - halfH * 0.22);
    canvas.drawPath(highlightPath, highlightPaint);

    // 5. Sleek rounded top & bottom end-caps
    final capPaint = Paint()
      ..color = accentColor.withValues(alpha: isDark ? 0.85 : 0.90)
      ..style = PaintingStyle.fill;

    final topCap = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx, cy - halfH - capH / 2), width: glassWidth + 4, height: capH),
      const Radius.circular(2.5),
    );
    final bottomCap = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx, cy + halfH + capH / 2), width: glassWidth + 4, height: capH),
      const Radius.circular(2.5),
    );
    canvas.drawRRect(topCap, capPaint);
    canvas.drawRRect(bottomCap, capPaint);
  }

  @override
  bool shouldRepaint(covariant _HourglassPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.streamOpacity != streamOpacity ||
        oldDelegate.streamPhase != streamPhase ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.isDark != isDark;
  }
}
