import 'dart:io';

import 'package:flutter/foundation.dart';

class StorageDirectory {
  const StorageDirectory({
    required this.path,
    required this.name,
    required this.fileCount,
  });

  final String path;
  final String name;
  final int fileCount;
}

class DirectoryScannerService {
  DirectoryScannerService._();

  static Future<List<StorageDirectory>> listDirectories(String path) async {
    final entries = await compute(_scanDirectories, path);
    return entries
        .map(
          (entry) => StorageDirectory(
            path: entry['path']! as String,
            name: entry['name']! as String,
            fileCount: entry['fileCount']! as int,
          ),
        )
        .toList();
  }
}

Future<List<Map<String, Object>>> _scanDirectories(String path) async {
  final directories = <Map<String, Object>>[];
  try {
    await for (final entity
        in Directory(path).list(followLinks: false, recursive: false)) {
      if (entity is! Directory) continue;
      final segments = entity.path
          .replaceAll('\\', '/')
          .split('/')
          .where((segment) => segment.isNotEmpty)
          .toList();
      final name = segments.isEmpty ? entity.path : segments.last;
      directories.add({
        'path': entity.path,
        'name': name,
        'fileCount': await _countDirectFiles(entity),
      });
    }
  } on FileSystemException {
    return directories;
  }

  directories.sort(
    (a, b) =>
        (a['name']! as String).toLowerCase().compareTo(
          (b['name']! as String).toLowerCase(),
        ),
  );
  return directories;
}

Future<int> _countDirectFiles(Directory directory) async {
  var count = 0;
  try {
    await for (final entity
        in directory.list(followLinks: false, recursive: false)) {
      if (entity is File) count++;
    }
  } on FileSystemException {
    // Unreadable folders remain visible with a count of zero.
  }
  return count;
}
