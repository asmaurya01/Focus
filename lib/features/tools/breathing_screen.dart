import 'dart:async';
import 'package:flutter/material.dart';

class _BreathTechnique {
  final String id;
  final String name;
  final String tag;
  final List<_BreathPhase> phases;

  const _BreathTechnique({
    required this.id,
    required this.name,
    required this.tag,
    required this.phases,
  });
}

class _BreathPhase {
  final String label;
  final int seconds;
  final double targetScale;

  const _BreathPhase({
    required this.label,
    required this.seconds,
    required this.targetScale,
  });
}

class BreathingScreen extends StatefulWidget {
  final Color accentColor;

  const BreathingScreen({super.key, required this.accentColor});

  @override
  State<BreathingScreen> createState() => _BreathingScreenState();
}

class _BreathingScreenState extends State<BreathingScreen> {
  int _selectedIndex = 0;
  bool _useGentleRest = false; // toggles Deep Rest between 4-7-8 and 3-5-6

  bool _isRunning = false;
  int _phaseIndex = 0;
  int _secondsLeft = 0;
  int _cyclesCompleted = 0;
  Timer? _timer;

  List<_BreathTechnique> get _techniques => [
        const _BreathTechnique(
          id: 'calm',
          name: 'Instant Calm',
          tag: 'Sigh',
          phases: [
            _BreathPhase(label: 'Inhale', seconds: 3, targetScale: 1.0),
            _BreathPhase(label: 'Top-up', seconds: 1, targetScale: 1.18),
            _BreathPhase(label: 'Long Exhale', seconds: 6, targetScale: 0.62),
          ],
        ),
        const _BreathTechnique(
          id: 'focus',
          name: 'Sharp Focus',
          tag: '4-4-4-4',
          phases: [
            _BreathPhase(label: 'Inhale', seconds: 4, targetScale: 1.15),
            _BreathPhase(label: 'Hold', seconds: 4, targetScale: 1.15),
            _BreathPhase(label: 'Exhale', seconds: 4, targetScale: 0.65),
            _BreathPhase(label: 'Hold', seconds: 4, targetScale: 0.65),
          ],
        ),
        const _BreathTechnique(
          id: 'work',
          name: 'Deep Work',
          tag: '5-5',
          phases: [
            _BreathPhase(label: 'Inhale', seconds: 5, targetScale: 1.15),
            _BreathPhase(label: 'Exhale', seconds: 5, targetScale: 0.65),
          ],
        ),
        _BreathTechnique(
          id: 'rest',
          name: 'Deep Rest',
          tag: _useGentleRest ? '3-5-6' : '4-7-8',
          phases: _useGentleRest
              ? const [
                  _BreathPhase(label: 'Inhale', seconds: 3, targetScale: 1.15),
                  _BreathPhase(label: 'Hold', seconds: 5, targetScale: 1.15),
                  _BreathPhase(label: 'Exhale', seconds: 6, targetScale: 0.62),
                ]
              : const [
                  _BreathPhase(label: 'Inhale', seconds: 4, targetScale: 1.15),
                  _BreathPhase(label: 'Hold', seconds: 7, targetScale: 1.15),
                  _BreathPhase(label: 'Exhale', seconds: 8, targetScale: 0.62),
                ],
        ),
      ];

  _BreathTechnique get _current => _techniques[_selectedIndex];
  _BreathPhase get _currentPhase => _current.phases[_phaseIndex];

  @override
  void initState() {
    super.initState();
    _secondsLeft = _current.phases.first.seconds;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _selectTechnique(int index) {
    _timer?.cancel();
    setState(() {
      _selectedIndex = index;
      _isRunning = false;
      _phaseIndex = 0;
      _cyclesCompleted = 0;
      _secondsLeft = _current.phases.first.seconds;
    });
  }

  void _toggleRestMode() {
    _timer?.cancel();
    setState(() {
      _useGentleRest = !_useGentleRest;
      _isRunning = false;
      _phaseIndex = 0;
      _secondsLeft = _current.phases.first.seconds;
    });
  }

  void _toggleRun() {
    if (_isRunning) {
      _timer?.cancel();
      setState(() => _isRunning = false);
    } else {
      setState(() => _isRunning = true);
      _timer?.cancel();
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        setState(() {
          if (_secondsLeft > 1) {
            _secondsLeft--;
          } else {
            final next = (_phaseIndex + 1) % _current.phases.length;
            if (next == 0) _cyclesCompleted++;
            _phaseIndex = next;
            _secondsLeft = _current.phases[_phaseIndex].seconds;
          }
        });
      });
    }
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _phaseIndex = 0;
      _cyclesCompleted = 0;
      _secondsLeft = _current.phases.first.seconds;
    });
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

    final targetScale = _isRunning ? _currentPhase.targetScale : 0.85;
    final animDuration = _isRunning
        ? Duration(seconds: _currentPhase.seconds)
        : const Duration(milliseconds: 350);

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
                  _IconBtn(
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
                        'RESET & RHYTHM',
                        style: TextStyle(
                          fontFamily: 'SpaceGrotesk',
                          fontSize: 10,
                          letterSpacing: 1.8,
                          fontWeight: FontWeight.w600,
                          color: accent,
                        ),
                      ),
                      Text(
                        'Breathing',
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
                  if (_cyclesCompleted > 0 || _isRunning)
                    _IconBtn(
                      icon: Icons.refresh_rounded,
                      bg: cardBg,
                      border: borderCol,
                      color: textMuted,
                      onTap: _reset,
                    ),
                ],
              ),

              const SizedBox(height: 18),

              // 2x2 Technique selector
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _techniques.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 2.35,
                ),
                itemBuilder: (_, i) {
                  final t = _techniques[i];
                  final selected = i == _selectedIndex;
                  return GestureDetector(
                    onTap: () => _selectTechnique(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: selected ? accent.withOpacity(0.16) : cardBg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: selected ? accent : borderCol,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            t.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'SpaceGrotesk',
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: selected ? accent : textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            t.tag,
                            style: TextStyle(
                              fontFamily: 'SpaceGrotesk',
                              fontSize: 11,
                              color: textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),

              // Optional 4-7-8 / 3-5-6 toggle for Deep Rest
              if (_selectedIndex == 3) ...[
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: _toggleRestMode,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: borderCol),
                    ),
                    child: Text(
                      _useGentleRest
                          ? 'Mode: 3-5-6 (Gentle) · Tap for 4-7-8'
                          : 'Mode: 4-7-8 (Deep) · Tap for 3-5-6',
                      style: TextStyle(
                        fontFamily: 'SpaceGrotesk',
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: accent,
                      ),
                    ),
                  ),
                ),
              ],

              // Breathing Orb
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedScale(
                        scale: targetScale,
                        duration: animDuration,
                        curve: Curves.easeInOut,
                        child: Container(
                          width: 170,
                          height: 170,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: accent.withOpacity(0.14),
                            border: Border.all(
                              color: accent.withOpacity(0.55),
                              width: 1.8,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: accent.withOpacity(
                                  _isRunning ? 0.30 : 0.12,
                                ),
                                blurRadius: _isRunning ? 40 : 20,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              _isRunning ? '$_secondsLeft' : _current.tag,
                              style: TextStyle(
                                fontFamily: 'SpaceGrotesk',
                                fontSize: _isRunning ? 46 : 20,
                                fontWeight: FontWeight.w700,
                                color: textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                      Text(
                        _isRunning ? _currentPhase.label : 'Ready',
                        style: TextStyle(
                          fontFamily: 'SpaceGrotesk',
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          color: accent,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Cycles: $_cyclesCompleted',
                        style: TextStyle(
                          fontFamily: 'SpaceGrotesk',
                          fontSize: 12,
                          color: textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Primary CTA
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: _toggleRun,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: const Color(0xFF07110F),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: Text(
                    _isRunning ? 'Pause' : 'Start Breathing',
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

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final Color bg;
  final Color border;
  final Color color;
  final VoidCallback onTap;

  const _IconBtn({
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
