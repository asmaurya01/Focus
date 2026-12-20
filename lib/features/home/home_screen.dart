import 'dart:async';
import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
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

  // Live Weather State (Jabalpur coordinates)
  final String _cityName = 'Jabalpur';
  final double _lat = 23.1815;
  final double _lon = 79.9864;

  String _tempText = '24°C';
  String _conditionText = 'Clear';
  int _weatherCode = 0;
  bool _isDay = true;
  bool _isLoadingWeather = false;
  String _weatherStatus = 'Tap to refresh';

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
    _fetchLiveWeather();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _fetchLiveWeather() async {
    if (_isLoadingWeather) return;
    if (mounted) {
      setState(() {
        _isLoadingWeather = true;
        _weatherStatus = 'Updating...';
      });
    }

    try {
      final url = Uri.parse(
        'https://api.open-meteo.com/v1/forecast'
        '?latitude=$_lat&longitude=$_lon'
        '&current=temperature_2m,weather_code,is_day'
        '&timezone=auto',
      );
      final response = await http.get(url).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final current = data['current'] as Map<String, dynamic>;
        final temp = (current['temperature_2m'] as num).round();
        final code = (current['weather_code'] as num).toInt();
        final isDay = (current['is_day'] as num).toInt() == 1;

        if (mounted) {
          setState(() {
            _tempText = '$temp°C';
            _weatherCode = code;
            _isDay = isDay;
            _conditionText = _mapWeatherCodeToText(code);
            _weatherStatus = 'Updated ${DateFormat('hh:mm a').format(DateTime.now())}';
            _isLoadingWeather = false;
          });
        }
      } else {
        throw Exception('HTTP ${response.statusCode}');
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _weatherStatus = 'Offline • Tap to retry';
          _isLoadingWeather = false;
        });
      }
    }
  }

  String _mapWeatherCodeToText(int code) {
    if (code == 0) return 'Clear';
    if (code == 1 || code == 2) return 'Partly';
    if (code == 3) return 'Cloudy';
    if (code == 45 || code == 48) return 'Fog';
    if (code >= 51 && code <= 57) return 'Drizzle';
    if (code >= 61 && code <= 67) return 'Rain';
    if (code >= 71 && code <= 77) return 'Snow';
    if (code >= 80 && code <= 82) return 'Showers';
    if (code >= 85 && code <= 86) return 'Snow';
    if (code >= 95) return 'Storm';
    return 'Clear';
  }

  Widget _buildWeatherIcon(bool isDark) {
    final cloudColor = isDark ? Colors.white70 : const Color(0xFF94A3B8);

    // Thunderstorm
    if (_weatherCode >= 95) {
      return SizedBox(
        width: 58,
        height: 42,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              right: 8,
              top: 0,
              child: Icon(Icons.cloud_outlined, size: 34, color: cloudColor),
            ),
            const Positioned(
              right: 14,
              bottom: -2,
              child: Icon(
                Icons.bolt_rounded,
                size: 22,
                color: Color(0xFFF59E0B),
              ),
            ),
          ],
        ),
      );
    }

    // Rain / Drizzle / Showers
    if ((_weatherCode >= 51 && _weatherCode <= 67) ||
        (_weatherCode >= 80 && _weatherCode <= 82)) {
      return SizedBox(
        width: 58,
        height: 42,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              right: 8,
              top: 0,
              child: Icon(Icons.cloud_outlined, size: 34, color: cloudColor),
            ),
            const Positioned(
              right: 15,
              bottom: -2,
              child: Icon(
                Icons.water_drop_rounded,
                size: 16,
                color: Color(0xFF38BDF8),
              ),
            ),
          ],
        ),
      );
    }

    // Fog / Cloudy
    if (_weatherCode == 3 || _weatherCode == 45 || _weatherCode == 48) {
      return SizedBox(
        width: 58,
        height: 42,
        child: Align(
          alignment: Alignment.centerRight,
          child: Icon(
            _weatherCode == 3 ? Icons.cloud_outlined : Icons.foggy,
            size: 36,
            color: cloudColor,
          ),
        ),
      );
    }

    // Partly Cloudy
    if (_weatherCode == 1 || _weatherCode == 2) {
      return SizedBox(
        width: 58,
        height: 42,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              right: 0,
              top: 0,
              child: Icon(
                _isDay ? Icons.wb_sunny_outlined : Icons.nights_stay_outlined,
                size: 26,
                color: _isDay
                    ? const Color(0xFFF59E0B)
                    : const Color(0xFF93C5FD),
              ),
            ),
            Positioned(
              right: 12,
              bottom: 0,
              child: Icon(Icons.cloud_outlined, size: 36, color: cloudColor),
            ),
          ],
        ),
      );
    }

    // Clear Day / Night
    return SizedBox(
      width: 58,
      height: 42,
      child: Align(
        alignment: Alignment.centerRight,
        child: Icon(
          _isDay ? Icons.wb_sunny_rounded : Icons.nights_stay_rounded,
          size: 36,
          color: _isDay ? const Color(0xFFF59E0B) : const Color(0xFF93C5FD),
        ),
      ),
    );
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
    final secondary = Theme.of(context).colorScheme.secondary;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hourText = DateFormat('HH').format(_now);
    final minuteText = DateFormat('mm').format(_now);
    final dateText = DateFormat('EEE, d MMM yyyy').format(_now);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textMuted = isDark ? Colors.white60 : const Color(0xFF475569);

    return Stack(
      children: [
        // Ambient Pastel Glow Blobs
        Positioned(
          top: -70,
          left: -60,
          child: Container(
            width: 260,
            height: 260,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: accent.withOpacity(isDark ? 0.25 : 0.28),
            ),
          ),
        ),
        Positioned(
          top: 240,
          right: -80,
          child: Container(
            width: 240,
            height: 240,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: secondary.withOpacity(isDark ? 0.22 : 0.26),
            ),
          ),
        ),
        Positioned(
          bottom: 90,
          left: -50,
          child: Container(
            width: 220,
            height: 220,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFA78BFA).withOpacity(isDark ? 0.16 : 0.20),
            ),
          ),
        ),
        Positioned.fill(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 65, sigmaY: 65),
            child: const SizedBox(),
          ),
        ),

        // Main Scroll Content
        SafeArea(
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
                          '$_greeting, Ankit Maurya 👋',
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
                        child: Icon(
                          Icons.person_outline_rounded,
                          color: accent,
                          size: 22,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Clock + Weather Card
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: GlassCard(
                        padding: const EdgeInsets.fromLTRB(20, 18, 16, 16),
                        borderRadius: 26,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  hourText,
                                  style: GoogleFonts.oxanium(
                                    fontSize: 66,
                                    fontWeight: FontWeight.w800,
                                    height: 0.90,
                                    letterSpacing: -1.0,
                                    color: textPrimary,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                                Text(
                                  minuteText,
                                  style: GoogleFonts.oxanium(
                                    fontSize: 66,
                                    fontWeight: FontWeight.w800,
                                    height: 0.90,
                                    letterSpacing: -1.0,
                                    color: textPrimary,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              dateText,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12.5,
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
                        onTap: _fetchLiveWeather,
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
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: textMuted,
                                  ),
                                ),
                              ],
                            ),
                            Align(
                              alignment: Alignment.centerRight,
                              child: _isLoadingWeather
                                  ? SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.2,
                                        color: accent,
                                      ),
                                    )
                                  : _buildWeatherIcon(isDark),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      _tempText,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -0.4,
                                        color: textPrimary,
                                      ),
                                    ),
                                    const SizedBox(width: 7),
                                    Container(
                                      width: 5,
                                      height: 5,
                                      decoration: BoxDecoration(
                                        color: textPrimary,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 7),
                                    Flexible(
                                      child: Text(
                                        _conditionText,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: -0.4,
                                          color: textPrimary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _cityName,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: textMuted,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  _weatherStatus,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w500,
                                    color: textMuted,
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
        ),
      ],
    );
  }
}
