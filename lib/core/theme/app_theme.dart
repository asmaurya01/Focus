import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum AppPalette {
  peachDawn,
  lavenderMist,
  mintBreeze,
  skyCalm,
  roseQuartz,
}

class FocusThemeConfig {
  final String name;
  final Color primary;
  final Color secondary;
  final Color lightBgStart;
  final Color lightBgEnd;
  final Color darkBgStart;
  final Color darkBgEnd;

  const FocusThemeConfig({
    required this.name,
    required this.primary,
    required this.secondary,
    required this.lightBgStart,
    required this.lightBgEnd,
    required this.darkBgStart,
    required this.darkBgEnd,
  });
}

const Map<AppPalette, FocusThemeConfig> kFocusPalettes = {
  AppPalette.peachDawn: FocusThemeConfig(
    name: 'Peach Dawn',
    primary: Color(0xFFFF7A45),
    secondary: Color(0xFFFFB07C),
    lightBgStart: Color(0xFFFFF4EA),
    lightBgEnd: Color(0xFFF3E8FF),
    darkBgStart: Color(0xFF1A1412),
    darkBgEnd: Color(0xFF231922),
  ),
  AppPalette.lavenderMist: FocusThemeConfig(
    name: 'Lavender Mist',
    primary: Color(0xFF7C6CF6),
    secondary: Color(0xFFB4A9FF),
    lightBgStart: Color(0xFFF2EEFF),
    lightBgEnd: Color(0xFFFFEEF8),
    darkBgStart: Color(0xFF141320),
    darkBgEnd: Color(0xFF1F1826),
  ),
  AppPalette.mintBreeze: FocusThemeConfig(
    name: 'Mint Breeze',
    primary: Color(0xFF10B981),
    secondary: Color(0xFF6EE7B7),
    lightBgStart: Color(0xFFECFDF5),
    lightBgEnd: Color(0xFFEFF6FF),
    darkBgStart: Color(0xFF0F1916),
    darkBgEnd: Color(0xFF111C24),
  ),
  AppPalette.skyCalm: FocusThemeConfig(
    name: 'Sky Calm',
    primary: Color(0xFF3B82F6),
    secondary: Color(0xFF93C5FD),
    lightBgStart: Color(0xFFEFF6FF),
    lightBgEnd: Color(0xFFF5F3FF),
    darkBgStart: Color(0xFF0F172A),
    darkBgEnd: Color(0xFF1A1B2E),
  ),
  AppPalette.roseQuartz: FocusThemeConfig(
    name: 'Rose Quartz',
    primary: Color(0xFFF43F5E),
    secondary: Color(0xFFFDA4AF),
    lightBgStart: Color(0xFFFFF1F2),
    lightBgEnd: Color(0xFFFFF7ED),
    darkBgStart: Color(0xFF1C1216),
    darkBgEnd: Color(0xFF221814),
  ),
};

class AppTheme {
  static ThemeData buildTheme({
    required AppPalette palette,
    required bool isDark,
  }) {
    final config = kFocusPalettes[palette]!;
    final brightness = isDark ? Brightness.dark : Brightness.light;
    final baseText = isDark
        ? ThemeData.dark().textTheme
        : ThemeData.light().textTheme;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: ColorScheme.fromSeed(
        seedColor: config.primary,
        primary: config.primary,
        secondary: config.secondary,
        brightness: brightness,
      ),
      scaffoldBackgroundColor:
          isDark ? config.darkBgStart : config.lightBgStart,
      textTheme: GoogleFonts.plusJakartaSansTextTheme(baseText).apply(
        bodyColor: isDark ? const Color(0xFFF8FAFC) : const Color(0xFF1E293B),
        displayColor:
            isDark ? const Color(0xFFFFFFFF) : const Color(0xFF0F172A),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: isDark
            ? Colors.white.withOpacity(0.08)
            : Colors.white.withOpacity(0.75),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
    );
  }
}
