import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/widgets/glass_card.dart';

class StudyTimerCard extends StatefulWidget {
  const StudyTimerCard({super.key});

  @override
  State<StudyTimerCard> createState() => _StudyTimerCardState();
}

class _StudyTimerCardState extends State<StudyTimerCard>
    with SingleTickerProviderStateMixin {
  static const List<int> _presets = [25, 45, 60];
  static const List<String> _subjects = [
    'Quant',
    'Reasoning',
    'DI',
    'English',
    'Current Affairs',
  ];

  int _selectedMinutes = 25;
  int _subjectIndex = 0;
  late int _remainingSeconds;
  bool _isRunning = false;
  Timer? _countdownTimer;

  late final AnimationController _waveController;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = _selectedMinutes * 60;
    // Performance fix: Do NOT call ..repeat() here.
    // Wave animates only while the timer is actively running.
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    );
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _waveController.dispose();
    super.dispose();
  }

  int get _totalSeconds => _selectedMinutes * 60;

  double get _progress {
    if (_totalSeconds <= 0) return 0;
    // Wave fills up smoothly as timer progresses (minimum 22% visible when ready)
    final elapsedRatio = 1.0 - (_remainingSeconds / _totalSeconds);
    return (0.22 + (elapsedRatio * 0.78)).clamp(0.0, 1.0);
  }

  String get _formattedTime {
    final mins = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (_remainingSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  void _selectPreset(int minutes) {
    _countdownTimer?.cancel();
    _waveController.stop();
    setState(() {
      _isRunning = false;
      _selectedMinutes = minutes;
      _remainingSeconds = minutes * 60;
    });
  }

  void _cycleSubject() {
    setState(() {
      _subjectIndex = (_subjectIndex + 1) % _subjects.length;
    });
  }

  void _toggleTimer() {
    if (_isRunning) {
      _countdownTimer?.cancel();
      _waveController.stop();
      setState(() => _isRunning = false);
      return;
    }

    if (_remainingSeconds <= 0) {
      _remainingSeconds = _totalSeconds;
    }

    setState(() => _isRunning = true);
    _waveController.repeat();

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_remainingSeconds > 0) {
        setState(() => _remainingSeconds--);
      } else {
        timer.cancel();
        _waveController.stop();
        setState(() => _isRunning = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '$_selectedMinutes min ${_subjects[_subjectIndex]} session complete! 🎉',
            ),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    });
  }

  void _resetTimer() {
    _countdownTimer?.cancel();
    _waveController.stop();
    setState(() {
      _isRunning = false;
      _remainingSeconds = _totalSeconds;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = Theme.of(context).colorScheme.primary;
    final secondary = Theme.of(context).colorScheme.secondary;
    final textMuted = isDark ? Colors.white60 : const Color(0xFF64748B);

    return GlassCard(
      padding: const EdgeInsets.all(16),
      borderRadius: 26,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Left Side: Info, Subject Pill, Presets & Controls
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.timer_outlined,
                      size: 16,
                      color: accent,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Study Timer',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: textMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Tap to cycle subject
                GestureDetector(
                  onTap: _cycleSubject,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: accent.withOpacity(isDark ? 0.18 : 0.12),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: accent.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _subjects[_subjectIndex].toUpperCase(),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.4,
                            color: accent,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.swap_horiz_rounded,
                          size: 12,
                          color: accent,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Presets + Play/Pause & Reset Row
                Row(
                  children: [
                    ..._presets.map((mins) {
                      final active = _selectedMinutes == mins;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: GestureDetector(
                          onTap: () => _selectPreset(mins),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: active
                                  ? accent.withOpacity(isDark ? 0.28 : 0.16)
                                  : (isDark
                                      ? Colors.white.withOpacity(0.06)
                                      : Colors.black.withOpacity(0.05)),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: active ? accent : Colors.transparent,
                                width: 1,
                              ),
                            ),
                            child: Text(
                              '${mins}m',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: active ? accent : textMuted,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                    const SizedBox(width: 4),
                    GestureDetector(
                      onTap: _toggleTimer,
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: accent,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _isRunning
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          size: 18,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    if (_remainingSeconds != _totalSeconds) ...[
                      const SizedBox(width: 6),
                      GestureDetector(
                        onTap: _resetTimer,
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: isDark
                                ? Colors.white.withOpacity(0.08)
                                : Colors.black.withOpacity(0.06),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.refresh_rounded,
                            size: 15,
                            color: textMuted,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(width: 14),

          // Right Side: Glass Wave Progress Box
          RepaintBoundary(
            child: GestureDetector(
              onTap: _toggleTimer,
              child: Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  color: isDark
                      ? Colors.white.withOpacity(0.05)
                      : Colors.black.withOpacity(0.03),
                  border: Border.all(
                    color: isDark
                        ? Colors.white.withOpacity(0.14)
                        : Colors.black.withOpacity(0.08),
                    width: 1.2,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(21),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      AnimatedBuilder(
                        animation: _waveController,
                        builder: (context, _) {
                          return CustomPaint(
                            size: const Size(96, 96),
                            painter: _GlassWavePainter(
                              phase: _waveController.value * 2 * math.pi,
                              fillPercent: _progress,
                              primaryColor: accent,
                              secondaryColor: secondary,
                              isRunning: _isRunning,
                            ),
                          );
                        },
                      ),
                      Text(
                        _formattedTime,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                          color: accent,
                          shadows: [
                            Shadow(
                              color: isDark
                                  ? Colors.black.withOpacity(0.35)
                                  : Colors.white.withOpacity(0.65),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassWavePainter extends CustomPainter {
  final double phase;
  final double fillPercent;
  final Color primaryColor;
  final Color secondaryColor;
  final bool isRunning;

  const _GlassWavePainter({
    required this.phase,
    required this.fillPercent,
    required this.primaryColor,
    required this.secondaryColor,
    required this.isRunning,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final baseHeight = size.height * (1.0 - fillPercent);
    final amplitude = isRunning ? 6.0 : 4.0;

    // Back wave (secondary color, slightly offset phase)
    final backPath = Path()..moveTo(0, size.height);
    for (double x = 0; x <= size.width; x++) {
      final y = baseHeight +
          math.sin((x / size.width * 2 * math.pi) + phase + 1.4) *
              (amplitude * 0.85);
      backPath.lineTo(x, y);
    }
    backPath
      ..lineTo(size.width, size.height)
      ..close();

    final backPaint = Paint()
      ..color = secondaryColor.withOpacity(0.32)
      ..style = PaintingStyle.fill;
    canvas.drawPath(backPath, backPaint);

    // Front wave (primary accent gradient)
    final frontPath = Path()..moveTo(0, size.height);
    for (double x = 0; x <= size.width; x++) {
      final y = baseHeight +
          math.sin((x / size.width * 2 * math.pi) + phase) * amplitude;
      frontPath.lineTo(x, y);
    }
    frontPath
      ..lineTo(size.width, size.height)
      ..close();

    final frontPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          primaryColor.withOpacity(0.55),
          secondaryColor.withOpacity(0.35),
        ],
      ).createShader(Rect.fromLTWH(0, baseHeight, size.width, size.height));
    canvas.drawPath(frontPath, frontPaint);
  }

  @override
  bool shouldRepaint(covariant _GlassWavePainter oldDelegate) {
    return oldDelegate.phase != phase ||
        oldDelegate.fillPercent != fillPercent ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.secondaryColor != secondaryColor ||
        oldDelegate.isRunning != isRunning;
  }
}
