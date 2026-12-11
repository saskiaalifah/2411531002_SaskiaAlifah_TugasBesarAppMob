import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Menyimpan tema dan tata letak katalog di penyimpanan preferensi perangkat.
class SettingsProvider extends ChangeNotifier {
  SettingsProvider({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  static const _darkThemeKey = 'playtrack_is_dark_theme';
  static const _gridLayoutKey = 'playtrack_is_grid_layout';
  final SharedPreferencesAsync _preferences;
  bool _isDark = false;
  bool _isGrid = true;

  bool get isDark => _isDark;
  bool get isGrid => _isGrid;
  ThemeMode get themeMode => _isDark ? ThemeMode.dark : ThemeMode.light;

  /// Tema awal terang; tata letak awal grid mengikuti katalog yang sudah ada.
  Future<void> load() async {
    _isDark = await _preferences.getBool(_darkThemeKey) ?? false;
    _isGrid = await _preferences.getBool(_gridLayoutKey) ?? true;
    notifyListeners();
  }

  Future<void> setDark(bool value) async {
    _isDark = value;
    notifyListeners();
    await _preferences.setBool(_darkThemeKey, value);
  }

  Future<void> setGrid(bool value) async {
    _isGrid = value;
    notifyListeners();
    await _preferences.setBool(_gridLayoutKey, value);
  }
}
