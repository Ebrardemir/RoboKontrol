import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Tema secimini hafizada tutar ve uygulama genelinde degisikligi yayinlar.
class ThemeProvider extends ChangeNotifier {
  static const String _key = "THEME_STATUS";

  bool _isDark = false;
  bool get isDark => _isDark;

  ThemeMode get themeMode => _isDark ? ThemeMode.dark : ThemeMode.light;

  SharedPreferences? _prefs;

  Future<void> load() async {
    _prefs ??= await SharedPreferences.getInstance();
    _isDark = _prefs!.getBool(_key) ?? false;
    notifyListeners();
  }

  Future<void> setDark(bool value) async {
    _isDark = value;
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setBool(_key, _isDark);
    notifyListeners();
  }

  Future<void> toggle() async => setDark(!_isDark);
}
