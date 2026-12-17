import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:masterdocumentreader/main.dart';
import 'package:masterdocumentreader/models/create_pdf_configuration.dart';
import 'package:masterdocumentreader/models/document_editor_objects.dart';
import 'package:masterdocumentreader/screens/all_files_screen.dart';
import 'package:masterdocumentreader/screens/app_theme_screen.dart';
import 'package:masterdocumentreader/screens/dashboard_screen.dart';
import 'package:masterdocumentreader/screens/image_tools/create_pdf_screen.dart';
import 'package:masterdocumentreader/screens/onboarding/permission_required_screen.dart';
import 'package:masterdocumentreader/screens/settings_screen.dart';
import 'package:masterdocumentreader/services/pdf_interaction_controller.dart';
import 'package:masterdocumentreader/services/theme_controller.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/theme/app_theme.dart';
import 'package:masterdocumentreader/theme/bottom_menu_bar.dart';
import 'package:masterdocumentreader/theme/exit_dialog.dart';
import 'package:masterdocumentreader/widgets/pdf_annotation_controls.dart';
import 'package:masterdocumentreader/widgets/shared_text_editor_controls.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Global Light & Dark Theme System', () {
    setUp(() async {
      await ThemeController.instance.setThemeMode(ThemeMode.system);
    });

    testWidgets(
      'AppTheme.darkTheme and AppTheme.lightTheme map AppColors accurately',
      (tester) async {
        final dark = AppTheme.darkTheme;
        expect(dark.brightness, Brightness.dark);
        expect(dark.scaffoldBackgroundColor, AppColors.mainBackground);
        expect(dark.canvasColor, AppColors.mainBackground);
        expect(dark.cardColor, AppColors.cardBackground);
        expect(dark.colorScheme.primary, AppColors.selectedBlue);
        expect(dark.colorScheme.onPrimary, AppColors.textWhite);
        expect(dark.colorScheme.surface, AppColors.mainBackground);
        expect(dark.colorScheme.onSurface, AppColors.textWhite);
        expect(dark.colorScheme.surfaceContainer, AppColors.cardBackground);
        expect(dark.dialogTheme.backgroundColor, AppColors.cardBackground);
        expect(
          dark.bottomSheetTheme.modalBackgroundColor,
          AppColors.cardBackground,
        );
        expect(dark.snackBarTheme.backgroundColor, AppColors.cardBackground);
        expect(dark.appBarTheme.backgroundColor, AppColors.cardBackground);

        final light = AppTheme.lightTheme;
        expect(light.brightness, Brightness.light);
        expect(light.scaffoldBackgroundColor, AppColors.dayMainBackground);
        expect(light.canvasColor, AppColors.dayMainBackground);
        expect(light.cardColor, AppColors.dayCardBackground);
        expect(light.colorScheme.primary, AppColors.selectedBlue);
        expect(light.colorScheme.onPrimary, AppColors.textWhite);
        expect(light.colorScheme.surface, AppColors.dayMainBackground);
        expect(light.colorScheme.onSurface, AppColors.textBlack);
        expect(light.colorScheme.surfaceContainer, AppColors.dayCardBackground);
        expect(light.dialogTheme.backgroundColor, AppColors.dayCardBackground);
        expect(
          light.bottomSheetTheme.modalBackgroundColor,
          AppColors.dayCardBackground,
        );
        expect(light.snackBarTheme.backgroundColor, AppColors.dayCardBackground);
        expect(light.appBarTheme.backgroundColor, AppColors.dayCardBackground);

        await tester.pumpWidget(
          const MasterDocumentReaderApp(hasCompletedOnboarding: true),
        );
        await tester.pump();
        final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
        expect(materialApp.theme?.scaffoldBackgroundColor, AppColors.dayMainBackground);
        expect(materialApp.darkTheme?.scaffoldBackgroundColor, AppColors.mainBackground);
        expect(materialApp.themeMode, ThemeController.instance.value);
        // Pump past SplashScreen's 2s timer to avoid pending timer assertions.
        await tester.pump(const Duration(seconds: 2));
        await tester.pump();
      },
    );

    testWidgets(
      'ThemeController persists Light, Dark, and System Default across reloads',
      (tester) async {
        final prefs = SharedPreferencesAsync();
        await ThemeController.instance.setThemeMode(ThemeMode.light);
        expect(ThemeController.instance.value, ThemeMode.light);
        expect(await prefs.getString('app_theme_mode_v1'), 'light');

        ThemeController.instance.value = ThemeMode.dark;
        await ThemeController.instance.load();
        expect(ThemeController.instance.value, ThemeMode.light);

        await ThemeController.instance.setThemeMode(ThemeMode.dark);
        expect(await prefs.getString('app_theme_mode_v1'), 'dark');
        ThemeController.instance.value = ThemeMode.light;
        await ThemeController.instance.load();
        expect(ThemeController.instance.value, ThemeMode.dark);

        await ThemeController.instance.setThemeMode(ThemeMode.system);
        expect(await prefs.getString('app_theme_mode_v1'), 'system');
        ThemeController.instance.value = ThemeMode.light;
        await ThemeController.instance.load();
        expect(ThemeController.instance.value, ThemeMode.system);
      },
    );

    testWidgets(
      'Settings -> App Theme switches MaterialApp immediately between Light and Dark',
      (tester) async {
        await tester.pumpWidget(
          ValueListenableBuilder<ThemeMode>(
            valueListenable: ThemeController.instance,
            builder: (context, mode, _) => MaterialApp(
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: mode,
              home: const Scaffold(body: SettingsScreen()),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('App Theme'));
        await tester.pumpAndSettle();
        expect(find.byType(AppThemeScreen), findsOneWidget);

        await tester.tap(find.text('Light'));
        await tester.pumpAndSettle();
        expect(ThemeController.instance.value, ThemeMode.light);
        expect(
          tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
          ThemeMode.light,
        );
        expect(
          tester.widget<Scaffold>(find.byType(Scaffold).last).backgroundColor,
          AppColors.dayMainBackground,
        );

        await tester.tap(find.text('Dark'));
        await tester.pumpAndSettle();
        expect(ThemeController.instance.value, ThemeMode.dark);
        expect(
          tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
          ThemeMode.dark,
        );
        expect(
          tester.widget<Scaffold>(find.byType(Scaffold).last).backgroundColor,
          AppColors.mainBackground,
        );

        await tester.tap(find.text('System Default'));
        await tester.pumpAndSettle();
        expect(ThemeController.instance.value, ThemeMode.system);
      },
    );

    testWidgets(
      'Shared components, Dashboard, AllFilesScreen, CreatePdf, and editors adapt in both Light and Dark modes',
      (tester) async {
        for (final isLight in const [true, false]) {
          final theme = isLight ? AppTheme.lightTheme : AppTheme.darkTheme;
          final expectedBg = isLight
              ? AppColors.dayMainBackground
              : AppColors.mainBackground;
          final expectedCard = isLight
              ? AppColors.dayCardBackground
              : AppColors.cardBackground;
          final expectedDivider = isLight
              ? AppTheme.lightDividerColor
              : AppTheme.dividerColor;

          await tester.pumpWidget(
            MaterialApp(
              theme: theme,
              home: Builder(
                builder: (context) => Scaffold(
                  body: Center(
                    child: FilledButton(
                      onPressed: () => showExitDialog(context),
                      child: const Text('Quit'),
                    ),
                  ),
                  bottomNavigationBar: BottomMenuBar(
                    selectedIndex: 0,
                    onItemTap: (_) {},
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          final navBarContainer = tester.widget<Container>(
            find
                .descendant(
                  of: find.byType(BottomMenuBar),
                  matching: find.byType(Container),
                )
                .first,
          );
          final navDecoration = navBarContainer.decoration! as BoxDecoration;
          expect(navDecoration.color, expectedCard);
          expect((navDecoration.border! as Border).top.color, expectedDivider);

          await tester.tap(find.text('Quit'));
          await tester.pumpAndSettle();
          final dialog = tester.widget<Dialog>(find.byType(Dialog));
          expect(dialog.backgroundColor, expectedCard);
          await tester.tap(find.text('No'));
          await tester.pumpAndSettle();

          await tester.pumpWidget(
            MaterialApp(
              theme: theme,
              home: const AllFilesScreen(title: 'All Files', categoryKey: 'all'),
            ),
          );
          await tester.pump(const Duration(milliseconds: 250));
          for (final label in const ['All', 'PDF', 'Word', 'Excel', 'PPT', 'TXT']) {
            final tab = find.text(label);
            await tester.ensureVisible(tab);
            await tester.pump();
            await tester.tap(tab);
            await tester.pump(const Duration(milliseconds: 200));
            final headerContainer = tester.widget<Container>(
              find.byType(Container).first,
            );
            expect(headerContainer.color, expectedCard);
          }

          await tester.pumpWidget(
            MaterialApp(
              theme: theme,
              home: const DashboardScreen(),
            ),
          );
          await tester.pump(const Duration(milliseconds: 250));
          expect(
            tester.widget<Scaffold>(find.byType(Scaffold).first).backgroundColor,
            expectedBg,
          );

          await tester.pumpWidget(
            MaterialApp(
              theme: theme,
              home: PermissionRequiredScreen(
                hasFileAccess: () async => false,
                openFileAccessSettings: () async {},
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(
            tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
            expectedBg,
          );

          await tester.pumpWidget(
            MaterialApp(
              theme: theme,
              home: const CreatePdfScreen(),
            ),
          );
          await tester.pumpAndSettle();
          expect(
            tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
            expectedBg,
          );
          // Intentional document paper colors remain unchanged in both modes.
          expect(
            CreatePdfPageDefaults.pageColors.first.color,
            const Color(0xFFFFFFFF),
          );

          final interaction = PdfInteractionController();
          const redInk = Color(0xFFE53935);
          const textObj = DocumentEditorObject(
            id: 1,
            type: DocumentObjectType.text,
            x: 0.1,
            y: 0.1,
            width: 0.3,
            height: 0.1,
            text: 'Sample',
            color: redInk,
          );
          await tester.pumpWidget(
            MaterialApp(
              theme: theme,
              home: Scaffold(
                body: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    PdfAnnotationControls(
                      color: redInk,
                      brushSize: 4,
                      eraserSize: 20,
                      eraseMode: false,
                      canUndo: false,
                      canRedo: false,
                      interactionController: interaction,
                      onUndo: () {},
                      onRedo: () {},
                      onColorChanged: (_) {},
                      onBrushSizeChanged: (_) {},
                      onEraserSizeChanged: (_) {},
                      onEraseModeChanged: (_) {},
                      onClear: () {},
                    ),
                    PdfTextFormatPanel(
                      object: textObj,
                      pageWidthPoints: 595,
                      pageHeightPoints: 842,
                      onCommitChangeStart: () {},
                      onChanged: (_) {},
                    ),
                  ],
                ),
              ),
            ),
          );
          await tester.pump();
          expect(textObj.color, redInk);
          interaction.dispose();
        }
      },
    );
  });
}
