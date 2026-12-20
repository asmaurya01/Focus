import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_theme.dart';

class ThemeController extends ChangeNotifier {
  static const _keyPalette = 'focus_palette';
  static const _keyIsDark = 'focus_is_dark';

  AppPalette _palette = AppPalette.peachDawn;
  bool _isDark = false;

  AppPalette get palette => _palette;
  bool get isDark => _isDark;
  FocusThemeConfig get config => kFocusPalettes[_palette]!;
  ThemeData get themeData =>
      AppTheme.buildTheme(palette: _palette, isDark: _isDark);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final paletteIndex = prefs.getInt(_keyPalette) ?? 0;
    if (paletteIndex >= 0 && paletteIndex < AppPalette.values.length) {
      _palette = AppPalette.values[paletteIndex];
    }
    _isDark = prefs.getBool(_keyIsDark) ?? false;
    notifyListeners();
  }

  Future<void> setPalette(AppPalette newPalette) async {
    if (_palette == newPalette) return;
    _palette = newPalette;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyPalette, newPalette.index);
  }

  Future<void> toggleDarkMode([bool? value]) async {
    _isDark = value ?? !_isDark;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsDark, _isDark);
  }
}
