import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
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
    final hourText = DateFormat('HH').format(_now);
    final minuteText = DateFormat('mm').format(_now);
    final dateText = DateFormat('EEE, d MMM yyyy').format(_now);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textMuted = isDark ? Colors.white60 : const Color(0xFF475569);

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
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 23,
                        fontWeight: FontWeight.w800,
                        height: 1.05,
                        letterSpacing: -0.5,
                        color: textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$_greeting, ANKIT 👋',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: textMuted,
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
                        accent.withOpacity(0.9),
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

          // Clock (Centered 24h Bold Stacked) + Weather Card
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: GlassCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 18,
                    ),
                    borderRadius: 26,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          hourText,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 58,
                            fontWeight: FontWeight.w800,
                            height: 0.94,
                            letterSpacing: -2.2,
                            color: textPrimary,
                          ),
                        ),
                        Text(
                          minuteText,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 58,
                            fontWeight: FontWeight.w800,
                            height: 0.94,
                            letterSpacing: -2.2,
                            color: textPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          dateText,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12.2,
                            fontWeight: FontWeight.w500,
                            color: textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: GlassCard(
                    padding: const EdgeInsets.all(16),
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
                              color: textMuted,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Weather',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: textMuted,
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
                                const Positioned(
                                  right: 2,
                                  top: 0,
                                  child: Icon(
                                    Icons.wb_sunny_rounded,
                                    size: 28,
                                    color: Color(0xFFF59E0B),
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
                                        : const Color(0xFFCBD5E1),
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
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: textPrimary,
                              ),
                            ),
                            const SizedBox(height: 1),
                            Text(
                              'Jabalpur',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                                color: textMuted,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Tap to refresh',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: isDark
                                    ? Colors.white38
                                    : const Color(0xFF64748B),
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

          // Exam Countdown Card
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
