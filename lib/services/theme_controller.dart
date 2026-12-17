import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists and broadcasts the user's selected [ThemeMode] across the app.
class ThemeController extends ValueNotifier<ThemeMode> {
  ThemeController._() : super(ThemeMode.dark);

  static final ThemeController instance = ThemeController._();

  static const String _storageKey = 'app_theme_mode_v1';

  /// Loads the persisted [ThemeMode] before the first frame renders.
  Future<void> load() async {
    try {
      final prefs = SharedPreferencesAsync();
      final saved = await prefs.getString(_storageKey);
      final parsed = _parseThemeMode(saved);
      if (value != parsed) {
        value = parsed;
      }
    } catch (error) {
      debugPrint('Could not load theme preference: $error');
    }
  }

  /// Updates the active [ThemeMode] immediately and persists it locally.
  Future<void> setThemeMode(ThemeMode mode) async {
    if (value != mode) {
      value = mode;
    }
    try {
      final prefs = SharedPreferencesAsync();
      await prefs.setString(_storageKey, mode.name);
    } catch (error) {
      debugPrint('Could not save theme preference: $error');
    }
  }

  /// Human-readable label shown in Settings.
  static String labelFor(ThemeMode mode) => switch (mode) {
    ThemeMode.system => 'System Default',
    ThemeMode.light => 'Light',
    ThemeMode.dark => 'Dark',
  };

  static ThemeMode _parseThemeMode(String? raw) => switch (raw) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    'system' => ThemeMode.system,
    _ => ThemeMode.dark,
  };
}
