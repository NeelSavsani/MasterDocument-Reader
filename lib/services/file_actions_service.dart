import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:masterdocumentreader/screens/viewers/pdf_viewer_screen.dart';
import 'package:masterdocumentreader/screens/viewers/ppt_viewer_screen.dart';
import 'package:masterdocumentreader/screens/viewers/excel_viewer_screen.dart';
import 'package:masterdocumentreader/screens/viewers/txt_viewer_screen.dart';
import 'package:masterdocumentreader/screens/viewers/word_viewer_screen.dart';
import 'package:masterdocumentreader/services/document_scanner_service.dart';
import 'package:masterdocumentreader/services/recent_files_service.dart';

class FileActionsService {
  FileActionsService._();

  static const _channel = MethodChannel('master_document_reader/sharing');

  static Future<void> open(
    BuildContext context,
    SupportedDocument document,
  ) async {
    if (document.category == 'pdf') {
      await RecentFilesService.recordOpened(document);
      if (!context.mounted) return;
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) =>
              PdfViewerScreen(filePath: document.path, fileName: document.name),
        ),
      );
      return;
    }

    if (document.category == 'word') {
      await RecentFilesService.recordOpened(document);
      if (!context.mounted) return;
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => WordViewerScreen(document: document),
        ),
      );
      return;
    }

    if (document.category == 'excel') {
      await RecentFilesService.recordOpened(document);
      if (!context.mounted) return;
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => ExcelViewerScreen(document: document),
        ),
      );
      return;
    }

    if (document.category == 'txt') {
      await RecentFilesService.recordOpened(document);
      if (!context.mounted) return;
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => TxtViewerScreen(document: document),
        ),
      );
      return;
    }

    if (document.category == 'ppt') {
      await RecentFilesService.recordOpened(document);
      if (!context.mounted) return;
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => PptViewerScreen(document: document),
        ),
      );
      return;
    }

    await _invokeFileAction(
      context,
      method: 'openFile',
      document: document,
      failureMessage: 'Unable to open this file.',
    );
  }

  static Future<void> share(BuildContext context, SupportedDocument document) =>
      _invokeFileAction(
        context,
        method: 'shareFile',
        document: document,
        failureMessage: 'Unable to share this file.',
        mimeType: document.category == 'word'
            ? 'application/vnd.openxmlformats-officedocument.wordprocessingml.document'
            : null,
      );

  static Future<void> shareFiles(
    BuildContext context,
    List<String> paths, {
    required List<String> fileNames,
    required String mimeType,
  }) async {
    try {
      await _channel.invokeMethod<void>('shareFiles', <String, Object>{
        'paths': paths,
        'fileNames': fileNames,
        'mimeType': mimeType,
      });
    } on PlatformException catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.message ?? 'Unable to share these files.'),
        ),
      );
    } on MissingPluginException {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sharing is unavailable on this device.')),
      );
    }
  }

  static Future<void> showDetails(
    BuildContext context,
    SupportedDocument document,
  ) => showDocumentDetailsSheet(
    context,
    fileName: document.name,
    filePath: document.path,
    category: document.category,
  );

  static Future<void> _invokeFileAction(
    BuildContext context, {
    required String method,
    required SupportedDocument document,
    required String failureMessage,
    String? mimeType,
  }) async {
    try {
      await _channel.invokeMethod<void>(method, {
        'path': document.path,
        'fileName': document.name,
        'mimeType': ?mimeType,
      });
    } on PlatformException catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message ?? failureMessage)));
    } on MissingPluginException {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(failureMessage)));
    }
  }
}
