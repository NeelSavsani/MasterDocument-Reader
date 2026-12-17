import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:masterdocumentreader/screens/onboarding/language_screen.dart';
import 'package:masterdocumentreader/screens/onboarding/permission_required_screen.dart';
import 'package:masterdocumentreader/services/file_access_permission_service.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/theme/app_theme.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  const expectedDescription =
      'To read and edit documents on your device, please allow Master Document Reader to access all your files';

  group('PermissionRequiredScreen Redesign & Workflow', () {
    testWidgets(
      'Renders supplied asset, bold heading, exact blue-highlighted description, and Allow button',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: PermissionRequiredScreen(
              hasFileAccess: () async => false,
              openFileAccessSettings: () async {},
            ),
          ),
        );
        await tester.pumpAndSettle();

        final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
        expect(scaffold.backgroundColor, AppColors.mainBackground);

        // Verify supplied asset Image widget, BoxFit.contain, and decoded frame.
        final imageFinder = find.byType(Image);
        expect(imageFinder, findsOneWidget);
        final imageWidget = tester.widget<Image>(imageFinder);
        expect(imageWidget.fit, BoxFit.contain);
        expect(imageWidget.image, isA<AssetImage>());
        expect(
          (imageWidget.image as AssetImage).assetName,
          'assets/images/permission_required.png',
        );
        final imageRect = tester.getRect(imageFinder);
        expect(imageRect.width, greaterThan(100));
        expect(imageRect.height, greaterThan(100));

        // Heading check.
        final headingFinder = find.text('Permission Required');
        expect(headingFinder, findsOneWidget);
        final headingWidget = tester.widget<Text>(headingFinder);
        expect(headingWidget.style?.fontWeight, FontWeight.bold);
        expect(headingWidget.style?.color, AppColors.textWhite);

        // Exact description wording + blue accent highlight on "Master Document Reader".
        final richTextFinder = find.byWidgetPredicate(
          (w) =>
              w is Text &&
              w.textSpan != null &&
              w.textSpan!.toPlainText() == expectedDescription,
        );
        expect(richTextFinder, findsOneWidget);
        final richText = tester.widget<Text>(richTextFinder);
        final spans = (richText.textSpan! as TextSpan).children!.cast<TextSpan>();
        final appNameSpan = spans.firstWhere(
          (s) => s.text == 'Master Document Reader',
        );
        expect(appNameSpan.style?.color, AppColors.excelHeader);

        // Heading sits below illustration; description below heading; button at bottom.
        expect(tester.getTopLeft(headingFinder).dy, greaterThan(imageRect.top));
        expect(
          tester.getTopLeft(richTextFinder).dy,
          greaterThan(tester.getTopLeft(headingFinder).dy),
        );

        final allowButtonFinder = find.byType(FilledButton);
        expect(allowButtonFinder, findsOneWidget);
        expect(find.text('Allow'), findsOneWidget);
        final button = tester.widget<FilledButton>(allowButtonFinder);
        expect(button.onPressed, isNotNull);
        final buttonRect = tester.getRect(allowButtonFinder);
        expect(
          buttonRect.top,
          greaterThan(tester.getBottomLeft(richTextFinder).dy),
        );
      },
    );

    testWidgets(
      'Responsive layout renders cleanly across small, large, landscape, scaled font, and nav-bar viewports without overflow',
      (tester) async {
        const scenarios = <({Size size, double textScale, double bottomPad})>[
          (size: Size(320, 480), textScale: 1.0, bottomPad: 16),
          (size: Size(360, 800), textScale: 1.0, bottomPad: 24),
          (size: Size(412, 915), textScale: 1.3, bottomPad: 48),
          (size: Size(800, 360), textScale: 1.0, bottomPad: 24),
          (size: Size(360, 640), textScale: 1.8, bottomPad: 48),
        ];

        for (final scenario in scenarios) {
          await tester.pumpWidget(
            MediaQuery(
              data: MediaQueryData(
                size: scenario.size,
                textScaler: TextScaler.linear(scenario.textScale),
                padding: EdgeInsets.only(top: 24, bottom: scenario.bottomPad),
                viewPadding: EdgeInsets.only(
                  top: 24,
                  bottom: scenario.bottomPad,
                ),
              ),
              child: MaterialApp(
                home: PermissionRequiredScreen(
                  hasFileAccess: () async => false,
                  openFileAccessSettings: () async {},
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          expect(find.byType(Image), findsOneWidget);
          expect(find.text('Permission Required'), findsOneWidget);
          expect(find.text('Allow'), findsOneWidget);
        }
      },
    );

    testWidgets(
      'Permission flow: Allow checks status -> opens settings -> keeps screen on denied resume (re-enables button) -> advances cleanly when granted',
      (tester) async {
        var granted = false;
        var checkCalls = 0;
        var openSettingsCalls = 0;
        var completedCount = 0;

        await tester.pumpWidget(
          MaterialApp(
            home: PermissionRequiredScreen(
              hasFileAccess: () async {
                checkCalls++;
                return granted;
              },
              openFileAccessSettings: () async {
                openSettingsCalls++;
              },
              onPermissionGranted: () {
                completedCount++;
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(checkCalls, 1);
        expect(openSettingsCalls, 0);
        expect(completedCount, 0);
        expect(find.byType(PermissionRequiredScreen), findsOneWidget);

        // First tap on Allow -> checks status, opens Android All files access settings.
        await tester.tap(find.byType(FilledButton));
        await tester.pumpAndSettle();
        expect(checkCalls, greaterThanOrEqualTo(2));
        expect(openSettingsCalls, 1);
        expect(completedCount, 0);

        // Simulate user returning from Settings without granting permission.
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pumpAndSettle();

        expect(completedCount, 0);
        expect(find.byType(PermissionRequiredScreen), findsOneWidget);
        expect(
          tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
          isNotNull,
        );
        // Must NOT auto-relaunch settings on resume.
        expect(openSettingsCalls, 1);

        // Tap Allow again, enable permission in Settings, then resume app.
        await tester.tap(find.byType(FilledButton));
        await tester.pumpAndSettle();
        expect(openSettingsCalls, 2);

        granted = true;
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pumpAndSettle();

        expect(completedCount, 1);

        // Additional resume must NOT trigger duplicate completion.
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        await tester.pumpAndSettle();
        expect(completedCount, 1);
      },
    );

    testWidgets(
      'Skips PermissionRequiredScreen immediately to LanguageScreen if permission is already granted',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: PermissionRequiredScreen(
              hasFileAccess: () async => true,
              openFileAccessSettings: () async {
                fail('Should not open settings when already granted.');
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(PermissionRequiredScreen), findsNothing);
        expect(find.byType(LanguageScreen), findsOneWidget);
      },
    );

    testWidgets(
      'Handles settings unavailable gracefully without leaving Allow disabled',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: PermissionRequiredScreen(
              hasFileAccess: () async => false,
              openFileAccessSettings: () async {
                throw PlatformException(
                  code: 'SETTINGS_UNAVAILABLE',
                  message: 'Settings unavailable',
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byType(FilledButton));
        await tester.pumpAndSettle();

        expect(
          find.text('Could not open Android permission settings'),
          findsOneWidget,
        );
        expect(
          tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
          isNotNull,
        );
      },
    );

    testWidgets(
      'FileAccessPermissionService.openFileAccessSettings dispatches openFileAccessSettings on Android SDK >= 30',
      (tester) async {
        const sharingChannel = MethodChannel('master_document_reader/sharing');
        final invoked = <String>[];
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(sharingChannel, (call) async {
              invoked.add(call.method);
              return null;
            });
        addTearDown(() {
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
              .setMockMethodCallHandler(sharingChannel, null);
        });

        await FileAccessPermissionService.openFileAccessSettings();
        expect(invoked, contains('openFileAccessSettings'));
      },
    );
  });
}
