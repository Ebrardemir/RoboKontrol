import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleProvider extends ChangeNotifier {
  static const String _key = 'APP_LOCALE_CODE';

  SharedPreferences? _prefs;
  Locale? _locale;

  Locale? get locale => _locale;

  Future<void> load() async {
    _prefs ??= await SharedPreferences.getInstance();
    final localeCode = _prefs!.getString(_key);

    if (localeCode == null || localeCode.isEmpty) {
      _locale = null;
      notifyListeners();
      return;
    }

    _locale = Locale(localeCode);
    notifyListeners();
  }

  Future<void> setLocale(Locale? locale) async {
    _locale = locale;
    _prefs ??= await SharedPreferences.getInstance();

    if (locale == null) {
      await _prefs!.remove(_key);
    } else {
      await _prefs!.setString(_key, locale.languageCode);
    }

    notifyListeners();
  }

  Future<void> useSystemLocale() async {
    await setLocale(null);
  }

  Future<void> setTurkish() async {
    await setLocale(const Locale('tr'));
  }

  Future<void> setEnglish() async {
    await setLocale(const Locale('en'));
  }
}
