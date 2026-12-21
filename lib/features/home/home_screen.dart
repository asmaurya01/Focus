import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/widgets/glass_card.dart';
import 'widgets/exam_countdown_card.dart';
import 'widgets/sun_position_card.dart';

class _SavedCity {
  final String name;
  final String admin;
  final double lat;
  final double lon;

  const _SavedCity({
    required this.name,
    this.admin = '',
    required this.lat,
    required this.lon,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'admin': admin,
        'lat': lat,
        'lon': lon,
      };

  factory _SavedCity.fromJson(Map<String, dynamic> json) => _SavedCity(
        name: json['name'] as String,
        admin: (json['admin'] as String?) ?? '',
        lat: (json['lat'] as num).toDouble(),
        lon: (json['lon'] as num).toDouble(),
      );
}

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

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  static const _kCitiesKey = 'focus_weather_cities_v1';
  static const _kActiveCityIndexKey = 'focus_weather_active_index_v1';
  static const int _maxCities = 3;

  late DateTime _now;
  Timer? _timer;

  // Pendulum Swing Animation (1 full swing side-to-side every second)
  late AnimationController _pendulumController;

  // Horizontal Flip (Left/Right swipe = switch city)
  late AnimationController _cityFlipController;
  late Animation<double> _cityFlipAnimation;
  bool _hasSwappedCityMidFlip = false;
  int _pendingCityDirection = 1; // 1 = left swipe, -1 = right swipe

  // Vertical Flip (Up/Down swipe = toggle Weather <-> AQI & Breeze)
  late AnimationController _modeFlipController;
  late Animation<double> _modeFlipAnimation;
  bool _hasSwappedModeMidFlip = false;
  int _pendingModeDirection = 1; // 1 = up swipe, -1 = down swipe
  bool _showAqiView = false;

  // Saved Cities (Max 3)
  List<_SavedCity> _cities = [
    const _SavedCity(
      name: 'Jabalpur',
      admin: 'Madhya Pradesh',
      lat: 23.1815,
      lon: 79.9864,
    ),
  ];
  int _activeCityIndex = 0;

  // Live Weather + AQI + Breeze State (for active city)
  String _tempText = '24°C';
  String _conditionText = 'Clear';
  int _weatherCode = 0;
  bool _isDay = true;
  int? _aqiValue;
  String _aqiLabel = 'Good';
  String _windText = '-- km/h';
  bool _isLoadingWeather = false;
  String _weatherStatus = 'Tap to refresh';

  // City-Synced Sunrise / Sunset
  DateTime? _sunriseTime;
  DateTime? _sunsetTime;

  _SavedCity get _activeCity =>
      _cities[_activeCityIndex.clamp(0, _cities.length - 1)];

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

    // Smooth continuous pendulum animation
    _pendulumController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    // Horizontal City Flip
    _cityFlipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 460),
    );
    _cityFlipAnimation = CurvedAnimation(
      parent: _cityFlipController,
      curve: Curves.easeInOutCubic,
    );
    _cityFlipController.addListener(() {
      if (_cityFlipAnimation.value >= 0.5 && !_hasSwappedCityMidFlip) {
        _hasSwappedCityMidFlip = true;
        _applyCitySwitch(_pendingCityDirection);
      }
    });

    // Vertical AQI/Breeze Flip
    _modeFlipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _modeFlipAnimation = CurvedAnimation(
      parent: _modeFlipController,
      curve: Curves.easeInOutCubic,
    );
    _modeFlipController.addListener(() {
      if (_modeFlipAnimation.value >= 0.5 && !_hasSwappedModeMidFlip) {
        _hasSwappedModeMidFlip = true;
        setState(() {
          _showAqiView = !_showAqiView;
        });
      }
    });

    _loadSavedCitiesAndWeather();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pendulumController.dispose();
    _cityFlipController.dispose();
    _modeFlipController.dispose();
    super.dispose();
  }

  Future<void> _loadSavedCitiesAndWeather() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_kCitiesKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = (jsonDecode(raw) as List)
            .map((e) => _SavedCity.fromJson(e as Map<String, dynamic>))
            .toList();
        if (decoded.isNotEmpty) {
          _cities = decoded.take(_maxCities).toList();
        }
      }
      final savedIndex = prefs.getInt(_kActiveCityIndexKey) ?? 0;
      _activeCityIndex = savedIndex.clamp(0, _cities.length - 1);
      if (mounted) setState(() {});
    } catch (_) {
      // Keep defaults on error
    }
    _fetchLiveWeather();
  }

  Future<void> _persistCities() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kCitiesKey,
      jsonEncode(_cities.map((c) => c.toJson()).toList()),
    );
    await prefs.setInt(_kActiveCityIndexKey, _activeCityIndex);
  }

  void _onHorizontalSwipe(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    if (velocity.abs() < 120) return;

    if (_cities.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Add a 2nd location (long press card) to swipe cities.'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    if (_cityFlipController.isAnimating || _modeFlipController.isAnimating) {
      return;
    }

    _pendingCityDirection = velocity < 0 ? 1 : -1;
    _hasSwappedCityMidFlip = false;
    _cityFlipController.forward(from: 0.0);
  }

  void _onVerticalSwipe(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    if (velocity.abs() < 120) return;
    if (_cityFlipController.isAnimating || _modeFlipController.isAnimating) {
      return;
    }

    _pendingModeDirection = velocity < 0 ? 1 : -1;
    _hasSwappedModeMidFlip = false;
    _modeFlipController.forward(from: 0.0);
  }

  Future<void> _applyCitySwitch(int direction) async {
    if (_cities.length < 2) return;
    setState(() {
      _activeCityIndex = (_activeCityIndex + direction) % _cities.length;
      if (_activeCityIndex < 0) _activeCityIndex += _cities.length;
      _showAqiView = false;
    });
    await _persistCities();
    await _fetchLiveWeather();
  }

  Future<void> _fetchLiveWeather() async {
    if (_isLoadingWeather) return;
    final city = _activeCity;
    if (mounted) {
      setState(() {
        _isLoadingWeather = true;
        _weatherStatus = 'Updating...';
      });
    }

    try {
      final weatherUrl = Uri.parse(
        'https://api.open-meteo.com/v1/forecast'
        '?latitude=${city.lat}&longitude=${city.lon}'
        '&current=temperature_2m,weather_code,is_day,wind_speed_10m'
        '&daily=sunrise,sunset'
        '&timezone=auto',
      );
      final aqiUrl = Uri.parse(
        'https://air-quality-api.open-meteo.com/v1/air-quality'
        '?latitude=${city.lat}&longitude=${city.lon}'
        '&current=us_aqi',
      );

      final responses = await Future.wait([
        http.get(weatherUrl).timeout(const Duration(seconds: 10)),
        http.get(aqiUrl).timeout(const Duration(seconds: 10)),
      ]);

      final weatherRes = responses[0];
      final aqiRes = responses[1];

      if (weatherRes.statusCode == 200) {
        final data = jsonDecode(weatherRes.body) as Map<String, dynamic>;
        final current = data['current'] as Map<String, dynamic>;
        final temp = (current['temperature_2m'] as num).round();
        final code = (current['weather_code'] as num).toInt();
        final isDay = (current['is_day'] as num).toInt() == 1;
        final windSpeed = (current['wind_speed_10m'] as num?)?.round();

        DateTime? parsedSunrise;
        DateTime? parsedSunset;
        final daily = data['daily'] as Map<String, dynamic>?;
        final sunrises = daily?['sunrise'] as List?;
        final sunsets = daily?['sunset'] as List?;
        if (sunrises != null && sunrises.isNotEmpty) {
          parsedSunrise = DateTime.tryParse(sunrises.first as String);
        }
        if (sunsets != null && sunsets.isNotEmpty) {
          parsedSunset = DateTime.tryParse(sunsets.first as String);
        }

        int? parsedAqi;
        if (aqiRes.statusCode == 200) {
          final aqiData = jsonDecode(aqiRes.body) as Map<String, dynamic>;
          final aqiCurrent = aqiData['current'] as Map<String, dynamic>?;
          parsedAqi = (aqiCurrent?['us_aqi'] as num?)?.round();
        }

        if (mounted) {
          setState(() {
            _tempText = '$temp°C';
            _weatherCode = code;
            _isDay = isDay;
            _conditionText = _mapWeatherCodeToText(code);
            _windText = windSpeed != null ? '$windSpeed km/h' : '-- km/h';
            _aqiValue = parsedAqi;
            _aqiLabel = _mapAqiToLabel(parsedAqi);
            _sunriseTime = parsedSunrise;
            _sunsetTime = parsedSunset;
            _weatherStatus =
                'Updated ${DateFormat('hh:mm a').format(DateTime.now())}';
            _isLoadingWeather = false;
          });
        }
      } else {
        throw Exception('HTTP ${weatherRes.statusCode}');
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

  // Fallback sunrise/sunset if API hasn't loaded yet
  DateTime get _effectiveSunrise =>
      _sunriseTime ?? DateTime(_now.year, _now.month, _now.day, 6, 48);

  DateTime get _effectiveSunset =>
      _sunsetTime ?? DateTime(_now.year, _now.month, _now.day, 17, 32);

  bool get _isSunCurrentlyUp {
    final now = _now;
    final sunrise = DateTime(
      now.year,
      now.month,
      now.day,
      _effectiveSunrise.hour,
      _effectiveSunrise.minute,
    );
    final sunset = DateTime(
      now.year,
      now.month,
      now.day,
      _effectiveSunset.hour,
      _effectiveSunset.minute,
    );
    return now.isAfter(sunrise) && now.isBefore(sunset);
  }

  // 0.0 -> 1.0 (for Sun: left->right; for Moon: right->left inside painter)
  double get _celestialProgress {
    final now = _now;
    final sunriseToday = DateTime(
      now.year,
      now.month,
      now.day,
      _effectiveSunrise.hour,
      _effectiveSunrise.minute,
    );
    final sunsetToday = DateTime(
      now.year,
      now.month,
      now.day,
      _effectiveSunset.hour,
      _effectiveSunset.minute,
    );

    if (_isSunCurrentlyUp) {
      final total = sunsetToday.difference(sunriseToday).inMinutes;
      if (total <= 0) return 0.5;
      return (now.difference(sunriseToday).inMinutes / total).clamp(0.0, 1.0);
    } else {
      DateTime nightStart;
      DateTime nightEnd;
      if (now.isAfter(sunsetToday)) {
        nightStart = sunsetToday;
        nightEnd = sunriseToday.add(const Duration(days: 1));
      } else {
        nightStart = sunsetToday.subtract(const Duration(days: 1));
        nightEnd = sunriseToday;
      }
      final total = nightEnd.difference(nightStart).inMinutes;
      if (total <= 0) return 0.5;
      return (now.difference(nightStart).inMinutes / total).clamp(0.0, 1.0);
    }
  }

  String get _sunCountdownText {
    final now = _now;
    final sunriseToday = DateTime(
      now.year,
      now.month,
      now.day,
      _effectiveSunrise.hour,
      _effectiveSunrise.minute,
    );
    final sunsetToday = DateTime(
      now.year,
      now.month,
      now.day,
      _effectiveSunset.hour,
      _effectiveSunset.minute,
    );

    Duration diff;
    String prefix;
    if (_isSunCurrentlyUp) {
      prefix = 'Sunset in';
      diff = sunsetToday.difference(now);
    } else {
      prefix = 'Sunrise in';
      final nextSunrise = now.isAfter(sunsetToday)
          ? sunriseToday.add(const Duration(days: 1))
          : sunriseToday;
      diff = nextSunrise.difference(now);
    }

    final totalMinutes = math.max(0, diff.inMinutes);
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    if (hours > 0) {
      return '$prefix ${hours}h ${minutes}m';
    }
    return '$prefix ${minutes}m';
  }

  String _mapAqiToLabel(int? aqi) {
    if (aqi == null) return 'Unavailable';
    if (aqi <= 50) return 'Good';
    if (aqi <= 100) return 'Moderate';
    if (aqi <= 150) return 'Sensitive';
    if (aqi <= 200) return 'Unhealthy';
    if (aqi <= 300) return 'Very Poor';
    return 'Hazardous';
  }

  Color _getAqiColor(int? aqi, Color fallback) {
    if (aqi == null) return fallback;
    if (aqi <= 50) return const Color(0xFF10B981);
    if (aqi <= 100) return const Color(0xFFF59E0B);
    if (aqi <= 150) return const Color(0xFFF97316);
    if (aqi <= 200) return const Color(0xFFEF4444);
    return const Color(0xFFA855F7);
  }

  Future<List<_SavedCity>> _searchCities(String query) async {
    final trimmed = query.trim();
    if (trimmed.length < 2) return [];
    final url = Uri.parse(
      'https://geocoding-api.open-meteo.com/v1/search'
      '?name=${Uri.encodeComponent(trimmed)}&count=6&language=en&format=json',
    );
    final res = await http.get(url).timeout(const Duration(seconds: 8));
    if (res.statusCode != 200) return [];
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final results = (data['results'] as List?) ?? [];
    return results.map((item) {
      final map = item as Map<String, dynamic>;
      final admin = (map['admin1'] as String?) ?? '';
      final country = (map['country'] as String?) ?? '';
      return _SavedCity(
        name: map['name'] as String,
        admin: [admin, country].where((s) => s.isNotEmpty).join(', '),
        lat: (map['latitude'] as num).toDouble(),
        lon: (map['longitude'] as num).toDouble(),
      );
    }).toList();
  }

  void _openLocationManager() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = Theme.of(context).colorScheme.primary;
    final searchCtrl = TextEditingController();
    List<_SavedCity> searchResults = [];
    bool searching = false;
    String? errorMsg;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor:
          isDark ? const Color(0xFF1A1622) : const Color(0xFFFDF7FA),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
            final textMuted = isDark ? Colors.white60 : const Color(0xFF475569);

            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                16,
                20,
                MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: textMuted.withOpacity(0.4),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Weather Locations (${_cities.length}/$_maxCities)',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Swipe ←/→ for city • Swipe ↑/↓ for AQI & Breeze • Tap to refresh',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11.5,
                      color: textMuted,
                    ),
                  ),
                  const SizedBox(height: 14),
                  ..._cities.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final city = entry.value;
                    final isActive = idx == _activeCityIndex;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: isActive
                            ? accent.withOpacity(0.16)
                            : (isDark
                                ? Colors.white.withOpacity(0.06)
                                : Colors.black.withOpacity(0.04)),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isActive
                              ? accent.withOpacity(0.5)
                              : Colors.transparent,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isActive
                                ? Icons.location_on_rounded
                                : Icons.location_on_outlined,
                            color: isActive ? accent : textMuted,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: GestureDetector(
                              onTap: () async {
                                setState(() {
                                  _activeCityIndex = idx;
                                  _showAqiView = false;
                                });
                                await _persistCities();
                                if (mounted) Navigator.pop(sheetContext);
                                _fetchLiveWeather();
                              },
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    city.name,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontWeight: FontWeight.w700,
                                      color: textPrimary,
                                    ),
                                  ),
                                  if (city.admin.isNotEmpty)
                                    Text(
                                      city.admin,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 11.5,
                                        color: textMuted,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                          if (_cities.length > 1)
                            IconButton(
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                size: 20,
                              ),
                              color: textMuted,
                              onPressed: () async {
                                setState(() {
                                  _cities.removeAt(idx);
                                  _activeCityIndex = _activeCityIndex.clamp(
                                    0,
                                    _cities.length - 1,
                                  );
                                  _showAqiView = false;
                                });
                                await _persistCities();
                                setSheetState(() {});
                                _fetchLiveWeather();
                              },
                            ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 10),
                  if (_cities.length < _maxCities) ...[
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: searchCtrl,
                            style: TextStyle(color: textPrimary),
                            decoration: InputDecoration(
                              hintText: 'Search city (e.g. Gwalior, Bhopal)',
                              hintStyle:
                                  TextStyle(color: textMuted, fontSize: 13),
                              filled: true,
                              fillColor: isDark
                                  ? Colors.white.withOpacity(0.08)
                                  : Colors.black.withOpacity(0.05),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide.none,
                              ),
                            ),
                            onSubmitted: (_) async {
                              setSheetState(() {
                                searching = true;
                                errorMsg = null;
                              });
                              try {
                                final found =
                                    await _searchCities(searchCtrl.text);
                                setSheetState(() {
                                  searchResults = found;
                                  searching = false;
                                  if (found.isEmpty) {
                                    errorMsg = 'No cities found.';
                                  }
                                });
                              } catch (_) {
                                setSheetState(() {
                                  searching = false;
                                  errorMsg = 'Check internet connection.';
                                });
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: accent,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 14,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: searching
                              ? null
                              : () async {
                                  setSheetState(() {
                                    searching = true;
                                    errorMsg = null;
                                  });
                                  try {
                                    final found =
                                        await _searchCities(searchCtrl.text);
                                    setSheetState(() {
                                      searchResults = found;
                                      searching = false;
                                      if (found.isEmpty) {
                                        errorMsg = 'No cities found.';
                                      }
                                    });
                                  } catch (_) {
                                    setSheetState(() {
                                      searching = false;
                                      errorMsg = 'Check internet connection.';
                                    });
                                  }
                                },
                          child: searching
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.search_rounded, size: 20),
                        ),
                      ],
                    ),
                    if (errorMsg != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        errorMsg!,
                        style: TextStyle(color: accent, fontSize: 12),
                      ),
                    ],
                    if (searchResults.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 190),
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: searchResults.length,
                          itemBuilder: (_, i) {
                            final item = searchResults[i];
                            return ListTile(
                              dense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                              leading: Icon(
                                Icons.add_location_alt_outlined,
                                color: accent,
                                size: 20,
                              ),
                              title: Text(
                                item.name,
                                style: TextStyle(
                                  color: textPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: item.admin.isNotEmpty
                                  ? Text(
                                      item.admin,
                                      style: TextStyle(
                                        color: textMuted,
                                        fontSize: 11.5,
                                      ),
                                    )
                                  : null,
                              onTap: () async {
                                setState(() {
                                  _cities.add(item);
                                  _activeCityIndex = _cities.length - 1;
                                  _showAqiView = false;
                                });
                                await _persistCities();
                                if (mounted) Navigator.pop(sheetContext);
                                _fetchLiveWeather();
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ] else
                    Text(
                      'Maximum $_maxCities locations reached. Delete one to add another.',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: textMuted,
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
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

  Widget _buildWeatherCardContent({
    required bool isDark,
    required Color accent,
    required Color textPrimary,
    required Color textMuted,
  }) {
    final aqiColor = _getAqiColor(_aqiValue, textMuted);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(
                  _showAqiView ? Icons.air_rounded : Icons.cloud_outlined,
                  size: 16,
                  color: _showAqiView ? aqiColor : textMuted,
                ),
                const SizedBox(width: 6),
                Text(
                  _showAqiView ? 'AQI & Breeze' : 'Weather',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: textMuted,
                  ),
                ),
              ],
            ),
            if (_cities.length > 1)
              Row(
                children: List.generate(
                  _cities.length,
                  (i) => Container(
                    width: 5,
                    height: 5,
                    margin: const EdgeInsets.only(left: 4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i == _activeCityIndex
                          ? accent
                          : textMuted.withOpacity(0.35),
                    ),
                  ),
                ),
              ),
          ],
        ),
        if (_showAqiView)
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _aqiValue != null ? '$_aqiValue' : '--',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        height: 1.0,
                        color: aqiColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'AQI • $_aqiLabel',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.air_rounded,
                size: 32,
                color: aqiColor.withOpacity(0.9),
              ),
            ],
          )
        else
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
            if (_showAqiView)
              Row(
                children: [
                  Icon(Icons.wind_power_rounded, size: 16, color: accent),
                  const SizedBox(width: 6),
                  Text(
                    'Breeze: $_windText',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: textPrimary,
                    ),
                  ),
                ],
              )
            else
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
              _activeCity.name,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: textMuted,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _showAqiView ? 'Swipe ↑/↓ for weather' : _weatherStatus,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: textMuted,
              ),
            ),
          ],
        ),
      ],
    );
  }

  String get _greeting {
    final hour = _now.hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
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
                          color:
                              isDark ? const Color(0xFF1F1D2B) : Colors.white,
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
                    // Clock Card with Theme-Synced Swinging Pendulum
                    Expanded(
                      child: GlassCard(
                        padding: const EdgeInsets.fromLTRB(20, 18, 14, 16),
                        borderRadius: 26,
                        child: Stack(
                          children: [
                            Column(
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

                            // Animated Swinging Pendulum on the right side
                            Positioned(
                              right: 6,
                              top: 4,
                              bottom: 26,
                              child: SizedBox(
                                width: 42,
                                child: AnimatedBuilder(
                                  animation: _pendulumController,
                                  builder: (context, _) {
                                    final t = Curves.easeInOutSine
                                        .transform(_pendulumController.value);
                                    final angle = (t * 2 - 1) * 0.35;
                                    return CustomPaint(
                                      painter: _PendulumPainter(
                                        angle: angle,
                                        rodColor: isDark
                                            ? Colors.white.withOpacity(0.42)
                                            : const Color(0xFF475569)
                                                .withOpacity(0.45),
                                        bobColor: accent,
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: AnimatedBuilder(
                        animation: Listenable.merge([
                          _cityFlipAnimation,
                          _modeFlipAnimation,
                        ]),
                        builder: (context, child) {
                          final cityVal = _cityFlipAnimation.value;
                          final cityAngle = (cityVal <= 0.5
                                  ? cityVal * math.pi
                                  : (cityVal - 1.0) * math.pi) *
                              _pendingCityDirection;

                          final modeVal = _modeFlipAnimation.value;
                          final modeAngle = (modeVal <= 0.5
                                  ? modeVal * math.pi
                                  : (modeVal - 1.0) * math.pi) *
                              _pendingModeDirection;

                          return Transform(
                            alignment: Alignment.center,
                            transform: Matrix4.identity()
                              ..setEntry(3, 2, 0.0016)
                              ..rotateY(cityAngle)
                              ..rotateX(modeAngle),
                            child: child,
                          );
                        },
                        child: GestureDetector(
                          onTap: _fetchLiveWeather,
                          onLongPress: _openLocationManager,
                          onHorizontalDragEnd: _onHorizontalSwipe,
                          onVerticalDragEnd: _onVerticalSwipe,
                          child: GlassCard(
                            padding: const EdgeInsets.all(16),
                            borderRadius: 26,
                            child: _buildWeatherCardContent(
                              isDark: isDark,
                              accent: accent,
                              textPrimary: textPrimary,
                              textMuted: textMuted,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // City-Synced Animated Sun / Moon Position Card
              SunPositionCard(
                sunriseText: DateFormat('hh:mm a').format(_effectiveSunrise),
                sunsetText: DateFormat('hh:mm a').format(_effectiveSunset),
                countdownText: _sunCountdownText,
                progress: _celestialProgress,
                isDay: _isSunCurrentlyUp,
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

class _PendulumPainter extends CustomPainter {
  final double angle;
  final Color rodColor;
  final Color bobColor;

  _PendulumPainter({
    required this.angle,
    required this.rodColor,
    required this.bobColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final pivot = Offset(size.width / 2, 4);
    final rodLength = size.height - 16;

    canvas.drawCircle(
      pivot,
      2.6,
      Paint()..color = rodColor.withOpacity(0.9),
    );

    canvas.save();
    canvas.translate(pivot.dx, pivot.dy);
    canvas.rotate(angle);

    final rodPaint = Paint()
      ..color = rodColor
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset.zero, Offset(0, rodLength), rodPaint);

    final bobCenter = Offset(0, rodLength);
    canvas.drawCircle(
      bobCenter,
      10.5,
      Paint()
        ..color = bobColor.withOpacity(0.28)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );

    canvas.drawCircle(bobCenter, 6.2, Paint()..color = bobColor);

    canvas.drawCircle(
      bobCenter.translate(-1.8, -1.8),
      1.8,
      Paint()..color = Colors.white.withOpacity(0.75),
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PendulumPainter oldDelegate) {
    return oldDelegate.angle != angle ||
        oldDelegate.rodColor != rodColor ||
        oldDelegate.bobColor != bobColor;
  }
}
