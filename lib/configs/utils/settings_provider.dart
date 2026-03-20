import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:room_flex/configs/utils/currency_utils.dart'; // Import CurrencyUtils
export 'package:room_flex/configs/utils/currency_utils.dart'; // Export for global access

class SettingsProvider extends ChangeNotifier {
  static const String _currencyKey = 'currency';
  static const String _localeKey = 'locale';
  static const String _themeKey = 'isDarkMode';

  SupportedCurrency _currency = SupportedCurrency.pkr;
  Locale _locale = Locale('en');
  bool _isDarkMode = false;

  SupportedCurrency get currency => _currency;
  Locale get locale => _locale;
  bool get isDarkMode => _isDarkMode;

  SettingsProvider() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();

    // Load currency
    final currencyCode = prefs.getString(_currencyKey) ?? 'PKR';
    // Use try/catch or orElse properly
    _currency = SupportedCurrency.values.firstWhere(
      (c) => c.code == currencyCode,
      orElse: () => SupportedCurrency.pkr,
    );
    CurrencyUtils.setCurrency(_currency); // Update CurrencyUtils

    // Load locale
    final localeCode = prefs.getString(_localeKey) ?? 'en';
    _locale = Locale(localeCode);

    // Load theme
    _isDarkMode = prefs.getBool(_themeKey) ?? false;

    notifyListeners();
  }

  Future<void> setCurrency(SupportedCurrency currency) async {
    _currency = currency;
    CurrencyUtils.setCurrency(currency); // Update CurrencyUtils
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currencyKey, currency.code);
    notifyListeners();
  }

  Future<void> setLocale(Locale locale) async {
    _locale = locale;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_localeKey, locale.languageCode);
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    _isDarkMode = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_themeKey, value);
    notifyListeners();
  }

  /// Get available locales
  static List<LocaleOption> get availableLocales => [
    LocaleOption(Locale('en'), 'English', 'EN'),
    LocaleOption(Locale('ur'), 'اردو', 'UR'),
    LocaleOption(Locale('hi'), 'हिंदी', 'HI'),
  ];
}

class LocaleOption {
  final Locale locale;
  final String name;
  final String code;

  LocaleOption(this.locale, this.name, this.code);
}
