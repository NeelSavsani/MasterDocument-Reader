import 'dart:io';

import 'package:flutter/foundation.dart';

import 'document_scanner_service.dart';

class StorageDirectory {
  const StorageDirectory({
    required this.path,
    required this.name,
    required this.itemCount,
  });

  final String path;
  final String name;
  final int itemCount;
}

class StorageSearchResults {
  const StorageSearchResults({required this.directories, required this.files});

  final List<StorageDirectory> directories;
  final List<SupportedDocument> files;
}

class DirectoryScannerService {
  DirectoryScannerService._();

  static Future<List<StorageDirectory>> listDirectories(String path) async {
    final contents = await listDirectoryContents(path);
    return contents.directories;
  }

  static Future<StorageSearchResults> listDirectoryContents(String path) async {
    final result = await compute(_scanDirectoryContents, path);
    return _toSearchResults(result);
  }

  static Future<StorageSearchResults> searchStorage(
    String rootPath,
    String query,
  ) async {
    final result = await compute(
      _searchStorage,
      <String, String>{'rootPath': rootPath, 'query': query},
    );
    return _toSearchResults(result);
  }

  static StorageSearchResults _toSearchResults(Map<String, Object> result) {
    final directoryEntries = result['directories']! as List;
    final fileEntries = result['files']! as List;
    return StorageSearchResults(
      directories: _toStorageDirectories(
        directoryEntries.cast<Map<String, Object>>(),
      ),
      files: fileEntries.map((entry) {
        final file = Map<String, Object>.from(entry as Map);
        return SupportedDocument(
          path: file['path']! as String,
          name: file['name']! as String,
          category: file['category']! as String,
          sizeBytes: file['sizeBytes']! as int,
          modified: DateTime.fromMillisecondsSinceEpoch(
            file['modifiedMillis']! as int,
          ),
        );
      }).toList(),
    );
  }

  static List<StorageDirectory> _toStorageDirectories(
    List<Map<String, Object>> entries,
  ) {
    return entries
        .map(
          (entry) => StorageDirectory(
            path: entry['path']! as String,
            name: entry['name']! as String,
            itemCount: entry['itemCount']! as int,
          ),
        )
        .toList();
  }
}

Future<Map<String, Object>> _scanDirectoryContents(String path) async {
  final directories = <Map<String, Object>>[];
  final files = <Map<String, Object>>[];
  try {
    await for (final entity
        in Directory(path).list(followLinks: false, recursive: false)) {
      if (entity is Directory) {
        final segments = entity.path
            .replaceAll('\\', '/')
            .split('/')
            .where((segment) => segment.isNotEmpty)
            .toList();
        directories.add({
          'path': entity.path,
          'name': segments.isEmpty ? entity.path : segments.last,
          'itemCount': await _countDirectItems(entity),
        });
      } else if (entity is File) {
        final name = entity.uri.pathSegments.isEmpty
            ? entity.path
            : entity.uri.pathSegments.last;
        if (DocumentScannerService.isImageFileName(name)) continue;
        final category = _documentCategoryForName(name) ?? 'other';
        try {
          final stat = await entity.stat();
          files.add({
            'path': entity.path,
            'name': name,
            'category': category,
            'sizeBytes': stat.size,
            'modifiedMillis': stat.modified.millisecondsSinceEpoch,
          });
        } on FileSystemException {
          // Skip files that disappear or become inaccessible during the read.
        }
      }
    }
  } on FileSystemException {
    return {'directories': directories, 'files': files};
  }

  directories.sort(
    (a, b) => (a['name']! as String).toLowerCase().compareTo(
      (b['name']! as String).toLowerCase(),
    ),
  );
  files.sort(
    (a, b) => (b['modifiedMillis']! as int).compareTo(
      a['modifiedMillis']! as int,
    ),
  );
  return {'directories': directories, 'files': files};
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
        'itemCount': await _countDirectItems(entity),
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

Future<Map<String, Object>> _searchStorage(
  Map<String, String> arguments,
) async {
  final rootPath = arguments['rootPath']!;
  final query = arguments['query']!.toLowerCase();
  final directoryMatches = <Map<String, Object>>[];
  final fileMatches = <Map<String, Object>>[];
  final pendingDirectories = <Directory>[Directory(rootPath)];

  while (pendingDirectories.isNotEmpty) {
    final parent = pendingDirectories.removeLast();
    try {
      await for (final entity in parent.list(followLinks: false)) {
        if (entity is Directory) {
          final normalizedPath = entity.path.replaceAll('\\', '/');
          if (normalizedPath.endsWith('/Android/data') ||
              normalizedPath.endsWith('/Android/obb')) {
            continue;
          }

          pendingDirectories.add(entity);
          final segments = normalizedPath
              .split('/')
              .where((segment) => segment.isNotEmpty)
              .toList();
          final name = segments.isEmpty ? entity.path : segments.last;
          if (name.toLowerCase().contains(query)) {
            directoryMatches.add({
              'path': entity.path,
              'name': name,
              'itemCount': await _countDirectItems(entity),
            });
          }
        } else if (entity is File) {
          final name = entity.uri.pathSegments.isEmpty
              ? entity.path
              : entity.uri.pathSegments.last;
          if (DocumentScannerService.isImageFileName(name)) continue;
          final category = _documentCategoryForName(name) ?? 'other';
          if (name.toLowerCase().contains(query)) {
            try {
              final stat = await entity.stat();
              fileMatches.add({
                'path': entity.path,
                'name': name,
                'category': category,
                'sizeBytes': stat.size,
                'modifiedMillis': stat.modified.millisecondsSinceEpoch,
              });
            } on FileSystemException {
              // Skip files that disappear or become inaccessible mid-scan.
            }
          }
        }
      }
    } on FileSystemException {
      // Keep searching other accessible directories.
    }
  }

  directoryMatches.sort(
    (a, b) => (a['name']! as String).toLowerCase().compareTo(
      (b['name']! as String).toLowerCase(),
    ),
  );
  fileMatches.sort(
    (a, b) => (b['modifiedMillis']! as int).compareTo(
      a['modifiedMillis']! as int,
    ),
  );
  return {'directories': directoryMatches, 'files': fileMatches};
}

String? _documentCategoryForName(String name) {
  final dot = name.lastIndexOf('.');
  if (dot < 0 || dot == name.length - 1) return null;
  return switch (name.substring(dot + 1).toLowerCase()) {
    'pdf' => 'pdf',
    'doc' || 'docx' => 'word',
    'xls' || 'xlsx' || 'xlsm' || 'xlsb' => 'excel',
    'ppt' || 'pptx' || 'pptm' || 'pps' || 'ppsx' => 'ppt',
    'txt' => 'txt',
    _ => null,
  };
}

Future<int> _countDirectItems(Directory directory) async {
  var count = 0;
  try {
    await for (final entity
        in directory.list(followLinks: false, recursive: false)) {
      if (entity is Directory ||
          (entity is File &&
              !DocumentScannerService.isImageFileName(entity.path))) {
        count++;
      }
    }
  } on FileSystemException {
    // Unreadable folders remain visible with a count of zero.
  }
  return count;
}
