import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';

class SettingsService {
  static final SettingsService instance =
      SettingsService._();

  SettingsService._();

  final ValueNotifier<bool> darkMode =
      ValueNotifier<bool>(false);

  Future<void> initialize() async {
    darkMode.value = await getDarkMode();
  }

  Future<void> saveDarkMode(bool value) async {
    final prefs =
        await SharedPreferences.getInstance();

    await prefs.setBool('dark_mode', value);

    darkMode.value = value;
  }

  Future<bool> getDarkMode() async {
    final prefs =
        await SharedPreferences.getInstance();

    return prefs.getBool('dark_mode') ?? false;
  }

  Future<void> saveLanguage(String language) async {
    final prefs =
        await SharedPreferences.getInstance();

    await prefs.setString('app_language', language);
  }

  Future<String> getLanguage() async {
    final prefs =
        await SharedPreferences.getInstance();

    return prefs.getString('app_language') ?? 'en';
  }
}