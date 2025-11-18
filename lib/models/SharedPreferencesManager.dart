// File: shared_preferences_manager.dart

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class SharedPreferencesManager {
  static SharedPreferences? _prefs;

  // Initialize the SharedPreferences instance
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    print("SharedPreferences initialized");
  }

  static Future<void> setBool(String key, bool value) async {
    //print("saving $key = $value");
    await _prefs?.setBool(key, value);
  }

  static bool getBool(String key, {bool defaultValue = false}) {
    final value = _prefs?.getBool(key);
    //print("getBool('$key') = $value");
    return value ?? defaultValue;
  }

  static Future<void> setString(String key, String value) async {
    //print("saving $key = $value");
    await _prefs?.setString(key, value);
  }

  static String getString(String key, {String defaultValue = ""}) {
    final value = _prefs?.getString(key);
    //print("getString('$key') = $value");
    return value ?? defaultValue;
  }
}
