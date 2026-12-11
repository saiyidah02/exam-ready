import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';

class SettingsService {
  static final SettingsService instance = SettingsService._();

  SettingsService._();

  final ValueNotifier<bool> darkMode = ValueNotifier<bool>(false);

  final ValueNotifier<String> language = ValueNotifier<String>('en');

  final ValueNotifier<bool> biometricEnabled = ValueNotifier<bool>(false);
  final ValueNotifier<bool> appLocked = ValueNotifier<bool>(false);

  Future<void> saveBiometricEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setBool('biometric_enabled', value)) {
      throw StateError('Unable to save security setting');
    }
    biometricEnabled.value = value;
  }

  static String normalizeLanguage(String value) {
    return value == 'ms' || value == 'bm' ? 'ms' : 'en';
  }

  Future<void> initialize() async {
    darkMode.value = await getDarkMode();
    language.value = await getLanguage();
    final prefs = await SharedPreferences.getInstance();
    biometricEnabled.value = prefs.getBool('biometric_enabled') ?? false;
    appLocked.value = biometricEnabled.value;
  }

  Future<void> saveDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool('dark_mode', value);

    darkMode.value = value;
  }

  Future<bool> getDarkMode() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getBool('dark_mode') ?? false;
  }

  Future<void> saveLanguage(String value) async {
    final prefs = await SharedPreferences.getInstance();

    final selected = normalizeLanguage(value);
    await prefs.setString('app_language', selected);
    language.value = selected;
  }

  Future<String> getLanguage() async {
    final prefs = await SharedPreferences.getInstance();

    return normalizeLanguage(prefs.getString('app_language') ?? 'en');
  }
}
