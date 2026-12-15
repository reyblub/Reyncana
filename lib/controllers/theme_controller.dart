// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/theme/app_colors.dart';

/// Permanent device-preference controller for theme, accent, body diagram, and rest timer.
class ThemeController extends GetxController {
  ThemeController(this._preferences)
    : themeMode = Rx<ThemeMode>(_readThemeMode(_preferences)),
      accentKey = Rx<AccentKey>(
        AccentKey.fromId(_preferences.getString(_accentPrefKey)),
      ),
      bodyDiagram = RxString(_readBodyDiagram(_preferences)),
      restSec = RxInt(_readRestSec(_preferences));

  static const String _themePrefKey = 'themeMode';
  static const String _accentPrefKey = 'accentKey';
  static const String _bodyPrefKey = 'bodyDiagram';
  static const String _restPrefKey = 'restSec';

  static const List<int> availableRestSeconds = [0, 60, 90, 120, 150, 180];

  final SharedPreferences _preferences;
  final Rx<ThemeMode> themeMode;
  final Rx<AccentKey> accentKey;
  final RxString bodyDiagram;
  final RxInt restSec;

  static ThemeMode _readThemeMode(SharedPreferences prefs) {
    return switch (prefs.getString(_themePrefKey)) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      'system' => ThemeMode.system,
      _ => ThemeMode.dark,
    };
  }

  static String _readBodyDiagram(SharedPreferences prefs) {
    return prefs.getString(_bodyPrefKey) == 'female' ? 'female' : 'male';
  }

  static int _readRestSec(SharedPreferences prefs) {
    final stored = prefs.getInt(_restPrefKey);
    if (stored != null && availableRestSeconds.contains(stored)) {
      return stored;
    }
    return 90;
  }

  String get themeModeLabel => switch (themeMode.value) {
    ThemeMode.system => 'System',
    ThemeMode.light => 'Light',
    ThemeMode.dark => 'Dark',
  };

  /// Header switch toggles to the opposite explicit mode (desain.md §2.2).
  void toggleTheme(Brightness currentBrightness) {
    final next = currentBrightness == Brightness.dark
        ? ThemeMode.light
        : ThemeMode.dark;
    setThemeMode(next);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode.value = mode;
    try {
      await _preferences.setString(_themePrefKey, mode.name);
    } catch (_) {}
  }

  Future<void> setAccent(AccentKey key) async {
    accentKey.value = key;
    try {
      await _preferences.setString(_accentPrefKey, key.id);
    } catch (_) {}
  }

  Future<void> setBodyDiagram(String gender) async {
    final normalized = gender == 'female' ? 'female' : 'male';
    bodyDiagram.value = normalized;
    try {
      await _preferences.setString(_bodyPrefKey, normalized);
    } catch (_) {}
  }

  Future<void> setRestSec(int seconds) async {
    if (!availableRestSeconds.contains(seconds)) return;
    restSec.value = seconds;
    try {
      await _preferences.setInt(_restPrefKey, seconds);
    } catch (_) {}
  }
}
