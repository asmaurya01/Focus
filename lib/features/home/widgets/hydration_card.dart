import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HydrationCard extends StatefulWidget {
  final Color accentColor;
  final double? currentTempC; // Weather sheet se pass kar sakte ho (optional)

  const HydrationCard({
    super.key,
    required this.accentColor,
    this.currentTempC,
  });

  @override
  State<HydrationCard> createState() => _HydrationCardState();
}

class _HydrationCardState extends State<HydrationCard>
    with SingleTickerProviderStateMixin {
  int _consumedMl = 0;
  int _dailyGoalMl = 2800;
  double _weightKg = 65.0;
  bool _expanded = false;
  final List<int> _history = [];

  late final AnimationController _waveCtrl;

  @override
  void initState() {
    super.initState();
    _waveCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
    _loadData();
  }

  @override
  void dispose() {
    _waveCtrl.dispose();
    super.dispose();
  }

  String get _todayKey {
    final now = DateTime.now();
    return '${now.year}-${now.month}-${now.day}';
  }

  int _calculateAutoGoal(double weightKg, double? tempC) {
    // Base: 35 ml per kg
    double base = weightKg * 35;

    // Season / temperature adjustment (no manual limit needed)
    final month = DateTime.now().month;
    final temp = tempC ??
        (month >= 3 && month <= 6
            ? 34.0
            : (month >= 11 || month <= 2 ? 18.0 : 27.0));

    if (temp >= 34) {
      base += 600;
    } else if (temp >= 28) {
      base += 300;
    } else if (temp <= 18) {
      base -= 150;
    }

    // Round to nearest 100 ml
    return ((base / 100).round() * 100).clamp(1800, 4500);
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final savedDate = prefs.getString('hydration_date');
    final savedWeight = prefs.getDouble('hydration_weight_kg') ?? 65.0;
    final autoGoal = _calculateAutoGoal(savedWeight, widget.currentTempC);

    if (savedDate != _todayKey) {
      // Daily auto reset
      await prefs.setString('hydration_date', _todayKey);
      await prefs.setInt('hydration_consumed_ml', 0);
      if (mounted) {
        setState(() {
          _weightKg = savedWeight;
          _dailyGoalMl = autoGoal;
          _consumedMl = 0;
          _history.clear();
        });
      }
      return;
    }

    final savedConsumed = prefs.getInt('hydration_consumed_ml') ?? 0;
    if (mounted) {
      setState(() {
        _weightKg = savedWeight;
        _dailyGoalMl = autoGoal;
        _consumedMl = savedConsumed;
      });
    }
  }

  Future<void> _saveConsumed() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('hydration_date', _todayKey);
    await prefs.setInt('hydration_consumed_ml', _consumedMl);
  }

  void _addWater(int ml) {
    setState(() {
      _consumedMl = (_consumedMl + ml).clamp(0, _dailyGoalMl + 2000);
      _history.add(ml);
    });
    _saveConsumed();
  }

  void _undo() {
    if (_history.isEmpty && _consumedMl == 0) return;
    setState(() {
      final last = _history.isNotEmpty ? _history.removeLast() : 250;
      _consumedMl = (_consumedMl - last).clamp(0, _dailyGoalMl + 2000);
    });
    _saveConsumed();
  }

  void _resetToday() {
    setState(() {
      _consumedMl = 0;
      _history.clear();
    });
    _saveConsumed();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = widget.accentColor;
    final textPrimary = isDark ? Colors.white : const Color(0xFF0E1716);
    final textMuted = isDark
        ? Colors.white.withOpacity(0.62)
        : Colors.black.withOpacity(0.55);

    // Emptying logic: progress badhne par bottle KHAALI hoti hai
    final progress = (_consumedMl / _dailyGoalMl).clamp(0.0, 1.0);
    final remainingLevel = (1.0 - progress).clamp(0.0, 1.0);
    final remainingMl = (_dailyGoalMl - _consumedMl).clamp(0, _dailyGoalMl);

    return GestureDetector(
      onTap: () => setState(() => _expanded = !_expanded),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        // No heavy background box — minimal clean surface synced with theme
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isDark
                ? accent.withOpacity(0.24)
                : Colors.black.withOpacity(0.08),
            width: 1.0,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                // Static Bottle Image + Clipped Emptying Water + Theme Cap
                SizedBox(
                  width: 58,
                  height: 118,
                  child: AnimatedBuilder(
                    animation: _waveCtrl,
                    builder: (_, __) {
                      return Stack(
                        alignment: Alignment.center,
                        children: [
                          // 1. Water layer clipped to hourglass bottle shape
                          ClipPath(
                            clipper: _HourglassBottleClipper(),
                            child: CustomPaint(
                              size: const Size(58, 118),
                              painter: _EmptyingWaterPainter(
                                level: remainingLevel,
                                phase: _waveCtrl.value * 2 * math.pi,
                                accent: accent,
                              ),
                            ),
                          ),

                          // 2. Static bottle PNG on top (glass reflections stay real)
                          Image.asset(
                            'assets/icons/bottle.png',
                            width: 58,
                            height: 118,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: accent.withOpacity(0.4),
                                ),
                              ),
                            ),
                          ),

                          // 3. Theme-tinted cap overlay (only top ~11% height)
                          Positioned(
                            top: 0,
                            left: 0,
                            right: 0,
                            height: 14,
                            child: ColorFiltered(
                              colorFilter: ColorFilter.mode(
                                accent.withOpacity(0.68),
                                BlendMode.srcATop,
                              ),
                              child: ClipRect(
                                child: Align(
                                  alignment: Alignment.topCenter,
                                  heightFactor: 0.12,
                                  child: Image.asset(
                                    'assets/icons/bottle.png',
                                    width: 58,
                                    height: 118,
                                    fit: BoxFit.contain,
                                    errorBuilder: (_, __, ___) =>
                                        const SizedBox.shrink(),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),

                const SizedBox(width: 16),

                // Right-side minimal stats
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'HYDRATION',
                            style: TextStyle(
                              fontFamily: 'SpaceGrotesk',
                              fontSize: 11,
                              letterSpacing: 1.8,
                              fontWeight: FontWeight.w600,
                              color: textMuted,
                            ),
                          ),
                          Icon(
                            _expanded
                                ? Icons.keyboard_arrow_up_rounded
                                : Icons.keyboard_arrow_down_rounded,
                            color: textMuted,
                            size: 20,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: '$_consumedMl',
                              style: TextStyle(
                                fontFamily: 'SpaceGrotesk',
                                fontSize: 28,
                                fontWeight: FontWeight.w700,
                                color: textPrimary,
                              ),
                            ),
                            TextSpan(
                              text: ' / $_dailyGoalMl ml',
                              style: TextStyle(
                                fontFamily: 'SpaceGrotesk',
                                fontSize: 13,
                                color: textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        remainingMl == 0
                            ? 'Daily goal complete'
                            : '$remainingMl ml left today',
                        style: TextStyle(
                          fontFamily: 'SpaceGrotesk',
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: remainingMl == 0 ? accent : textMuted,
                        ),
                      ),
                      const SizedBox(height: 10),
                      // Thin glowing bar showing emptied progress
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: SizedBox(
                          height: 4,
                          width: double.infinity,
                          child: Stack(
                            children: [
                              Container(color: accent.withOpacity(0.14)),
                              FractionallySizedBox(
                                widthFactor: progress,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: accent,
                                    boxShadow: [
                                      BoxShadow(
                                        color: accent.withOpacity(0.65),
                                        blurRadius: 8,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // Expanded quick-log section
            if (_expanded) ...[
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _QuickMlChip(
                    label: '+150 ml',
                    accent: accent,
                    onTap: () => _addWater(150),
                  ),
                  _QuickMlChip(
                    label: '+250 ml',
                    accent: accent,
                    onTap: () => _addWater(250),
                  ),
                  _QuickMlChip(
                    label: '+500 ml',
                    accent: accent,
                    onTap: () => _addWater(500),
                  ),
                  _QuickMlChip(
                    label: '+1000 ml',
                    accent: accent,
                    onTap: () => _addWater(1000),
                  ),
                  _QuickMlChip(
                    label: 'Undo',
                    accent: textMuted,
                    outlined: true,
                    onTap: _undo,
                  ),
                  _QuickMlChip(
                    label: 'Reset',
                    accent: textMuted,
                    outlined: true,
                    onTap: _resetToday,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Auto target (${_weightKg.round()} kg · season/temp adjusted)',
                  style: TextStyle(
                    fontFamily: 'SpaceGrotesk',
                    fontSize: 10.5,
                    color: textMuted,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _QuickMlChip extends StatelessWidget {
  final String label;
  final Color accent;
  final bool outlined;
  final VoidCallback onTap;

  const _QuickMlChip({
    required this.label,
    required this.accent,
    this.outlined = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: outlined ? Colors.transparent : accent.withOpacity(0.15),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: accent.withOpacity(outlined ? 0.35 : 0.45),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'SpaceGrotesk',
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: accent,
          ),
        ),
      ),
    );
  }
}

// Hourglass silhouette matching your bottle.png shape
class _HourglassBottleClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    final p = Path();

    // Start below neck
    p.moveTo(w * 0.30, h * 0.14);
    p.lineTo(w * 0.70, h * 0.14);
    // Upper shoulder bulge
    p.cubicTo(w * 0.88, h * 0.22, w * 0.90, h * 0.36, w * 0.82, h * 0.45);
    // Narrow waist
    p.cubicTo(w * 0.72, h * 0.56, w * 0.72, h * 0.64, w * 0.82, h * 0.74);
    // Lower base bulge
    p.cubicTo(w * 0.94, h * 0.86, w * 0.90, h * 0.96, w * 0.68, h * 0.97);
    p.lineTo(w * 0.32, h * 0.97);
    p.cubicTo(w * 0.10, h * 0.96, w * 0.06, h * 0.86, w * 0.18, h * 0.74);
    // Left waist
    p.cubicTo(w * 0.28, h * 0.64, w * 0.28, h * 0.56, w * 0.18, h * 0.45);
    // Left shoulder
    p.cubicTo(w * 0.10, h * 0.36, w * 0.12, h * 0.22, w * 0.30, h * 0.14);
    p.close();
    return p;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _EmptyingWaterPainter extends CustomPainter {
  final double level; // 1.0 = full, 0.0 = empty
  final double phase;
  final Color accent;

  _EmptyingWaterPainter({
    required this.level,
    required this.phase,
    required this.accent,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (level <= 0.01) return;

    final w = size.width;
    final h = size.height;
    final topY = h * 0.16;
    final bottomY = h * 0.97;
    final waterY = bottomY - (bottomY - topY) * level;

    // Back wave
    final backPath = Path()..moveTo(0, h);
    for (double x = 0; x <= w; x += 2) {
      final y = waterY + math.sin((x / w) * 2 * math.pi + phase + 1.4) * 3.0;
      backPath.lineTo(x, y);
    }
    backPath.lineTo(w, h);
    backPath.close();

    final backPaint = Paint()..color = accent.withOpacity(0.32);
    canvas.drawPath(backPath, backPaint);

    // Front wave
    final frontPath = Path()..moveTo(0, h);
    for (double x = 0; x <= w; x += 2) {
      final y = waterY + math.sin((x / w) * 2 * math.pi + phase) * 2.5;
      frontPath.lineTo(x, y);
    }
    frontPath.lineTo(w, h);
    frontPath.close();

    final frontPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          accent.withOpacity(0.75),
          accent.withOpacity(0.45),
        ],
      ).createShader(Rect.fromLTRB(0, waterY, w, h));
    canvas.drawPath(frontPath, frontPaint);
  }

  @override
  bool shouldRepaint(covariant _EmptyingWaterPainter oldDelegate) {
    return oldDelegate.level != level ||
        oldDelegate.phase != phase ||
        oldDelegate.accent != accent;
  }
}
