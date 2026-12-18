import 'dart:ui';

/// Honest translation availability status for a language in the catalog.
enum TranslationStatus {
  /// Full application UI translation catalog is available.
  complete,

  /// Core screens are translated; remaining strings fall back to English.
  partial,

  /// Not yet translated; falls back to English while preserving the user's choice.
  awaitingTranslation,
}

/// Centralized metadata for a language shown in the language selector.
class AppLanguage {
  const AppLanguage({
    required this.id,
    required this.displayName,
    required this.nativeName,
    required this.iso639Code,
    required this.bcp47Tag,
    required this.locale,
    required this.translationStatus,
    this.isSystemDefault = false,
  });

  /// Stable identifier persisted in SharedPreferences (BCP-47 tag or 'system').
  final String id;

  /// English display name (matches MDR's alphabetical catalog).
  final String displayName;

  /// Native language name in its native script where available.
  final String nativeName;

  /// ISO 639-1 or ISO 639-2 code.
  final String iso639Code;

  /// Valid BCP-47 tag (including script/region subtags where applicable).
  final String bcp47Tag;

  /// Parsed [Locale] representing this language (for System Default, `Locale('en')` is fallback).
  final Locale locale;

  /// Honest status describing translation coverage.
  final TranslationStatus translationStatus;

  /// True for the System Default option if included.
  final bool isSystemDefault;

  /// Whether this language has at least partial translated resources in `lib/l10n/`.
  bool get hasTranslations =>
      translationStatus != TranslationStatus.awaitingTranslation;
}
