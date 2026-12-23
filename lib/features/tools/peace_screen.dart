import 'dart:async';
import 'dart:math' as math;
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

  Timer? _timer;
  late final AnimationController _animCtrl;

  // Natural ambient sounds only (no noise tracks)
  final List<_AmbientSound> _sounds = const [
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
    _AmbientSound(
      id: 'flute',
      label: 'Flute',
      icon: Icons.music_note_rounded,
    ),
  ];

  final Set<String> _activeSounds = {'rain'};

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _animCtrl.dispose();
    super.dispose();
  }

  void _toggleSession() {
    if (_isRunning) {
      _pauseSession();
    } else {
      _startSession();
    }
  }

  void _startSession() {
    if (_remainingSeconds <= 0) {
      _remainingSeconds = _selectedMinutes * 60;
    }
    setState(() => _isRunning = true);
    _animCtrl.repeat();

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_remainingSeconds <= 1) {
        t.cancel();
        _animCtrl.stop();
        setState(() {
          _remainingSeconds = 0;
          _isRunning = false;
        });
      } else {
        setState(() => _remainingSeconds--);
      }
    });
  }

  void _pauseSession() {
    _timer?.cancel();
    _animCtrl.stop();
    setState(() => _isRunning = false);
  }

  void _resetSession() {
    _timer?.cancel();
    _animCtrl.reset();
    setState(() {
      _isRunning = false;
      _remainingSeconds = _selectedMinutes * 60;
    });
  }

  void _selectPreset(int minutes) {
    _timer?.cancel();
    _animCtrl.reset();
    setState(() {
      _selectedMinutes = minutes;
      _remainingSeconds = minutes * 60;
      _isRunning = false;
    });
  }

  void _toggleSound(String id) {
    setState(() {
      if (_activeSounds.contains(id)) {
        _activeSounds.remove(id);
      } else {
        _activeSounds.add(id);
      }
    });
    // TODO: Connect audioplayers / just_audio loop for `id`
  }

  String _formatTime(int totalSeconds) {
    final m = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF070D0C) : const Color(0xFFF3F6F5);
    final cardBg = isDark
        ? Colors.white.withOpacity(0.05)
        : Colors.black.withOpacity(0.04);
    final borderCol = isDark
        ? Colors.white.withOpacity(0.10)
        : Colors.black.withOpacity(0.08);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0E1716);
    final textMuted = isDark ? Colors.white60 : Colors.black54;
    final accent = widget.accentColor;

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            children: [
              // Top bar
              Row(
                children: [
                  _GlassIconButton(
                    icon: Icons.arrow_back_ios_new_rounded,
                    bg: cardBg,
                    border: borderCol,
                    color: textPrimary,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'FOCUS & STILLNESS',
                        style: TextStyle(
                          fontFamily: 'SpaceGrotesk',
                          fontSize: 10,
                          letterSpacing: 1.8,
                          fontWeight: FontWeight.w600,
                          color: accent,
                        ),
                      ),
                      Text(
                        'Peace',
                        style: TextStyle(
                          fontFamily: 'SpaceGrotesk',
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  if (_isRunning || _remainingSeconds != _selectedMinutes * 60)
                    _GlassIconButton(
                      icon: Icons.refresh_rounded,
                      bg: cardBg,
                      border: borderCol,
                      color: textMuted,
                      onTap: _resetSession,
                    ),
                ],
              ),

              const SizedBox(height: 18),

              // Mode switcher: Meditation / Ambient
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: borderCol),
                ),
                child: Row(
                  children: [
                    _SegmentTab(
                      label: 'Meditation',
                      selected: _mode == 0,
                      accent: accent,
                      textMuted: textMuted,
                      onTap: () => setState(() => _mode = 0),
                    ),
                    _SegmentTab(
                      label: 'Ambient',
                      selected: _mode == 1,
                      accent: accent,
                      textMuted: textMuted,
                      onTap: () => setState(() => _mode = 1),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Center organic wavy rings canvas (strictly idle until Start)
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 240,
                        height: 240,
                        child: AnimatedBuilder(
                          animation: _animCtrl,
                          builder: (_, __) {
                            return CustomPaint(
                              painter: _PeaceRingsPainter(
                                progress: _animCtrl.value,
                                isRunning: _isRunning,
                                accent: accent,
                              ),
                              child: Center(
                                child: Container(
                                  width: 82,
                                  height: 82,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: accent.withOpacity(0.14),
                                    border: Border.all(
                                      color: accent.withOpacity(0.45),
                                      width: 1.5,
                                    ),
                                  ),
                                  // Custom Buddha icon slot
                                  child: Icon(
                                    Icons.self_improvement_rounded,
                                    size: 40,
                                    color: accent,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (_mode == 0)
                        Text(
                          _formatTime(_remainingSeconds),
                          style: TextStyle(
                            fontFamily: 'SpaceGrotesk',
                            fontSize: 44,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.5,
                            color: textPrimary,
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              // Duration presets (Meditation mode)
              if (_mode == 0) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: _presets.map((min) {
                    final active = _selectedMinutes == min;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: GestureDetector(
                        onTap: () => _selectPreset(min),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 9,
                          ),
                          decoration: BoxDecoration(
                            color: active ? accent.withOpacity(0.18) : cardBg,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: active ? accent : borderCol,
                            ),
                          ),
                          child: Text(
                            '${min}m',
                            style: TextStyle(
                              fontFamily: 'SpaceGrotesk',
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: active ? accent : textMuted,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),
              ],

              // Natural Ambient sounds strip
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'AMBIENT',
                  style: TextStyle(
                    fontFamily: 'SpaceGrotesk',
                    fontSize: 11,
                    letterSpacing: 1.6,
                    fontWeight: FontWeight.w600,
                    color: textMuted,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 76,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _sounds.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (_, i) {
                    final s = _sounds[i];
                    final selected = _activeSounds.contains(s.id);
                    return GestureDetector(
                      onTap: () => _toggleSound(s.id),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 72,
                        decoration: BoxDecoration(
                          color: selected ? accent.withOpacity(0.16) : cardBg,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: selected ? accent : borderCol,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              s.icon,
                              size: 22,
                              color: selected ? accent : textMuted,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              s.label,
                              style: TextStyle(
                                fontFamily: 'SpaceGrotesk',
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: selected ? accent : textMuted,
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

              // Primary CTA
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: _toggleSession,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: const Color(0xFF07110F),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: Text(
                    _mode == 0
                        ? (_isRunning ? 'Pause Session' : 'Start Meditation')
                        : (_isRunning ? 'Pause Ambient' : 'Start Ambient'),
                    style: const TextStyle(
                      fontFamily: 'SpaceGrotesk',
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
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

class _GlassIconButton extends StatelessWidget {
  final IconData icon;
  final Color bg;
  final Color border;
  final Color color;
  final VoidCallback onTap;

  const _GlassIconButton({
    required this.icon,
    required this.bg,
    required this.border,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: border),
        ),
        child: Icon(icon, size: 18, color: color),
      ),
    );
  }
}

class _SegmentTab extends StatelessWidget {
  final String label;
  final bool selected;
  final Color accent;
  final Color textMuted;
  final VoidCallback onTap;

  const _SegmentTab({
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
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? accent.withOpacity(0.18) : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontFamily: 'SpaceGrotesk',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: selected ? accent : textMuted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PeaceRingsPainter extends CustomPainter {
  final double progress;
  final bool isRunning;
  final Color accent;

  _PeaceRingsPainter({
    required this.progress,
    required this.isRunning,
    required this.accent,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final phase = isRunning ? progress * 2 * math.pi : 0.0;

    // 3 outer subtle pulsing rings
    for (int i = 0; i < 3; i++) {
      final pulse = isRunning ? math.sin(phase + i * 1.1) * 5.0 : 0.0;
      final radius = 92.0 + i * 14.0 + pulse;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = accent.withOpacity(0.12 - i * 0.03);
      canvas.drawCircle(center, radius, paint);
    }

    // 4 inner organic wavy rings
    for (int r = 0; r < 4; r++) {
      final baseRadius = 56.0 + r * 9.5;
      final amp = isRunning ? 3.8 + r * 0.7 : 2.0;
      final path = Path();
      const steps = 120;

      for (int i = 0; i <= steps; i++) {
        final theta = (i / steps) * 2 * math.pi;
        final wave = math.sin(theta * (3 + r) + phase * (r.isEven ? 1 : -1)) * amp;
        final rad = baseRadius + wave;
        final x = center.dx + math.cos(theta) * rad;
        final y = center.dy + math.sin(theta) * rad;
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      path.close();

      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3
        ..color = accent.withOpacity(0.45 - r * 0.08);
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _PeaceRingsPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.isRunning != isRunning ||
        oldDelegate.accent != accent;
  }
}
