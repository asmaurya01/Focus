import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum AppPalette {
  peachDawn,
  roseQuartz,
  lavenderMist,
  mintBreeze,
  skyCalm,
  amberGlow,
  sageLeaf,
  arcticCyan,
  indigoDusk,
  monoSlate,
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
  AppPalette.amberGlow: PaletteConfig(
    name: 'Amber Glow',
    primary: Color(0xFFF59E0B),
    secondary: Color(0xFFFBBF24),
    lightBgStart: Color(0xFFFFF6E0),
    lightBgEnd: Color(0xFFFFEDE2),
    darkBgStart: Color(0xFF1C160C),
    darkBgEnd: Color(0xFF211714),
  ),
  AppPalette.sageLeaf: PaletteConfig(
    name: 'Sage Leaf',
    primary: Color(0xFF65A30D),
    secondary: Color(0xFF84CC16),
    lightBgStart: Color(0xFFEEF7E3),
    lightBgEnd: Color(0xFFE4F4EC),
    darkBgStart: Color(0xFF121A0E),
    darkBgEnd: Color(0xFF101C18),
  ),
  AppPalette.arcticCyan: PaletteConfig(
    name: 'Arctic Cyan',
    primary: Color(0xFF06B6D4),
    secondary: Color(0xFF22D3EE),
    lightBgStart: Color(0xFFE0F9FC),
    lightBgEnd: Color(0xFFEBF1FF),
    darkBgStart: Color(0xFF0B1B20),
    darkBgEnd: Color(0xFF111728),
  ),
  AppPalette.indigoDusk: PaletteConfig(
    name: 'Indigo Dusk',
    primary: Color(0xFF6366F1),
    secondary: Color(0xFF818CF8),
    lightBgStart: Color(0xFFEBEDFF),
    lightBgEnd: Color(0xFFF3ECFF),
    darkBgStart: Color(0xFF101124),
    darkBgEnd: Color(0xFF191329),
  ),
  AppPalette.monoSlate: PaletteConfig(
    name: 'Mono Slate',
    primary: Color(0xFF475569),
    secondary: Color(0xFF94A3B8),
    lightBgStart: Color(0xFFF1F5F9),
    lightBgEnd: Color(0xFFE2E8F0),
    darkBgStart: Color(0xFF0F1115),
    darkBgEnd: Color(0xFF181B22),
  ),
};

class AppTheme {
  static ThemeData build(AppPalette palette, bool isDark) {
    final config = kFocusPalettes[palette]!;
    final brightness = isDark ? Brightness.dark : Brightness.light;
    final baseText = GoogleFonts.plusJakartaSansTextTheme(
      isDark ? ThemeData.dark().textTheme : ThemeData.light().textTheme,
    );

    final colorScheme = ColorScheme.fromSeed(
      seedColor: config.primary,
      brightness: brightness,
      primary: config.primary,
      secondary: config.secondary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor:
          isDark ? config.darkBgStart : config.lightBgStart,
      textTheme: baseText,
      fontFamily: GoogleFonts.plusJakartaSans().fontFamily,
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return Colors.white;
          return isDark ? Colors.white70 : Colors.grey.shade500;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return config.primary;
          return isDark ? Colors.white24 : Colors.grey.shade300;
        }),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: config.primary,
          foregroundColor: Colors.white,
        ),
      ),
    );
  }
}
