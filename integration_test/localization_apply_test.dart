import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:masterdocumentreader/main.dart';
import 'package:masterdocumentreader/models/app_language.dart';
import 'package:masterdocumentreader/screens/onboarding/language_screen.dart';
import 'package:masterdocumentreader/services/locale_catalog.dart';
import 'package:masterdocumentreader/services/locale_controller.dart';
import 'package:masterdocumentreader/services/theme_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> resetLocaleAndThemeToEnglishDark() async {
    await SharedPreferencesAsync().remove('app_language_code_v1');
    await LocaleController.instance.reloadForTesting();
    await ThemeController.instance.setThemeMode(ThemeMode.dark);
  }

  group('Multilingual system with explicit Apply workflow', () {
    test('Catalog contains every sorted ARB locale and only those locales', () {
      expect(LocaleCatalog.totalSelectorLanguages, 183);
      expect(LocaleCatalog.languages.length, LocaleCatalog.translatedLocales.length);
      expect(
        LocaleCatalog.languages
            .map((language) => language.locale.toLanguageTag())
            .toSet(),
        LocaleCatalog.translatedLocales
            .map((locale) => locale.toLanguageTag())
            .toSet(),
      );
      final names = LocaleCatalog.languages.map((l) => l.displayName).toList();
      final sorted = [...names]
        ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
      expect(names, sorted);

      // Verify accurate ISO 639 codes / BCP-47 tags (not naive .toLowerCase())
      expect(LocaleCatalog.findById('sq')?.displayName, 'Albanian');
      expect(LocaleCatalog.findById('hi')?.bcp47Tag, 'hi');
      expect(LocaleCatalog.findById('gu')?.bcp47Tag, 'gu');
      expect(LocaleCatalog.findById('zh')?.iso639Code, 'zh');
      expect(LocaleCatalog.findById('en')?.translationStatus,
          TranslationStatus.complete);
      expect(LocaleCatalog.findById('hi')?.translationStatus,
          TranslationStatus.complete);
      expect(LocaleCatalog.findById('gu')?.translationStatus,
          TranslationStatus.complete);
      expect(
        LocaleCatalog.findById('ay')?.translationStatus,
        TranslationStatus.partial,
      );
      expect(LocaleCatalog.translatedLocales, contains(const Locale('ay')));
      expect(LocaleCatalog.findById('zh')?.translationStatus,
          TranslationStatus.complete);
      expect(LocaleCatalog.findById('zh')?.locale, const Locale('zh'));
      expect(LocaleCatalog.languages.any((language) => language.id == 'system'),
          isFalse);
      expect(LocaleCatalog.findById('zu')?.translationStatus,
          TranslationStatus.awaitingTranslation);

      expect(LocaleCatalog.completeTranslationCount, 29);
      expect(LocaleCatalog.partialTranslationCount, 1);
      expect(LocaleCatalog.awaitingTranslationCount, 153);
    });

    testWidgets(
      'Scenarios 1-12: Select without apply, explicit Apply to Hindi, persist restart, Back discards, Search, Themes, English fallback',
      (tester) async {
        await resetLocaleAndThemeToEnglishDark();

        await tester.pumpWidget(
          const MasterDocumentReaderApp(hasCompletedOnboarding: true),
        );
        await tester.pumpAndSettle();

        // Scenario 1: Open Settings -> verify English is applied.
        await tester.tap(find.text('Settings'));
        await tester.pumpAndSettle();
        expect(find.text('App Language'), findsOneWidget);
        expect(find.text('English'), findsOneWidget);

        // Open Settings -> Language.
        await tester.tap(find.text('App Language'));
        await tester.pumpAndSettle();

        // Verify Apply is initially disabled when applied language is selected.
        final applyFinder = find.byKey(const ValueKey('language_apply_button'));
        expect(applyFinder, findsOneWidget);
        expect(
          tester.widget<FilledButton>(applyFinder).onPressed,
          isNull,
        );

        // Scenario 2 & 3: Search and select Hindi without tapping Apply.
        final searchField = find.byKey(const ValueKey('language_search_field'));
        await tester.enterText(searchField, 'Hindi');
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('language_item_hi')), findsOneWidget);

        await tester.tap(find.byKey(const ValueKey('language_item_hi')));
        await tester.pumpAndSettle();

        // Scenario 4: Verify app UI has NOT changed before Apply and Apply is now enabled.
        expect(LocaleController.instance.appliedLanguage.id, 'en');
        expect(find.text('Language'), findsOneWidget);
        expect(find.text('भाषा'), findsNothing);
        expect(
          tester.widget<FilledButton>(applyFinder).onPressed,
          isNotNull,
        );

        // Scenario 5: Tap Apply -> verify UI immediately updates to Hindi!
        await tester.tap(applyFinder);
        await tester.pumpAndSettle();

        expect(LocaleController.instance.appliedLanguage.id, 'hi');
        expect(find.text('सेटिंग्स'), findsWidgets);
        expect(find.text('ऐप की भाषा'), findsOneWidget);
        expect(find.text('Hindi (हिन्दी)'), findsOneWidget);

        // Verify Dashboard renders Hindi when switching to All Files tab.
        await tester.tap(find.text('सभी फ़ाइलें').last);
        await tester.pumpAndSettle();
        expect(find.text('टूल्स'), findsOneWidget);
        expect(find.text('PDF बनाएँ'), findsOneWidget);

        // Scenario 6: Simulate full app restart & reload from SharedPreferencesAsync.
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
        await LocaleController.instance.reloadForTesting();
        expect(LocaleController.instance.appliedLanguage.id, 'hi');

        await tester.pumpWidget(
          const MasterDocumentReaderApp(hasCompletedOnboarding: true),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('सेटिंग्स'));
        await tester.pumpAndSettle();
        expect(find.text('ऐप की भाषा'), findsOneWidget);
        expect(find.text('Hindi (हिन्दी)'), findsOneWidget);

        // Scenario 7 & 8: Open Language, select Gujarati, press Back WITHOUT Apply -> remains Hindi!
        await tester.tap(find.text('ऐप की भाषा'));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const ValueKey('language_search_field')),
          'Gujarati',
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('language_item_gu')));
        await tester.pumpAndSettle();

        // Still in Hindi before Apply.
        expect(LocaleController.instance.appliedLanguage.id, 'hi');
        expect(find.text('भाषा'), findsOneWidget);

        // Press Back without Apply.
        await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
        await tester.pumpAndSettle();
        expect(LocaleController.instance.appliedLanguage.id, 'hi');
        expect(find.text('Hindi (हिन्दी)'), findsOneWidget);
        expect(find.text('Gujarati (ગુજરાતી)'), findsNothing);

        // Scenario 9: Search filtering check across catalog (Japanese & Swahili).
        await tester.tap(find.text('ऐप की भाषा'));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const ValueKey('language_search_field')),
          'Japan',
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('language_item_ja')), findsOneWidget);

        await tester.enterText(
          find.byKey(const ValueKey('language_search_field')),
          'Swah',
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('language_item_sw')), findsOneWidget);

        // Scenario 10 & 11: Dark Mode and Light Mode verification on LanguageScreen.
        await ThemeController.instance.setThemeMode(ThemeMode.light);
        await tester.pumpAndSettle();
        expect(find.byType(LanguageScreen), findsOneWidget);
        await ThemeController.instance.setThemeMode(ThemeMode.dark);
        await tester.pumpAndSettle();

        // Scenario 12: Switch to complete Gujarati -> Apply -> verify full Gujarati tools!
        await tester.enterText(
          find.byKey(const ValueKey('language_search_field')),
          'Gujarati',
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('language_item_gu')));
        await tester.pumpAndSettle();
        await tester.tap(applyFinder);
        await tester.pumpAndSettle();

        expect(LocaleController.instance.appliedLanguage.id, 'gu');
        expect(find.text('સેટિંગ્સ'), findsWidgets);
        expect(find.text('એપની ભાષા'), findsOneWidget);

        // Go to Dashboard: all Gujarati tool labels render properly.
        await tester.tap(find.text('બધી ફાઇલો').last);
        await tester.pumpAndSettle();
        expect(find.text('ટૂલ્સ'), findsOneWidget);
        expect(find.text('PDF બનાવો'), findsOneWidget);
        expect(find.text('ટેક્સ્ટ સંપાદિત કરો'), findsOneWidget);

        // Clean up back to English default at end of test.
        await resetLocaleAndThemeToEnglishDark();
      },
    );
  });
}
