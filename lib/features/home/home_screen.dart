import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/widgets/glass_card.dart';
import 'widgets/exam_countdown_card.dart';
import 'widgets/sun_position_card.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onProfileTap;
  final VoidCallback onOpenTools;

  const HomeScreen({
    super.key,
    required this.onProfileTap,
    required this.onOpenTools,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late DateTime _now;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final current = DateTime.now();
      if (current.minute != _now.minute || current.day != _now.day) {
        if (mounted) setState(() => _now = current);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _greeting {
    final hour = _now.hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  double get _sunProgress {
    final sunrise = DateTime(_now.year, _now.month, _now.day, 6, 48);
    final sunset = DateTime(_now.year, _now.month, _now.day, 17, 32);
    final total = sunset.difference(sunrise).inMinutes;
    final elapsed = _now.difference(sunrise).inMinutes;
    return (elapsed / total).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // 24-hour stacked bold (no AM/PM)
    final hourText = DateFormat('HH').format(_now);
    final minuteText = DateFormat('mm').format(_now);
    final dateText = DateFormat('EEE, d MMM yyyy').format(_now);

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 110),
        physics: const BouncingScrollPhysics(),
        children: [
          // Header
          Row(
            children: [
              ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [
                    Color(0xFFFF8A5B),
                    Color(0xFFFF5C8A),
                    Color(0xFFA78BFA),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ).createShader(bounds),
                child: const Icon(
                  Icons.all_inclusive_rounded,
                  color: Colors.white,
                  size: 40,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Focus',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            fontSize: 22,
                            height: 1.05,
                            letterSpacing: -0.4,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$_greeting, ANKIT 👋',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: isDark ? Colors.white60 : Colors.black54,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: widget.onProfileTap,
                child: Container(
                  width: 44,
                  height: 44,
                  padding: const EdgeInsets.all(2.2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        accent.withOpacity(0.85),
                        const Color(0xFFB4A9FF),
                      ],
                    ),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isDark ? const Color(0xFF1F1D2B) : Colors.white,
                    ),
                    child: Icon(Icons.person_rounded, color: accent, size: 22),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Clock (24h Stacked Bold) + Weather Row
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: GlassCard(
                    padding: const EdgeInsets.fromLTRB(20, 18, 18, 16),
                    borderRadius: 26,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              hourText,
                              style: TextStyle(
                                fontSize: 50,
                                fontWeight: FontWeight.w900,
                                height: 0.92,
                                letterSpacing: -2.0,
                                color: isDark
                                    ? Colors.white
                                    : const Color(0xFF0F172A),
                              ),
                            ),
                            Text(
                              minuteText,
                              style: TextStyle(
                                fontSize: 50,
                                fontWeight: FontWeight.w900,
                                height: 0.92,
                                letterSpacing: -2.0,
                                color: isDark
                                    ? Colors.white
                                    : const Color(0xFF0F172A),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          dateText,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: isDark
                                        ? Colors.white60
                                        : Colors.black54,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: GlassCard(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                    borderRadius: 26,
                    onTap: () {},
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.cloud_outlined,
                              size: 16,
                              color: isDark ? Colors.white60 : Colors.black54,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Weather',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: isDark
                                        ? Colors.white70
                                        : Colors.black54,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12.5,
                                  ),
                            ),
                          ],
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: SizedBox(
                            width: 58,
                            height: 44,
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Positioned(
                                  right: 2,
                                  top: 0,
                                  child: Icon(
                                    Icons.wb_sunny_rounded,
                                    size: 28,
                                    color: const Color(0xFFF59E0B),
                                  ),
                                ),
                                Positioned(
                                  right: 12,
                                  bottom: 0,
                                  child: Icon(
                                    Icons.cloud_rounded,
                                    size: 38,
                                    color: isDark
                                        ? Colors.white70
                                        : const Color(0xFFE2E8F0),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '24°C • Clear',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15,
                                  ),
                            ),
                            Text(
                              'Jabalpur',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: isDark
                                        ? Colors.white60
                                        : Colors.black54,
                                    fontSize: 12,
                                  ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Tap to refresh',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: isDark
                                        ? Colors.white38
                                        : Colors.black45,
                                    fontSize: 11,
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
          ),
          const SizedBox(height: 16),

          // Sun Position Card
          SunPositionCard(
            sunriseText: '06:48 AM',
            sunsetText: '05:32 PM',
            progress: _sunProgress,
          ),
          const SizedBox(height: 16),

          // Exam Countdown Card (Exact Reference Match)
          ExamCountdownCard(
            examName: 'SBI Clerk Prelims',
            targetDate: DateTime(2027, 2, 3),
            preparedPercent: 82,
            onTap: widget.onOpenTools,
          ),
        ],
      ),
    );
  }
}
