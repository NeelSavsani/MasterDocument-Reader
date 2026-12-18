import 'dart:ui';

import '../models/app_language.dart';

/// Centralized catalog of all supported selector languages and their metadata.
///
/// Contains all 183 ISO 639-1 languages from MDR's language list (sorted
/// alphabetically by display name), plus System Default (`Default`) = 184
/// selector entries total.
class LocaleCatalog {
  LocaleCatalog._();

  static const String systemDefaultId = 'system';
  static const String defaultFallbackId = 'en';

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

  /// All 184 languages sorted alphabetically by [AppLanguage.displayName].
  static final List<AppLanguage> languages = _buildSortedLanguages();

  /// Lookup table indexed by canonical id / BCP-47 tag and ISO 639 code.
  static final Map<String, AppLanguage> _byId = {
    systemDefaultId: systemDefault,
    for (final lang in languages) lang.id.toLowerCase(): lang,
    for (final lang in languages) lang.iso639Code.toLowerCase(): lang,
    for (final lang in languages) lang.bcp47Tag.toLowerCase(): lang,
    for (final lang in languages) lang.displayName.toLowerCase(): lang,
  };

  /// Locales that actually have ARB translations and can be passed safely to
  /// [MaterialApp.supportedLocales] / [AppLocalizations.delegate].
  static final List<Locale> translatedLocales = [
    const Locale('en'),
    ...languages
        .where((lang) => lang.hasTranslations && lang.id != 'en')
        .map((lang) => lang.locale),
  ];

  static AppLanguage? findById(String? id) {
    if (id == null || id.trim().isEmpty) return null;
    final normalized = id.trim().toLowerCase().replaceAll('_', '-');
    return _byId[normalized] ?? _byId[normalized.split('-').first];
  }

  /// Resolves an arbitrary device [Locale] to one of [translatedLocales], or
  /// falls back to English.
  static Locale resolveEffectiveUiLocale(
    AppLanguage language, {
    Locale? deviceLocale,
  }) {
    if (language.isSystemDefault) {
      if (deviceLocale != null) {
        final match = findById(deviceLocale.toLanguageTag()) ??
            findById(deviceLocale.languageCode);
        if (match != null && match.hasTranslations) {
          return match.locale;
        }
      }
      return const Locale('en');
    }
    return language.hasTranslations ? language.locale : const Locale('en');
  }

  static int get totalSelectorLanguages => languages.length;

  static int get completeTranslationCount => languages
      .where((l) => l.translationStatus == TranslationStatus.complete)
      .length;

  static int get partialTranslationCount => languages
      .where((l) => l.translationStatus == TranslationStatus.partial)
      .length;

  static int get awaitingTranslationCount => languages
      .where(
        (l) => l.translationStatus == TranslationStatus.awaitingTranslation,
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
      locale: Locale(iso639),
      translationStatus: status,
    );
  }

  static List<AppLanguage> _buildSortedLanguages() {
    final list = <AppLanguage>[
      _entry('Abkhazian', 'Аҧсуа', 'ab'),
      _entry('Afar', 'Afaraf', 'aa'),
      _entry('Afrikaans', 'Afrikaans', 'af'),
      _entry('Akan', 'Akan', 'ak'),
      _entry('Albanian', 'Shqip', 'sq'),
      _entry('Amharic', 'አማርኛ', 'am'),
      _entry('Arabic', 'العربية', 'ar', TranslationStatus.partial),
      _entry('Aragonese', 'Aragonés', 'an'),
      _entry('Armenian', 'Հայերեն', 'hy'),
      _entry('Assamese', 'অসমীয়া', 'as'),
      _entry('Avaric', 'Авар', 'av'),
      _entry('Avestan', 'Avesta', 'ae'),
      _entry('Aymara', 'Aymar aru', 'ay'),
      _entry('Azerbaijani', 'Azərbaycan', 'az'),
      _entry('Bambara', 'Bamanankan', 'bm'),
      _entry('Bashkir', 'Башҡорт', 'ba'),
      _entry('Basque', 'Euskara', 'eu'),
      _entry('Belarusian', 'Беларуская', 'be'),
      _entry('Bengali', 'বাংলা', 'bn'),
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
      _entry('Chinese', '中文', 'zh', TranslationStatus.awaitingTranslation, 'zh-Hans'),
      _entry('Church Slavic', 'Словѣньскъ', 'cu'),
      _entry('Chuvash', 'Чӑваш', 'cv'),
      _entry('Cornish', 'Kernewek', 'kw'),
      _entry('Corsican', 'Corsu', 'co'),
      _entry('Cree', 'ᓀᐦᐃᔭᐍᐏᐣ', 'cr'),
      _entry('Croatian', 'Hrvatski', 'hr'),
      _entry('Czech', 'Čeština', 'cs'),
      _entry('Danish', 'Dansk', 'da'),
      _entry('Divehi', 'ދިވެހި', 'dv'),
      _entry('Dutch', 'Nederlands', 'nl'),
      _entry('Dzongkha', 'རྫོང་ཁ', 'dz'),
      _entry('English', 'English', 'en', TranslationStatus.complete),
      _entry('Esperanto', 'Esperanto', 'eo'),
      _entry('Estonian', 'Eesti', 'et'),
      _entry('Ewe', 'Eʋegbe', 'ee'),
      _entry('Faroese', 'Føroyskt', 'fo'),
      _entry('Fijian', 'Vosa Vakaviti', 'fj'),
      _entry('Finnish', 'Suomi', 'fi'),
      _entry('French', 'Français', 'fr', TranslationStatus.partial),
      _entry('Fulah', 'Fulfulde', 'ff'),
      _entry('Gaelic', 'Gàidhlig', 'gd'),
      _entry('Galician', 'Galego', 'gl'),
      _entry('Ganda', 'Luganda', 'lg'),
      _entry('Georgian', 'ქართული', 'ka'),
      _entry('German', 'Deutsch', 'de', TranslationStatus.partial),
      _entry('Greek', 'Ελληνικά', 'el'),
      _entry('Guarani', "Avañe'ẽ", 'gn'),
      _entry('Gujarati', 'ગુજરાતી', 'gu', TranslationStatus.partial),
      _entry('Haitian', 'Kreyòl ayisyen', 'ht'),
      _entry('Hausa', 'Hausa', 'ha'),
      _entry('Hebrew', 'עברית', 'he'),
      _entry('Herero', 'Otjiherero', 'hz'),
      _entry('Hindi', 'हिन्दी', 'hi', TranslationStatus.complete),
      _entry('Hiri Motu', 'Hiri Motu', 'ho'),
      _entry('Hungarian', 'Magyar', 'hu'),
      _entry('Icelandic', 'Íslenska', 'is'),
      _entry('Ido', 'Ido', 'io'),
      _entry('Igbo', 'Asụsụ Igbo', 'ig'),
      _entry('Indonesian', 'Bahasa Indonesia', 'id'),
      _entry('Interlingua', 'Interlingua', 'ia'),
      _entry('Interlingue', 'Interlingue', 'ie'),
      _entry('Inuktitut', 'ᐃᓄᒃᑎᑐᑦ', 'iu'),
      _entry('Inupiaq', 'Iñupiaq', 'ik'),
      _entry('Irish', 'Gaeilge', 'ga'),
      _entry('Italian', 'Italiano', 'it'),
      _entry('Japanese', '日本語', 'ja'),
      _entry('Javanese', 'Basa Jawa', 'jv'),
      _entry('Kalaallisut', 'Kalaallisut', 'kl'),
      _entry('Kannada', 'ಕನ್ನಡ', 'kn'),
      _entry('Kanuri', 'Kanuri', 'kr'),
      _entry('Kashmiri', 'कॉशुर / كٲشُر', 'ks'),
      _entry('Kazakh', 'Қазақ тілі', 'kk'),
      _entry('Kikuyu', 'Gĩkũyũ', 'ki'),
      _entry('Kinyarwanda', 'Ikinyarwanda', 'rw'),
      _entry('Kirghiz', 'Кыргызча', 'ky'),
      _entry('Komi', 'Коми', 'kv'),
      _entry('Kongo', 'Kikongo', 'kg'),
      _entry('Korean', '한국어', 'ko'),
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
      _entry('Malayalam', 'മലയാളം', 'ml'),
      _entry('Maltese', 'Malti', 'mt'),
      _entry('Manx', 'Gaelg', 'gv'),
      _entry('Maori', 'Te Reo Māori', 'mi'),
      _entry('Marathi', 'मराठी', 'mr'),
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
      _entry('Polish', 'Polski', 'pl'),
      _entry('Portuguese', 'Português', 'pt', TranslationStatus.partial),
      _entry('Punjabi', 'ਪੰਜਾਬੀ', 'pa'),
      _entry('Quechua', 'Runa Simi', 'qu'),
      _entry('Romanian', 'Română', 'ro'),
      _entry('Romansh', 'Rumantsch', 'rm'),
      _entry('Rundi', 'Kirundi', 'rn'),
      _entry('Russian', 'Русский', 'ru'),
      _entry('Samoan', 'Gagana Sāmoa', 'sm'),
      _entry('Sango', 'Sängö', 'sg'),
      _entry('Sanskrit', 'संस्कृतम्', 'sa'),
      _entry('Sardinian', 'Sardu', 'sc'),
      _entry('Serbian', 'Српски', 'sr'),
      _entry('Shona', 'chiShona', 'sn'),
      _entry('Sichuan Yi', 'ꆈꌠ꒿', 'ii'),
      _entry('Sindhi', 'سنڌي', 'sd'),
      _entry('Sinhala', 'සිංහල', 'si'),
      _entry('Slovak', 'Slovenčina', 'sk'),
      _entry('Slovenian', 'Slovenščina', 'sl'),
      _entry('Somali', 'Soomaali', 'so'),
      _entry('South Ndebele', 'isiNdebele', 'nr'),
      _entry('Southern Sotho', 'Sesotho', 'st'),
      _entry('Spanish', 'Español', 'es', TranslationStatus.partial),
      _entry('Sundanese', 'Basa Sunda', 'su'),
      _entry('Swahili', 'Kiswahili', 'sw'),
      _entry('Swati', 'SiSwati', 'ss'),
      _entry('Swedish', 'Svenska', 'sv'),
      _entry('Tagalog', 'Tagalog', 'tl'),
      _entry('Tahitian', 'Reo Tahiti', 'ty'),
      _entry('Tajik', 'Тоҷикӣ', 'tg'),
      _entry('Tamil', 'தமிழ்', 'ta'),
      _entry('Tatar', 'Татарча', 'tt'),
      _entry('Telugu', 'తెలుగు', 'te'),
      _entry('Thai', 'ไทย', 'th'),
      _entry('Tibetan', 'བོད་ཡིག', 'bo'),
      _entry('Tigrinya', 'ትግርኛ', 'ti'),
      _entry('Tonga', 'Lea faka-Tonga', 'to'),
      _entry('Tsonga', 'Xitsonga', 'ts'),
      _entry('Tswana', 'Setswana', 'tn'),
      _entry('Turkish', 'Türkçe', 'tr'),
      _entry('Turkmen', 'Türkmençe', 'tk'),
      _entry('Twi', 'Twi', 'tw'),
      _entry('Uighur', 'ئۇيغۇرچە', 'ug'),
      _entry('Ukrainian', 'Українська', 'uk'),
      _entry('Urdu', 'اردو', 'ur'),
      _entry('Uzbek', 'Oʻzbek', 'uz'),
      _entry('Venda', 'Tshivenḓa', 've'),
      _entry('Vietnamese', 'Tiếng Việt', 'vi'),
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
      (a, b) => a.displayName.toLowerCase().compareTo(
            b.displayName.toLowerCase(),
          ),
    );
    return List.unmodifiable(list);
  }
}
