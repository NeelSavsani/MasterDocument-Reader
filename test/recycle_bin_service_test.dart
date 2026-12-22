import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masterdocumentreader/services/bookmark_service.dart';
import 'package:masterdocumentreader/services/document_scanner_service.dart';
import 'package:masterdocumentreader/services/recent_files_service.dart';
import 'package:masterdocumentreader/services/recycle_bin_service.dart';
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
  late DateTime currentTime;
  late List<String> notifiedDeletedPaths;
  late List<String> notifiedAddedPaths;

  setUp(() async {
    tempRoot = await Directory.systemTemp.createTemp('mdr_recycle_bin_test_');
    privateSupportDir = Directory(p.join(tempRoot.path, 'app_private'));
    externalDocsDir = Directory(p.join(tempRoot.path, 'external_docs'));
    await privateSupportDir.create(recursive: true);
    await externalDocsDir.create(recursive: true);
    currentTime = DateTime(2026, 12, 22, 12, 0);
    notifiedDeletedPaths = [];
    notifiedAddedPaths = [];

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
    RecycleBinService.clock = () => currentTime;
    RecycleBinService.mediaStoreDeleteNotifier = (path) async {
      notifiedDeletedPaths.add(path);
    };
    RecycleBinService.mediaStoreAddNotifier = (path) async {
      notifiedAddedPaths.add(path);
    };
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

  Future<SupportedDocument> createDocument(
    String name, {
    String content = 'hello world',
    String category = 'pdf',
  }) async {
    final file = File(p.join(externalDocsDir.path, name));
    await file.writeAsString(content);
    final stat = await file.stat();
    return SupportedDocument(
      path: file.path,
      name: name,
      category: category,
      sizeBytes: stat.size,
      modified: stat.modified,
    );
  }

  test(
    'moveToRecycleBin moves file to private storage, stores metadata, and clears caches',
    () async {
      final doc = await createDocument('report.pdf', content: 'pdf payload');
      final keepDoc = await createDocument('keep.pdf', content: 'keep me');

      await BookmarkService.setBookmarked(doc, bookmarked: true);
      await BookmarkService.setBookmarked(keepDoc, bookmarked: true);
      await RecentFilesService.recordOpened(doc);
      await RecentFilesService.recordOpened(keepDoc);

      final cacheFile = File(
        p.join(privateSupportDir.path, 'supported_documents_index_v2.json'),
      );
      await cacheFile.writeAsString(
        jsonEncode([
          {
            'path': doc.path,
            'name': doc.name,
            'category': doc.category,
            'sizeBytes': doc.sizeBytes,
            'modifiedMillis': doc.modified.millisecondsSinceEpoch,
          },
          {
            'path': keepDoc.path,
            'name': keepDoc.name,
            'category': keepDoc.category,
            'sizeBytes': keepDoc.sizeBytes,
            'modifiedMillis': keepDoc.modified.millisecondsSinceEpoch,
          },
        ]),
      );

      final moved = await RecycleBinService.moveToRecycleBin(doc);

      expect(await File(doc.path).exists(), isFalse);
      expect(await File(moved.trashedPath).exists(), isTrue);
      expect(
        p.isWithin(privateSupportDir.path, moved.trashedPath),
        isTrue,
      );
      expect(moved.originalName, 'report.pdf');
      expect(moved.originalPath, doc.path);
      expect(moved.deletedAt, currentTime);
      expect(notifiedDeletedPaths, [doc.path]);

      final items = await RecycleBinService.getItems();
      expect(items.length, 1);
      expect(items.first.id, moved.id);

      final bookmarks = await BookmarkService.getBookmarks();
      expect(bookmarks.map((e) => e.path), [keepDoc.path]);

      final recents = await RecentFilesService.getRecentDocuments();
      expect(recents.map((e) => e.document.path), [keepDoc.path]);

      final cachedDocs = DocumentScannerService.documentsNotifier.value;
      expect(cachedDocs?.map((e) => e.path), [keepDoc.path]);
    },
  );

  test(
    'moveToRecycleBin handles duplicate filenames without overwriting',
    () async {
      final first = await createDocument('notes.txt', content: 'first');
      final movedFirst = await RecycleBinService.moveToRecycleBin(first);

      currentTime = currentTime.add(const Duration(minutes: 1));
      final second = await createDocument('notes.txt', content: 'second');
      final movedSecond = await RecycleBinService.moveToRecycleBin(second);

      expect(movedFirst.id, isNot(movedSecond.id));
      expect(movedFirst.trashedPath, isNot(movedSecond.trashedPath));
      expect(await File(movedFirst.trashedPath).readAsString(), 'first');
      expect(await File(movedSecond.trashedPath).readAsString(), 'second');

      final items = await RecycleBinService.getItems();
      expect(items.length, 2);
      expect(items.first.id, movedSecond.id);
    },
  );

  test('moveToRecycleBin fails safely when source file is missing', () async {
    final missingDoc = SupportedDocument(
      path: p.join(externalDocsDir.path, 'missing.pdf'),
      name: 'missing.pdf',
      category: 'pdf',
      sizeBytes: 12,
      modified: currentTime,
    );

    await expectLater(
      RecycleBinService.moveToRecycleBin(missingDoc),
      throwsA(isA<PathNotFoundException>()),
    );
    expect(await RecycleBinService.getItems(), isEmpty);
    expect(notifiedDeletedPaths, isEmpty);
  });

  test(
    'deletePermanentlyFromTrash deletes file and metadata and handles missing file safely',
    () async {
      final doc1 = await createDocument('a.pdf', content: 'alpha');
      final doc2 = await createDocument('b.pdf', content: 'beta');
      final moved1 = await RecycleBinService.moveToRecycleBin(doc1);
      final moved2 = await RecycleBinService.moveToRecycleBin(doc2);

      // Normal permanent deletion
      await RecycleBinService.deletePermanentlyFromTrash(moved1.id);
      expect(await File(moved1.trashedPath).exists(), isFalse);
      var items = await RecycleBinService.getItems();
      expect(items.map((e) => e.id), [moved2.id]);

      // Backing file removed externally before permanent delete
      await File(moved2.trashedPath).delete();
      await RecycleBinService.deletePermanentlyFromTrash(moved2.id);
      items = await RecycleBinService.getItems();
      expect(items, isEmpty);
    },
  );

  test(
    'deleteFilePermanently deletes normal file and clears caches',
    () async {
      final doc = await createDocument('direct.docx', content: 'docx');
      await BookmarkService.setBookmarked(doc, bookmarked: true);
      await RecentFilesService.recordOpened(doc);

      await RecycleBinService.deleteFilePermanently(doc);

      expect(await File(doc.path).exists(), isFalse);
      expect(await RecycleBinService.getItems(), isEmpty);
      expect(await BookmarkService.getBookmarks(), isEmpty);
      expect(await RecentFilesService.getRecentDocuments(), isEmpty);
      expect(notifiedDeletedPaths, [doc.path]);
    },
  );

  test(
    'purgeExpiredItems removes items >= 30 days old including missing files',
    () async {
      final oldDoc = await createDocument('old.pdf', content: 'old');
      final oldMissingDoc = await createDocument(
        'old_missing.pdf',
        content: 'gone',
      );
      final freshDoc = await createDocument('fresh.pdf', content: 'fresh');

      final oldItem = await RecycleBinService.moveToRecycleBin(oldDoc);
      final oldMissingItem = await RecycleBinService.moveToRecycleBin(
        oldMissingDoc,
      );
      await File(oldMissingItem.trashedPath).delete();

      // Move fresh file 10 days later.
      currentTime = currentTime.add(const Duration(days: 10));
      final freshItem = await RecycleBinService.moveToRecycleBin(freshDoc);

      // Advance so old items are 30 days old and fresh item is 20 days old.
      currentTime = currentTime.add(const Duration(days: 20));
      final purged = await RecycleBinService.purgeExpiredItems();

      expect(purged, 2);
      expect(await File(oldItem.trashedPath).exists(), isFalse);
      expect(await File(freshItem.trashedPath).exists(), isTrue);

      final remaining = await RecycleBinService.getItems();
      expect(remaining.map((e) => e.id), [freshItem.id]);
      expect(remaining.first.daysRemaining(currentTime), 10);
    },
  );

  test(
    'restoreItem restores file to original path, recreates parent dir, and updates index',
    () async {
      final nestedDir = Directory(p.join(externalDocsDir.path, 'sub', 'folder'));
      await nestedDir.create(recursive: true);
      final file = File(p.join(nestedDir.path, 'restored.pdf'));
      await file.writeAsString('restored content');
      final stat = await file.stat();
      final doc = SupportedDocument(
        path: file.path,
        name: 'restored.pdf',
        category: 'pdf',
        sizeBytes: stat.size,
        modified: stat.modified,
      );

      final moved = await RecycleBinService.moveToRecycleBin(doc);
      expect(await file.exists(), isFalse);
      await nestedDir.delete(recursive: true);

      final restored = await RecycleBinService.restoreItem(moved.id);
      expect(restored.path, doc.path);
      expect(await File(doc.path).exists(), isTrue);
      expect(await File(doc.path).readAsString(), 'restored content');
      expect(await File(moved.trashedPath).exists(), isFalse);
      expect(await RecycleBinService.getItems(), isEmpty);
      expect(notifiedAddedPaths, [doc.path]);
      expect(
        DocumentScannerService.documentsNotifier.value?.map((e) => e.path),
        contains(doc.path),
      );
    },
  );

  test(
    'restoreItem avoids overwriting existing file with same name',
    () async {
      final doc = await createDocument('duplicate.txt', content: 'from trash');
      final moved = await RecycleBinService.moveToRecycleBin(doc);

      // Create a new file at the original path before restoring.
      await File(doc.path).writeAsString('existing live file');

      final restored = await RecycleBinService.restoreItem(moved.id);
      expect(restored.path, isNot(doc.path));
      expect(restored.name, 'duplicate (1).txt');
      expect(await File(doc.path).readAsString(), 'existing live file');
      expect(await File(restored.path).readAsString(), 'from trash');
      expect(await RecycleBinService.getItems(), isEmpty);
    },
  );

  test('restoreItems and deletePermanentlyManyFromTrash handle batches', () async {
    final a = await createDocument('a.pdf', content: 'a');
    final b = await createDocument('b.pdf', content: 'b');
    final c = await createDocument('c.pdf', content: 'c');

    final movedA = await RecycleBinService.moveToRecycleBin(a);
    final movedB = await RecycleBinService.moveToRecycleBin(b);
    final movedC = await RecycleBinService.moveToRecycleBin(c);

    final restoreResult = await RecycleBinService.restoreItems([
      movedA.id,
      movedB.id,
    ]);
    expect(restoreResult.restored.length, 2);
    expect(restoreResult.failedIds, isEmpty);
    expect(await File(a.path).exists(), isTrue);
    expect(await File(b.path).exists(), isTrue);

    final deleteResult = await RecycleBinService.deletePermanentlyManyFromTrash([
      movedC.id,
    ]);
    expect(deleteResult.deletedCount, 1);
    expect(deleteResult.failedIds, isEmpty);
    expect(await File(movedC.trashedPath).exists(), isFalse);
    expect(await RecycleBinService.getItems(), isEmpty);
  });
}
