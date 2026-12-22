import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import 'file_access_permission_service.dart';

class DocumentScannerService {
  DocumentScannerService._();

  static const _emptyCounts = <String, int>{
    'all': 0,
    'pdf': 0,
    'word': 0,
    'excel': 0,
    'ppt': 0,
    'txt': 0,
  };
  // Do not reuse indexes written by versions that included image files.
  static const _cacheFileName = 'supported_documents_index_v2.json';
  static const _refreshInterval = Duration(minutes: 5);
  static const _platformChannel = MethodChannel(
    'master_document_reader/sharing',
  );
  static const _storageChangesChannel = EventChannel(
    'master_document_reader/storage_changes',
  );

  static final ValueNotifier<List<SupportedDocument>?> documentsNotifier =
      ValueNotifier<List<SupportedDocument>?>(null);
  static List<SupportedDocument>? _cachedDocuments;
  static Future<List<SupportedDocument>?>? _cacheRead;
  static Future<List<SupportedDocument>>? _activeRefresh;
  static StreamSubscription<dynamic>? _storageChangesSubscription;
  static DateTime? _lastRefresh;

  static void startWatchingForStorageChanges() {
    if (!Platform.isAndroid || _storageChangesSubscription != null) return;
    _storageChangesSubscription = _storageChangesChannel
        .receiveBroadcastStream()
        .listen((_) {
          unawaited(
            refreshSupportedDocuments().catchError((Object error) {
              debugPrint('Could not update the document index: $error');
              return _cachedDocuments ?? const <SupportedDocument>[];
            }),
          );
        }, onError: (Object error) {
          debugPrint('Could not watch storage changes: $error');
        });
  }

  /// Returns the saved index immediately when available. A stale index triggers
  /// one background refresh shared by every screen using this service.
  static Future<List<SupportedDocument>> findSupportedDocuments({
    bool forceRefresh = false,
  }) async {
    if (!await FileAccessPermissionService.hasFileAccess()) return [];

    if (forceRefresh) return refreshSupportedDocuments();

    final inMemory = _cachedDocuments;
    if (inMemory != null) {
      _refreshInBackgroundIfStale();
      return inMemory;
    }

    final diskCache = await (_cacheRead ??= _readCache());
    if (diskCache != null) {
      final refreshedWhileLoading = _cachedDocuments;
      if (refreshedWhileLoading == null) _setCachedDocuments(diskCache);
      // The saved index may have changed while the process was not running.
      _refreshInBackgroundIfStale(force: true);
      return _cachedDocuments ?? diskCache;
    }

    return refreshSupportedDocuments();
  }

  /// Rebuilds the index. Concurrent callers share the same scan.
  static Future<List<SupportedDocument>> refreshSupportedDocuments() async {
    if (!await FileAccessPermissionService.hasFileAccess()) return [];
    final refresh = _activeRefresh ??= _scanAndSaveDocuments();
    try {
      return await refresh;
    } finally {
      if (identical(_activeRefresh, refresh)) _activeRefresh = null;
    }
  }

  static Future<Map<String, int>> countSupportedDocuments() async {
    final documents = await findSupportedDocuments();
    return countsForDocuments(documents);
  }

  /// Removes a deleted or trashed document path from the in-memory and disk index immediately.
  static Future<void> removeDocument(String path) async {
    final target = path.replaceAll('\\', '/');
    final inMemory = _cachedDocuments;
    if (inMemory != null) {
      final updated = inMemory
          .where((doc) => doc.path.replaceAll('\\', '/') != target)
          .toList();
      if (updated.length != inMemory.length) {
        _setCachedDocuments(updated);
        await _writeCache(updated);
      }
      return;
    }

    try {
      final diskCache = await _readCache();
      if (diskCache == null) return;
      final updated = diskCache
          .where((doc) => doc.path.replaceAll('\\', '/') != target)
          .toList();
      if (updated.length != diskCache.length) {
        _setCachedDocuments(updated);
        await _writeCache(updated);
      }
    } on MissingPluginException {
      // Safe in minimal test harnesses without path_provider.
    }
  }

  /// Adds or replaces a restored document in the in-memory and disk index immediately.
  static Future<void> addOrUpdateDocument(SupportedDocument document) async {
    if (document.category == 'other' ||
        isImageFileName(document.name)) {
      return;
    }
    final target = document.path.replaceAll('\\', '/');
    List<SupportedDocument>? base = _cachedDocuments;
    if (base == null) {
      try {
        base = await _readCache();
      } on MissingPluginException {
        return;
      }
    }
    if (base == null) {
      final single = [document];
      _setCachedDocuments(single);
      await _writeCache(single);
      return;
    }
    final updated = base
        .where((doc) => doc.path.replaceAll('\\', '/') != target)
        .toList()
      ..add(document)
      ..sort((a, b) => b.modified.compareTo(a.modified));
    _setCachedDocuments(updated);
    await _writeCache(updated);
  }

  static Map<String, int> countsForDocuments(
    Iterable<SupportedDocument> documents,
  ) {
    final counts = Map<String, int>.from(_emptyCounts);
    for (final document in documents) {
      counts['all'] = counts['all']! + 1;
      counts[document.category] = counts[document.category]! + 1;
    }
    return counts;
  }

  static bool isImageFileName(String fileName) {
    final extension = _extensionOf(fileName);
    return const {
      'jpg', 'jpeg', 'png', 'ico', 'gif', 'bmp', 'webp', 'tif', 'tiff',
      'heic', 'heif', 'avif', 'svg', 'raw', 'dng',
    }.contains(extension);
  }

  static void _refreshInBackgroundIfStale({bool force = false}) {
    final lastRefresh = _lastRefresh;
    if (force ||
        lastRefresh == null ||
        DateTime.now().difference(lastRefresh) >= _refreshInterval) {
      unawaited(
        refreshSupportedDocuments().catchError((Object error) {
          debugPrint('Could not refresh device document index: $error');
          return _cachedDocuments ?? const <SupportedDocument>[];
        }),
      );
    }
  }

  static Future<List<SupportedDocument>> _scanAndSaveDocuments() async {
    try {
      final indexedDocuments = await _scanAndroidMediaIndex();
      final documents = indexedDocuments ?? await _scanFilesystem();
      documents.sort((a, b) => b.modified.compareTo(a.modified));
      _setCachedDocuments(documents);
      _lastRefresh = DateTime.now();
      await _writeCache(documents);
      return documents;
    } catch (error) {
      debugPrint('Could not list device documents: $error');
      return _cachedDocuments ?? const <SupportedDocument>[];
    }
  }

  static Future<List<SupportedDocument>?> _scanAndroidMediaIndex() async {
    if (!Platform.isAndroid) return null;
    try {
      final rows = await _platformChannel.invokeListMethod<dynamic>(
        'scanDocuments',
      );
      if (rows == null) return null;
      return rows.map((row) {
        final item = Map<String, dynamic>.from(row as Map);
        return SupportedDocument(
          path: item['path'] as String,
          name: item['name'] as String,
          category: item['category'] as String,
          sizeBytes: (item['sizeBytes'] as num).toInt(),
          modified: DateTime.fromMillisecondsSinceEpoch(
            (item['modifiedMillis'] as num).toInt(),
          ),
        );
      }).toList();
    } on PlatformException catch (error) {
      debugPrint('Media index unavailable, scanning storage directly: $error');
      return null;
    } on MissingPluginException {
      return null;
    } on TypeError {
      return null;
    }
  }

  static Future<List<SupportedDocument>> _scanFilesystem() async {
    final storageRoots = await _getStorageRoots();
    final results = await Future.wait(
      storageRoots.map((root) => compute(_scanDocumentsInRoot, root)),
    );
    final uniqueDocuments = <String, SupportedDocument>{};
    for (final volume in results) {
      for (final item in volume) {
        final document = SupportedDocument(
          path: item['path']! as String,
          name: item['name']! as String,
          category: item['category']! as String,
          sizeBytes: item['sizeBytes']! as int,
          modified: DateTime.fromMillisecondsSinceEpoch(
            item['modifiedMillis']! as int,
          ),
        );
        uniqueDocuments[document.path] = document;
      }
    }
    return uniqueDocuments.values.toList();
  }

  static Future<List<SupportedDocument>?> _readCache() async {
    try {
      final file = await _cacheFile();
      if (!await file.exists()) return null;
      final decoded = jsonDecode(await file.readAsString()) as List<dynamic>;
      final documents = decoded.map((entry) {
        final item = Map<String, dynamic>.from(entry as Map);
        return SupportedDocument(
          path: item['path'] as String,
          name: item['name'] as String,
          category: item['category'] as String,
          sizeBytes: item['sizeBytes'] as int,
          modified: DateTime.fromMillisecondsSinceEpoch(
            item['modifiedMillis'] as int,
          ),
        );
      }).toList();
      _lastRefresh = (await file.stat()).modified;
      return documents;
    } on FormatException {
      return null;
    } on FileSystemException {
      return null;
    } on TypeError {
      return null;
    }
  }

  static Future<void> _writeCache(List<SupportedDocument> documents) async {
    try {
      final file = await _cacheFile();
      await file.parent.create(recursive: true);
      final contents = jsonEncode(
        documents
            .map(
              (document) => {
                'path': document.path,
                'name': document.name,
                'category': document.category,
                'sizeBytes': document.sizeBytes,
                'modifiedMillis': document.modified.millisecondsSinceEpoch,
              },
            )
            .toList(),
      );
      await file.writeAsString(contents, flush: true);
    } on FileSystemException catch (error) {
      debugPrint('Could not save device document index: $error');
    } on MissingPluginException {
      // Safe in minimal test harnesses without path_provider.
    }
  }

  static Future<File> _cacheFile() async {
    final supportDirectory = await getApplicationSupportDirectory();
    return File('${supportDirectory.path}/$_cacheFileName');
  }

  static void _setCachedDocuments(List<SupportedDocument> documents) {
    final snapshot = List<SupportedDocument>.unmodifiable(documents);
    _cachedDocuments = snapshot;
    documentsNotifier.value = snapshot;
  }

  static Future<Set<String>> _getStorageRoots() async {
    final storageRoots = <String>{'/storage/emulated/0'};
    final appExternalDirectories = await getExternalStorageDirectories();
    if (appExternalDirectories != null) {
      for (final appDirectory in appExternalDirectories) {
        var storageRoot = Directory(appDirectory.path);
        for (var level = 0; level < 4; level++) {
          storageRoot = storageRoot.parent;
        }
        storageRoots.add(storageRoot.path);
      }
    }
    return storageRoots;
  }
}

class SupportedDocument {
  const SupportedDocument({
    required this.path,
    required this.name,
    required this.category,
    required this.sizeBytes,
    required this.modified,
  });

  final String path;
  final String name;
  final String category;
  final int sizeBytes;
  final DateTime modified;
}

Future<List<Map<String, Object>>> _scanDocumentsInRoot(String rootPath) async {
  final documents = <Map<String, Object>>[];
  final pendingDirectories = <Directory>[Directory(rootPath)];

  while (pendingDirectories.isNotEmpty) {
    final directory = pendingDirectories.removeLast();
    try {
      await for (final entity in directory.list(followLinks: false)) {
        if (entity is Directory) {
          final normalizedPath = entity.path.replaceAll('\\', '/');
          if (normalizedPath.endsWith('/Android/data') ||
              normalizedPath.endsWith('/Android/obb')) {
            continue;
          }
          pendingDirectories.add(entity);
          continue;
        }
        if (entity is! File) continue;

        final filename = entity.uri.pathSegments.isEmpty
            ? entity.path
            : entity.uri.pathSegments.last;
        final category = _categoryForExtension(_extensionOf(filename));
        if (category == null) continue;

        try {
          final stat = await entity.stat();
          documents.add({
            'path': entity.path,
            'name': filename,
            'category': category,
            'sizeBytes': stat.size,
            'modifiedMillis': stat.modified.millisecondsSinceEpoch,
          });
        } on FileSystemException {
          // A file can disappear or become inaccessible during a scan.
        }
      }
    } on FileSystemException {
      // Keep scanning other accessible directories.
    }
  }

  return documents;
}

String _extensionOf(String filename) {
  final dot = filename.lastIndexOf('.');
  if (dot < 0 || dot == filename.length - 1) return '';
  return filename.substring(dot + 1).toLowerCase();
}

// String? _categoryForExtension(String extension) {
//   return switch (extension) {
//     'pdf' => 'pdf',
//     'doc' || 'docx' => 'word',
//     'xls' || 'xlsx' || 'xlsm' || 'xlsb' => 'excel',
//     'ppt' || 'pptx' || 'pptm' || 'pps' || 'ppsx' => 'ppt',
//     'txt' => 'txt',
//     _ => null,
//   };
// }

String? _categoryForExtension(String extension){
  return switch(extension){
    'pdf' => 'pdf',
    'doc' || 'docx' || 'rtf' || 'odt' => 'word',
    'xls' || 'xlsx' || 'csv' || 'ods' => 'excel',
    'ppt' || 'pptx' || 'pps' || 'ppsx' || 'odp' => 'ppt',
    'txt' || 'md' || 'log' => 'txt',
    _ => null,
  };
}