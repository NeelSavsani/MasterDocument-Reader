import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'document_scanner_service.dart';

class RecentDocument {
  const RecentDocument({required this.document, required this.openedAt});

  final SupportedDocument document;
  final DateTime openedAt;
}

class RecentFilesService {
  RecentFilesService._();

  static const _storageKey = 'recent_documents_v1';
  static final ValueNotifier<int> changesNotifier = ValueNotifier<int>(0);

  static Future<List<RecentDocument>> getRecentDocuments() async {
    final encoded = await SharedPreferencesAsync().getString(_storageKey);
    if (encoded == null || encoded.isEmpty) return [];

    try {
      final entries = jsonDecode(encoded) as List<dynamic>;
      final recent = entries.map((entry) {
        final data = Map<String, dynamic>.from(entry as Map);
        return RecentDocument(
          document: SupportedDocument(
            path: data['path'] as String,
            name: data['name'] as String,
            category: data['category'] as String,
            sizeBytes: data['sizeBytes'] as int,
            modified: DateTime.fromMillisecondsSinceEpoch(
              data['modifiedMillis'] as int,
            ),
          ),
          openedAt: DateTime.fromMillisecondsSinceEpoch(
            data['openedAtMillis'] as int,
          ),
        );
      }).toList();
      return recent
          .where(
            (entry) =>
                entry.document.category != 'image' &&
                !DocumentScannerService.isImageFileName(entry.document.name),
          )
          .toList();
    } on FormatException {
      return [];
    } on TypeError {
      return [];
    }
  }

  static Future<void> recordOpened(SupportedDocument document) async {
    final recent = await getRecentDocuments();
    recent.removeWhere((entry) => entry.document.path == document.path);
    recent.insert(
      0,
      RecentDocument(document: document, openedAt: DateTime.now()),
    );
    if (recent.length > 100) recent.removeRange(100, recent.length);

    final encoded = jsonEncode(
      recent
          .map(
            (entry) => {
              'path': entry.document.path,
              'name': entry.document.name,
              'category': entry.document.category,
              'sizeBytes': entry.document.sizeBytes,
              'modifiedMillis': entry.document.modified.millisecondsSinceEpoch,
              'openedAtMillis': entry.openedAt.millisecondsSinceEpoch,
            },
          )
          .toList(),
    );
    await SharedPreferencesAsync().setString(_storageKey, encoded);
    changesNotifier.value++;
  }

  /// Removes a recent entry matching [path] if present.
  static Future<void> removeRecent(String path) async {
    final target = path.replaceAll('\\', '/');
    final recent = await getRecentDocuments();
    final updated = recent
        .where((entry) => entry.document.path.replaceAll('\\', '/') != target)
        .toList();
    if (updated.length == recent.length) return;

    final encoded = jsonEncode(
      updated
          .map(
            (entry) => {
              'path': entry.document.path,
              'name': entry.document.name,
              'category': entry.document.category,
              'sizeBytes': entry.document.sizeBytes,
              'modifiedMillis': entry.document.modified.millisecondsSinceEpoch,
              'openedAtMillis': entry.openedAt.millisecondsSinceEpoch,
            },
          )
          .toList(),
    );
    await SharedPreferencesAsync().setString(_storageKey, encoded);
    changesNotifier.value++;
  }
}
