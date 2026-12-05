import 'dart:io';

import 'package:flutter/foundation.dart';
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
    'image': 0,
  };

  static Future<Map<String, int>> countSupportedDocuments() async {
    try {
      if (!await FileAccessPermissionService.hasFileAccess()) {
        return _emptyCounts;
      }

      // Include Android's primary shared-storage root explicitly. The paths
      // returned by path_provider are app-specific directories and may be
      // unavailable on some devices even when all-files access is granted.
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

      final volumeCounts = await Future.wait(
        storageRoots.map((root) => compute(_scanStorageRoot, root)),
      );
      final combinedCounts = Map<String, int>.from(_emptyCounts);
      for (final counts in volumeCounts) {
        for (final category in combinedCounts.keys) {
          combinedCounts[category] =
              combinedCounts[category]! + counts[category]!;
        }
      }
      return combinedCounts;
    } catch (error) {
      debugPrint('Could not scan device storage: $error');
      return _emptyCounts;
    }
  }

  static Future<List<SupportedDocument>> findSupportedDocuments() async {
    try {
      if (!await FileAccessPermissionService.hasFileAccess()) return [];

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
      final documents = uniqueDocuments.values.toList()
        ..sort((a, b) => b.modified.compareTo(a.modified));
      return documents;
    } catch (error) {
      debugPrint('Could not list device documents: $error');
      return [];
    }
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

Future<Map<String, int>> _scanStorageRoot(String rootPath) async {
  final counts = Map<String, int>.from(DocumentScannerService._emptyCounts);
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
        final extension = _extensionOf(filename);
        final category = _categoryForExtension(extension);
        if (category == null) continue;

        counts[category] = counts[category]! + 1;
        counts['all'] = counts['all']! + 1;
      }
    } on FileSystemException {
      // Continue scanning accessible folders if one path is unavailable.
    }
  }

  return counts;
}

String _extensionOf(String filename) {
  final dot = filename.lastIndexOf('.');
  if (dot < 0 || dot == filename.length - 1) return '';
  return filename.substring(dot + 1).toLowerCase();
}

String? _categoryForExtension(String extension) {
  return switch (extension) {
    'pdf' => 'pdf',
    'doc' || 'docx' => 'word',
    'xls' || 'xlsx' || 'xlsm' || 'xlsb' => 'excel',
    'ppt' || 'pptx' || 'pptm' || 'pps' || 'ppsx' => 'ppt',
    'txt' => 'txt',
    'jpg' || 'jpeg' || 'png' || 'ico' => 'image',
    _ => null,
  };
}
