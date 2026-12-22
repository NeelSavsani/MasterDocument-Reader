import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masterdocumentreader/l10n/app_localizations.dart';
import 'package:masterdocumentreader/screens/recycle_bin_screen.dart';
import 'package:masterdocumentreader/services/document_scanner_service.dart';
import 'package:masterdocumentreader/services/recycle_bin_service.dart';
import 'package:masterdocumentreader/theme/app_theme.dart';
import 'package:masterdocumentreader/theme/file_actions_menu.dart';
import 'package:path/path.dart' as p;
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempRoot;
  late Directory privateSupportDir;
  late Directory externalDocsDir;

  setUp(() async {
    tempRoot = await Directory.systemTemp.createTemp('mdr_recycle_ui_test_');
    privateSupportDir = Directory(p.join(tempRoot.path, 'app_private'));
    externalDocsDir = Directory(p.join(tempRoot.path, 'external_docs'));
    await privateSupportDir.create(recursive: true);
    await externalDocsDir.create(recursive: true);

    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async {
            if (call.method == 'getApplicationSupportDirectory') {
              return privateSupportDir.path;
            }
            return null;
          },
        );

    RecycleBinService.storageDirectoryProvider = () async => privateSupportDir;
    RecycleBinService.clock = () => DateTime(2026, 12, 22, 12, 0);
    RecycleBinService.mediaStoreDeleteNotifier = (_) async {};
    RecycleBinService.mediaStoreAddNotifier = (_) async {};
    RecycleBinService.itemsNotifier.value = const [];
    DocumentScannerService.documentsNotifier.value = null;
  });

  tearDown(() async {
    RecycleBinService.storageDirectoryProvider = null;
    RecycleBinService.clock = null;
    RecycleBinService.mediaStoreDeleteNotifier = null;
    RecycleBinService.mediaStoreAddNotifier = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          null,
        );
    if (await tempRoot.exists()) {
      await tempRoot.delete(recursive: true);
    }
  });

  Widget buildApp(Widget home, {ThemeMode themeMode = ThemeMode.light}) =>
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: themeMode,
        home: home,
      );

  testWidgets('RecycleBinScreen shows exact localized empty state', (
    tester,
  ) async {
    await tester.pumpWidget(buildApp(const RecycleBinScreen()));
    await tester.pumpAndSettle();

    expect(find.text('The recycle bin is empty'), findsOneWidget);
    expect(
      find.text(
        'Files deleted within 30 days can be restored from the recycle bin',
      ),
      findsOneWidget,
    );
  });

  testWidgets(
    'RecycleBinScreen lists trashed files and updates to empty after permanent delete',
    (tester) async {
      final file = File(p.join(externalDocsDir.path, 'invoice.pdf'));
      await file.writeAsString('invoice data');
      final stat = await file.stat();
      final moved = await RecycleBinService.moveToRecycleBin(
        SupportedDocument(
          path: file.path,
          name: 'invoice.pdf',
          category: 'pdf',
          sizeBytes: stat.size,
          modified: stat.modified,
        ),
      );

      await tester.pumpWidget(
        buildApp(const RecycleBinScreen(), themeMode: ThemeMode.dark),
      );
      await tester.pumpAndSettle();

      expect(find.text('invoice.pdf'), findsOneWidget);
      expect(find.textContaining('30 days left'), findsOneWidget);

      await tester.tap(find.byTooltip('Delete Permanently'));
      await tester.pumpAndSettle();

      // Screenshot confirmation dialog
      expect(find.text('Are you sure you want to delete?'), findsOneWidget);
      expect(
        find.text('Once deleted, the file(s) can’t be restored.'),
        findsOneWidget,
      );
      await tester.tap(find.widgetWithText(ElevatedButton, 'Yes'));
      await tester.pumpAndSettle();

      expect(await File(moved.trashedPath).exists(), isFalse);
      expect(find.text('invoice.pdf'), findsNothing);
      expect(find.text('The recycle bin is empty'), findsOneWidget);
    },
  );

  testWidgets(
    'RecycleBinScreen top-right select-all checkbox supports Restore and confirmed Delete',
    (tester) async {
      final file1 = File(p.join(externalDocsDir.path, 'doc1.pdf'));
      final file2 = File(p.join(externalDocsDir.path, 'doc2.pdf'));
      await file1.writeAsString('one');
      await file2.writeAsString('two');
      final stat1 = await file1.stat();
      final stat2 = await file2.stat();
      await RecycleBinService.moveToRecycleBin(
        SupportedDocument(
          path: file1.path,
          name: 'doc1.pdf',
          category: 'pdf',
          sizeBytes: stat1.size,
          modified: stat1.modified,
        ),
      );
      await RecycleBinService.moveToRecycleBin(
        SupportedDocument(
          path: file2.path,
          name: 'doc2.pdf',
          category: 'pdf',
          sizeBytes: stat2.size,
          modified: stat2.modified,
        ),
      );

      await tester.pumpWidget(buildApp(const RecycleBinScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('recycle_bin_select_all')));
      await tester.pumpAndSettle();

      expect(find.text('Selected: 2'), findsOneWidget);
      expect(find.text('Restore'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);

      // Tap Delete -> No keeps both files
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(find.text('Are you sure you want to delete?'), findsOneWidget);
      await tester.tap(find.widgetWithText(OutlinedButton, 'No'));
      await tester.pumpAndSettle();
      expect(await RecycleBinService.getItems(), hasLength(2));

      // Tap Restore -> restores both files
      await tester.tap(find.text('Restore'));
      await tester.pumpAndSettle();
      expect(await file1.exists(), isTrue);
      expect(await file2.exists(), isTrue);
      expect(find.text('The recycle bin is empty'), findsOneWidget);
    },
  );

  testWidgets(
    'FileActionsMenu Delete Permanently opens confirmation dialog before deleting',
    (tester) async {
      final file = File(p.join(externalDocsDir.path, 'perm.txt'));
      await file.writeAsString('perm text');
      final stat = await file.stat();
      final doc = SupportedDocument(
        path: file.path,
        name: 'perm.txt',
        category: 'txt',
        sizeBytes: stat.size,
        modified: stat.modified,
      );
      var deletedCalled = false;

      await tester.pumpWidget(
        buildApp(
          Scaffold(
            body: Center(
              child: FileActionsMenu(
                document: doc,
                onOpen: () {},
                onShare: () {},
                onDetails: () {},
                onDeleted: () => deletedCalled = true,
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byTooltip('More options'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete Permanently'));
      await tester.pumpAndSettle();

      // Selecting No keeps the file
      expect(find.text('Are you sure you want to delete?'), findsOneWidget);
      await tester.tap(find.widgetWithText(OutlinedButton, 'No'));
      await tester.pumpAndSettle();
      expect(await file.exists(), isTrue);
      expect(deletedCalled, isFalse);

      // Selecting Yes deletes permanently
      await tester.tap(find.byTooltip('More options'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete Permanently'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ElevatedButton, 'Yes'));
      await tester.pumpAndSettle();
      expect(await file.exists(), isFalse);
      expect(deletedCalled, isTrue);
    },
  );

  testWidgets(
    'FileActionsMenu Move to Recycle Bin moves file and calls onDeleted',
    (tester) async {
      final file = File(p.join(externalDocsDir.path, 'summary.txt'));
      await file.writeAsString('summary text');
      final stat = await file.stat();
      final doc = SupportedDocument(
        path: file.path,
        name: 'summary.txt',
        category: 'txt',
        sizeBytes: stat.size,
        modified: stat.modified,
      );
      var deletedCalled = false;

      await tester.pumpWidget(
        buildApp(
          Scaffold(
            body: Center(
              child: FileActionsMenu(
                document: doc,
                onOpen: () {},
                onShare: () {},
                onDetails: () {},
                onDeleted: () => deletedCalled = true,
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byTooltip('More options'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(find.text('Move to Recycle bin?'), findsOneWidget);
      await tester.tap(find.text('Move to Recycle Bin'));
      await tester.pumpAndSettle();

      expect(deletedCalled, isTrue);
      expect(await file.exists(), isFalse);
      final items = await RecycleBinService.getItems();
      expect(items.length, 1);
      expect(items.first.originalName, 'summary.txt');
    },
  );

  testWidgets(
    'tapping a Recycle Bin file opens Restore/Delete bottom sheet overlay',
    (tester) async {
      final file = File(p.join(externalDocsDir.path, 'sheet_item.pdf'));
      await file.writeAsString('sheet payload');
      final stat = await file.stat();
      await RecycleBinService.moveToRecycleBin(
        SupportedDocument(
          path: file.path,
          name: 'sheet_item.pdf',
          category: 'pdf',
          sizeBytes: stat.size,
          modified: stat.modified,
        ),
      );

      await tester.pumpWidget(
        buildApp(const RecycleBinScreen(), themeMode: ThemeMode.dark),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('sheet_item.pdf'));
      await tester.pumpAndSettle();

      expect(find.text('sheet_item.pdf'), findsNWidgets(2));
      expect(find.text('Restore'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);

      await tester.tap(find.text('Restore'));
      await tester.pumpAndSettle();
      expect(await file.exists(), isTrue);
      expect(find.text('The recycle bin is empty'), findsOneWidget);
    },
  );
}
