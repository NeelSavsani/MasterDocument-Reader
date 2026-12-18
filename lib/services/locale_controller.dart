import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_language.dart';
import 'locale_catalog.dart';

/// Single authoritative controller managing the persisted & active application
/// language across Master Document Reader.
///
/// Only [applyLanguage] mutates the active global locale and writes to storage.
/// Temporary selections on the Language screen live purely in widget state
/// until the user taps Apply.
class LocaleController extends ValueNotifier<AppLanguage> {
  LocaleController._()
      : super(LocaleCatalog.findById(LocaleCatalog.defaultFallbackId)!);

  static final LocaleController instance = LocaleController._();

  static const String _storageKey = 'app_language_code_v1';

  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();
  bool _loaded = false;

  /// Currently applied language entry.
  AppLanguage get appliedLanguage => value;

  /// Effective Flutter [Locale] passed to [MaterialApp.locale].
  /// Untranslated catalog languages resolve safely to English (`en`).
  Locale get effectiveUiLocale {
    final deviceLocale = PlatformDispatcher.instance.locale;
    return LocaleCatalog.resolveEffectiveUiLocale(
      value,
      deviceLocale: deviceLocale,
    );
  }

  /// All locales supported by [MaterialApp] / [AppLocalizations].
  List<Locale> get supportedLocales => LocaleCatalog.translatedLocales;

  /// Validates whether an identifier maps to a known language in the catalog.
  bool isSupported(String? id) => LocaleCatalog.findExactById(id) != null;

  /// Loads the persisted language preference on app startup before `runApp`.
  Future<void> load() async {
    if (_loaded) return;
    _loaded = true;
    try {
      final savedId = await _prefs.getString(_storageKey);
      final resolved = LocaleCatalog.findExactById(savedId) ??
          LocaleCatalog.findExactById(LocaleCatalog.defaultFallbackId)!;
      if (resolved.id != value.id) {
        value = resolved;
      }
    } catch (_) {
      value = LocaleCatalog.findExactById(LocaleCatalog.defaultFallbackId)!;
    }
  }

  /// Applies [language] globally across MDR and persists the preference.
  Future<void> applyLanguage(AppLanguage language) async {
    final validated = LocaleCatalog.findExactById(language.id) ??
        LocaleCatalog.findExactById(LocaleCatalog.defaultFallbackId)!;
    final previous = value;
    if (previous.id == validated.id) {
      try {
        await _prefs.setString(_storageKey, validated.id);
      } catch (_) {}
      return;
    }
    value = validated;
    try {
      await _prefs.setString(_storageKey, validated.id);
    } catch (_) {
      // Keep UI consistent even if platform persistence is temporarily unavailable.
    }
  }

  /// Convenience wrapper accepting a catalog id or BCP-47 tag.
  Future<bool> applyLanguageById(String id) async {
    final entry = LocaleCatalog.findExactById(id);
    if (entry == null) return false;
    await applyLanguage(entry);
    return true;
  }

  /// Testing helper: reloads state from storage cleanly.
  @visibleForTesting
  Future<void> reloadForTesting() async {
    _loaded = false;
    value = LocaleCatalog.findExactById(LocaleCatalog.defaultFallbackId)!;
    await load();
  }
}
