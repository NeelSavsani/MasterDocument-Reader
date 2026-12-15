import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:masterdocumentreader/services/image_pdf_generation_service.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf_document/pdf_document.dart' as pdfopt;
import 'package:pdfrx/pdfrx.dart';

enum PdfCompressionProfile { small, medium, large }

extension PdfCompressionProfileLabel on PdfCompressionProfile {
  String get label => switch (this) {
    PdfCompressionProfile.small => 'Small size',
    PdfCompressionProfile.medium => 'Medium size',
    PdfCompressionProfile.large => 'Large size',
  };

  String get qualityLabel => switch (this) {
    PdfCompressionProfile.small => 'Low quality',
    PdfCompressionProfile.medium => 'Good quality',
    PdfCompressionProfile.large => 'Best quality',
  };
}

class PdfCompressionResult {
  const PdfCompressionResult({
    required this.path,
    required this.fileName,
    required this.originalFileName,
    required this.profile,
    required this.originalSizeBytes,
    required this.compressedSizeBytes,
  });

  final String path;
  final String fileName;
  final String originalFileName;
  final PdfCompressionProfile profile;
  final int originalSizeBytes;
  final int compressedSizeBytes;

  int get savedBytes =>
      (originalSizeBytes - compressedSizeBytes).clamp(0, originalSizeBytes);

  double get reductionPercentage =>
      originalSizeBytes <= 0 ? 0 : (savedBytes / originalSizeBytes) * 100;

  bool get wasReduced => compressedSizeBytes < originalSizeBytes;
}

/// Compresses locally and publishes a new PDF in Downloads. The source is
/// read before isolate dispatch and is never modified.
class PdfCompressionService {
  PdfCompressionService._();

  static Future<PdfCompressionResult> compress({
    required String sourcePath,
    required String sourceName,
    required PdfCompressionProfile profile,
  }) async {
    final source = File(sourcePath);
    if (!await source.exists()) {
      throw FileSystemException('The selected PDF is unavailable.', sourcePath);
    }
    final originalSize = await source.length();
    final sourceBytes = await source.readAsBytes();
    if (sourceBytes.length < 8 ||
        !String.fromCharCodes(sourceBytes.take(5)).startsWith('%PDF-')) {
      throw const FormatException('The selected file is not a valid PDF.');
    }

    final result = await compute(_compressPdfBytes, <String, Object>{
      'bytes': sourceBytes,
      'profile': profile.index,
    });
    final pdfBytes = result['bytes']! as Uint8List;
    final pageCount = result['pageCount']! as int;
    if (pdfBytes.length < 8 ||
        !String.fromCharCodes(pdfBytes.take(5)).startsWith('%PDF-')) {
      throw const FormatException(
        'The PDF optimizer returned an invalid file.',
      );
    }

    final directory = await getTemporaryDirectory();
    final baseName = _compressedBaseName(sourceName);
    final temporary = File(
      '${directory.path}${Platform.pathSeparator}'
      '${baseName}_${DateTime.now().microsecondsSinceEpoch}.pdf',
    );
    try {
      await temporary.writeAsBytes(pdfBytes, flush: true);
      await pdfrxFlutterInitialize();
      final verified = await PdfDocument.openFile(
        temporary.path,
        useProgressiveLoading: false,
      );
      try {
        if (verified.pages.length != pageCount) {
          throw const FormatException(
            'Compression changed the number of pages in the PDF.',
          );
        }
        if (verified.pages.isEmpty) {
          throw const FormatException('The compressed PDF has no pages.');
        }
      } finally {
        await verified.dispose();
      }

      String? savedPath;
      String? savedName;
      for (var suffix = 1; suffix <= 100; suffix++) {
        final candidate = suffix == 1 ? baseName : '${baseName}_$suffix';
        try {
          savedPath = await ImagePdfGenerationService.publishTemporaryPdf(
            temporary.path,
            '$candidate.pdf',
          );
          savedName = '$candidate.pdf';
          break;
        } on PlatformException catch (error) {
          if (error.code != 'FILE_EXISTS' || suffix == 100) rethrow;
        }
      }
      if (savedPath == null || savedName == null) {
        throw StateError('Could not choose a unique filename for the PDF.');
      }
      final outputFile = File(savedPath);
      final outputSize = await outputFile.exists()
          ? await outputFile.length()
          : pdfBytes.length;
      return PdfCompressionResult(
        path: savedPath,
        fileName: savedName,
        originalFileName: sourceName,
        profile: profile,
        originalSizeBytes: originalSize,
        compressedSizeBytes: outputSize,
      );
    } finally {
      if (await temporary.exists()) {
        try {
          await temporary.delete();
        } on FileSystemException {
          // Publishing succeeded; temporary cleanup must not hide that result.
        }
      }
    }
  }

  static String _compressedBaseName(String sourceName) {
    final stem = sourceName
        .replaceFirst(RegExp(r'\.pdf$', caseSensitive: false), '')
        .trim();
    if (stem.isEmpty || RegExp(r'[<>:"/\\|?*\x00-\x1F]').hasMatch(stem)) {
      throw const FormatException('The source filename cannot be used.');
    }
    return '${stem}_compressed';
  }
}

Map<String, Object> _compressPdfBytes(Map<String, Object> input) {
  final bytes = input['bytes']! as Uint8List;
  final profile = PdfCompressionProfile.values[input['profile']! as int];
  final document = pdfopt.PdfDocument.open(bytes);
  final pageCount = document.pageCount;
  final options = switch (profile) {
    PdfCompressionProfile.small => pdfopt.PdfCompressionPreset.screen.options,
    PdfCompressionProfile.medium => pdfopt.PdfCompressionPreset.ebook.options,
    // Structural cleanup stays enabled, but image samples are left untouched.
    PdfCompressionProfile.large => const pdfopt.PdfCompressionOptions(),
  };
  final result = pdfopt.PdfCompressor.optimize(document, options: options);
  return <String, Object>{'bytes': result.bytes, 'pageCount': pageCount};
}
