import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models/question.dart';
import 'models/user_progress.dart';

/// Persists offline user preferences and learning progress in [SharedPreferences].
class ProgressRepository {
  ProgressRepository({this._preferences});

  static const String localeKey = 'locale';
  static const String soundEnabledKey = 'sound_enabled';
  static const String examVoiceEnabledKey = 'exam_voice_enabled';
  static const String themeModeKey = 'theme_mode';
  static const String userProgressKey = 'user_progress_v1';

  SharedPreferences? _preferences;

  Future<SharedPreferences> _getPreferences() async {
    return _preferences ??= await SharedPreferences.getInstance();
  }

  Future<AppLocale> loadLocale() async {
    try {
      final prefs = await _getPreferences();
      final raw = prefs.get(localeKey);
      return AppLocale.fromCode(raw is String ? raw : null);
    } catch (_) {
      return AppLocale.fr;
    }
  }

  Future<void> saveLocale(AppLocale locale) async {
    final prefs = await _getPreferences();
    await prefs.setString(localeKey, locale.code);
  }

  Future<bool> loadSoundEnabled() async {
    try {
      final prefs = await _getPreferences();
      final raw = prefs.get(soundEnabledKey);
      return raw is bool ? raw : true;
    } catch (_) {
      return true;
    }
  }

  Future<void> saveSoundEnabled(bool enabled) async {
    final prefs = await _getPreferences();
    await prefs.setBool(soundEnabledKey, enabled);
  }

  Future<bool> loadExamVoiceEnabled() async {
    try {
      final prefs = await _getPreferences();
      final raw = prefs.get(examVoiceEnabledKey);
      return raw is bool ? raw : false;
    } catch (_) {
      return false;
    }
  }

  Future<void> saveExamVoiceEnabled(bool enabled) async {
    final prefs = await _getPreferences();
    await prefs.setBool(examVoiceEnabledKey, enabled);
  }

  Future<ThemeMode> loadThemeMode() async {
    try {
      final prefs = await _getPreferences();
      final raw = prefs.get(themeModeKey);
      if (raw is! String) {
        return ThemeMode.system;
      }
      return switch (raw) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };
    } catch (_) {
      return ThemeMode.system;
    }
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    final prefs = await _getPreferences();
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await prefs.setString(themeModeKey, value);
  }

  Future<UserProgress> loadProgress() async {
    try {
      final prefs = await _getPreferences();
      final raw = prefs.get(userProgressKey);
      if (raw is! String || raw.isEmpty) {
        return UserProgress.initial();
      }
      final decoded = jsonDecode(raw);
      if (decoded is! Map) {
        return UserProgress.initial();
      }
      return UserProgress.fromJson(Map<String, dynamic>.from(decoded));
    } catch (_) {
      return UserProgress.initial();
    }
  }

  Future<void> saveProgress(UserProgress progress) async {
    final prefs = await _getPreferences();
    final encoded = jsonEncode(progress.toJson());
    await prefs.setString(userProgressKey, encoded);
  }

  Future<void> clearProgress() async {
    final prefs = await _getPreferences();
    await prefs.remove(userProgressKey);
  }
}
