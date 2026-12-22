import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'document_scanner_service.dart';

class BookmarkService {
  BookmarkService._();

  static const _storageKey = 'bookmarked_documents_v1';
  static final ValueNotifier<int> changesNotifier = ValueNotifier<int>(0);

  static Future<List<SupportedDocument>> getBookmarks() async {
    final preferences = SharedPreferencesAsync();
    final encoded = await preferences.getString(_storageKey);
    if (encoded == null || encoded.isEmpty) return [];

    try {
      final entries = jsonDecode(encoded) as List<dynamic>;
      final documents = entries.map((entry) {
        final data = Map<String, dynamic>.from(entry as Map);
        return SupportedDocument(
          path: data['path'] as String,
          name: data['name'] as String,
          category: data['category'] as String,
          sizeBytes: data['sizeBytes'] as int,
          modified: DateTime.fromMillisecondsSinceEpoch(
            data['modifiedMillis'] as int,
          ),
        );
      }).toList();
      return documents
          .where(
            (document) =>
                document.category != 'image' &&
                !DocumentScannerService.isImageFileName(document.name),
          )
          .toList();
    } on FormatException {
      return [];
    } on TypeError {
      return [];
    }
  }

  static Future<void> setBookmarked(
    SupportedDocument document, {
    required bool bookmarked,
  }) async {
    final documents = await getBookmarks();
    documents.removeWhere((item) => item.path == document.path);
    if (bookmarked) documents.add(document);

    final encoded = jsonEncode(
      documents
          .map(
            (item) => {
              'path': item.path,
              'name': item.name,
              'category': item.category,
              'sizeBytes': item.sizeBytes,
              'modifiedMillis': item.modified.millisecondsSinceEpoch,
            },
          )
          .toList(),
    );
    await SharedPreferencesAsync().setString(_storageKey, encoded);
    changesNotifier.value++;
  }

  /// Removes a bookmark matching [path] if present.
  static Future<void> removeBookmark(String path) async {
    final target = path.replaceAll('\\', '/');
    final documents = await getBookmarks();
    final updated = documents
        .where((item) => item.path.replaceAll('\\', '/') != target)
        .toList();
    if (updated.length == documents.length) return;

    final encoded = jsonEncode(
      updated
          .map(
            (item) => {
              'path': item.path,
              'name': item.name,
              'category': item.category,
              'sizeBytes': item.sizeBytes,
              'modifiedMillis': item.modified.millisecondsSinceEpoch,
            },
          )
          .toList(),
    );
    await SharedPreferencesAsync().setString(_storageKey, encoded);
    changesNotifier.value++;
  }
}
