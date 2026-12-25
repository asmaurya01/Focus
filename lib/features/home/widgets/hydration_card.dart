import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/widgets/glass_card.dart';

class HydrationCard extends StatefulWidget {
  final Color accentColor;
  final double? currentTempC;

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

  // Constant natural water color (independent of app theme)
  static const Color _waterLight = Color(0xFF38BDF8);
  static const Color _waterDeep = Color(0xFF0284C7);

  late final AnimationController _waveCtrl;
  double _sloshTilt = 0.0; // smooth tilt physics on tap/log

  @override
  void initState() {
    super.initState();
    _waveCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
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
    double base = weightKg * 35;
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

    return ((base / 100).round() * 100).clamp(1800, 4500);
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final savedDate = prefs.getString('hydration_date');
    final savedWeight = prefs.getDouble('hydration_weight_kg') ?? 65.0;
    final autoGoal = _calculateAutoGoal(savedWeight, widget.currentTempC);

    if (savedDate != _todayKey) {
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

  void _triggerSlosh() {
    setState(() => _sloshTilt = 0.22);
    Future.delayed(const Duration(milliseconds: 650), () {
      if (mounted) setState(() => _sloshTilt = 0.0);
    });
  }

  void _addWater(int ml) {
    setState(() {
      _consumedMl = (_consumedMl + ml).clamp(0, _dailyGoalMl + 2000);
      _history.add(ml);
    });
    _triggerSlosh();
    _saveConsumed();
  }

  void _undo() {
    if (_history.isEmpty && _consumedMl == 0) return;
    setState(() {
      final last = _history.isNotEmpty ? _history.removeLast() : 250;
      _consumedMl = (_consumedMl - last).clamp(0, _dailyGoalMl + 2000);
    });
    _triggerSlosh();
    _saveConsumed();
  }

  void _resetToday() {
    setState(() {
      _consumedMl = 0;
      _history.clear();
    });
    _triggerSlosh();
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
      onTap: () {
        setState(() => _expanded = !_expanded);
        _triggerSlosh();
      },
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        borderRadius: 26,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                // Static Bottle Image + Strictly-Inner Emptying Water + Particles + Theme Cap
                SizedBox(
                  width: 58,
                  height: 128,
                  child: AnimatedBuilder(
                    animation: _waveCtrl,
                    builder: (_, __) {
                      final phase = _waveCtrl.value * 2 * math.pi;
                      // Continuous gentle tilt physics + slosh on tap
                      final tilt =
                          math.sin(phase) * 0.06 + _sloshTilt * math.cos(phase * 2);

                      return Stack(
                        alignment: Alignment.center,
                        children: [
                          // 1. Clipped water + bubbles strictly INSIDE the bottle glass
                          ClipPath(
                            clipper: _InnerBottleClipper(),
                            child: CustomPaint(
                              size: const Size(58, 128),
                              painter: _EmptyingWaterPainter(
                                level: remainingLevel,
                                phase: phase,
                                tilt: tilt,
                                waterLight: _waterLight,
                                waterDeep: _waterDeep,
                              ),
                            ),
                          ),

                          // 2. Static bottle PNG overlaid with multiply blend so water shines through glass
                          IgnorePointer(
                            child: Image.asset(
                              'assets/icons/bottle.png',
                              width: 58,
                              height: 128,
                              fit: BoxFit.contain,
                              color: Colors.white.withOpacity(0.92),
                              colorBlendMode: BlendMode.modulate,
                              errorBuilder: (_, __, ___) =>
                                  const SizedBox.shrink(),
                            ),
                          ),

                          // 3. Clean theme-tinted cap overlay (only covers top cap band)
                          Positioned(
                            top: 2,
                            width: 34,
                            height: 12,
                            child: ClipRRect(
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(6),
                                bottom: Radius.circular(2),
                              ),
                              child: Container(
                                color: accent.withOpacity(0.55),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),

                const SizedBox(width: 16),

                // Right-side stats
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
                          color: remainingMl == 0 ? _waterLight : textMuted,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: SizedBox(
                          height: 4,
                          width: double.infinity,
                          child: Stack(
                            children: [
                              Container(color: _waterLight.withOpacity(0.16)),
                              FractionallySizedBox(
                                widthFactor: progress,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: _waterLight,
                                    boxShadow: [
                                      BoxShadow(
                                        color: _waterLight.withOpacity(0.6),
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

            if (_expanded) ...[
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _QuickMlChip(
                    label: '+150 ml',
                    color: _waterLight,
                    onTap: () => _addWater(150),
                  ),
                  _QuickMlChip(
                    label: '+250 ml',
                    color: _waterLight,
                    onTap: () => _addWater(250),
                  ),
                  _QuickMlChip(
                    label: '+500 ml',
                    color: _waterLight,
                    onTap: () => _addWater(500),
                  ),
                  _QuickMlChip(
                    label: '+1000 ml',
                    color: _waterLight,
                    onTap: () => _addWater(1000),
                  ),
                  _QuickMlChip(
                    label: 'Undo',
                    color: textMuted,
                    outlined: true,
                    onTap: _undo,
                  ),
                  _QuickMlChip(
                    label: 'Reset',
                    color: textMuted,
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
  final Color color;
  final bool outlined;
  final VoidCallback onTap;

  const _QuickMlChip({
    required this.label,
    required this.color,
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
          color: outlined ? Colors.transparent : color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: color.withOpacity(outlined ? 0.35 : 0.45),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'SpaceGrotesk',
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ),
    );
  }
}

// Tighter inner hourglass path so water NEVER spills outside bottle.png edges
class _InnerBottleClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    final p = Path();

    p.moveTo(w * 0.32, h * 0.16);
    p.lineTo(w * 0.68, h * 0.16);
    // Right shoulder (tucked inside bottle glass)
    p.cubicTo(w * 0.78, h * 0.24, w * 0.79, h * 0.36, w * 0.73, h * 0.46);
    // Right waist
    p.cubicTo(w * 0.66, h * 0.56, w * 0.66, h * 0.64, w * 0.73, h * 0.74);
    // Right base
    p.cubicTo(w * 0.80, h * 0.85, w * 0.78, h * 0.94, w * 0.64, h * 0.95);
    p.lineTo(w * 0.36, h * 0.95);
    // Left base
    p.cubicTo(w * 0.22, h * 0.94, w * 0.20, h * 0.85, w * 0.27, h * 0.74);
    // Left waist
    p.cubicTo(w * 0.34, h * 0.64, w * 0.34, h * 0.56, w * 0.27, h * 0.46);
    // Left shoulder
    p.cubicTo(w * 0.21, h * 0.36, w * 0.22, h * 0.24, w * 0.32, h * 0.16);
    p.close();
    return p;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _EmptyingWaterPainter extends CustomPainter {
  final double level; // 1.0 = full, 0.0 = empty
  final double phase;
  final double tilt;
  final Color waterLight;
  final Color waterDeep;

  _EmptyingWaterPainter({
    required this.level,
    required this.phase,
    required this.tilt,
    required this.waterLight,
    required this.waterDeep,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (level <= 0.01) return;

    final w = size.width;
    final h = size.height;
    final topY = h * 0.17;
    final bottomY = h * 0.95;
    final baseWaterY = bottomY - (bottomY - topY) * level;

    // Back translucent wave with tilt
    final backPath = Path()..moveTo(0, h);
    for (double x = 0; x <= w; x += 2) {
      final normX = (x / w) - 0.5;
      final y = baseWaterY +
          normX * w * tilt +
          math.sin((x / w) * 2 * math.pi + phase + 1.5) * 2.8;
      backPath.lineTo(x, y);
    }
    backPath.lineTo(w, h);
    backPath.close();
    canvas.drawPath(backPath, Paint()..color = waterLight.withOpacity(0.40));

    // Front main water body with tilt
    final frontPath = Path()..moveTo(0, h);
    for (double x = 0; x <= w; x += 2) {
      final normX = (x / w) - 0.5;
      final y = baseWaterY +
          normX * w * tilt +
          math.sin((x / w) * 2 * math.pi + phase) * 2.4;
      frontPath.lineTo(x, y);
    }
    frontPath.lineTo(w, h);
    frontPath.close();

    final frontPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          waterLight.withOpacity(0.88),
          waterDeep.withOpacity(0.92),
        ],
      ).createShader(Rect.fromLTRB(0, baseWaterY, w, h));
    canvas.drawPath(frontPath, frontPaint);

    // Rising water bubbles / particles inside the water body
    final bubblePaint = Paint()..style = PaintingStyle.fill;
    for (int i = 0; i < 8; i++) {
      final t = ((_waveFrac(phase) + i * 0.13) % 1.0);
      final bx = w * (0.28 + ((i * 19) % 44) / 100.0) +
          math.sin(phase * 2 + i) * 1.8;
      final by = bottomY - (bottomY - baseWaterY) * t;
      if (by > baseWaterY + 4 && by < bottomY - 2) {
        final r = (i % 3 == 0) ? 1.8 : 1.1;
        bubblePaint.color = Colors.white.withOpacity(0.55 - t * 0.35);
        canvas.drawCircle(Offset(bx, by), r, bubblePaint);
      }
    }
  }

  double _waveFrac(double p) => p / (2 * math.pi);

  @override
  bool shouldRepaint(covariant _EmptyingWaterPainter oldDelegate) {
    return oldDelegate.level != level ||
        oldDelegate.phase != phase ||
        oldDelegate.tilt != tilt;
  }
}
