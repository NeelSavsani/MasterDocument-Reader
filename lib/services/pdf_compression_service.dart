import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:masterdocumentreader/services/image_pdf_generation_service.dart';
import 'package:native_pdf_kit/native_pdf_kit.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdfrx/pdfrx.dart' as pdfrx;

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

  PdfCompressionSettings get settings => switch (this) {
    PdfCompressionProfile.small => const PdfCompressionSettings(
      maxImageDimension: 1200,
      jpegQuality: 45,
    ),
    PdfCompressionProfile.medium => const PdfCompressionSettings(
      maxImageDimension: 2000,
      jpegQuality: 70,
    ),
    PdfCompressionProfile.large => const PdfCompressionSettings(
      maxImageDimension: 3000,
      jpegQuality: 92,
    ),
  };
}

@immutable
class PdfCompressionSettings {
  const PdfCompressionSettings({
    required this.maxImageDimension,
    required this.jpegQuality,
    this.reduceImages = true,
  });

  final int maxImageDimension;
  final int jpegQuality;
  final bool reduceImages;
}

enum PdfCompressionFailure { noReduction }

class PdfCompressionException implements Exception {
  const PdfCompressionException(this.failure);

  final PdfCompressionFailure failure;

  String get message =>
      'No meaningful file-size reduction was achieved. The PDF may already be optimized or contain unsupported features. The original file was not changed.';

  @override
  String toString() => message;
}

class PdfCompressionResult {
  const PdfCompressionResult({
    required this.path,
    required this.fileName,
    required this.originalFileName,
    required this.profile,
    required this.originalSizeBytes,
    required this.compressedSizeBytes,
    required this.pages,
    required this.imagesReduced,
    required this.streamsRecompressed,
  });

  final String path;
  final String fileName;
  final String originalFileName;
  final PdfCompressionProfile profile;
  final int originalSizeBytes;
  final int compressedSizeBytes;
  final int pages;
  final int imagesReduced;
  final int streamsRecompressed;

  int get savedBytes =>
      (originalSizeBytes - compressedSizeBytes).clamp(0, originalSizeBytes);

  double get reductionPercentage =>
      originalSizeBytes <= 0 ? 0 : (savedBytes / originalSizeBytes) * 100;

  bool get wasReduced => compressedSizeBytes < originalSizeBytes;
}

/// Optimizes a PDF locally and publishes a new copy in Downloads.
///
/// File access stays on the UI isolate. Only PDF bytes and an integer profile
/// index cross the isolate boundary. The optimizer and JPEG work then run in
/// the worker; its Android JNI wrapper uses a process-wide environment that
/// supports calls from worker threads.
class PdfCompressionService {
  PdfCompressionService._();

  static Future<PdfCompressionResult> compress({
    required String sourcePath,
    required String sourceName,
    required PdfCompressionProfile profile,
  }) async {
    final sourceFile = File(sourcePath);
    if (!await sourceFile.exists()) {
      throw FileSystemException('The selected PDF is unavailable.', sourcePath);
    }
    final originalSize = await sourceFile.length();
    if (originalSize == 0) {
      throw const FormatException('The selected PDF is empty.');
    }
    final sourceBytes = await sourceFile.readAsBytes();
    if (!_hasPdfHeader(sourceBytes)) {
      throw const FormatException('The selected file is not a valid PDF.');
    }

    final originalPageSizes = await _readPageSizes(sourcePath);
    final optimized = await compute(_optimizePdfInBackground, <String, Object>{
      'bytes': sourceBytes,
      'profileIndex': profile.index,
    });
    final outputBytes = optimized['bytes']! as Uint8List;
    final pageCount = optimized['pageCount']! as int;
    final changed = optimized['changed']! as bool;
    final imagesReduced = optimized['imagesReduced']! as int;
    final streamsRecompressed = optimized['streamsRecompressed']! as int;

    // The package deliberately returns the source unchanged for unsupported
    // structures and when its rewrite would not reduce the file size.
    if (!changed || outputBytes.length >= sourceBytes.length) {
      throw PdfCompressionException(PdfCompressionFailure.noReduction);
    }
    if (!_hasPdfHeader(outputBytes) || pageCount != originalPageSizes.length) {
      throw const FormatException(
        'The optimizer produced an invalid PDF. The original was not changed.',
      );
    }

    final baseName = _compressedBaseName(sourceName);
    final temporaryDirectory = await getTemporaryDirectory();
    final temporaryFile = File(
      '${temporaryDirectory.path}${Platform.pathSeparator}'
      '${baseName}_${DateTime.now().microsecondsSinceEpoch}.pdf',
    );
    String? publishedPath;
    try {
      await temporaryFile.writeAsBytes(outputBytes, flush: true);
      final outputPageSizes = await _readPageSizes(temporaryFile.path);
      if (!_samePageGeometry(originalPageSizes, outputPageSizes)) {
        throw const FormatException(
          'The optimized PDF changed page dimensions or orientation. The original was not changed.',
        );
      }

      String? publishedName;
      for (var suffix = 1; suffix <= 100; suffix++) {
        final candidate = suffix == 1 ? baseName : '${baseName}_$suffix';
        try {
          publishedPath = await ImagePdfGenerationService.publishTemporaryPdf(
            temporaryFile.path,
            '$candidate.pdf',
          );
          publishedName = '$candidate.pdf';
          break;
        } on PlatformException catch (error) {
          if (error.code != 'FILE_EXISTS' || suffix == 100) rethrow;
        }
      }
      if (publishedPath == null || publishedName == null) {
        throw StateError('Could not choose a unique output filename.');
      }

      final outputFile = File(publishedPath);
      if (!await outputFile.exists()) {
        throw FileSystemException(
          'The compressed PDF was not found in Downloads.',
          publishedPath,
        );
      }
      final outputSize = await outputFile.length();
      if (outputSize <= 0) {
        await outputFile.delete();
        throw const FormatException(
          'The compressed PDF is empty. The original was not changed.',
        );
      }
      if (outputSize >= originalSize) {
        await outputFile.delete();
        throw PdfCompressionException(PdfCompressionFailure.noReduction);
      }

      return PdfCompressionResult(
        path: publishedPath,
        fileName: publishedName,
        originalFileName: sourceName,
        profile: profile,
        originalSizeBytes: originalSize,
        compressedSizeBytes: outputSize,
        pages: pageCount,
        imagesReduced: imagesReduced,
        streamsRecompressed: streamsRecompressed,
      );
    } finally {
      if (await temporaryFile.exists()) {
        try {
          await temporaryFile.delete();
        } on FileSystemException {
          // Cleanup errors must not mask a compression error or success.
        }
      }
    }
  }

  static Future<List<({double width, double height})>> _readPageSizes(
    String path,
  ) async {
    await pdfrx.pdfrxFlutterInitialize();
    final document = await pdfrx.PdfDocument.openFile(
      path,
      useProgressiveLoading: false,
    );
    try {
      if (document.pages.isEmpty) {
        throw const FormatException('The PDF contains no pages.');
      }
      return document.pages
          .map((page) => (width: page.width, height: page.height))
          .toList(growable: false);
    } finally {
      await document.dispose();
    }
  }

  static bool _samePageGeometry(
    List<({double width, double height})> source,
    List<({double width, double height})> output,
  ) {
    if (source.length != output.length) return false;
    for (var i = 0; i < source.length; i++) {
      if ((source[i].width - output[i].width).abs() > .1 ||
          (source[i].height - output[i].height).abs() > .1) {
        return false;
      }
    }
    return true;
  }

  static bool _hasPdfHeader(Uint8List bytes) =>
      bytes.length >= 8 && String.fromCharCodes(bytes.take(5)) == '%PDF-';

  static String _compressedBaseName(String sourceName) {
    final stem = sourceName
        .replaceFirst(RegExp(r'(?:\.pdf)+$', caseSensitive: false), '')
        .trim();
    if (stem.isEmpty || RegExp(r'[<>:"/\\|?*\x00-\x1F]').hasMatch(stem)) {
      throw const FormatException('The source filename cannot be used.');
    }
    return '${stem}_compressed';
  }
}

Map<String, Object> _optimizePdfInBackground(Map<String, Object> input) {
  final bytes = input['bytes']! as Uint8List;
  final profile = PdfCompressionProfile.values[input['profileIndex']! as int];
  final settings = profile.settings;
  final report = NativePdfOptimizer.optimize(
    bytes,
    reduceImages: settings.reduceImages,
    maxImageDimension: settings.maxImageDimension.toDouble(),
    jpegQuality: settings.jpegQuality,
  );
  return <String, Object>{
    'bytes': report.bytes,
    'changed': report.changed,
    'pageCount': report.pageCount,
    'imagesReduced': report.imagesReduced,
    'streamsRecompressed': report.streamsRecompressed,
  };
}
