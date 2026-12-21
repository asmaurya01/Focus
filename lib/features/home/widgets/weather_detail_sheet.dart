import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

Future<void> showWeatherDetailSheet({
  required BuildContext context,
  required String cityName,
  required double lat,
  required double lon,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    transitionAnimationController: null,
    builder: (_) => _WeatherDetailSheet(
      cityName: cityName,
      lat: lat,
      lon: lon,
    ),
  );
}

class _WeatherDetailData {
  final int currentTemp;
  final int apparentTemp;
  final int weatherCode;
  final bool isDay;
  final int humidity;
  final int pressure;
  final double windSpeed;
  final int windDir;
  final double uvIndex;
  final int? aqi;
  final int todayMax;
  final int todayMin;
  final DateTime sunrise;
  final DateTime sunset;
  final List<_DailyForecast> daily;
  final List<_HourlyForecast> hourly;

  _WeatherDetailData({
    required this.currentTemp,
    required this.apparentTemp,
    required this.weatherCode,
    required this.isDay,
    required this.humidity,
    required this.pressure,
    required this.windSpeed,
    required this.windDir,
    required this.uvIndex,
    required this.aqi,
    required this.todayMax,
    required this.todayMin,
    required this.sunrise,
    required this.sunset,
    required this.daily,
    required this.hourly,
  });
}

class _DailyForecast {
  final String dayLabel;
  final int code;
  final int minTemp;
  final int maxTemp;

  _DailyForecast({
    required this.dayLabel,
    required this.code,
    required this.minTemp,
    required this.maxTemp,
  });
}

class _HourlyForecast {
  final DateTime time;
  final int temp;
  final double windSpeed;
  final int code;
  final bool isDay;

  _HourlyForecast({
    required this.time,
    required this.temp,
    required this.windSpeed,
    required this.code,
    required this.isDay,
  });
}

class _WeatherDetailSheet extends StatefulWidget {
  final String cityName;
  final double lat;
  final double lon;

  const _WeatherDetailSheet({
    required this.cityName,
    required this.lat,
    required this.lon,
  });

  @override
  State<_WeatherDetailSheet> createState() => _WeatherDetailSheetState();
}

class _WeatherDetailSheetState extends State<_WeatherDetailSheet> {
  _WeatherDetailData? _data;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchDetails();
  }

  Future<void> _fetchDetails() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final weatherUrl = Uri.parse(
        'https://api.open-meteo.com/v1/forecast'
        '?latitude=${widget.lat}&longitude=${widget.lon}'
        '&current=temperature_2m,relative_humidity_2m,apparent_temperature,is_day,weather_code,surface_pressure,wind_speed_10m,wind_direction_10m'
        '&hourly=temperature_2m,weather_code,wind_speed_10m,is_day'
        '&daily=weather_code,temperature_2m_max,temperature_2m_min,sunrise,sunset,uv_index_max'
        '&forecast_days=5'
        '&timezone=auto',
      );
      final aqiUrl = Uri.parse(
        'https://air-quality-api.open-meteo.com/v1/air-quality'
        '?latitude=${widget.lat}&longitude=${widget.lon}'
        '&current=us_aqi',
      );

      final responses = await Future.wait([
        http.get(weatherUrl).timeout(const Duration(seconds: 12)),
        http.get(aqiUrl).timeout(const Duration(seconds: 12)),
      ]);

      final wRes = responses[0];
      final aRes = responses[1];

      if (wRes.statusCode != 200) {
        throw Exception('HTTP ${wRes.statusCode}');
      }

      final wJson = jsonDecode(wRes.body) as Map<String, dynamic>;
      final cur = wJson['current'] as Map<String, dynamic>;
      final dailyJson = wJson['daily'] as Map<String, dynamic>;
      final hourlyJson = wJson['hourly'] as Map<String, dynamic>;

      int? aqiVal;
      if (aRes.statusCode == 200) {
        final aJson = jsonDecode(aRes.body) as Map<String, dynamic>;
        final aCur = aJson['current'] as Map<String, dynamic>?;
        aqiVal = (aCur?['us_aqi'] as num?)?.round();
      }

      final dDates = (dailyJson['time'] as List).cast<String>();
      final dCodes = (dailyJson['weather_code'] as List);
      final dMax = (dailyJson['temperature_2m_max'] as List);
      final dMin = (dailyJson['temperature_2m_min'] as List);
      final dUv = (dailyJson['uv_index_max'] as List);
      final dRise = (dailyJson['sunrise'] as List).cast<String>();
      final dSet = (dailyJson['sunset'] as List).cast<String>();

      final dailyList = <_DailyForecast>[];
      for (int i = 0; i < dDates.length && i < 5; i++) {
        final dt = DateTime.parse(dDates[i]);
        final label = i == 0
            ? 'Today'
            : (i == 1 ? 'Tomorrow' : DateFormat('EEE').format(dt));
        dailyList.add(
          _DailyForecast(
            dayLabel: label,
            code: (dCodes[i] as num).toInt(),
            minTemp: (dMin[i] as num).round(),
            maxTemp: (dMax[i] as num).round(),
          ),
        );
      }

      final hTimes = (hourlyJson['time'] as List).cast<String>();
      final hTemps = (hourlyJson['temperature_2m'] as List);
      final hWinds = (hourlyJson['wind_speed_10m'] as List);
      final hCodes = (hourlyJson['weather_code'] as List);
      final hDays = (hourlyJson['is_day'] as List);

      final now = DateTime.now();
      final hourlyList = <_HourlyForecast>[];
      for (int i = 0; i < hTimes.length; i++) {
        final dt = DateTime.parse(hTimes[i]);
        if (dt.isBefore(now.subtract(const Duration(minutes: 55)))) continue;
        hourlyList.add(
          _HourlyForecast(
            time: dt,
            temp: (hTemps[i] as num).round(),
            windSpeed: (hWinds[i] as num).toDouble(),
            code: (hCodes[i] as num).toInt(),
            isDay: (hDays[i] as num).toInt() == 1,
          ),
        );
        if (hourlyList.length >= 24) break;
      }

      final parsed = _WeatherDetailData(
        currentTemp: (cur['temperature_2m'] as num).round(),
        apparentTemp: (cur['apparent_temperature'] as num).round(),
        weatherCode: (cur['weather_code'] as num).toInt(),
        isDay: (cur['is_day'] as num).toInt() == 1,
        humidity: (cur['relative_humidity_2m'] as num).round(),
        pressure: (cur['surface_pressure'] as num).round(),
        windSpeed: (cur['wind_speed_10m'] as num).toDouble(),
        windDir: (cur['wind_direction_10m'] as num).round(),
        uvIndex: dUv.isNotEmpty ? (dUv.first as num).toDouble() : 2.0,
        aqi: aqiVal,
        todayMax: dailyList.isNotEmpty ? dailyList.first.maxTemp : 0,
        todayMin: dailyList.isNotEmpty ? dailyList.first.minTemp : 0,
        sunrise: DateTime.parse(dRise.first),
        sunset: DateTime.parse(dSet.first),
        daily: dailyList,
        hourly: hourlyList,
      );

      if (mounted) {
        setState(() {
          _data = parsed;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = 'Unable to load live weather. Check internet & retry.';
          _loading = false;
        });
      }
    }
  }

  String _codeToText(int code) {
    if (code == 0) return 'Clear';
    if (code == 1 || code == 2) return 'Partly Cloudy';
    if (code == 3) return 'Cloudy';
    if (code == 45 || code == 48) return 'Haze';
    if (code >= 51 && code <= 57) return 'Drizzle';
    if (code >= 61 && code <= 67) return 'Rain';
    if (code >= 71 && code <= 77) return 'Snow';
    if (code >= 80 && code <= 82) return 'Showers';
    if (code >= 95) return 'Thunderstorm';
    return 'Clear';
  }

  IconData _codeToIcon(int code, bool isDay) {
    if (code >= 95) return Icons.thunderstorm_rounded;
    if ((code >= 51 && code <= 67) || (code >= 80 && code <= 82)) {
      return Icons.grain_rounded;
    }
    if (code == 45 || code == 48) return Icons.foggy;
    if (code == 3) return Icons.cloud_rounded;
    if (code == 1 || code == 2) {
      return isDay ? Icons.wb_cloudy_outlined : Icons.nights_stay_outlined;
    }
    return isDay ? Icons.wb_sunny_rounded : Icons.nights_stay_rounded;
  }

  String _uvLabel(double uv) {
    if (uv < 3) return 'Weak';
    if (uv < 6) return 'Moderate';
    if (uv < 8) return 'High';
    if (uv < 11) return 'Very High';
    return 'Extreme';
  }

  String _windCompass(int deg) {
    const dirs = [
      'North',
      'Northeast',
      'East',
      'Southeast',
      'South',
      'Southwest',
      'West',
      'Northwest',
    ];
    final idx = ((deg + 22.5) % 360) ~/ 45;
    return dirs[idx.clamp(0, 7)];
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = Theme.of(context).colorScheme.primary;
    final secondary = Theme.of(context).colorScheme.secondary;
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textMuted = isDark ? Colors.white60 : const Color(0xFF475569);
    final cardBg = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.white.withValues(alpha: 0.72);
    final cardBorder = isDark
        ? Colors.white.withValues(alpha: 0.12)
        : Colors.black.withValues(alpha: 0.06);

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
        child: Container(
          height: MediaQuery.of(context).size.height * 0.90,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: isDark
                  ? [
                      const Color(0xFF1F1926).withValues(alpha: 0.92),
                      const Color(0xFF12101A).withValues(alpha: 0.96),
                    ]
                  : [
                      const Color(0xFFF6F2F8).withValues(alpha: 0.94),
                      const Color(0xFFEDE8F5).withValues(alpha: 0.96),
                    ],
            ),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: textMuted.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              // Top bar
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 12, 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.location_on_rounded,
                            size: 18, color: accent),
                        const SizedBox(width: 6),
                        Text(
                          widget.cityName,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: textPrimary,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        IconButton(
                          icon: Icon(Icons.refresh_rounded, color: textMuted),
                          onPressed: _fetchDetails,
                        ),
                        IconButton(
                          icon: Icon(Icons.close_rounded, color: textMuted),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _loading
                    ? Center(
                        child: CircularProgressIndicator(color: accent),
                      )
                    : _error != null
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.cloud_off_rounded,
                                    size: 40, color: textMuted),
                                const SizedBox(height: 10),
                                Text(
                                  _error!,
                                  style: GoogleFonts.plusJakartaSans(
                                    color: textMuted,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                ElevatedButton(
                                  onPressed: _fetchDetails,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: accent,
                                    foregroundColor: Colors.white,
                                  ),
                                  child: const Text('Retry'),
                                ),
                              ],
                            ),
                          )
                        : _buildDashboard(
                            data: _data!,
                            isDark: isDark,
                            accent: accent,
                            secondary: secondary,
                            textPrimary: textPrimary,
                            textMuted: textMuted,
                            cardBg: cardBg,
                            cardBorder: cardBorder,
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDashboard({
    required _WeatherDetailData data,
    required bool isDark,
    required Color accent,
    required Color secondary,
    required Color textPrimary,
    required Color textMuted,
    required Color cardBg,
    required Color cardBorder,
  }) {
    final allMin = data.daily.map((d) => d.minTemp).reduce(math.min);
    final allMax = data.daily.map((d) => d.maxTemp).reduce(math.max);
    final totalSpan = math.max(1, allMax - allMin);

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(18, 6, 18, 30),
      children: [
        // Hero Temp Block
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${data.currentTemp}°',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 78,
                  fontWeight: FontWeight.w300,
                  height: 0.95,
                  color: textPrimary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${_codeToText(data.weatherCode)}  ${data.todayMax}°/${data.todayMin}°',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: textPrimary.withValues(alpha: 0.9),
                ),
              ),
              const SizedBox(height: 10),
              if (data.aqi != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: cardBorder),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.air_rounded, size: 14, color: accent),
                      const SizedBox(width: 6),
                      Text(
                        'AQI ${data.aqi}',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 5-Day Forecast Card
        _glassBox(
          bg: cardBg,
          border: cardBorder,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.calendar_today_rounded,
                      size: 14, color: textMuted),
                  const SizedBox(width: 6),
                  Text(
                    '5-day forecast',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: textMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ...data.daily.map((d) {
                final leftFrac = (d.minTemp - allMin) / totalSpan;
                final widthFrac = math.max(0.18, (d.maxTemp - d.minTemp) / totalSpan);
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 78,
                        child: Text(
                          d.dayLabel,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                            color: textPrimary,
                          ),
                        ),
                      ),
                      Icon(
                        _codeToIcon(d.code, true),
                        size: 20,
                        color: d.code == 0
                            ? const Color(0xFFF59E0B)
                            : textPrimary.withValues(alpha: 0.85),
                      ),
                      const Spacer(),
                      SizedBox(
                        width: 30,
                        child: Text(
                          '${d.minTemp}°',
                          textAlign: TextAlign.right,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13.5,
                            color: textMuted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 72,
                        height: 6,
                        child: Stack(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                color: textMuted.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            FractionallySizedBox(
                              widthFactor: 1.0,
                              child: Padding(
                                padding: EdgeInsets.only(
                                  left: 72 * leftFrac.clamp(0.0, 0.75),
                                ),
                                child: FractionallySizedBox(
                                  widthFactor: widthFrac.clamp(0.2, 1.0),
                                  alignment: Alignment.centerLeft,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          const Color(0xFF34D399),
                                          const Color(0xFFF59E0B),
                                          accent,
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 30,
                        child: Text(
                          '${d.maxTemp}°',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13.5,
                            color: textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 24-Hour Forecast Card
        _glassBox(
          bg: cardBg,
          border: cardBorder,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '24-hour forecast',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: textMuted,
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 120,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: data.hourly.length,
                  itemBuilder: (_, i) {
                    final h = data.hourly[i];
                    final timeStr = i == 0
                        ? 'Now'
                        : DateFormat('HH:00').format(h.time);
                    return Container(
                      width: 64,
                      margin: const EdgeInsets.only(right: 6),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: i == 0
                          ? BoxDecoration(
                              color: accent.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(14),
                            )
                          : null,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${h.temp}°',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: textPrimary,
                            ),
                          ),
                          Icon(
                            _codeToIcon(h.code, h.isDay),
                            size: 20,
                            color: h.isDay
                                ? const Color(0xFFF59E0B)
                                : const Color(0xFF93C5FD),
                          ),
                          Text(
                            '${h.windSpeed.toStringAsFixed(1)}km/h',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 9.5,
                              color: textMuted,
                            ),
                          ),
                          Text(
                            timeStr,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight:
                                  i == 0 ? FontWeight.w700 : FontWeight.w500,
                              color: i == 0 ? accent : textMuted,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 2x3 Metric Grid (UV, Humidity, Real Feel, Wind, Sunset, Pressure)
        GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.18,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            _metricTile(
              bg: cardBg,
              border: cardBorder,
              title: 'UV',
              value: _uvLabel(data.uvIndex),
              textPrimary: textPrimary,
              textMuted: textMuted,
              trailing: _miniGauge(
                value: (data.uvIndex / 11).clamp(0.05, 1.0),
                centerText: '${data.uvIndex.round()}',
                colors: const [
                  Color(0xFF22C55E),
                  Color(0xFFF59E0B),
                  Color(0xFFEF4444),
                  Color(0xFFA855F7),
                ],
                textPrimary: textPrimary,
              ),
            ),
            _metricTile(
              bg: cardBg,
              border: cardBorder,
              title: 'Humidity',
              value: '${data.humidity}%',
              textPrimary: textPrimary,
              textMuted: textMuted,
              trailing: _miniGauge(
                value: (data.humidity / 100).clamp(0.05, 1.0),
                centerIcon: Icons.water_drop_rounded,
                colors: const [Color(0xFF38BDF8), Color(0xFF0EA5E9)],
                textPrimary: textPrimary,
              ),
            ),
            _metricTile(
              bg: cardBg,
              border: cardBorder,
              title: 'Real feel',
              value: '${data.apparentTemp}°',
              textPrimary: textPrimary,
              textMuted: textMuted,
              trailing: _miniGauge(
                value: ((data.apparentTemp + 5) / 50).clamp(0.05, 1.0),
                centerIcon: Icons.thermostat_rounded,
                colors: const [
                  Color(0xFF38BDF8),
                  Color(0xFF22C55E),
                  Color(0xFFF97316),
                ],
                textPrimary: textPrimary,
              ),
            ),
            _metricTile(
              bg: cardBg,
              border: cardBorder,
              title: _windCompass(data.windDir),
              value: '${data.windSpeed.toStringAsFixed(1)}',
              textPrimary: textPrimary,
              textMuted: textMuted,
              trailing: _miniCompass(data.windDir, accent, textMuted),
            ),
            _metricTile(
              bg: cardBg,
              border: cardBorder,
              title: 'Sunset',
              value: DateFormat('HH:mm').format(data.sunset),
              textPrimary: textPrimary,
              textMuted: textMuted,
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Icon(Icons.wb_twilight_rounded, size: 32, color: accent),
                  const SizedBox(height: 2),
                  Text(
                    '↑ ${DateFormat('HH:mm').format(data.sunrise)}',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10,
                      color: textMuted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            _metricTile(
              bg: cardBg,
              border: cardBorder,
              title: 'Pressure',
              value: '${data.pressure}',
              textPrimary: textPrimary,
              textMuted: textMuted,
              trailing: _miniGauge(
                value: ((data.pressure - 970) / 80).clamp(0.1, 1.0),
                centerText: 'hPa',
                colors: [secondary, accent],
                textPrimary: textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Center(
          child: Text(
            'Live data via Open-Meteo',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              color: textMuted,
            ),
          ),
        ),
      ],
    );
  }

  Widget _glassBox({
    required Color bg,
    required Color border,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: border),
      ),
      child: child,
    );
  }

  Widget _metricTile({
    required Color bg,
    required Color border,
    required String title,
    required String value,
    required Color textPrimary,
    required Color textMuted,
    required Widget trailing,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  color: textMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  color: textPrimary,
                ),
              ),
            ],
          ),
          Align(alignment: Alignment.bottomRight, child: trailing),
        ],
      ),
    );
  }

  Widget _miniGauge({
    required double value,
    String? centerText,
    IconData? centerIcon,
    required List<Color> colors,
    required Color textPrimary,
  }) {
    return SizedBox(
      width: 52,
      height: 52,
      child: CustomPaint(
        painter: _MiniGaugePainter(value: value, colors: colors),
        child: Center(
          child: centerIcon != null
              ? Icon(centerIcon, size: 18, color: colors.first)
              : Text(
                  centerText ?? '',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: centerText != null && centerText.length > 2
                        ? 10
                        : 14,
                    fontWeight: FontWeight.w800,
                    color: textPrimary,
                  ),
                ),
        ),
      ),
    );
  }

  Widget _miniCompass(int deg, Color accent, Color muted) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: muted.withValues(alpha: 0.35), width: 1.5),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 2,
            child: Text('N',
                style: TextStyle(
                    fontSize: 8, color: muted, fontWeight: FontWeight.w700)),
          ),
          Transform.rotate(
            angle: deg * math.pi / 180,
            child: Icon(Icons.navigation_rounded, size: 22, color: accent),
          ),
        ],
      ),
    );
  }
}

class _MiniGaugePainter extends CustomPainter {
  final double value;
  final List<Color> colors;

  _MiniGaugePainter({required this.value, required this.colors});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2 - 4;
    const startAngle = math.pi * 0.75;
    const totalSweep = math.pi * 1.5;

    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r),
      startAngle,
      totalSweep,
      false,
      Paint()
        ..color = Colors.grey.withValues(alpha: 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r),
      startAngle,
      totalSweep * value,
      false,
      Paint()
        ..shader = SweepGradient(
          colors: colors,
        ).createShader(Rect.fromCircle(center: c, radius: r))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _MiniGaugePainter old) => old.value != value;
}
