import 'dart:io';

import 'package:flutter/services.dart';
import 'package:masterdocumentreader/services/document_scanner_service.dart';
import 'package:masterdocumentreader/services/image_pdf_generation_service.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdfrx/pdfrx.dart';

/// Merges PDF pages with PDFium through the app's existing pdfrx dependency.
/// Pages remain vector/native PDF content; the source files are never changed.
class PdfMergeService {
  PdfMergeService._();

  static Future<int> pageCount(String path) async {
    await pdfrxFlutterInitialize();
    final document = await PdfDocument.openFile(
      path,
      useProgressiveLoading: false,
    );
    try {
      return document.pages.length;
    } finally {
      await document.dispose();
    }
  }

  static Future<String> merge(
    List<SupportedDocument> documents, {
    required String outputBaseName,
  }) async {
    if (documents.length < 2) {
      throw ArgumentError('Select at least two PDF files to merge.');
    }
    final paths = documents.map((document) => document.path).toSet();
    if (paths.length != documents.length) {
      throw ArgumentError('A PDF has been selected more than once.');
    }
    for (final document in documents) {
      if (document.category != 'pdf' || !await File(document.path).exists()) {
        throw FileSystemException(
          'A selected PDF is unavailable.',
          document.path,
        );
      }
    }

    await pdfrxFlutterInitialize();
    PdfDocument? destination;
    final sources = <PdfDocument>[];
    File? temporaryFile;
    try {
      destination = await PdfDocument.createNew(
        sourceName: 'mdr-merge-${DateTime.now().microsecondsSinceEpoch}',
      );
      for (final document in documents) {
        final source = await PdfDocument.openFile(
          document.path,
          useProgressiveLoading: false,
        );
        sources.add(source);
        if (source.pages.isEmpty) {
          throw FormatException('"${document.name}" has no readable pages.');
        }
      }

      destination.pages = [for (final source in sources) ...source.pages];
      if (!await destination.assemble()) {
        throw StateError('PDFium could not assemble the selected pages.');
      }
      final pdfBytes = await destination.encodePdf();
      if (pdfBytes.length < 8 ||
          !String.fromCharCodes(pdfBytes.take(5)).startsWith('%PDF-')) {
        throw const FormatException('The merged document is not a valid PDF.');
      }

      final tempDirectory = await getTemporaryDirectory();
      final safeBaseName = _validatedBaseName(outputBaseName);
      temporaryFile = File(
        '${tempDirectory.path}${Platform.pathSeparator}'
        '${safeBaseName}_${DateTime.now().microsecondsSinceEpoch}.pdf',
      );
      await temporaryFile.writeAsBytes(pdfBytes, flush: true);

      // Downloads publication rejects collisions. Retry with a numbered name;
      // no existing file is overwritten and the temporary PDF is retained
      // until publication succeeds.
      for (var suffix = 1; suffix <= 100; suffix++) {
        final candidate = suffix == 1
            ? safeBaseName
            : '${safeBaseName}_$suffix';
        try {
          return await ImagePdfGenerationService.publishTemporaryPdf(
            temporaryFile.path,
            '$candidate.pdf',
          );
        } on PlatformException catch (error) {
          if (error.code != 'FILE_EXISTS' || suffix == 100) rethrow;
        }
      }
      throw StateError(
        'Could not choose a unique filename for the merged PDF.',
      );
    } finally {
      if (destination != null) await destination.dispose();
      for (final source in sources.reversed) {
        await source.dispose();
      }
      if (temporaryFile != null && await temporaryFile.exists()) {
        try {
          await temporaryFile.delete();
        } on FileSystemException {
          // A failed cleanup must not hide the merge/publication result.
        }
      }
    }
  }

  static String _validatedBaseName(String value) {
    final name = value.trim().replaceFirst(
      RegExp(r'\.pdf$', caseSensitive: false),
      '',
    );
    if (name.isEmpty || RegExp(r'[<>:"/\\|?*\x00-\x1F]').hasMatch(name)) {
      throw ArgumentError.value(
        value,
        'outputBaseName',
        'Invalid PDF filename.',
      );
    }
    return name;
  }
}
