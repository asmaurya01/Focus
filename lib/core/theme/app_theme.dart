import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum AppPalette {
  peachDawn,
  roseQuartz,
  lavenderMist,
  mintBreeze,
  skyCalm,
}

class PaletteConfig {
  final String name;
  final Color primary;
  final Color secondary;
  final Color lightBgStart;
  final Color lightBgEnd;
  final Color darkBgStart;
  final Color darkBgEnd;

  const PaletteConfig({
    required this.name,
    required this.primary,
    required this.secondary,
    required this.lightBgStart,
    required this.lightBgEnd,
    required this.darkBgStart,
    required this.darkBgEnd,
  });
}

const Map<AppPalette, PaletteConfig> kFocusPalettes = {
  AppPalette.peachDawn: PaletteConfig(
    name: 'Peach Dawn',
    primary: Color(0xFFFF8A5B),
    secondary: Color(0xFFFFB58A),
    lightBgStart: Color(0xFFFFF1E6),
    lightBgEnd: Color(0xFFF3ECFF),
    darkBgStart: Color(0xFF1A1412),
    darkBgEnd: Color(0xFF1E192B),
  ),
  AppPalette.roseQuartz: PaletteConfig(
    name: 'Rose Quartz',
    primary: Color(0xFFF43F5E),
    secondary: Color(0xFFFB7185),
    lightBgStart: Color(0xFFFFEAF0),
    lightBgEnd: Color(0xFFF3ECFF),
    darkBgStart: Color(0xFF1E1217),
    darkBgEnd: Color(0xFF1A1626),
  ),
  AppPalette.lavenderMist: PaletteConfig(
    name: 'Lavender Mist',
    primary: Color(0xFF8B5CF6),
    secondary: Color(0xFFA78BFA),
    lightBgStart: Color(0xFFF0EBFF),
    lightBgEnd: Color(0xFFE6F4FF),
    darkBgStart: Color(0xFF161326),
    darkBgEnd: Color(0xFF121A26),
  ),
  AppPalette.mintBreeze: PaletteConfig(
    name: 'Mint Breeze',
    primary: Color(0xFF10B981),
    secondary: Color(0xFF34D399),
    lightBgStart: Color(0xFFE2FBF2),
    lightBgEnd: Color(0xFFEAF3FF),
    darkBgStart: Color(0xFF0E1D19),
    darkBgEnd: Color(0xFF111A26),
  ),
  AppPalette.skyCalm: PaletteConfig(
    name: 'Sky Calm',
    primary: Color(0xFF0EA5E9),
    secondary: Color(0xFF38BDF8),
    lightBgStart: Color(0xFFE0F4FF),
    lightBgEnd: Color(0xFFF0EBFF),
    darkBgStart: Color(0xFF0E1924),
    darkBgEnd: Color(0xFF181426),
  ),
};

class AppTheme {
  static ThemeData build(AppPalette palette, bool isDark) {
    final config = kFocusPalettes[palette]!;
    final brightness = isDark ? Brightness.dark : Brightness.light;
    final baseText = GoogleFonts.plusJakartaSansTextTheme(
      isDark ? ThemeData.dark().textTheme : ThemeData.light().textTheme,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: ColorScheme.fromSeed(
        seedColor: config.primary,
        brightness: brightness,
        primary: config.primary,
        secondary: config.secondary,
      ),
      scaffoldBackgroundColor:
          isDark ? config.darkBgStart : config.lightBgStart,
      textTheme: baseText,
      fontFamily: GoogleFonts.plusJakartaSans().fontFamily,
    );
  }
}
