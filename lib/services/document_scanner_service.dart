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
