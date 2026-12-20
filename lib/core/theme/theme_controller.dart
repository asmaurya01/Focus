import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_theme.dart';

class ThemeController extends ChangeNotifier {
  static const _paletteKey = 'focus_palette';
  static const _darkModeKey = 'focus_dark_mode';

  AppPalette _palette = AppPalette.mintBreeze;
  bool _isDark = false;

  AppPalette get palette => _palette;
  bool get isDark => _isDark;

  PaletteConfig get config => kFocusPalettes[_palette]!;

  ThemeData get themeData => AppTheme.build(_palette, _isDark);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final savedPalette = prefs.getString(_paletteKey);
    if (savedPalette != null) {
      _palette = AppPalette.values.firstWhere(
        (p) => p.name == savedPalette,
        orElse: () => AppPalette.mintBreeze,
      );
    }
    _isDark = prefs.getBool(_darkModeKey) ?? false;
    notifyListeners();
  }

  Future<void> setPalette(AppPalette palette) async {
    if (_palette == palette) return;
    _palette = palette;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_paletteKey, palette.name);
  }

  Future<void> toggleDarkMode(bool value) async {
    if (_isDark == value) return;
    _isDark = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_darkModeKey, value);
  }
}
