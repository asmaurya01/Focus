import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show FontFeature, ImageFilter;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:shared_preferences/shared_preferences.dart';
import 'hourglass_timer.dart';

/// Metadata for all 17 clock presets.
class ClockPresetInfo {
  final int id;
  final String name;
  final String tag;

  const ClockPresetInfo({
    required this.id,
    required this.name,
    required this.tag,
  });
}

const List<ClockPresetInfo> kClockPresets = [
  ClockPresetInfo(id: 0, name: 'Stacked Hourglass', tag: 'Default'),
  ClockPresetInfo(id: 1, name: 'Soft Neumorphic', tag: 'Analog'),
  ClockPresetInfo(id: 2, name: 'Neon Cyber', tag: 'Analog'),
  ClockPresetInfo(id: 3, name: 'Celestial Orbital', tag: 'Creative'),
  ClockPresetInfo(id: 4, name: 'Chrono Sport', tag: 'Analog'),
  ClockPresetInfo(id: 5, name: 'Neon Cyber Digital', tag: 'Digital'),
  ClockPresetInfo(id: 6, name: 'Dashboard Hybrid', tag: 'Hybrid'),
  ClockPresetInfo(id: 7, name: 'Analog Digital Combo', tag: 'Hybrid'),
  ClockPresetInfo(id: 8, name: 'Minimal Digital', tag: 'Digital'),
  ClockPresetInfo(id: 9, name: 'Radial Progress Ring', tag: 'Creative'),
  ClockPresetInfo(id: 10, name: 'World Time Dual Zone', tag: 'Hybrid'),
  ClockPresetInfo(id: 11, name: 'Bauhaus Art Analog', tag: 'Analog'),
  ClockPresetInfo(id: 12, name: 'HUD / Tech Sci-Fi', tag: 'Sci-Fi'),
  ClockPresetInfo(id: 13, name: 'Vertical Digital', tag: 'Digital'),
  ClockPresetInfo(id: 14, name: 'Dual Compact', tag: 'Hybrid'),
  ClockPresetInfo(id: 15, name: 'Cyberpunk HUD', tag: 'Sci-Fi'),
  ClockPresetInfo(id: 16, name: 'Glass Chronograph', tag: 'Luxury'),
];

/// Main Clock Card widget with Long-Press Frosted Glass Picker.
class SwipeableClockCard extends StatefulWidget {
  final Color accentColor;
  final Color secondaryColor;
  final bool isDark;
  final bool demoHourglass;

  const SwipeableClockCard({
    super.key,
    required this.accentColor,
    required this.secondaryColor,
    required this.isDark,
    this.demoHourglass = false,
  });

  @override
  State<SwipeableClockCard> createState() => _SwipeableClockCardState();
}

class _SwipeableClockCardState extends State<SwipeableClockCard> {
  static const String _prefKey = 'focus_clock_preset_index_v2';
  int _selectedPreset = 0;
  Timer? _timer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadSavedPreset();
    _timer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  Future<void> _loadSavedPreset() async {
    final prefs = await SharedPreferences.getInstance();
    final savedIndex = prefs.getInt(_prefKey) ?? 0;
    if (!mounted) return;
    setState(() {
      _selectedPreset = savedIndex.clamp(0, kClockPresets.length - 1);
    });
  }

  Future<void> _savePreset(int index) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_prefKey, index);
    if (mounted) setState(() => _selectedPreset = index);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _openPresetPicker() {
    int tempSelected = _selectedPreset;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final textPrimary =
                widget.isDark ? Colors.white : const Color(0xFF0F172A);
            final textMuted =
                widget.isDark ? Colors.white60 : const Color(0xFF475569);

            return ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(30)),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
                child: Container(
                  height: MediaQuery.of(context).size.height * 0.78,
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: widget.isDark
                          ? [
                              const Color(0xFF1A1625).withValues(alpha: 0.88),
                              const Color(0xFF0F0D18).withValues(alpha: 0.92),
                            ]
                          : [
                              Colors.white.withValues(alpha: 0.88),
                              const Color(0xFFF3F0FA).withValues(alpha: 0.92),
                            ],
                    ),
                    border: Border(
                      top: BorderSide(
                        color: widget.isDark
                            ? Colors.white.withValues(alpha: 0.16)
                            : Colors.black.withValues(alpha: 0.08),
                      ),
                    ),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 42,
                        height: 4,
                        decoration: BoxDecoration(
                          color: textMuted.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Clock Presets (${kClockPresets.length})',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: textPrimary,
                                ),
                              ),
                              Text(
                                'Select a style & tap Save to apply',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11.5,
                                  color: textMuted,
                                ),
                              ),
                            ],
                          ),
                          ElevatedButton.icon(
                            onPressed: () async {
                              await _savePreset(tempSelected);
                              if (mounted) Navigator.pop(sheetContext);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: widget.accentColor,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            icon: const Icon(Icons.check_rounded, size: 17),
                            label: Text(
                              'Save',
                              style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Expanded(
                        child: GridView.builder(
                          physics: const BouncingScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 0.86,
                          ),
                          itemCount: kClockPresets.length,
                          itemBuilder: (_, index) {
                            final info = kClockPresets[index];
                            final isSelected = tempSelected == info.id;
                            return GestureDetector(
                              onTap: () =>
                                  setSheetState(() => tempSelected = info.id),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  color: widget.isDark
                                      ? Colors.white.withValues(
                                          alpha: isSelected ? 0.11 : 0.05)
                                      : Colors.black.withValues(
                                          alpha: isSelected ? 0.07 : 0.03),
                                  border: Border.all(
                                    color: isSelected
                                        ? widget.accentColor
                                        : (widget.isDark
                                            ? Colors.white
                                                .withValues(alpha: 0.12)
                                            : Colors.black
                                                .withValues(alpha: 0.08)),
                                    width: isSelected ? 2 : 1,
                                  ),
                                  boxShadow: isSelected
                                      ? [
                                          BoxShadow(
                                            color: widget.accentColor
                                                .withValues(alpha: 0.28),
                                            blurRadius: 14,
                                            spreadRadius: 0,
                                          ),
                                        ]
                                      : null,
                                ),
                                child: Column(
                                  children: [
                                    Expanded(
                                      child: IgnorePointer(
                                        child: _ClockPresetRenderer(
                                          presetId: info.id,
                                          now: _now,
                                          accent: widget.accentColor,
                                          secondary: widget.secondaryColor,
                                          isDark: widget.isDark,
                                          demoHourglass: false,
                                          compact: true,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            info.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: textPrimary,
                                            ),
                                          ),
                                        ),
                                        if (isSelected)
                                          Icon(
                                            Icons.check_circle_rounded,
                                            size: 15,
                                            color: widget.accentColor,
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onLongPress: _openPresetPicker,
      child: SizedBox(
        height: 184,
        child: _ClockPresetRenderer(
          presetId: _selectedPreset,
          now: _now,
          accent: widget.accentColor,
          secondary: widget.secondaryColor,
          isDark: widget.isDark,
          demoHourglass: widget.demoHourglass,
          compact: false,
        ),
      ),
    );
  }
}

// =============================================================================
// RENDERER FOR ALL 17 THEME-ADAPTIVE PRESETS
// =============================================================================

class _ClockPresetRenderer extends StatelessWidget {
  final int presetId;
  final DateTime now;
  final Color accent;
  final Color secondary;
  final bool isDark;
  final bool demoHourglass;
  final bool compact;

  const _ClockPresetRenderer({
    required this.presetId,
    required this.now,
    required this.accent,
    required this.secondary,
    required this.isDark,
    required this.demoHourglass,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final subColor = isDark
        ? Colors.white.withValues(alpha: 0.62)
        : const Color(0xFF475569);

    switch (presetId) {
      case 0:
        return _buildHourglassPreset(textColor, subColor);
      case 1:
        return _buildPaintedClock(
          painter: _SoftNeumorphicPainter(
              now: now, accent: accent, secondary: secondary, isDark: isDark),
          footer: DateFormat('EEE, d MMM').format(now),
          subColor: subColor,
        );
      case 2:
        return _buildPaintedClock(
          painter: _NeonCyberAnalogPainter(
              now: now, accent: accent, secondary: secondary, isDark: isDark),
          footer: DateFormat('EEE, d MMM').format(now),
          subColor: subColor,
        );
      case 3:
        return _buildPaintedClock(
          painter: _CelestialOrbitalPainter(
              now: now, accent: accent, secondary: secondary, isDark: isDark),
          footer: DateFormat('EEE, d MMM').format(now),
          subColor: subColor,
        );
      case 4:
        return _buildPaintedClock(
          painter: _ChronoSportPainter(
              now: now, accent: accent, secondary: secondary, isDark: isDark),
          footer: DateFormat('EEE, d MMM').format(now),
          subColor: subColor,
        );
      case 5:
        return _buildNeonCyberDigital(textColor, subColor);
      case 6:
        return _buildDashboardHybrid(textColor, subColor);
      case 7:
        return _buildAnalogDigitalCombo(textColor, subColor);
      case 8:
        return _buildMinimalDigital(textColor, subColor);
      case 9:
        return _buildRadialProgressRings(textColor, subColor);
      case 10:
        return _buildWorldTimeDualZone(textColor, subColor);
      case 11:
        return _buildPaintedClock(
          painter: _BauhausArtPainter(
              now: now, accent: accent, secondary: secondary, isDark: isDark),
          footer: DateFormat('EEE, d MMM').format(now).toLowerCase(),
          subColor: subColor,
        );
      case 12:
        return _buildHudTechSciFi(textColor, subColor);
      case 13:
        return _buildVerticalDigital(textColor, subColor);
      case 14:
        return _buildDualAnalogDigitalCompact(textColor, subColor);
      case 15:
        return _buildCyberpunkHud(textColor, subColor);
      case 16:
        return _buildPaintedClock(
          painter: _GlassChronographPainter(
              now: now, accent: accent, secondary: secondary, isDark: isDark),
          footer: DateFormat('EEE, d MMM').format(now),
          subColor: subColor,
        );
      default:
        return _buildHourglassPreset(textColor, subColor);
    }
  }

  Widget _buildPaintedClock({
    required CustomPainter painter,
    required String footer,
    required Color subColor,
  }) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Center(
            child: AspectRatio(
              aspectRatio: 1,
              child: CustomPaint(painter: painter),
            ),
          ),
        ),
        SizedBox(height: compact ? 3 : 6),
        Text(
          footer,
          style: GoogleFonts.plusJakartaSans(
            fontSize: compact ? 9.5 : 12,
            fontWeight: FontWeight.w500,
            color: subColor,
          ),
        ),
      ],
    );
  }

  // PRESET 0: Stacked Oxanium Time + Hourglass (Kept from original)
  Widget _buildHourglassPreset(Color textColor, Color subColor) {
    final hh = DateFormat('HH').format(now);
    final mm = DateFormat('mm').format(now);
    final dateStr = DateFormat('EEE, d MMM yyyy').format(now);
    final fontSize = compact ? 34.0 : 58.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hh,
                    style: GoogleFonts.oxanium(
                      fontSize: fontSize,
                      fontWeight: FontWeight.w800,
                      height: 0.88,
                      color: textColor,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  Text(
                    mm,
                    style: GoogleFonts.oxanium(
                      fontSize: fontSize,
                      fontWeight: FontWeight.w800,
                      height: 0.88,
                      color: textColor,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
              SizedBox(
                width: compact ? 44 : 72,
                height: compact ? 64 : 100,
                child: OverflowBox(
                  maxWidth: compact ? 64 : 100,
                  maxHeight: compact ? 64 : 100,
                  child: HourglassTimer(
                    accentColor: accent,
                    isDark: isDark,
                    canvasSize: compact ? 64 : 100,
                    glassHeight: compact ? 48 : 78,
                    glassWidth: compact ? 22 : 36,
                    demoMode: demoHourglass,
                  ),
                ),
              ),
            ],
          ),
        ),
        Text(
          dateStr,
          style: TextStyle(
            fontSize: compact ? 9 : 12.5,
            fontWeight: FontWeight.w500,
            color: subColor,
          ),
        ),
      ],
    );
  }

  // PRESET 5: Neon Cyber Digital
  Widget _buildNeonCyberDigital(Color textColor, Color subColor) {
    final hhmm = DateFormat('HH:mm').format(now);
    final ss = DateFormat('ss').format(now);
    final dateStr = DateFormat('EEE, d MMM').format(now).toUpperCase();

    return Container(
      padding: EdgeInsets.all(compact ? 6 : 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: accent.withValues(alpha: 0.75),
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.22),
            blurRadius: 12,
            spreadRadius: 0,
          ),
        ],
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accent.withValues(alpha: 0.14),
            secondary.withValues(alpha: 0.08),
          ],
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: accent.withValues(alpha: 0.16),
              border: Border.all(color: accent.withValues(alpha: 0.45)),
            ),
            child: Text(
              'FOCUS SYNC',
              style: GoogleFonts.orbitron(
                fontSize: compact ? 6.5 : 8.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.1,
                color: accent,
              ),
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: ShaderMask(
              shaderCallback: (bounds) =>
                  LinearGradient(colors: [accent, secondary])
                      .createShader(bounds),
              child: Text(
                '$hhmm:$ss',
                style: GoogleFonts.orbitron(
                  fontSize: compact ? 18 : 26,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: 1.2,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: (isDark ? Colors.black : Colors.white)
                  .withValues(alpha: 0.28),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              dateStr,
              style: GoogleFonts.orbitron(
                fontSize: compact ? 7.5 : 9.5,
                fontWeight: FontWeight.w600,
                color: textColor.withValues(alpha: 0.85),
                letterSpacing: 0.8,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // PRESET 6: Dashboard Hybrid (Circular Gauge + Digital Center)
  Widget _buildDashboardHybrid(Color textColor, Color subColor) {
    final hhmm = DateFormat('HH:mm').format(now);
    final dateStr = DateFormat('EEE, d MMM').format(now);
    final dayProgress = (now.hour * 60 + now.minute) / 1440.0;

    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Center(
            child: AspectRatio(
              aspectRatio: 1,
              child: CustomPaint(
                painter: _DashboardGaugePainter(
                  progress: dayProgress,
                  accent: accent,
                  secondary: secondary,
                  isDark: isDark,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${(dayProgress * 100).round()}%',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: compact ? 7.5 : 9.5,
                        fontWeight: FontWeight.w700,
                        color: accent,
                      ),
                    ),
                    Text(
                      hhmm,
                      style: GoogleFonts.oxanium(
                        fontSize: compact ? 16 : 25,
                        fontWeight: FontWeight.w800,
                        height: 1.05,
                        color: textColor,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    Text(
                      dateStr,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: compact ? 6.5 : 8.5,
                        color: subColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: compact ? 2 : 4),
        Text(
          'Day Progress',
          style: GoogleFonts.plusJakartaSans(
            fontSize: compact ? 8.5 : 11,
            color: subColor,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  // PRESET 7: Analog Digital Combo
  Widget _buildAnalogDigitalCombo(Color textColor, Color subColor) {
    final hhmm = DateFormat('HH:mm').format(now);
    final dateStr = DateFormat('EEE, d MMM').format(now);
    return _buildPaintedClock(
      painter: _AnalogDigitalComboPainter(
        now: now,
        digitalText: hhmm,
        accent: accent,
        secondary: secondary,
        isDark: isDark,
      ),
      footer: dateStr,
      subColor: subColor,
    );
  }

  // PRESET 8: Minimal Digital + Day Progress Bar
  Widget _buildMinimalDigital(Color textColor, Color subColor) {
    final hhmm = DateFormat('HH:mm').format(now);
    final ss = DateFormat('ss').format(now);
    final dateStr = DateFormat('EEE, d MMM').format(now);
    final dayProgress = (now.hour * 60 + now.minute) / 1440.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const SizedBox(height: 4),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    hhmm,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: compact ? 26 : 42,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1.5,
                      color: textColor,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    ss,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: compact ? 13 : 19,
                      fontWeight: FontWeight.w700,
                      color: accent,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
            Text(
              dateStr,
              style: GoogleFonts.plusJakartaSans(
                fontSize: compact ? 9.5 : 12.5,
                fontWeight: FontWeight.w500,
                color: subColor,
              ),
            ),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Day',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: compact ? 8.5 : 10.5,
                    color: subColor,
                  ),
                ),
                Text(
                  '${(dayProgress * 100).round()}%',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: compact ? 8.5 : 10.5,
                    fontWeight: FontWeight.w700,
                    color: accent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: dayProgress,
                minHeight: compact ? 4 : 6,
                backgroundColor: isDark
                    ? Colors.white.withValues(alpha: 0.12)
                    : Colors.black.withValues(alpha: 0.08),
                valueColor: AlwaysStoppedAnimation<Color>(accent),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // PRESET 9: Radial Progress Rings (Hours / Minutes / Seconds)
  Widget _buildRadialProgressRings(Color textColor, Color subColor) {
    final hhmmss = DateFormat('HH:mm:ss').format(now);
    final dateStr = DateFormat('EEE, d MMM').format(now);

    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Center(
            child: AspectRatio(
              aspectRatio: 1,
              child: CustomPaint(
                painter: _RadialRingsPainter(
                  now: now,
                  accent: accent,
                  secondary: secondary,
                  isDark: isDark,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      hhmmss,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: compact ? 11.5 : 17,
                        fontWeight: FontWeight.w800,
                        color: textColor,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    Text(
                      dateStr,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: compact ? 6.5 : 9,
                        color: subColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // PRESET 10: World Time Dual Zone (India + London UTC/GMT)
  Widget _buildWorldTimeDualZone(Color textColor, Color subColor) {
    final utc = now.toUtc();
    final londonStr = DateFormat('HH:mm').format(utc);
    final nyStr = DateFormat('HH:mm').format(utc.subtract(const Duration(hours: 5)));

    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Center(
            child: AspectRatio(
              aspectRatio: 1,
              child: CustomPaint(
                painter: _SoftNeumorphicPainter(
                  now: now,
                  accent: accent,
                  secondary: secondary,
                  isDark: isDark,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _zoneTile('NYC', nyStr, textColor, subColor),
            Container(
              width: 1,
              height: compact ? 18 : 24,
              color: subColor.withValues(alpha: 0.25),
            ),
            _zoneTile('LDN', londonStr, textColor, subColor),
          ],
        ),
      ],
    );
  }

  Widget _zoneTile(
      String code, String time, Color textColor, Color subColor) {
    return Expanded(
      child: Column(
        children: [
          Text(
            code,
            style: GoogleFonts.plusJakartaSans(
              fontSize: compact ? 7.5 : 9.5,
              fontWeight: FontWeight.w700,
              color: accent,
            ),
          ),
          Text(
            time,
            style: GoogleFonts.oxanium(
              fontSize: compact ? 11 : 14,
              fontWeight: FontWeight.w700,
              color: textColor,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  // PRESET 12: HUD / Tech Sci-Fi
  Widget _buildHudTechSciFi(Color textColor, Color subColor) {
    final hhmmss = DateFormat('HH:mm:ss').format(now);
    final dateStr = DateFormat('EEE, d MMM').format(now).toUpperCase();

    return Center(
      child: AspectRatio(
        aspectRatio: 1,
        child: CustomPaint(
          painter: _HudSciFiPainter(
            now: now,
            accent: accent,
            secondary: secondary,
            isDark: isDark,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'SYS • LIVE',
                style: GoogleFonts.orbitron(
                  fontSize: compact ? 6 : 8,
                  color: accent,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                hhmmss,
                style: GoogleFonts.orbitron(
                  fontSize: compact ? 10 : 15,
                  fontWeight: FontWeight.w800,
                  color: textColor,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 2),
              Text(
                dateStr,
                style: GoogleFonts.orbitron(
                  fontSize: compact ? 5.5 : 7.5,
                  color: subColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // PRESET 13: Minimalist Vertical Digital
  Widget _buildVerticalDigital(Color textColor, Color subColor) {
    final hh = DateFormat('HH').format(now);
    final mm = DateFormat('mm').format(now);
    final dateStr = DateFormat('EEE • d MMM').format(now).toUpperCase();

    return Stack(
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: RotatedBox(
            quarterTurns: 3,
            child: Text(
              dateStr,
              style: GoogleFonts.plusJakartaSans(
                fontSize: compact ? 7 : 9,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.4,
                color: subColor,
              ),
            ),
          ),
        ),
        Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                hh,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: compact ? 30 : 50,
                  fontWeight: FontWeight.w900,
                  height: 0.90,
                  color: textColor,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              Text(
                mm,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: compact ? 30 : 50,
                  fontWeight: FontWeight.w900,
                  height: 0.90,
                  color: accent,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // PRESET 14: Dual Analog Digital Compact
  Widget _buildDualAnalogDigitalCompact(Color textColor, Color subColor) {
    final hhmm = DateFormat('HH:mm').format(now);
    final dateStr = DateFormat('EEE, d MMM').format(now);

    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'FOCUS',
              style: GoogleFonts.plusJakartaSans(
                fontSize: compact ? 7.5 : 9.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.0,
                color: accent,
              ),
            ),
            Icon(Icons.bolt_rounded, size: compact ? 11 : 14, color: secondary),
          ],
        ),
        Expanded(
          child: Row(
            children: [
              Expanded(
                flex: 5,
                child: AspectRatio(
                  aspectRatio: 1,
                  child: CustomPaint(
                    painter: _SoftNeumorphicPainter(
                      now: now,
                      accent: accent,
                      secondary: secondary,
                      isDark: isDark,
                    ),
                  ),
                ),
              ),
              Container(
                width: 1,
                height: compact ? 34 : 52,
                margin: const EdgeInsets.symmetric(horizontal: 6),
                color: subColor.withValues(alpha: 0.25),
              ),
              Expanded(
                flex: 6,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        hhmm,
                        style: GoogleFonts.oxanium(
                          fontSize: compact ? 15 : 22,
                          fontWeight: FontWeight.w800,
                          color: textColor,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    Text(
                      dateStr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: compact ? 7.5 : 9.5,
                        color: subColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 2),
      ],
    );
  }

  // PRESET 15: Cyberpunk HUD
  Widget _buildCyberpunkHud(Color textColor, Color subColor) {
    final hhmmss = DateFormat('HH:mm:ss').format(now);
    final dateStr = DateFormat('EEE, d MMM').format(now).toUpperCase();

    return Center(
      child: AspectRatio(
        aspectRatio: 1,
        child: CustomPaint(
          painter: _CyberpunkHudPainter(
            now: now,
            accent: accent,
            secondary: secondary,
            isDark: isDark,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                hhmmss,
                style: GoogleFonts.orbitron(
                  fontSize: compact ? 9.5 : 13.5,
                  fontWeight: FontWeight.w800,
                  color: textColor,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 2),
              Text(
                dateStr,
                style: GoogleFonts.orbitron(
                  fontSize: compact ? 5.5 : 7.5,
                  color: secondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// HIGH-DEPTH CUSTOM PAINTERS (ALL THEME-ADAPTIVE)
// =============================================================================

void _drawHand(
    Canvas canvas, Offset center, double deg, double len, double width, Color c,
    {bool glow = false}) {
  final a = (deg - 90) * math.pi / 180;
  final end = Offset(center.dx + math.cos(a) * len, center.dy + math.sin(a) * len);
  if (glow) {
    canvas.drawLine(
      center,
      end,
      Paint()
        ..color = c.withValues(alpha: 0.45)
        ..strokeWidth = width + 3
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
  }
  canvas.drawLine(
    center,
    end,
    Paint()
      ..color = c
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round,
  );
}

// 1. Soft Neumorphic
class _SoftNeumorphicPainter extends CustomPainter {
  final DateTime now;
  final Color accent;
  final Color secondary;
  final bool isDark;

  _SoftNeumorphicPainter(
      {required this.now,
      required this.accent,
      required this.secondary,
      required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = math.min(size.width, size.height) / 2 - 4;

    // Soft bevel rim gradient
    final rimRect = Rect.fromCircle(center: c, radius: r);
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
                  Colors.white.withValues(alpha: 0.22),
                  accent.withValues(alpha: 0.14),
                  Colors.black.withValues(alpha: 0.45),
                ]
              : [
                  Colors.white,
                  const Color(0xFFDDE3EC),
                ],
        ).createShader(rimRect),
    );
    canvas.drawCircle(
      c,
      r * 0.86,
      Paint()
        ..color = isDark ? const Color(0xFF1A1826) : const Color(0xFFF1F5F9),
    );

    final sec = now.second + now.millisecond / 1000.0;
    final min = now.minute + sec / 60.0;
    final hr = (now.hour % 12) + min / 60.0;
    final handMain = isDark ? Colors.white.withValues(alpha: 0.9) : const Color(0xFF1E293B);

    _drawHand(canvas, c, hr * 30, r * 0.44, 3.0, handMain);
    _drawHand(canvas, c, min * 6, r * 0.65, 2.1, handMain);
    _drawHand(canvas, c, sec * 6, r * 0.72, 1.3, accent, glow: true);
    canvas.drawCircle(c, 3.4, Paint()..color = accent);
  }

  @override
  bool shouldRepaint(covariant _SoftNeumorphicPainter old) => true;
}

// 2. Neon Cyber Analog
class _NeonCyberAnalogPainter extends CustomPainter {
  final DateTime now;
  final Color accent;
  final Color secondary;
  final bool isDark;

  _NeonCyberAnalogPainter(
      {required this.now,
      required this.accent,
      required this.secondary,
      required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = math.min(size.width, size.height) / 2 - 5;
    final rect = Rect.fromCircle(center: c, radius: r);

    // Outer neon glow ring
    final ringShader = SweepGradient(colors: [accent, secondary, accent])
        .createShader(rect);
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = ringShader
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = ringShader
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    // Glowing ticks
    for (int i = 0; i < 60; i++) {
      final a = (i * 6 - 90) * math.pi / 180;
      final isHour = i % 5 == 0;
      final inner = r - (isHour ? 11 : 6);
      canvas.drawLine(
        Offset(c.dx + math.cos(a) * inner, c.dy + math.sin(a) * inner),
        Offset(c.dx + math.cos(a) * (r - 3), c.dy + math.sin(a) * (r - 3)),
        Paint()
          ..color = isHour ? accent : secondary.withValues(alpha: 0.45)
          ..strokeWidth = isHour ? 2.0 : 1.0
          ..strokeCap = StrokeCap.round,
      );
    }

    final sec = now.second + now.millisecond / 1000.0;
    final min = now.minute + sec / 60.0;
    final hr = (now.hour % 12) + min / 60.0;
    _drawHand(canvas, c, hr * 30, r * 0.46, 3.0, secondary, glow: true);
    _drawHand(canvas, c, min * 6, r * 0.68, 2.2, accent, glow: true);
    _drawHand(canvas, c, sec * 6, r * 0.78, 1.3, Colors.white, glow: true);
    canvas.drawCircle(c, 3.2, Paint()..color = accent);
  }

  @override
  bool shouldRepaint(covariant _NeonCyberAnalogPainter old) => true;
}

// 3. Celestial Orbital
class _CelestialOrbitalPainter extends CustomPainter {
  final DateTime now;
  final Color accent;
  final Color secondary;
  final bool isDark;

  _CelestialOrbitalPainter(
      {required this.now,
      required this.accent,
      required this.secondary,
      required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = math.min(size.width, size.height) / 2 - 4;

    final track = Paint()
      ..color = isDark
          ? Colors.white.withValues(alpha: 0.14)
          : Colors.black.withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    canvas.drawCircle(c, r, track);
    canvas.drawCircle(c, r * 0.70, track);
    canvas.drawCircle(c, r * 0.42, track);

    // Subtle crescent moon in center
    final moonPaint = Paint()..color = accent.withValues(alpha: 0.25);
    canvas.drawCircle(c, r * 0.24, moonPaint);
    canvas.drawCircle(
      Offset(c.dx + r * 0.08, c.dy - r * 0.05),
      r * 0.21,
      Paint()..color = isDark ? const Color(0xFF171422) : Colors.white,
    );

    final sec = (now.second + now.millisecond / 1000.0) / 60.0;
    final min = (now.minute + sec) / 60.0;
    final hr = ((now.hour % 12) + min) / 12.0;

    void planet(double orbitR, double prog, double dotR, Color col) {
      final a = prog * 2 * math.pi - math.pi / 2;
      final p = Offset(c.dx + math.cos(a) * orbitR, c.dy + math.sin(a) * orbitR);
      canvas.drawCircle(
        p,
        dotR + 3,
        Paint()
          ..color = col.withValues(alpha: 0.35)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
      canvas.drawCircle(p, dotR, Paint()..color = col);
    }

    planet(r, sec, 3.2, secondary);
    planet(r * 0.70, min, 4.2, accent);
    planet(r * 0.42, hr, 4.8, isDark ? Colors.white : const Color(0xFF0F172A));
  }

  @override
  bool shouldRepaint(covariant _CelestialOrbitalPainter old) => true;
}

// 4. Chrono Sport
class _ChronoSportPainter extends CustomPainter {
  final DateTime now;
  final Color accent;
  final Color secondary;
  final bool isDark;

  _ChronoSportPainter(
      {required this.now,
      required this.accent,
      required this.secondary,
      required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = math.min(size.width, size.height) / 2 - 3;

    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = isDark
            ? Colors.white.withValues(alpha: 0.06)
            : Colors.black.withValues(alpha: 0.04),
    );
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = isDark ? Colors.white24 : Colors.black26
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    for (int i = 0; i < 60; i++) {
      final a = (i * 6 - 90) * math.pi / 180;
      final isMajor = i % 5 == 0;
      canvas.drawLine(
        Offset(c.dx + math.cos(a) * (r - (isMajor ? 10 : 5)),
            c.dy + math.sin(a) * (r - (isMajor ? 10 : 5))),
        Offset(c.dx + math.cos(a) * (r - 2), c.dy + math.sin(a) * (r - 2)),
        Paint()
          ..color = isMajor
              ? (isDark ? Colors.white : Colors.black87)
              : (isDark ? Colors.white38 : Colors.black38)
          ..strokeWidth = isMajor ? 2.4 : 0.9,
      );
    }

    // Bottom sub-dial for seconds
    final subC = Offset(c.dx, c.dy + r * 0.44);
    final subR = r * 0.24;
    canvas.drawCircle(
      subC,
      subR,
      Paint()
        ..color = accent.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1,
    );
    final sec = now.second + now.millisecond / 1000.0;
    _drawHand(canvas, subC, sec * 6, subR * 0.78, 1.3, accent);

    final min = now.minute + sec / 60.0;
    final hr = (now.hour % 12) + min / 60.0;
    final handCol = isDark ? Colors.white : const Color(0xFF0F172A);
    _drawHand(canvas, c, hr * 30, r * 0.48, 3.6, handCol);
    _drawHand(canvas, c, min * 6, r * 0.72, 2.5, handCol);
    _drawHand(canvas, c, sec * 6, r * 0.80, 1.3, accent);
    canvas.drawCircle(c, 3.5, Paint()..color = accent);
  }

  @override
  bool shouldRepaint(covariant _ChronoSportPainter old) => true;
}

// 6. Dashboard Gauge Painter
class _DashboardGaugePainter extends CustomPainter {
  final double progress;
  final Color accent;
  final Color secondary;
  final bool isDark;

  _DashboardGaugePainter(
      {required this.progress,
      required this.accent,
      required this.secondary,
      required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = math.min(size.width, size.height) / 2 - 5;

    for (int i = 0; i < 40; i++) {
      final a = (i * 9 - 90) * math.pi / 180;
      canvas.drawLine(
        Offset(c.dx + math.cos(a) * (r - 6), c.dy + math.sin(a) * (r - 6)),
        Offset(c.dx + math.cos(a) * r, c.dy + math.sin(a) * r),
        Paint()
          ..color = isDark ? Colors.white24 : Colors.black26
          ..strokeWidth = 1.2,
      );
    }

    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r),
      -math.pi / 2,
      progress * 2 * math.pi,
      false,
      Paint()
        ..shader = SweepGradient(colors: [accent, secondary, accent])
            .createShader(Rect.fromCircle(center: c, radius: r))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.2
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _DashboardGaugePainter old) =>
      old.progress != progress;
}

// 7. Analog Digital Combo Painter
class _AnalogDigitalComboPainter extends CustomPainter {
  final DateTime now;
  final String digitalText;
  final Color accent;
  final Color secondary;
  final bool isDark;

  _AnalogDigitalComboPainter(
      {required this.now,
      required this.digitalText,
      required this.accent,
      required this.secondary,
      required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = math.min(size.width, size.height) / 2 - 4;

    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = isDark
            ? Colors.white.withValues(alpha: 0.05)
            : Colors.black.withValues(alpha: 0.04),
    );
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = isDark ? Colors.white24 : Colors.black26
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );

    // Digital pill window
    final pill = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(c.dx, c.dy - r * 0.34), width: r * 0.78, height: r * 0.30),
      const Radius.circular(6),
    );
    canvas.drawRRect(
      pill,
      Paint()..color = accent.withValues(alpha: 0.16),
    );
    canvas.drawRRect(
      pill,
      Paint()
        ..color = accent.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9,
    );
    final tp = TextPainter(
      text: TextSpan(
        text: digitalText,
        style: GoogleFonts.oxanium(
          color: isDark ? Colors.white : const Color(0xFF0F172A),
          fontSize: math.max(8, r * 0.20),
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(c.dx - tp.width / 2, c.dy - r * 0.34 - tp.height / 2));

    final sec = now.second + now.millisecond / 1000.0;
    final min = now.minute + sec / 60.0;
    final hr = (now.hour % 12) + min / 60.0;
    final handCol = isDark ? Colors.white : const Color(0xFF0F172A);
    _drawHand(canvas, c, hr * 30, r * 0.45, 2.8, handCol);
    _drawHand(canvas, c, min * 6, r * 0.68, 2.0, handCol);
    _drawHand(canvas, c, sec * 6, r * 0.76, 1.2, accent);
    canvas.drawCircle(c, 3.0, Paint()..color = accent);
  }

  @override
  bool shouldRepaint(covariant _AnalogDigitalComboPainter old) => true;
}

// 9. Radial Progress Rings Painter
class _RadialRingsPainter extends CustomPainter {
  final DateTime now;
  final Color accent;
  final Color secondary;
  final bool isDark;

  _RadialRingsPainter(
      {required this.now,
      required this.accent,
      required this.secondary,
      required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final maxR = math.min(size.width, size.height) / 2 - 6;

    void ring(double r, double prog, Color col, double sw) {
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..color = col.withValues(alpha: 0.14)
          ..style = PaintingStyle.stroke
          ..strokeWidth = sw,
      );
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: r),
        -math.pi / 2,
        prog * 2 * math.pi,
        false,
        Paint()
          ..color = col.withValues(alpha: 0.40)
          ..style = PaintingStyle.stroke
          ..strokeWidth = sw + 2
          ..strokeCap = StrokeCap.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: r),
        -math.pi / 2,
        prog * 2 * math.pi,
        false,
        Paint()
          ..color = col
          ..style = PaintingStyle.stroke
          ..strokeWidth = sw
          ..strokeCap = StrokeCap.round,
      );
    }

    final sec = (now.second + now.millisecond / 1000.0) / 60.0;
    final min = (now.minute + sec) / 60.0;
    final hr = ((now.hour % 12) + min) / 12.0;
    ring(maxR, sec, accent, 5.2);
    ring(maxR * 0.78, min, secondary, 5.2);
    ring(maxR * 0.56, hr, isDark ? Colors.white70 : Colors.black54, 4.5);
  }

  @override
  bool shouldRepaint(covariant _RadialRingsPainter old) => true;
}

// 11. Bauhaus Art Analog Painter
class _BauhausArtPainter extends CustomPainter {
  final DateTime now;
  final Color accent;
  final Color secondary;
  final bool isDark;

  _BauhausArtPainter(
      {required this.now,
      required this.accent,
      required this.secondary,
      required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = math.min(size.width, size.height) / 2 - 4;

    const colors = [
      Color(0xFFEF4444),
      Color(0xFF3B82F6),
      Color(0xFFF59E0B),
    ];

    for (int i = 0; i < 12; i++) {
      final a = (i * 30 - 90) * math.pi / 180;
      final p = Offset(c.dx + math.cos(a) * (r - 8), c.dy + math.sin(a) * (r - 8));
      if (i % 3 == 0) {
        canvas.drawCircle(p, 4.2, Paint()..color = i == 0 ? accent : colors[i % 3]);
      } else {
        canvas.drawLine(
          Offset(c.dx + math.cos(a) * (r - 12), c.dy + math.sin(a) * (r - 12)),
          Offset(c.dx + math.cos(a) * (r - 3), c.dy + math.sin(a) * (r - 3)),
          Paint()
            ..color = isDark ? Colors.white54 : Colors.black54
            ..strokeWidth = 2.0,
        );
      }
    }

    final sec = now.second + now.millisecond / 1000.0;
    final min = now.minute + sec / 60.0;
    final hr = (now.hour % 12) + min / 60.0;
    _drawHand(canvas, c, hr * 30, r * 0.48, 5.2, const Color(0xFFEF4444));
    _drawHand(canvas, c, min * 6, r * 0.72, 3.0, secondary);
    _drawHand(canvas, c, sec * 6, r * 0.78, 1.5, const Color(0xFFF59E0B));
    canvas.drawCircle(c, 3.5, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _BauhausArtPainter old) => true;
}

// 12. HUD / Tech Sci-Fi Painter
class _HudSciFiPainter extends CustomPainter {
  final DateTime now;
  final Color accent;
  final Color secondary;
  final bool isDark;

  _HudSciFiPainter(
      {required this.now,
      required this.accent,
      required this.secondary,
      required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = math.min(size.width, size.height) / 2 - 4;
    final rot = (now.second + now.millisecond / 1000.0) / 60.0 * 2 * math.pi;

    canvas.drawCircle(
      c,
      r * 0.92,
      Paint()
        ..color = accent.withValues(alpha: 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    for (int i = 0; i < 3; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: r * 0.80),
        rot + i * (2 * math.pi / 3),
        math.pi / 3,
        false,
        Paint()
          ..color = accent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.2
          ..strokeCap = StrokeCap.round,
      );
    }

    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r * 0.68),
      -rot * 1.4,
      math.pi * 1.2,
      false,
      Paint()
        ..color = secondary.withValues(alpha: 0.65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
  }

  @override
  bool shouldRepaint(covariant _HudSciFiPainter old) => true;
}

// 15. Cyberpunk HUD Painter
class _CyberpunkHudPainter extends CustomPainter {
  final DateTime now;
  final Color accent;
  final Color secondary;
  final bool isDark;

  _CyberpunkHudPainter(
      {required this.now,
      required this.accent,
      required this.secondary,
      required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = math.min(size.width, size.height) / 2 - 4;
    final sweep = (now.second + now.millisecond / 1000.0) / 60.0 * 2 * math.pi;

    // Crosshair grid
    final grid = Paint()..color = accent.withValues(alpha: 0.16)..strokeWidth = 0.8;
    canvas.drawLine(Offset(c.dx - r, c.dy), Offset(c.dx + r, c.dy), grid);
    canvas.drawLine(Offset(c.dx, c.dy - r), Offset(c.dx, c.dy + r), grid);

    // Radar sweep sector
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r * 0.88),
      sweep - math.pi / 2,
      math.pi / 4,
      true,
      Paint()..color = secondary.withValues(alpha: 0.22),
    );

    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r),
      -math.pi / 2,
      math.pi * 0.7,
      false,
      Paint()
        ..color = accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r),
      math.pi * 0.4,
      math.pi * 0.7,
      false,
      Paint()
        ..color = secondary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0,
    );
  }

  @override
  bool shouldRepaint(covariant _CyberpunkHudPainter old) => true;
}

// 16. Glassmorphic Chronograph Painter
class _GlassChronographPainter extends CustomPainter {
  final DateTime now;
  final Color accent;
  final Color secondary;
  final bool isDark;

  _GlassChronographPainter(
      {required this.now,
      required this.accent,
      required this.secondary,
      required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = math.min(size.width, size.height) / 2 - 3;

    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: isDark
              ? [Colors.white.withValues(alpha: 0.14), Colors.black.withValues(alpha: 0.22)]
              : [Colors.white, const Color(0xFFE2E8F0)],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = isDark ? Colors.white30 : Colors.black26
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // 3 Chronograph sub-dials
    void subDial(Offset sc) {
      canvas.drawCircle(
        sc,
        r * 0.21,
        Paint()
          ..color = isDark ? Colors.white24 : Colors.black26
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      );
      canvas.drawCircle(sc, 1.5, Paint()..color = accent);
    }

    subDial(Offset(c.dx - r * 0.42, c.dy));
    subDial(Offset(c.dx + r * 0.42, c.dy));
    subDial(Offset(c.dx, c.dy + r * 0.42));

    final sec = now.second + now.millisecond / 1000.0;
    final min = now.minute + sec / 60.0;
    final hr = (now.hour % 12) + min / 60.0;
    final handCol = isDark ? Colors.white : const Color(0xFF0F172A);
    _drawHand(canvas, c, hr * 30, r * 0.46, 3.0, handCol);
    _drawHand(canvas, c, min * 6, r * 0.70, 2.1, handCol);
    _drawHand(canvas, c, sec * 6, r * 0.80, 1.2, accent, glow: true);
    canvas.drawCircle(c, 3.2, Paint()..color = accent);
  }

  @override
  bool shouldRepaint(covariant _GlassChronographPainter old) => true;
}
