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

  // Constant natural water palette (stays realistic across all themes)
  static const Color _waterSurface = Color(0xFF7DD3FC);
  static const Color _waterLight = Color(0xFF38BDF8);
  static const Color _waterDeep = Color(0xFF0369A1);

  late final AnimationController _waveCtrl;
  double _sloshTilt = 0.0;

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
    setState(() => _sloshTilt = 0.24);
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
    final textMuted = isDark
        ? Colors.white.withOpacity(0.62)
        : Colors.black.withOpacity(0.55);

    // Emptying logic: water level drops as daily goal progresses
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
                // Original untouched bottle + fallback outline + edge-to-edge water
                SizedBox(
                  width: 58,
                  height: 128,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(end: remainingLevel),
                    duration: const Duration(milliseconds: 650),
                    curve: Curves.easeInOutCubic,
                    builder: (_, animatedLevel, __) {
                      return AnimatedBuilder(
                        animation: _waveCtrl,
                        builder: (_, __) {
                          final phase = _waveCtrl.value * 2 * math.pi;
                          final tilt = math.sin(phase) * 0.06 +
                              _sloshTilt * math.cos(phase * 2);

                          return Stack(
                            alignment: Alignment.center,
                            children: [
                              // 1. Original bottle image (with subtle glass outline fallback if PNG fails to load)
                              Image.asset(
                                'assets/icons/bottle.png',
                                width: 58,
                                height: 128,
                                fit: BoxFit.contain,
                                errorBuilder: (_, __, ___) => CustomPaint(
                                  size: const Size(58, 128),
                                  painter: _BottleOutlineFallbackPainter(
                                    strokeColor:
                                        isDark ? Colors.white38 : Colors.black26,
                                  ),
                                ),
                              ),

                              // 2. Realistic edge-to-edge water inside the glass rim
                              ClipPath(
                                clipper: _InnerBottleClipper(),
                                child: CustomPaint(
                                  size: const Size(58, 128),
                                  painter: _RealisticWaterPainter(
                                    level: animatedLevel,
                                    phase: phase,
                                    tilt: tilt,
                                    surfaceColor: _waterSurface,
                                    lightColor: _waterLight,
                                    deepColor: _waterDeep,
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      );
                    },
                  ),
                ),

                const SizedBox(width: 16),

                // Right-side theme-matched stats & progress line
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
                                color: accent,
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
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: SizedBox(
                          height: 4,
                          width: double.infinity,
                          child: TweenAnimationBuilder<double>(
                            tween: Tween<double>(end: progress),
                            duration: const Duration(milliseconds: 650),
                            curve: Curves.easeInOutCubic,
                            builder: (_, animatedProgress, __) {
                              return Stack(
                                children: [
                                  Container(color: accent.withOpacity(0.18)),
                                  FractionallySizedBox(
                                    widthFactor: animatedProgress,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: accent,
                                        boxShadow: [
                                          BoxShadow(
                                            color: accent.withOpacity(0.6),
                                            blurRadius: 8,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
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
                    color: accent,
                    onTap: () => _addWater(150),
                  ),
                  _QuickMlChip(
                    label: '+250 ml',
                    color: accent,
                    onTap: () => _addWater(250),
                  ),
                  _QuickMlChip(
                    label: '+500 ml',
                    color: accent,
                    onTap: () => _addWater(500),
                  ),
                  _QuickMlChip(
                    label: '+1000 ml',
                    color: accent,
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

// Wider edge-to-edge hourglass path leaving only a thin glass wall rim
class _InnerBottleClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    final p = Path();

    p.moveTo(w * 0.28, h * 0.165);
    p.lineTo(w * 0.72, h * 0.165);
    // Right shoulder (hugged close to inner glass line)
    p.cubicTo(w * 0.855, h * 0.24, w * 0.865, h * 0.36, w * 0.79, h * 0.465);
    // Right waist
    p.cubicTo(w * 0.70, h * 0.565, w * 0.70, h * 0.64, w * 0.79, h * 0.74);
    // Right base
    p.cubicTo(w * 0.88, h * 0.855, w * 0.85, h * 0.935, w * 0.66, h * 0.95);
    p.lineTo(w * 0.34, h * 0.95);
    // Left base
    p.cubicTo(w * 0.15, h * 0.935, w * 0.12, h * 0.855, w * 0.21, h * 0.74);
    // Left waist
    p.cubicTo(w * 0.30, h * 0.64, w * 0.30, h * 0.565, w * 0.21, h * 0.465);
    // Left shoulder
    p.cubicTo(w * 0.135, h * 0.36, w * 0.145, h * 0.24, w * 0.28, h * 0.165);
    p.close();
    return p;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _RealisticWaterPainter extends CustomPainter {
  final double level; // 1.0 = full, 0.0 = empty
  final double phase;
  final double tilt;
  final Color surfaceColor;
  final Color lightColor;
  final Color deepColor;

  _RealisticWaterPainter({
    required this.level,
    required this.phase,
    required this.tilt,
    required this.surfaceColor,
    required this.lightColor,
    required this.deepColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (level <= 0.005) return;

    final w = size.width;
    final h = size.height;
    final topY = h * 0.17;
    final bottomY = h * 0.95;
    final baseWaterY = bottomY - (bottomY - topY) * level;

    // 1. Back wave (depth layer)
    final backPath = Path()..moveTo(0, h);
    for (double x = 0; x <= w; x += 2) {
      final normX = (x / w) - 0.5;
      final y = baseWaterY -
          1.5 +
          normX * w * tilt +
          math.sin((x / w) * 2 * math.pi + phase + 1.6) * 2.6;
      backPath.lineTo(x, y);
    }
    backPath.lineTo(w, h);
    backPath.close();
    canvas.drawPath(backPath, Paint()..color = lightColor.withOpacity(0.38));

    // 2. Front water body with rich depth gradient
    final frontPath = Path()..moveTo(0, h);
    final meniscusPath = Path();
    for (double x = 0; x <= w; x += 2) {
      final normX = (x / w) - 0.5;
      final y = baseWaterY +
          normX * w * tilt +
          math.sin((x / w) * 2 * math.pi + phase) * 2.2;
      frontPath.lineTo(x, y);
      if (x == 0) {
        meniscusPath.moveTo(x, y);
      } else {
        meniscusPath.lineTo(x, y);
      }
    }
    frontPath.lineTo(w, h);
    frontPath.close();

    final frontPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          surfaceColor.withOpacity(0.68),
          lightColor.withOpacity(0.62),
          deepColor.withOpacity(0.76),
        ],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(Rect.fromLTRB(0, baseWaterY, w, h));
    canvas.drawPath(frontPath, frontPaint);

    // 3. Crisp luminous meniscus surface line
    final meniscusPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..color = Colors.white.withOpacity(0.80);
    canvas.drawPath(meniscusPath, meniscusPaint);

    // 4. Rising micro-bubbles inside the water
    final bubbleFill = Paint()..style = PaintingStyle.fill;
    final bubbleStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.6;
    for (int i = 0; i < 9; i++) {
      final t = ((phase / (2 * math.pi)) + i * 0.115) % 1.0;
      final bx = w * (0.24 + ((i * 23) % 52) / 100.0) +
          math.sin(phase * 2 + i) * 1.6;
      final by = bottomY - (bottomY - baseWaterY) * t;
      if (by > baseWaterY + 4 && by < bottomY - 2) {
        final r = (i % 3 == 0) ? 1.9 : 1.15;
        final alpha = (0.65 - t * 0.45).clamp(0.1, 0.65);
        bubbleFill.color = Colors.white.withOpacity(alpha * 0.45);
        bubbleStroke.color = Colors.white.withOpacity(alpha);
        canvas.drawCircle(Offset(bx, by), r, bubbleFill);
        canvas.drawCircle(Offset(bx, by), r, bubbleStroke);
      }
    }

    // 5. Subtle vertical specular glass reflections over the water
    canvas.save();
    canvas.clipPath(frontPath);
    final leftGlare = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          Colors.white.withOpacity(0.32),
          Colors.white.withOpacity(0.0),
        ],
      ).createShader(Rect.fromLTWH(w * 0.18, baseWaterY, w * 0.14, h));
    canvas.drawRect(
      Rect.fromLTWH(w * 0.18, baseWaterY, w * 0.14, h - baseWaterY),
      leftGlare,
    );

    final rightRim = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          Colors.white.withOpacity(0.0),
          Colors.white.withOpacity(0.22),
        ],
      ).createShader(Rect.fromLTWH(w * 0.68, baseWaterY, w * 0.14, h));
    canvas.drawRect(
      Rect.fromLTWH(w * 0.68, baseWaterY, w * 0.14, h - baseWaterY),
      rightRim,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _RealisticWaterPainter oldDelegate) {
    return oldDelegate.level != level ||
        oldDelegate.phase != phase ||
        oldDelegate.tilt != tilt;
  }
}

class _BottleOutlineFallbackPainter extends CustomPainter {
  final Color strokeColor;

  _BottleOutlineFallbackPainter({required this.strokeColor});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final bodyPath = Path()
      ..moveTo(w * 0.28, h * 0.165)
      ..lineTo(w * 0.72, h * 0.165)
      ..cubicTo(w * 0.855, h * 0.24, w * 0.865, h * 0.36, w * 0.79, h * 0.465)
      ..cubicTo(w * 0.70, h * 0.565, w * 0.70, h * 0.64, w * 0.79, h * 0.74)
      ..cubicTo(w * 0.88, h * 0.855, w * 0.85, h * 0.935, w * 0.66, h * 0.95)
      ..lineTo(w * 0.34, h * 0.95)
      ..cubicTo(w * 0.15, h * 0.935, w * 0.12, h * 0.855, w * 0.21, h * 0.74)
      ..cubicTo(w * 0.30, h * 0.64, w * 0.30, h * 0.565, w * 0.21, h * 0.465)
      ..cubicTo(w * 0.135, h * 0.36, w * 0.145, h * 0.24, w * 0.28, h * 0.165)
      ..close();

    final capRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.27, h * 0.04, w * 0.46, h * 0.11),
      const Radius.circular(6),
    );

    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = strokeColor;

    canvas.drawPath(bodyPath, stroke);
    canvas.drawRRect(capRect, stroke);
  }

  @override
  bool shouldRepaint(covariant _BottleOutlineFallbackPainter oldDelegate) {
    return oldDelegate.strokeColor != strokeColor;
  }
}
