import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';
import 'game_providers.dart';

class SpeechRateNotifier extends StateNotifier<double> {
  final SharedPreferences _prefs;
  static const String _key = AppConstants.prefKeySpeechRate;

  SpeechRateNotifier(this._prefs) : super(_prefs.getDouble(_key) ?? 1.0);

  Future<void> setRate(double rate) async {
    state = rate;
    await _prefs.setDouble(_key, rate);
  }
}

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  final SharedPreferences _prefs;
  static const String _key = AppConstants.prefKeyDarkMode;

  ThemeModeNotifier(this._prefs) : super(_loadFromPrefs(_prefs));

  static ThemeMode _loadFromPrefs(SharedPreferences prefs) {
    final val = prefs.getString(_key);
    switch (val) {
      case 'dark':
        return ThemeMode.dark;
      case 'light':
        return ThemeMode.light;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    String val;
    switch (mode) {
      case ThemeMode.dark:
        val = 'dark';
        break;
      case ThemeMode.light:
        val = 'light';
        break;
      default:
        val = 'system';
        break;
    }
    await _prefs.setString(_key, val);
  }
}

class AutoAdvanceDelayNotifier extends StateNotifier<int> {
  final SharedPreferences _prefs;
  static const String _key = AppConstants.prefKeyAutoAdvanceSeconds;

  AutoAdvanceDelayNotifier(this._prefs)
      : super(_prefs.getInt(_key) ?? AppConstants.defaultFeedbackTimerSeconds);

  Future<void> setDelay(int seconds) async {
    state = seconds;
    await _prefs.setInt(_key, seconds);
  }
}

class BooleanSettingNotifier extends StateNotifier<bool> {
  final SharedPreferences _prefs;
  final String _key;

  BooleanSettingNotifier(this._prefs, this._key, {bool defaultValue = true})
      : super(_prefs.getBool(_key) ?? defaultValue);

  Future<void> toggle() async {
    state = !state;
    await _prefs.setBool(_key, state);
  }

  Future<void> setVal(bool val) async {
    state = val;
    await _prefs.setBool(_key, val);
  }
}

final speechRateSettingProvider =
    StateNotifierProvider<SpeechRateNotifier, double>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return SpeechRateNotifier(prefs);
});

final themeModeSettingProvider =
    StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return ThemeModeNotifier(prefs);
});

final autoAdvanceDelaySettingProvider =
    StateNotifierProvider<AutoAdvanceDelayNotifier, int>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return AutoAdvanceDelayNotifier(prefs);
});

final sfxEnabledSettingProvider =
    StateNotifierProvider<BooleanSettingNotifier, bool>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return BooleanSettingNotifier(prefs, 'setting_sfx_enabled', defaultValue: true);
});

final hapticEnabledSettingProvider =
    StateNotifierProvider<BooleanSettingNotifier, bool>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return BooleanSettingNotifier(prefs, 'setting_haptic_enabled', defaultValue: true);
});
