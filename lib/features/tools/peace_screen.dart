import 'dart:async';
import 'dart:math' as math;
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

class PeaceScreen extends StatefulWidget {
  final Color accentColor;

  const PeaceScreen({super.key, required this.accentColor});

  @override
  State<PeaceScreen> createState() => _PeaceScreenState();
}

class _PeaceScreenState extends State<PeaceScreen>
    with SingleTickerProviderStateMixin {
  // 0 = Meditation, 1 = Ambient
  int _mode = 0;

  final List<int> _presets = [5, 10, 15, 20];
  int _selectedMinutes = 5;
  int _remainingSeconds = 5 * 60;
  bool _isRunning = false;
  bool _endChime = true;

  Timer? _timer;
  late final AnimationController _animCtrl;

  // Ambient Audio Player
  final AudioPlayer _ambientPlayer = AudioPlayer();
  final AudioPlayer _bellPlayer = AudioPlayer();

  // Natural ambient sounds only (no noise tracks)
  final List<_AmbientSound> _sounds = const [
    _AmbientSound(id: 'off', label: 'Off', icon: Icons.volume_off_rounded),
    _AmbientSound(id: 'rain', label: 'Rain', icon: Icons.water_drop_rounded),
    _AmbientSound(
      id: 'waterfall',
      label: 'Waterfall',
      icon: Icons.waterfall_chart_rounded,
    ),
    _AmbientSound(id: 'river', label: 'River', icon: Icons.waves_rounded),
    _AmbientSound(id: 'wind', label: 'Wind', icon: Icons.air_rounded),
    _AmbientSound(
      id: 'birds',
      label: 'Birds',
      icon: Icons.flutter_dash_rounded,
    ),
    _AmbientSound(id: 'forest', label: 'Forest', icon: Icons.forest_rounded),
    _AmbientSound(id: 'flute', label: 'Flute', icon: Icons.music_note_rounded),
  ];

  String _selectedSound = 'off';

  @override
  void initState() {
    super.initState();
    // Exact 12s cycle with integer-only phase multipliers = seamless loop
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    );
    _ambientPlayer.setReleaseMode(ReleaseMode.loop);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _animCtrl.dispose();
    _ambientPlayer.dispose();
    _bellPlayer.dispose();
    super.dispose();
  }

  Future<void> _playAmbient(String id) async {
    try {
      await _ambientPlayer.stop();
      if (id == 'off') return;
      await _ambientPlayer.play(AssetSource('sounds/$id.mp3'));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Add assets/sounds/$id.mp3 to play $id sound.',
            style: const TextStyle(fontFamily: 'SpaceGrotesk'),
          ),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF102825),
        ),
      );
    }
  }

  Future<void> _stopAmbient() async {
    try {
      await _ambientPlayer.pause();
    } catch (_) {}
  }

  Future<void> _playBell() async {
    try {
      await _bellPlayer.stop();
      await _bellPlayer.play(AssetSource('sounds/bell.mp3'));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Add assets/sounds/bell.mp3 for End Chime.',
            style: TextStyle(fontFamily: 'SpaceGrotesk'),
          ),
          duration: const Duration(milliseconds: 1500),
          behavior: SnackBarBehavior.floating,
          backgroundColor: widget.accentColor.withOpacity(0.85),
        ),
      );
    }
  }

  void _toggleSession() {
    if (_isRunning) {
      _pauseSession();
    } else {
      _startSession();
    }
  }

  void _startSession() {
    if (_mode == 0 && _remainingSeconds <= 0) {
      _remainingSeconds = _selectedMinutes * 60;
    }
    setState(() => _isRunning = true);
    _animCtrl.repeat();

    if (_selectedSound != 'off') {
      _playAmbient(_selectedSound);
    }

    _timer?.cancel();
    if (_mode == 0) {
      _timer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (!mounted) return;
        if (_remainingSeconds <= 1) {
          t.cancel();
          _animCtrl.stop();
          _stopAmbient();
          setState(() {
            _remainingSeconds = 0;
            _isRunning = false;
          });
          if (_endChime) {
            _playBell();
          }
        } else {
          setState(() => _remainingSeconds--);
        }
      });
    }
  }

  void _pauseSession() {
    _timer?.cancel();
    _animCtrl.stop();
    _stopAmbient();
    setState(() => _isRunning = false);
  }

  void _resetSession() {
    _timer?.cancel();
    _animCtrl.reset();
    _stopAmbient();
    setState(() {
      _isRunning = false;
      _remainingSeconds = _selectedMinutes * 60;
    });
  }

  void _selectPreset(int minutes) {
    _timer?.cancel();
    _animCtrl.reset();
    _stopAmbient();
    setState(() {
      _selectedMinutes = minutes;
      _remainingSeconds = minutes * 60;
      _isRunning = false;
    });
  }

  void _onSelectSound(String id) {
    setState(() => _selectedSound = id);
    if (_isRunning || _mode == 1) {
      _playAmbient(id);
    } else if (id == 'off') {
      _stopAmbient();
    }
  }

  String _formatTime(int totalSeconds) {
    final m = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = widget.accentColor;
    final bgDark = const Color(0xFF040D0C);
    final bgGlow = Color.lerp(const Color(0xFF0B2F2B), accent, 0.16)!;
    final cardBg = isDark
        ? Colors.white.withOpacity(0.05)
        : Colors.black.withOpacity(0.04);
    final borderCol = isDark
        ? accent.withOpacity(0.18)
        : Colors.black.withOpacity(0.08);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0E1716);
    final textMuted = isDark ? Colors.white60 : Colors.black54;

    return Scaffold(
      backgroundColor: isDark ? bgDark : const Color(0xFFF3F6F5),
      body: Stack(
        children: [
          // Deep ambient radial glow behind Peace canvas
          if (isDark)
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0.0, -0.18),
                    radius: 1.05,
                    colors: [
                      bgGlow,
                      const Color(0xFF061615),
                      bgDark,
                    ],
                    stops: const [0.0, 0.48, 1.0],
                  ),
                ),
              ),
            ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Column(
                children: [
                  // Top bar
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: cardBg,
                            border: Border.all(
                              color: Colors.white.withOpacity(0.14),
                            ),
                          ),
                          child: Icon(
                            Icons.arrow_back_ios_new_rounded,
                            size: 16,
                            color: textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Peace',
                            style: TextStyle(
                              fontFamily: 'SpaceGrotesk',
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: textPrimary,
                            ),
                          ),
                          Text(
                            'FOCUS & STILLNESS',
                            style: TextStyle(
                              fontFamily: 'SpaceGrotesk',
                              fontSize: 10,
                              letterSpacing: 1.8,
                              fontWeight: FontWeight.w600,
                              color: textMuted,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  // Glowing Meditation | Ambient pill switcher
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.white.withOpacity(0.06)
                          : Colors.black.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: isDark
                            ? Colors.white.withOpacity(0.10)
                            : Colors.black.withOpacity(0.08),
                      ),
                    ),
                    child: Row(
                      children: [
                        _GlowSegmentTab(
                          label: 'Meditation',
                          selected: _mode == 0,
                          accent: accent,
                          textMuted: textMuted,
                          onTap: () => setState(() => _mode = 0),
                        ),
                        _GlowSegmentTab(
                          label: 'Ambient',
                          selected: _mode == 1,
                          accent: accent,
                          textMuted: textMuted,
                          onTap: () => setState(() => _mode = 1),
                        ),
                      ],
                    ),
                  ),

                  // Center seamlessly looping organic rings + custom Buddha icon
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 260,
                            height: 260,
                            child: AnimatedBuilder(
                              animation: _animCtrl,
                              builder: (_, __) {
                                return CustomPaint(
                                  painter: _SeamlessPeaceRingsPainter(
                                    progress: _animCtrl.value,
                                    isRunning: _isRunning,
                                    accent: accent,
                                  ),
                                  child: Center(
                                    child: Container(
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                            color: const Color(0xFFFFD89B)
                                                .withOpacity(0.30),
                                            blurRadius: 28,
                                            spreadRadius: 4,
                                          ),
                                        ],
                                      ),
                                      child: Image.asset(
                                        'assets/icons/buddha.png',
                                        width: 58,
                                        height: 58,
                                        color: const Color(0xFFFFE1B0),
                                        errorBuilder: (_, __, ___) =>
                                            const Icon(
                                          Icons.self_improvement_rounded,
                                          size: 58,
                                          color: Color(0xFFFFE1B0),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 10),
                          if (_mode == 0)
                            Text(
                              _formatTime(_remainingSeconds),
                              style: TextStyle(
                                fontFamily: 'SpaceGrotesk',
                                fontSize: 48,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 2.0,
                                color: textPrimary,
                                shadows: [
                                  Shadow(
                                    color: accent.withOpacity(0.45),
                                    blurRadius: 22,
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),

                  // Duration row + End Chime pill (Meditation mode)
                  if (_mode == 0) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'DURATION',
                          style: TextStyle(
                            fontFamily: 'SpaceGrotesk',
                            fontSize: 11,
                            letterSpacing: 1.8,
                            fontWeight: FontWeight.w600,
                            color: textMuted,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => setState(() => _endChime = !_endChime),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: _endChime
                                  ? accent.withOpacity(0.14)
                                  : cardBg,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: _endChime
                                    ? accent.withOpacity(0.45)
                                    : borderCol,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _endChime
                                      ? Icons.notifications_active_outlined
                                      : Icons.notifications_off_outlined,
                                  size: 14,
                                  color: _endChime ? accent : textMuted,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'End Chime',
                                  style: TextStyle(
                                    fontFamily: 'SpaceGrotesk',
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: _endChime ? textPrimary : textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: _presets.map((min) {
                        final active = _selectedMinutes == min;
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: GestureDetector(
                              onTap: () => _selectPreset(min),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 11),
                                decoration: BoxDecoration(
                                  color: active
                                      ? accent.withOpacity(0.18)
                                      : cardBg,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: active ? accent : borderCol,
                                    width: active ? 1.4 : 1.0,
                                  ),
                                  boxShadow: active
                                      ? [
                                          BoxShadow(
                                            color: accent.withOpacity(0.28),
                                            blurRadius: 14,
                                          ),
                                        ]
                                      : null,
                                ),
                                child: Center(
                                  child: Text(
                                    '$min min',
                                    style: TextStyle(
                                      fontFamily: 'SpaceGrotesk',
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: active ? textPrimary : textMuted,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Ambient header + Test Bell
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'AMBIENT',
                        style: TextStyle(
                          fontFamily: 'SpaceGrotesk',
                          fontSize: 11,
                          letterSpacing: 1.8,
                          fontWeight: FontWeight.w600,
                          color: textMuted,
                        ),
                      ),
                      GestureDetector(
                        onTap: _playBell,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.notifications_none_rounded,
                              size: 14,
                              color: accent,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Test Bell',
                              style: TextStyle(
                                fontFamily: 'SpaceGrotesk',
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: accent,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Horizontal Ambient pills
                  SizedBox(
                    height: 42,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _sounds.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (_, i) {
                        final s = _sounds[i];
                        final selected = _selectedSound == s.id;
                        return GestureDetector(
                          onTap: () => _onSelectSound(s.id),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            decoration: BoxDecoration(
                              color: selected
                                  ? accent.withOpacity(0.18)
                                  : cardBg,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: selected ? accent : borderCol,
                                width: selected ? 1.3 : 1.0,
                              ),
                              boxShadow: selected
                                  ? [
                                      BoxShadow(
                                        color: accent.withOpacity(0.24),
                                        blurRadius: 12,
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (s.id != 'off') ...[
                                  Icon(
                                    s.icon,
                                    size: 15,
                                    color: selected ? accent : textMuted,
                                  ),
                                  const SizedBox(width: 6),
                                ],
                                Text(
                                  s.label,
                                  style: TextStyle(
                                    fontFamily: 'SpaceGrotesk',
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: selected ? textPrimary : textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Bottom Controls: Reset circle + Glowing Pill CTA
                  Row(
                    children: [
                      GestureDetector(
                        onTap: _resetSession,
                        child: Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: cardBg,
                            border: Border.all(
                              color: Colors.white.withOpacity(0.14),
                            ),
                          ),
                          child: Icon(
                            Icons.refresh_rounded,
                            color: textPrimary,
                            size: 22,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GestureDetector(
                          onTap: _toggleSession,
                          child: Container(
                            height: 54,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(28),
                              gradient: LinearGradient(
                                colors: [
                                  accent,
                                  Color.lerp(
                                    accent,
                                    const Color(0xFF5BF0C8),
                                    0.35,
                                  )!,
                                ],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: accent.withOpacity(0.45),
                                  blurRadius: 22,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  _isRunning
                                      ? Icons.pause_rounded
                                      : Icons.play_arrow_rounded,
                                  color: const Color(0xFF051816),
                                  size: 22,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  _isRunning ? 'Pause' : 'Start',
                                  style: const TextStyle(
                                    fontFamily: 'SpaceGrotesk',
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF051816),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AmbientSound {
  final String id;
  final String label;
  final IconData icon;
  const _AmbientSound({
    required this.id,
    required this.label,
    required this.icon,
  });
}

class _GlowSegmentTab extends StatelessWidget {
  final String label;
  final bool selected;
  final Color accent;
  final Color textMuted;
  final VoidCallback onTap;

  const _GlowSegmentTab({
    required this.label,
    required this.selected,
    required this.accent,
    required this.textMuted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            color: selected ? accent : Colors.transparent,
            borderRadius: BorderRadius.circular(26),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: accent.withOpacity(0.42),
                      blurRadius: 16,
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontFamily: 'SpaceGrotesk',
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: selected ? const Color(0xFF051816) : textMuted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SeamlessPeaceRingsPainter extends CustomPainter {
  final double progress;
  final bool isRunning;
  final Color accent;

  _SeamlessPeaceRingsPainter({
    required this.progress,
    required this.isRunning,
    required this.accent,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final phase = isRunning ? progress * 2 * math.pi : 0.0;

    // 4 inner glowing rounded-organic wavy rings (integer multipliers = seamless loop)
    for (int r = 0; r < 4; r++) {
      final baseRadius = 62.0 + r * 11.5;
      final amp = isRunning ? 5.5 + r * 1.1 : 3.2;
      final lobes = r == 0 ? 6 : (4 + r);
      final int dir = r.isEven ? 1 : -1;
      final int speed = r == 0 ? 1 : (r % 2 == 0 ? 2 : 1);

      final path = Path();
      const steps = 160;
      for (int i = 0; i <= steps; i++) {
        final theta = (i / steps) * 2 * math.pi;
        final wave = math.sin(theta * lobes + phase * dir * speed) * amp;
        final breathe = isRunning ? math.sin(phase + r) * 2.5 : 0.0;
        final rad = baseRadius + wave + breathe;
        final x = center.dx + math.cos(theta) * rad;
        final y = center.dy + math.sin(theta) * rad;
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      path.close();

      // Soft outer glow pass
      final glowPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r == 0 ? 5.0 : 3.5
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8)
        ..color = accent.withOpacity(r == 0 ? 0.55 : 0.28 - r * 0.05);
      canvas.drawPath(path, glowPaint);

      // Crisp inner neon line
      final strokePaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r == 0 ? 1.8 : 1.15
        ..color = accent.withOpacity(r == 0 ? 0.92 : 0.55 - r * 0.10);
      canvas.drawPath(path, strokePaint);
    }

    // 3 outer subtle halo rings
    for (int i = 0; i < 3; i++) {
      final pulse = isRunning ? math.sin(phase + i * 1.2) * 3.5 : 0.0;
      final radius = 104.0 + i * 11.0 + pulse;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9
        ..color = accent.withOpacity(0.16 - i * 0.04);
      canvas.drawCircle(center, radius, paint);
    }

    // Floating ambient sparkle dots (integer multipliers = seamless loop)
    final dotPaint = Paint()..style = PaintingStyle.fill;
    for (int i = 0; i < 16; i++) {
      final int dir = i.isEven ? 1 : -1;
      final angle = (i / 16) * 2 * math.pi + phase * dir;
      final dist = 68.0 +
          (i % 5) * 12.0 +
          (isRunning ? math.sin(phase * 2 + i) * 3 : 0);
      final dx = center.dx + math.cos(angle) * dist;
      final dy = center.dy + math.sin(angle) * dist;
      final dotRadius = (i % 3 == 0) ? 2.2 : 1.3;
      dotPaint.color = accent.withOpacity((i % 3 == 0) ? 0.85 : 0.45);
      canvas.drawCircle(Offset(dx, dy), dotRadius, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _SeamlessPeaceRingsPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.isRunning != isRunning ||
        oldDelegate.accent != accent;
  }
}
