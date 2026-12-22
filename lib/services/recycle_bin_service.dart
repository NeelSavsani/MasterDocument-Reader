import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'bookmark_service.dart';
import 'document_scanner_service.dart';
import 'recent_files_service.dart';

class RecycleBinItem {
  const RecycleBinItem({
    required this.id,
    required this.originalName,
    required this.originalPath,
    required this.trashedPath,
    required this.category,
    required this.sizeBytes,
    required this.modified,
    required this.deletedAt,
  });

  final String id;
  final String originalName;
  final String originalPath;
  final String trashedPath;
  final String category;
  final int sizeBytes;
  final DateTime modified;
  final DateTime deletedAt;

  bool isExpired(DateTime now) =>
      now.difference(deletedAt) >= RecycleBinService.retentionDuration;

  int daysRemaining(DateTime now) {
    final expiresAt = deletedAt.add(RecycleBinService.retentionDuration);
    final remaining = expiresAt.difference(now);
    if (remaining <= Duration.zero) return 0;
    final fullDays = remaining.inHours / 24.0;
    return fullDays.ceil().clamp(1, RecycleBinService.retentionDays);
  }

  Map<String, Object> toJson() => {
    'id': id,
    'originalName': originalName,
    'originalPath': originalPath,
    'trashedPath': trashedPath,
    'category': category,
    'sizeBytes': sizeBytes,
    'modifiedMillis': modified.millisecondsSinceEpoch,
    'deletedAtMillis': deletedAt.millisecondsSinceEpoch,
  };

  factory RecycleBinItem.fromJson(Map<String, dynamic> data) => RecycleBinItem(
    id: data['id'] as String,
    originalName: data['originalName'] as String,
    originalPath: data['originalPath'] as String,
    trashedPath: data['trashedPath'] as String,
    category: data['category'] as String,
    sizeBytes: (data['sizeBytes'] as num).toInt(),
    modified: DateTime.fromMillisecondsSinceEpoch(
      (data['modifiedMillis'] as num).toInt(),
    ),
    deletedAt: DateTime.fromMillisecondsSinceEpoch(
      (data['deletedAtMillis'] as num).toInt(),
    ),
  );
}

class RecycleBinService {
  RecycleBinService._();

  static const int retentionDays = 30;
  static const Duration retentionDuration = Duration(days: retentionDays);
  static const _binDirectoryName = 'recycle_bin';
  static const _filesDirectoryName = 'files';
  static const _metadataFileName = 'metadata.json';
  static const _platformChannel = MethodChannel(
    'master_document_reader/sharing',
  );

  static final ValueNotifier<List<RecycleBinItem>> itemsNotifier =
      ValueNotifier<List<RecycleBinItem>>(const []);

  static final Random _random = Random();
  static int _idCounter = 0;
  static Future<void> _serialTail = Future<void>.value();

  @visibleForTesting
  static Future<Directory> Function()? storageDirectoryProvider;

  @visibleForTesting
  static DateTime Function()? clock;

  @visibleForTesting
  static Future<void> Function(String path)? mediaStoreDeleteNotifier;

  @visibleForTesting
  static Future<void> Function(String path)? mediaStoreAddNotifier;

  static DateTime now() => (clock ?? DateTime.now)();

  static Future<T> _runSerialized<T>(Future<T> Function() action) {
    final completer = Completer<T>();
    final previous = _serialTail;
    _serialTail = () async {
      await previous;
      try {
        completer.complete(await action());
      } catch (error, stackTrace) {
        completer.completeError(error, stackTrace);
      }
    }();
    return completer.future;
  }

  static Future<Directory> _binDirectory() async {
    final root = await (storageDirectoryProvider ??
        getApplicationSupportDirectory)();
    return Directory(p.join(root.path, _binDirectoryName));
  }

  static Future<Directory> _filesDirectory() async {
    final binDir = await _binDirectory();
    return Directory(p.join(binDir.path, _filesDirectoryName));
  }

  static Future<File> _metadataFile() async {
    final binDir = await _binDirectory();
    return File(p.join(binDir.path, _metadataFileName));
  }

  static String _generateId(DateTime timestamp) {
    _idCounter++;
    final nonce = _random.nextInt(1 << 20).toRadixString(16);
    return '${timestamp.microsecondsSinceEpoch}_${_idCounter}_$nonce';
  }

  static String _sanitizeExtension(String fileName) {
    final extension = p.extension(fileName);
    if (extension.isEmpty) return '';
    final cleaned = extension.replaceAll(RegExp(r'[^A-Za-z0-9.]'), '');
    if (!cleaned.startsWith('.') || cleaned.length > 16) return '';
    return cleaned.toLowerCase();
  }

  static Future<List<RecycleBinItem>> _readMetadataUnlocked() async {
    try {
      final file = await _metadataFile();
      if (!await file.exists()) return [];
      final raw = await file.readAsString();
      if (raw.trim().isEmpty) return [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      final items = <RecycleBinItem>[];
      for (final entry in decoded) {
        if (entry is Map) {
          try {
            items.add(RecycleBinItem.fromJson(Map<String, dynamic>.from(entry)));
          } on TypeError {
            // Skip malformed individual metadata rows without losing valid entries.
          } on FormatException {
            // Skip malformed individual metadata rows without losing valid entries.
          }
        }
      }
      return items;
    } on FormatException catch (error) {
      debugPrint('Could not parse recycle bin metadata: $error');
      return [];
    } on FileSystemException catch (error) {
      debugPrint('Could not read recycle bin metadata: $error');
      return [];
    }
  }

  static Future<void> _writeMetadataUnlocked(List<RecycleBinItem> items) async {
    final file = await _metadataFile();
    await file.parent.create(recursive: true);
    final tempFile = File('${file.path}.tmp');
    final contents = jsonEncode(items.map((item) => item.toJson()).toList());
    await tempFile.writeAsString(contents, flush: true);
    try {
      if (await tempFile.exists()) {
        await tempFile.rename(file.path);
      }
    } on FileSystemException {
      // Some platforms do not allow renaming over an existing file.
      await file.writeAsString(contents, flush: true);
      await _deleteQuietly(tempFile);
    }
  }

  static Future<void> _deleteQuietly(File file) async {
    try {
      if (await file.exists()) {
        await file.delete();
      }
    } on FileSystemException {
      // Ignore cleanup errors for temporary or already-missing files.
    }
  }

  static void _publish(List<RecycleBinItem> items) {
    final sorted = List<RecycleBinItem>.from(items)
      ..sort((a, b) => b.deletedAt.compareTo(a.deletedAt));
    itemsNotifier.value = List<RecycleBinItem>.unmodifiable(sorted);
  }

  /// Safely deletes expired items older than [retentionDays]. Returns purged count.
  static Future<int> purgeExpiredItems() => _runSerialized(() async {
    final items = await _readMetadataUnlocked();
    final result = await _purgeExpiredUnlocked(items);
    _publish(result.remaining);
    return result.purgedCount;
  });

  static Future<({List<RecycleBinItem> remaining, int purgedCount})>
  _purgeExpiredUnlocked(List<RecycleBinItem> items) async {
    if (items.isEmpty) {
      return (remaining: const <RecycleBinItem>[], purgedCount: 0);
    }
    final now = RecycleBinService.now();
    final remaining = <RecycleBinItem>[];
    var purgedCount = 0;

    for (final item in items) {
      if (!item.isExpired(now)) {
        remaining.add(item);
        continue;
      }
      final file = File(item.trashedPath);
      try {
        if (await file.exists()) {
          await file.delete();
        }
        purgedCount++;
      } on PathNotFoundException {
        purgedCount++;
      } on FileSystemException catch (error) {
        debugPrint(
          'Could not purge expired recycle bin file "${item.originalName}": $error',
        );
        // Keep metadata if an existing file could not be removed so it retries later.
        remaining.add(item);
      }
    }

    if (purgedCount > 0) {
      await _writeMetadataUnlocked(remaining);
    }
    return (remaining: remaining, purgedCount: purgedCount);
  }

  /// Lists active trashed files, automatically purging items older than 30 days.
  static Future<List<RecycleBinItem>> getItems({bool purgeExpired = true}) =>
      _runSerialized(() async {
        final items = await _readMetadataUnlocked();
        final active = purgeExpired
            ? (await _purgeExpiredUnlocked(items)).remaining
            : items;
        _publish(active);
        return itemsNotifier.value;
      });

  /// Moves [document] from its current location into app-private recycle bin storage.
  static Future<RecycleBinItem> moveToRecycleBin(
    SupportedDocument document,
  ) => _runSerialized(() async {
    final source = File(document.path);
    if (!await source.exists()) {
      throw PathNotFoundException(
        document.path,
        const OSError('Source file does not exist'),
      );
    }

    final stat = await source.stat();
    final now = RecycleBinService.now();
    final id = _generateId(now);
    final extension = _sanitizeExtension(document.name);
    final filesDir = await _filesDirectory();
    await filesDir.create(recursive: true);
    final destination = File(p.join(filesDir.path, '$id$extension'));

    final existingItems = await _readMetadataUnlocked();
    var movedByRename = false;

    try {
      await source.rename(destination.path);
      movedByRename = true;
    } on FileSystemException {
      // Cross-device moves on Android fail with EXDEV; fall back to verified copy + delete.
      final tempDestination = File('${destination.path}.tmp');
      try {
        await source.copy(tempDestination.path);
        final copiedStat = await tempDestination.stat();
        if (copiedStat.size != stat.size) {
          throw FileSystemException(
            'Copied file size mismatch (${copiedStat.size} != ${stat.size}).',
            tempDestination.path,
          );
        }
        await tempDestination.rename(destination.path);
      } catch (_) {
        await _deleteQuietly(tempDestination);
        await _deleteQuietly(destination);
        rethrow;
      }
    }

    final item = RecycleBinItem(
      id: id,
      originalName: document.name,
      originalPath: document.path,
      trashedPath: destination.path,
      category: document.category,
      sizeBytes: stat.size,
      modified: stat.modified,
      deletedAt: now,
    );

    final updatedItems = [item, ...existingItems];
    try {
      await _writeMetadataUnlocked(updatedItems);
    } catch (_) {
      if (movedByRename) {
        try {
          await destination.rename(source.path);
        } on FileSystemException catch (rollbackError) {
          debugPrint('Could not roll back renamed file: $rollbackError');
        }
      } else {
        await _deleteQuietly(destination);
      }
      rethrow;
    }

    if (!movedByRename) {
      try {
        await source.delete();
      } catch (_) {
        await _writeMetadataUnlocked(existingItems);
        await _deleteQuietly(destination);
        rethrow;
      }
    }

    _publish(updatedItems);
    await _invalidateCachesAndNotifyPlatform(document.path);
    return item;
  });

  /// Restores a single trashed item back to its original location (or a unique
  /// non-conflicting filename in the same directory) and removes its metadata.
  static Future<SupportedDocument> restoreItem(String itemId) =>
      _runSerialized(() async {
        final items = await _readMetadataUnlocked();
        final index = items.indexWhere((item) => item.id == itemId);
        if (index < 0) {
          throw PathNotFoundException(
            itemId,
            const OSError('Recycle bin item not found'),
          );
        }
        final target = items[index];
        final restored = await _restoreSingleUnlocked(target);
        final updated = List<RecycleBinItem>.from(items)..removeAt(index);
        await _writeMetadataUnlocked(updated);
        _publish(updated);
        await _registerRestoredDocument(restored);
        return restored;
      });

  /// Restores multiple trashed items. Continues across individual failures and
  /// returns both successfully restored documents and failed item IDs.
  static Future<({List<SupportedDocument> restored, List<String> failedIds})>
  restoreItems(Iterable<String> itemIds) => _runSerialized(() async {
    final targetIds = itemIds.toSet();
    if (targetIds.isEmpty) {
      return (restored: const <SupportedDocument>[], failedIds: const <String>[]);
    }
    final items = await _readMetadataUnlocked();
    final remaining = <RecycleBinItem>[];
    final restored = <SupportedDocument>[];
    final failedIds = <String>[];

    for (final item in items) {
      if (!targetIds.contains(item.id)) {
        remaining.add(item);
        continue;
      }
      try {
        final doc = await _restoreSingleUnlocked(item);
        restored.add(doc);
      } catch (error) {
        debugPrint(
          'Could not restore recycle bin file "${item.originalName}": $error',
        );
        remaining.add(item);
        failedIds.add(item.id);
      }
    }

    if (restored.isNotEmpty) {
      await _writeMetadataUnlocked(remaining);
      _publish(remaining);
      for (final doc in restored) {
        await _registerRestoredDocument(doc);
      }
    }

    return (restored: restored, failedIds: failedIds);
  });

  /// Permanently deletes multiple trashed items. Preserves metadata for any
  /// existing file that fails to delete.
  static Future<({int deletedCount, List<String> failedIds})>
  deletePermanentlyManyFromTrash(Iterable<String> itemIds) =>
      _runSerialized(() async {
        final targetIds = itemIds.toSet();
        if (targetIds.isEmpty) {
          return (deletedCount: 0, failedIds: const <String>[]);
        }
        final items = await _readMetadataUnlocked();
        final remaining = <RecycleBinItem>[];
        var deletedCount = 0;
        final failedIds = <String>[];

        for (final item in items) {
          if (!targetIds.contains(item.id)) {
            remaining.add(item);
            continue;
          }
          final file = File(item.trashedPath);
          try {
            if (await file.exists()) {
              await file.delete();
            }
            deletedCount++;
          } on PathNotFoundException {
            deletedCount++;
          } on FileSystemException catch (error) {
            debugPrint(
              'Could not permanently delete "${item.originalName}": $error',
            );
            remaining.add(item);
            failedIds.add(item.id);
          }
        }

        if (deletedCount > 0) {
          await _writeMetadataUnlocked(remaining);
          _publish(remaining);
        }

        return (deletedCount: deletedCount, failedIds: failedIds);
      });

  static Future<SupportedDocument> _restoreSingleUnlocked(
    RecycleBinItem item,
  ) async {
    final source = File(item.trashedPath);
    if (!await source.exists()) {
      throw PathNotFoundException(
        item.trashedPath,
        const OSError('Trashed file is missing'),
      );
    }

    final stat = await source.stat();
    final destination = await _resolveRestoreDestination(item.originalPath);
    await destination.parent.create(recursive: true);

    var movedByRename = false;
    try {
      await source.rename(destination.path);
      movedByRename = true;
    } on FileSystemException {
      final tempDestination = File('${destination.path}.restore_tmp');
      try {
        await source.copy(tempDestination.path);
        final copiedStat = await tempDestination.stat();
        if (copiedStat.size != stat.size) {
          throw FileSystemException(
            'Restored file size mismatch (${copiedStat.size} != ${stat.size}).',
            tempDestination.path,
          );
        }
        await tempDestination.rename(destination.path);
      } catch (_) {
        await _deleteQuietly(tempDestination);
        await _deleteQuietly(destination);
        rethrow;
      }
    }

    if (!movedByRename) {
      try {
        await source.delete();
      } catch (_) {
        await _deleteQuietly(destination);
        rethrow;
      }
    }

    final restoredStat = await destination.stat();
    final restoredName = p.basename(destination.path);
    return SupportedDocument(
      path: destination.path,
      name: restoredName,
      category: item.category,
      sizeBytes: restoredStat.size,
      modified: item.modified,
    );
  }

  static Future<File> _resolveRestoreDestination(String originalPath) async {
    final candidate = File(originalPath);
    if (!await candidate.exists()) return candidate;

    final dir = p.dirname(originalPath);
    final baseName = p.basenameWithoutExtension(originalPath);
    final extension = p.extension(originalPath);
    for (var counter = 1; counter < 10000; counter++) {
      final next = File(p.join(dir, '$baseName ($counter)$extension'));
      if (!await next.exists()) return next;
    }
    final fallbackSuffix = DateTime.now().microsecondsSinceEpoch;
    return File(p.join(dir, '$baseName ($fallbackSuffix)$extension'));
  }

  static Future<void> _registerRestoredDocument(
    SupportedDocument document,
  ) async {
    await Future.wait([
      DocumentScannerService.addOrUpdateDocument(document),
      _notifyMediaStoreAdded(document.path),
    ]);
  }

  static Future<void> _notifyMediaStoreAdded(String path) async {
    final notifier = mediaStoreAddNotifier;
    if (notifier != null) {
      await notifier(path);
      return;
    }
    if (!Platform.isAndroid) return;
    try {
      await _platformChannel.invokeMethod<void>('notifyMediaAdded', {
        'path': path,
      });
    } on PlatformException catch (error) {
      debugPrint('Could not notify MediaStore about restored file: $error');
    } on MissingPluginException {
      // Safe on non-Android platforms or minimal test harnesses.
    }
  }

  /// Permanently deletes a trashed item from app-private storage and removes its metadata.
  /// Safe if the backing file is already missing.
  static Future<void> deletePermanentlyFromTrash(String itemId) =>
      _runSerialized(() async {
        final items = await _readMetadataUnlocked();
        final index = items.indexWhere((item) => item.id == itemId);
        if (index < 0) return;

        final target = items[index];
        final file = File(target.trashedPath);
        try {
          if (await file.exists()) {
            await file.delete();
          }
        } on PathNotFoundException {
          // Safe to remove metadata when the trashed file is already missing.
        }

        final updated = List<RecycleBinItem>.from(items)..removeAt(index);
        await _writeMetadataUnlocked(updated);
        _publish(updated);
      });

  /// Permanently deletes [document]. If it resides in recycle bin metadata,
  /// removes both the private trashed file and its metadata entry.
  static Future<void> deleteFilePermanently(SupportedDocument document) =>
      _runSerialized(() async {
        final items = await _readMetadataUnlocked();
        final normalizedTarget = _normalizePath(document.path);
        final trashIndex = items.indexWhere(
          (item) =>
              _normalizePath(item.trashedPath) == normalizedTarget ||
              item.id == document.path,
        );

        if (trashIndex >= 0) {
          final target = items[trashIndex];
          final file = File(target.trashedPath);
          try {
            if (await file.exists()) {
              await file.delete();
            }
          } on PathNotFoundException {
            // Safe when already missing.
          }
          final updated = List<RecycleBinItem>.from(items)..removeAt(trashIndex);
          await _writeMetadataUnlocked(updated);
          _publish(updated);
          return;
        }

        final source = File(document.path);
        try {
          if (await source.exists()) {
            await source.delete();
          }
        } on PathNotFoundException {
          // Already gone; still clear stale caches below.
        }
        await _invalidateCachesAndNotifyPlatform(document.path);
      });

  static Future<void> _invalidateCachesAndNotifyPlatform(String path) async {
    await Future.wait([
      DocumentScannerService.removeDocument(path),
      BookmarkService.removeBookmark(path),
      RecentFilesService.removeRecent(path),
      _notifyMediaStoreDeleted(path),
    ]);
  }

  static Future<void> _notifyMediaStoreDeleted(String path) async {
    final notifier = mediaStoreDeleteNotifier;
    if (notifier != null) {
      await notifier(path);
      return;
    }
    if (!Platform.isAndroid) return;
    try {
      await _platformChannel.invokeMethod<void>('notifyMediaDeleted', {
        'path': path,
      });
    } on PlatformException catch (error) {
      debugPrint('Could not notify MediaStore about deleted file: $error');
    } on MissingPluginException {
      // Safe on non-Android platforms or minimal test harnesses.
    }
  }

  static String _normalizePath(String path) => path.replaceAll('\\', '/');
}
