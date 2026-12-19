import 'dart:ui';

import '../l10n/app_localizations.dart';
import '../models/app_language.dart';

/// Centralized catalog of all supported selector languages and their metadata.
///
/// Language availability and locale identifiers come from the locales
/// generated from `lib/arbs`. Curated metadata supplies readable language
/// names; it does not decide which languages are available.
class LocaleCatalog {
  LocaleCatalog._();

  static const String systemDefaultId = 'system';
  static const String defaultFallbackId = 'en';
  static const Set<String> _selectorLocaleIds = {
    'ar',
    'en',
    'fr',
    'de',
    'gu',
    'hi',
    'id',
    'it',
    'ja',
    'ko',
    'pt',
    'es',
    'ur',
    'vi',
  };

  /// System Default pseudo-entry (resolves against device locale with English
  /// fallback for untranslated locales).
  static const AppLanguage systemDefault = AppLanguage(
    id: systemDefaultId,
    displayName: 'Default',
    nativeName: 'System Default',
    iso639Code: 'und',
    bcp47Tag: 'und',
    locale: Locale('en'),
    translationStatus: TranslationStatus.complete,
    isSystemDefault: true,
  );

  /// Languages with generated ARB resources, sorted by display name.
  static final List<AppLanguage> _languageMetadata = _buildLanguageMetadata();
  static final List<AppLanguage> languages = _buildAvailableLanguages();

  /// Lookup table indexed by canonical id / BCP-47 tag and ISO 639 code.
  static final Map<String, AppLanguage> _byId = _buildLanguageLookup();

  static Map<String, AppLanguage> _buildLanguageLookup() {
    final lookup = <String, AppLanguage>{};
    for (final language in languages) {
      lookup[language.id.toLowerCase()] = language;
      lookup[language.bcp47Tag.toLowerCase()] = language;
    }
    for (final language in languages) {
      lookup.putIfAbsent(language.iso639Code.toLowerCase(), () => language);
      lookup.putIfAbsent(language.displayName.toLowerCase(), () => language);
    }
    return Map.unmodifiable(lookup);
  }

  /// Locales generated from the ARB resources by Flutter's l10n generator.
  /// This prevents the selector metadata from claiming a locale is available
  /// when its generated localization resource is missing.
  static List<Locale> get translatedLocales =>
      AppLocalizations.supportedLocales;

  /// Reports status only when a matching generated localization resource
  /// exists. A missing resource always means English fallback, regardless of
  /// stale status metadata in the language list.
  static TranslationStatus translationStatusFor(AppLanguage language) {
    if (!_hasGeneratedResource(language.locale)) {
      return TranslationStatus.awaitingTranslation;
    }
    return language.translationStatus;
  }

  static bool _hasGeneratedResource(Locale locale) =>
      AppLocalizations.supportedLocales.any(
        (supported) =>
            supported.languageCode == locale.languageCode &&
            (locale.scriptCode == null ||
                supported.scriptCode == locale.scriptCode) &&
            (locale.countryCode == null ||
                supported.countryCode == locale.countryCode),
      );

  static AppLanguage? findById(String? id) {
    final exact = findExactById(id);
    if (exact != null) return exact;
    if (id == null || id.trim().isEmpty) return null;
    final normalized = id.trim().toLowerCase().replaceAll('_', '-');
    return _byId[normalized.split('-').first];
  }

  /// Matches a catalog ID without silently substituting a base-language
  /// resource for a missing script or region variant.
  static AppLanguage? findExactById(String? id) {
    if (id == null || id.trim().isEmpty) return null;
    final normalized = id.trim().toLowerCase().replaceAll('_', '-');
    return _byId[normalized];
  }

  /// Resolves an arbitrary device [Locale] to one of [translatedLocales], or
  /// falls back to English.
  static Locale resolveEffectiveUiLocale(
    AppLanguage language, {
    Locale? deviceLocale,
  }) {
    if (language.isSystemDefault) {
      if (deviceLocale != null) {
        final tag = deviceLocale.toLanguageTag().toLowerCase();
        if (tag.startsWith('zh-hant') ||
            tag.startsWith('zh-tw') ||
            tag.startsWith('zh-hk') ||
            tag.startsWith('zh-mo')) {
          return const Locale.fromSubtags(
            languageCode: 'zh',
            scriptCode: 'Hant',
          );
        }
        if (tag == 'pt-br') {
          return const Locale('pt', 'BR');
        }
        final match = findById(tag) ?? findById(deviceLocale.languageCode);
        if (match != null && _hasGeneratedResource(match.locale)) {
          return match.locale;
        }
      }
      return const Locale('en');
    }
    return _hasGeneratedResource(language.locale)
        ? language.locale
        : const Locale('en');
  }

  static int get totalSelectorLanguages => languages.length;

  static int get completeTranslationCount => languages
      .where((l) => translationStatusFor(l) == TranslationStatus.complete)
      .length;

  static int get partialTranslationCount => languages
      .where((l) => translationStatusFor(l) == TranslationStatus.partial)
      .length;

  static int get awaitingTranslationCount => languages
      .where(
        (l) => translationStatusFor(l) == TranslationStatus.awaitingTranslation,
      )
      .length;

  static AppLanguage _entry(
    String displayName,
    String nativeName,
    String iso639, [
    TranslationStatus status = TranslationStatus.awaitingTranslation,
    String? bcp47,
  ]) {
    final tag = bcp47 ?? iso639;
    return AppLanguage(
      id: tag,
      displayName: displayName,
      nativeName: nativeName,
      iso639Code: iso639,
      bcp47Tag: tag,
      locale: _parseLocaleFromBcp47(tag),
      translationStatus: status,
    );
  }

  static Locale _parseLocaleFromBcp47(String tag) {
    final parts = tag.split('-');
    if (parts.length == 2) {
      final sub = parts[1];
      if (sub.length == 4) {
        return Locale.fromSubtags(languageCode: parts[0], scriptCode: sub);
      }
      return Locale(parts[0], sub);
    }
    if (parts.length >= 3) {
      return Locale.fromSubtags(
        languageCode: parts[0],
        scriptCode: parts[1].length == 4 ? parts[1] : null,
        countryCode: parts[2].length == 2 ? parts[2] : null,
      );
    }
    return Locale(parts[0]);
  }

  static List<AppLanguage> _buildAvailableLanguages() {
    final metadataByCode = {
      for (final language in _languageMetadata)
        language.iso639Code.toLowerCase(): language,
    };
    final result = <AppLanguage>[];
    final seenLocaleIds = <String>{};

    for (final locale in AppLocalizations.supportedLocales) {
      final localeId = locale.toLanguageTag();
      if (!_selectorLocaleIds.contains(localeId.toLowerCase())) continue;
      if (!seenLocaleIds.add(localeId.toLowerCase())) continue;

      final metadata = metadataByCode[locale.languageCode.toLowerCase()];
      final baseName = metadata?.displayName ?? locale.languageCode;
      final variant = _localeVariantName(locale);
      final displayName = variant == null ? baseName : '$baseName ($variant)';

      result.add(
        AppLanguage(
          id: localeId,
          displayName: displayName,
          nativeName: metadata?.nativeName ?? locale.languageCode,
          iso639Code: metadata?.iso639Code ?? locale.languageCode,
          bcp47Tag: localeId,
          locale: locale,
          translationStatus:
              metadata?.translationStatus ??
              TranslationStatus.awaitingTranslation,
        ),
      );
    }

    result.sort(
      (a, b) =>
          a.displayName.toLowerCase().compareTo(b.displayName.toLowerCase()),
    );
    return List.unmodifiable(result);
  }

  static String? _localeVariantName(Locale locale) {
    final script = locale.scriptCode;
    final scriptName = script == null
        ? null
        : switch (script.toLowerCase()) {
            'hans' => 'Simplified',
            'hant' => 'Traditional',
            'latn' => 'Latin',
            'cyrl' => 'Cyrillic',
            'arab' => 'Arabic script',
            'deva' => 'Devanagari',
            _ => '${script[0].toUpperCase()}${script.substring(1)}',
          };
    final region = locale.countryCode?.toUpperCase();
    final regionName = region == null
        ? null
        : switch (region) {
            'BR' => 'Brazil',
            'US' => 'United States',
            'GB' => 'United Kingdom',
            'IN' => 'India',
            'CN' => 'China',
            'TW' => 'Taiwan',
            'HK' => 'Hong Kong',
            'PT' => 'Portugal',
            _ => region,
          };
    final variants = [?scriptName, ?regionName];
    return variants.isEmpty ? null : variants.join(', ');
  }

  static List<AppLanguage> _buildLanguageMetadata() {
    final list = <AppLanguage>[
      _entry('Abkhazian', 'Аҧсуа', 'ab'),
      _entry('Afar', 'Afaraf', 'aa'),
      _entry('Afrikaans', 'Afrikaans', 'af'),
      _entry('Akan', 'Akan', 'ak'),
      _entry('Albanian', 'Shqip', 'sq'),
      _entry('Amharic', 'አማርኛ', 'am'),
      _entry('Arabic', 'العربية', 'ar', TranslationStatus.complete),
      _entry('Aragonese', 'Aragonés', 'an'),
      _entry('Armenian', 'Հայերեն', 'hy'),
      _entry('Assamese', 'অসমীয়া', 'as'),
      _entry('Avaric', 'Авар', 'av'),
      _entry('Avestan', 'Avesta', 'ae'),
      _entry('Aymara', 'Aymar aru', 'ay', TranslationStatus.partial),
      _entry('Azerbaijani', 'Azərbaycan', 'az'),
      _entry('Bambara', 'Bamanankan', 'bm'),
      _entry('Bashkir', 'Башҡорт', 'ba'),
      _entry('Basque', 'Euskara', 'eu'),
      _entry('Belarusian', 'Беларуская', 'be'),
      _entry('Bengali', 'বাংলা', 'bn', TranslationStatus.complete),
      _entry('Bislama', 'Bislama', 'bi'),
      _entry('Bosnian', 'Bosanski', 'bs'),
      _entry('Breton', 'Brezhoneg', 'br'),
      _entry('Bulgarian', 'Български', 'bg'),
      _entry('Burmese', 'မြန်မာဘာသာ', 'my'),
      _entry('Catalan', 'Català', 'ca'),
      _entry('Central Khmer', 'ភាសាខ្មែរ', 'km'),
      _entry('Chamorro', 'Chamoru', 'ch'),
      _entry('Chechen', 'Нохчийн', 'ce'),
      _entry('Chichewa', 'ChiCheŵa', 'ny'),
      _entry('Chinese', '中文', 'zh', TranslationStatus.complete, 'zh-Hans'),
      _entry('Church Slavic', 'Словѣньскъ', 'cu'),
      _entry('Chuvash', 'Чӑваш', 'cv'),
      _entry('Cornish', 'Kernewek', 'kw'),
      _entry('Corsican', 'Corsu', 'co'),
      _entry('Cree', 'ᓀᐦᐃᔭᐍᐏᐣ', 'cr'),
      _entry('Croatian', 'Hrvatski', 'hr'),
      _entry('Czech', 'Čeština', 'cs'),
      _entry('Danish', 'Dansk', 'da', TranslationStatus.complete),
      _entry('Divehi', 'ދިވެހި', 'dv'),
      _entry('Dutch', 'Nederlands', 'nl', TranslationStatus.complete),
      _entry('Dzongkha', 'རྫོང་ཁ', 'dz'),
      _entry('English', 'English', 'en', TranslationStatus.complete),
      _entry('Esperanto', 'Esperanto', 'eo'),
      _entry('Estonian', 'Eesti', 'et'),
      _entry('Ewe', 'Eʋegbe', 'ee'),
      _entry('Faroese', 'Føroyskt', 'fo'),
      _entry('Fijian', 'Vosa Vakaviti', 'fj'),
      _entry('Finnish', 'Suomi', 'fi', TranslationStatus.complete),
      _entry('French', 'Français', 'fr', TranslationStatus.complete),
      _entry('Fulah', 'Fulfulde', 'ff'),
      _entry('Gaelic', 'Gàidhlig', 'gd'),
      _entry('Galician', 'Galego', 'gl'),
      _entry('Ganda', 'Luganda', 'lg'),
      _entry('Georgian', 'ქართული', 'ka'),
      _entry('German', 'Deutsch', 'de', TranslationStatus.complete),
      _entry('Greek', 'Ελληνικά', 'el', TranslationStatus.complete),
      _entry('Guarani', "Avañe'ẽ", 'gn'),
      _entry('Gujarati', 'ગુજરાતી', 'gu', TranslationStatus.complete),
      _entry('Haitian', 'Kreyòl ayisyen', 'ht'),
      _entry('Hausa', 'Hausa', 'ha'),
      _entry('Hebrew', 'עברית', 'he', TranslationStatus.complete),
      _entry('Herero', 'Otjiherero', 'hz'),
      _entry('Hindi', 'हिन्दी', 'hi', TranslationStatus.complete),
      _entry('Hiri Motu', 'Hiri Motu', 'ho'),
      _entry('Hungarian', 'Magyar', 'hu', TranslationStatus.complete),
      _entry('Icelandic', 'Íslenska', 'is'),
      _entry('Ido', 'Ido', 'io'),
      _entry('Igbo', 'Asụsụ Igbo', 'ig'),
      _entry(
        'Indonesian',
        'Bahasa Indonesia',
        'id',
        TranslationStatus.complete,
      ),
      _entry('Interlingua', 'Interlingua', 'ia'),
      _entry('Interlingue', 'Interlingue', 'ie'),
      _entry('Inuktitut', 'ᐃᓄᒃᑎᑐᑦ', 'iu'),
      _entry('Inupiaq', 'Iñupiaq', 'ik'),
      _entry('Irish', 'Gaeilge', 'ga'),
      _entry('Italian', 'Italiano', 'it', TranslationStatus.complete),
      _entry('Japanese', '日本語', 'ja', TranslationStatus.complete),
      _entry('Javanese', 'Basa Jawa', 'jv'),
      _entry('Kalaallisut', 'Kalaallisut', 'kl'),
      _entry('Kannada', 'ಕನ್ನಡ', 'kn', TranslationStatus.complete),
      _entry('Kanuri', 'Kanuri', 'kr'),
      _entry('Kashmiri', 'कॉशुर / كٲشُر', 'ks'),
      _entry('Kazakh', 'Қазақ тілі', 'kk'),
      _entry('Kikuyu', 'Gĩkũyũ', 'ki'),
      _entry('Kinyarwanda', 'Ikinyarwanda', 'rw'),
      _entry('Kirghiz', 'Кыргызча', 'ky'),
      _entry('Komi', 'Коми', 'kv'),
      _entry('Kongo', 'Kikongo', 'kg'),
      _entry('Korean', '한국어', 'ko', TranslationStatus.complete),
      _entry('Kuanyama', 'Kuanyama', 'kj'),
      _entry('Kurdish', 'Kurdî', 'ku'),
      _entry('Lao', 'ລາວ', 'lo'),
      _entry('Latin', 'Latina', 'la'),
      _entry('Latvian', 'Latviešu', 'lv'),
      _entry('Limburgan', 'Limburgs', 'li'),
      _entry('Lingala', 'Lingála', 'ln'),
      _entry('Lithuanian', 'Lietuvių', 'lt'),
      _entry('Luba-Katanga', 'Kiluba', 'lu'),
      _entry('Luxembourgish', 'Lëtzebuergesch', 'lb'),
      _entry('Macedonian', 'Македонски', 'mk'),
      _entry('Malagasy', 'Malagasy', 'mg'),
      _entry('Malay', 'Bahasa Melayu', 'ms'),
      _entry('Malayalam', 'മലയാളം', 'ml', TranslationStatus.complete),
      _entry('Maltese', 'Malti', 'mt'),
      _entry('Manx', 'Gaelg', 'gv'),
      _entry('Maori', 'Te Reo Māori', 'mi'),
      _entry('Marathi', 'मराठी', 'mr', TranslationStatus.complete),
      _entry('Marshallese', 'Kajin M̧ajeļ', 'mh'),
      _entry('Mongolian', 'Монгол', 'mn'),
      _entry('Nauru', 'Ekakairũ Naoero', 'na'),
      _entry('Navajo', 'Diné bizaad', 'nv'),
      _entry('Ndonga', 'Owambo', 'ng'),
      _entry('Nepali', 'नेपाली', 'ne'),
      _entry('North Ndebele', 'isiNdebele', 'nd'),
      _entry('Northern Sami', 'Davvisámegiella', 'se'),
      _entry('Norwegian', 'Norsk', 'no'),
      _entry('Norwegian Bokmål', 'Norsk bokmål', 'nb'),
      _entry('Norwegian Nynorsk', 'Norsk nynorsk', 'nn'),
      _entry('Occitan', 'Occitan', 'oc'),
      _entry('Ojibwa', 'ᐊᓂᔑᓈᐯᒧᐎᓐ', 'oj'),
      _entry('Oriya', 'ଓଡ଼ିଆ', 'or'),
      _entry('Oromo', 'Afaan Oromoo', 'om'),
      _entry('Ossetian', 'Ирон', 'os'),
      _entry('Pali', 'पाऴि', 'pi'),
      _entry('Pashto', 'پښتو', 'ps'),
      _entry('Persian', 'فارسی', 'fa'),
      _entry('Polish', 'Polski', 'pl', TranslationStatus.complete),
      _entry('Portuguese', 'Português', 'pt', TranslationStatus.complete),
      _entry('Punjabi', 'ਪੰਜਾਬੀ', 'pa', TranslationStatus.complete),
      _entry('Quechua', 'Runa Simi', 'qu'),
      _entry('Romanian', 'Română', 'ro', TranslationStatus.complete),
      _entry('Romansh', 'Rumantsch', 'rm'),
      _entry('Rundi', 'Kirundi', 'rn'),
      _entry('Russian', 'Русский', 'ru', TranslationStatus.complete),
      _entry('Samoan', 'Gagana Sāmoa', 'sm'),
      _entry('Sango', 'Sängö', 'sg'),
      _entry('Sanskrit', 'संस्कृतम्', 'sa'),
      _entry('Sardinian', 'Sardu', 'sc'),
      _entry('Serbian', 'Српски', 'sr', TranslationStatus.complete),
      _entry('Shona', 'chiShona', 'sn'),
      _entry('Sichuan Yi', 'ꆈꌠ꒿', 'ii'),
      _entry('Sindhi', 'سنڌي', 'sd'),
      _entry('Sinhala', 'සිංහල', 'si'),
      _entry('Slovak', 'Slovenčina', 'sk'),
      _entry('Slovenian', 'Slovenščina', 'sl'),
      _entry('Somali', 'Soomaali', 'so'),
      _entry('South Ndebele', 'isiNdebele', 'nr'),
      _entry('Southern Sotho', 'Sesotho', 'st'),
      _entry('Spanish', 'Español', 'es', TranslationStatus.complete),
      _entry('Sundanese', 'Basa Sunda', 'su'),
      _entry('Swahili', 'Kiswahili', 'sw'),
      _entry('Swati', 'SiSwati', 'ss'),
      _entry('Swedish', 'Svenska', 'sv', TranslationStatus.complete),
      _entry('Tagalog', 'Tagalog', 'tl'),
      _entry('Tahitian', 'Reo Tahiti', 'ty'),
      _entry('Tajik', 'Тоҷикӣ', 'tg'),
      _entry('Tamil', 'தமிழ்', 'ta', TranslationStatus.complete),
      _entry('Tatar', 'Татарча', 'tt'),
      _entry('Telugu', 'తెలుగు', 'te', TranslationStatus.complete),
      _entry('Thai', 'ไทย', 'th', TranslationStatus.complete),
      _entry('Tibetan', 'བོད་ཡིག', 'bo'),
      _entry('Tigrinya', 'ትግርኛ', 'ti'),
      _entry('Tonga', 'Lea faka-Tonga', 'to'),
      _entry('Tsonga', 'Xitsonga', 'ts'),
      _entry('Tswana', 'Setswana', 'tn'),
      _entry('Turkish', 'Türkçe', 'tr', TranslationStatus.complete),
      _entry('Turkmen', 'Türkmençe', 'tk'),
      _entry('Twi', 'Twi', 'tw'),
      _entry('Uighur', 'ئۇيغۇرچە', 'ug'),
      _entry('Ukrainian', 'Українська', 'uk', TranslationStatus.complete),
      _entry('Urdu', 'اردو', 'ur', TranslationStatus.complete),
      _entry('Uzbek', 'Oʻzbek', 'uz'),
      _entry('Venda', 'Tshivenḓa', 've'),
      _entry('Vietnamese', 'Tiếng Việt', 'vi', TranslationStatus.complete),
      _entry('Volapük', 'Volapük', 'vo'),
      _entry('Walloon', 'Walon', 'wa'),
      _entry('Welsh', 'Cymraeg', 'cy'),
      _entry('Western Frisian', 'Frysk', 'fy'),
      _entry('Wolof', 'Wolof', 'wo'),
      _entry('Xhosa', 'isiXhosa', 'xh'),
      _entry('Yiddish', 'ייִדיש', 'yi'),
      _entry('Yoruba', 'Yorùbá', 'yo'),
      _entry('Zhuang', 'Saɯ cueŋƅ', 'za'),
      _entry('Zulu', 'isiZulu', 'zu'),
    ];
    list.sort(
      (a, b) =>
          a.displayName.toLowerCase().compareTo(b.displayName.toLowerCase()),
    );
    return List.unmodifiable(list);
  }
}
