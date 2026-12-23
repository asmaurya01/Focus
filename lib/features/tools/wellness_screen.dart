import 'dart:async';
import 'package:flutter/material.dart';

class WellnessScreen extends StatefulWidget {
  final Color accentColor;

  const WellnessScreen({super.key, required this.accentColor});

  @override
  State<WellnessScreen> createState() => _WellnessScreenState();
}

class _WellnessScreenState extends State<WellnessScreen> {
  // 0 = Eye Rest, 1 = Brain Dump, 2 = Grounding
  int _tab = 0;

  // Eye Rest state (20-20-20 rule)
  static const int _eyeDuration = 20;
  int _eyeSeconds = _eyeDuration;
  bool _eyeRunning = false;
  Timer? _eyeTimer;

  // Brain Dump state
  final TextEditingController _dumpCtrl = TextEditingController();

  // 5-4-3-2-1 Grounding state
  static const List<({int count, String sense, String prompt})> _steps = [
    (count: 5, sense: 'See', prompt: 'Notice 5 things around you right now.'),
    (count: 4, sense: 'Touch', prompt: 'Feel 4 textures near you.'),
    (count: 3, sense: 'Hear', prompt: 'Listen for 3 distinct sounds.'),
    (count: 2, sense: 'Smell', prompt: 'Notice 2 scents in the air.'),
    (count: 1, sense: 'Taste', prompt: 'Notice 1 taste or take a slow sip.'),
  ];
  int _stepIndex = 0;
  int _checkedInStep = 0;
  bool _groundingDone = false;
  Timer? _autoCloseTimer;

  @override
  void dispose() {
    _eyeTimer?.cancel();
    _autoCloseTimer?.cancel();
    _dumpCtrl.dispose();
    super.dispose();
  }

  // --- Eye Rest controls ---
  void _toggleEye() {
    if (_eyeRunning) {
      _eyeTimer?.cancel();
      setState(() => _eyeRunning = false);
    } else {
      if (_eyeSeconds <= 0) _eyeSeconds = _eyeDuration;
      setState(() => _eyeRunning = true);
      _eyeTimer?.cancel();
      _eyeTimer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (!mounted) return;
        if (_eyeSeconds <= 1) {
          t.cancel();
          setState(() {
            _eyeSeconds = 0;
            _eyeRunning = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(
                'Eye rest complete. Blink and return to focus.',
                style: TextStyle(fontFamily: 'SpaceGrotesk'),
              ),
              behavior: SnackBarBehavior.floating,
              backgroundColor: widget.accentColor.withOpacity(0.9),
            ),
          );
        } else {
          setState(() => _eyeSeconds--);
        }
      });
    }
  }

  void _resetEye() {
    _eyeTimer?.cancel();
    setState(() {
      _eyeRunning = false;
      _eyeSeconds = _eyeDuration;
    });
  }

  // --- Grounding controls ---
  void _tapGroundingDot() {
    if (_groundingDone) return;
    final step = _steps[_stepIndex];

    if (_checkedInStep + 1 < step.count) {
      setState(() => _checkedInStep++);
      return;
    }

    // Current sense finished
    if (_stepIndex + 1 < _steps.length) {
      setState(() {
        _stepIndex++;
        _checkedInStep = 0;
      });
    } else {
      // All 5 senses complete -> show confirmation, then auto-close to Eye Rest
      setState(() {
        _checkedInStep = step.count;
        _groundingDone = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Grounding complete.',
            style: TextStyle(fontFamily: 'SpaceGrotesk'),
          ),
          duration: const Duration(milliseconds: 1400),
          behavior: SnackBarBehavior.floating,
          backgroundColor: widget.accentColor.withOpacity(0.9),
        ),
      );

      _autoCloseTimer?.cancel();
      _autoCloseTimer = Timer(const Duration(milliseconds: 1500), () {
        if (!mounted) return;
        setState(() {
          _tab = 0;
          _stepIndex = 0;
          _checkedInStep = 0;
          _groundingDone = false;
        });
      });
    }
  }

  void _resetGrounding() {
    _autoCloseTimer?.cancel();
    setState(() {
      _stepIndex = 0;
      _checkedInStep = 0;
      _groundingDone = false;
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
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: borderCol),
                      ),
                      child: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 18,
                        color: textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'MICRO-RESET',
                        style: TextStyle(
                          fontFamily: 'SpaceGrotesk',
                          fontSize: 10,
                          letterSpacing: 1.8,
                          fontWeight: FontWeight.w600,
                          color: accent,
                        ),
                      ),
                      Text(
                        'Wellness',
                        style: TextStyle(
                          fontFamily: 'SpaceGrotesk',
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: textPrimary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // 3-tab selector
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: borderCol),
                ),
                child: Row(
                  children: [
                    _WellTab(
                      label: 'Eye Rest',
                      selected: _tab == 0,
                      accent: accent,
                      textMuted: textMuted,
                      onTap: () => setState(() => _tab = 0),
                    ),
                    _WellTab(
                      label: 'Brain Dump',
                      selected: _tab == 1,
                      accent: accent,
                      textMuted: textMuted,
                      onTap: () => setState(() => _tab = 1),
                    ),
                    _WellTab(
                      label: 'Grounding',
                      selected: _tab == 2,
                      accent: accent,
                      textMuted: textMuted,
                      onTap: () => setState(() => _tab = 2),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Body
              Expanded(
                child: _tab == 0
                    ? _buildEyeRest(accent, cardBg, borderCol, textPrimary, textMuted)
                    : _tab == 1
                        ? _buildBrainDump(accent, cardBg, borderCol, textPrimary, textMuted)
                        : _buildGrounding(accent, cardBg, borderCol, textPrimary, textMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEyeRest(
    Color accent,
    Color cardBg,
    Color borderCol,
    Color textPrimary,
    Color textMuted,
  ) {
    final progress = _eyeSeconds / _eyeDuration;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          '20-20-20 Rule',
          style: TextStyle(
            fontFamily: 'SpaceGrotesk',
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: accent,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Look at something 20 ft away for 20 seconds.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'SpaceGrotesk',
            fontSize: 13,
            color: textMuted,
          ),
        ),
        const SizedBox(height: 36),
        SizedBox(
          width: 190,
          height: 190,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 190,
                height: 190,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 7,
                  backgroundColor: borderCol,
                  valueColor: AlwaysStoppedAnimation<Color>(accent),
                ),
              ),
              Text(
                '${_eyeSeconds}s',
                style: TextStyle(
                  fontFamily: 'SpaceGrotesk',
                  fontSize: 44,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 40),
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _toggleEye,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: const Color(0xFF07110F),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: Text(
                    _eyeRunning ? 'Pause' : 'Start 20s Rest',
                    style: const TextStyle(
                      fontFamily: 'SpaceGrotesk',
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            GestureDetector(
              onTap: _resetEye,
              child: Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: borderCol),
                ),
                child: Icon(Icons.refresh_rounded, color: textMuted),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBrainDump(
    Color accent,
    Color cardBg,
    Color borderCol,
    Color textPrimary,
    Color textMuted,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Clear your head',
              style: TextStyle(
                fontFamily: 'SpaceGrotesk',
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: textPrimary,
              ),
            ),
            TextButton(
              onPressed: () => _dumpCtrl.clear(),
              child: Text(
                'Clear All',
                style: TextStyle(
                  fontFamily: 'SpaceGrotesk',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: accent,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: borderCol),
            ),
            child: TextField(
              controller: _dumpCtrl,
              maxLines: null,
              expands: true,
              textAlignVertical: TextAlignVertical.top,
              style: TextStyle(
                fontFamily: 'SpaceGrotesk',
                fontSize: 14,
                height: 1.5,
                color: textPrimary,
              ),
              decoration: InputDecoration(
                hintText:
                    'Dump distracting thoughts, random tasks, or worries here...',
                hintStyle: TextStyle(
                  fontFamily: 'SpaceGrotesk',
                  fontSize: 14,
                  color: textMuted,
                ),
                border: InputBorder.none,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGrounding(
    Color accent,
    Color cardBg,
    Color borderCol,
    Color textPrimary,
    Color textMuted,
  ) {
    if (_groundingDone) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: accent.withOpacity(0.18),
                border: Border.all(color: accent, width: 2),
              ),
              child: Icon(Icons.check_rounded, size: 42, color: accent),
            ),
            const SizedBox(height: 18),
            Text(
              'Grounded & Present',
              style: TextStyle(
                fontFamily: 'SpaceGrotesk',
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Closing tab...',
              style: TextStyle(
                fontFamily: 'SpaceGrotesk',
                fontSize: 13,
                color: textMuted,
              ),
            ),
          ],
        ),
      );
    }

    final step = _steps[_stepIndex];
    return Column(
      children: [
        // 5-4-3-2-1 progress pills
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_steps.length, (i) {
            final s = _steps[i];
            final active = i == _stepIndex;
            final done = i < _stepIndex;
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
              decoration: BoxDecoration(
                color: done
                    ? accent
                    : active
                        ? accent.withOpacity(0.18)
                        : cardBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: active || done ? accent : borderCol),
              ),
              child: Text(
                '${s.count}',
                style: TextStyle(
                  fontFamily: 'SpaceGrotesk',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: done
                      ? const Color(0xFF07110F)
                      : active
                          ? accent
                          : textMuted,
                ),
              ),
            );
          }),
        ),
        const Spacer(),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: borderCol),
          ),
          child: Column(
            children: [
              Text(
                '${step.count}',
                style: TextStyle(
                  fontFamily: 'SpaceGrotesk',
                  fontSize: 52,
                  fontWeight: FontWeight.w700,
                  color: accent,
                ),
              ),
              Text(
                step.sense,
                style: TextStyle(
                  fontFamily: 'SpaceGrotesk',
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                step.prompt,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'SpaceGrotesk',
                  fontSize: 13,
                  color: textMuted,
                ),
              ),
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(step.count, (i) {
                  final filled = i < _checkedInStep;
                  return GestureDetector(
                    onTap: _tapGroundingDot,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: filled ? accent : Colors.transparent,
                        border: Border.all(
                          color: filled ? accent : borderCol,
                          width: 1.8,
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
        const Spacer(),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: _tapGroundingDot,
            style: ElevatedButton.styleFrom(
              backgroundColor: accent,
              foregroundColor: const Color(0xFF07110F),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            child: const Text(
              'I noticed one',
              style: TextStyle(
                fontFamily: 'SpaceGrotesk',
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: _resetGrounding,
          child: Text(
            'Reset',
            style: TextStyle(
              fontFamily: 'SpaceGrotesk',
              fontSize: 12,
              color: textMuted,
            ),
          ),
        ),
      ],
    );
  }
}

class _WellTab extends StatelessWidget {
  final String label;
  final bool selected;
  final Color accent;
  final Color textMuted;
  final VoidCallback onTap;

  const _WellTab({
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
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? accent.withOpacity(0.18) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontFamily: 'SpaceGrotesk',
                fontSize: 12,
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
