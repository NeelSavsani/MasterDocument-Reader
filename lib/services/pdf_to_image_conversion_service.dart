import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:pdfrx/pdfrx.dart';

class PdfToImageConversionResult {
  const PdfToImageConversionResult({
    required this.paths,
    required this.fileNames,
    required this.totalPageCount,
  });

  final List<String> paths;
  final List<String> fileNames;
  final int totalPageCount;
}

class PdfToImageConversionService {
  PdfToImageConversionService._();

  static const _channel = MethodChannel('master_document_reader/sharing');
  static const _mimeType = 'image/jpeg';

  static Future<PdfToImageConversionResult> convert({
    required String pdfPath,
    required String pdfFileName,
    required List<int> selectedPageNumbers,
    void Function(int completed, int total)? onProgress,
  }) async {
    if (selectedPageNumbers.isEmpty) {
      throw const FormatException('Select at least one PDF page.');
    }
    final source = File(pdfPath);
    if (!await source.exists()) {
      throw const FileSystemException('The selected PDF is unavailable.');
    }

    await pdfrxFlutterInitialize();
    final temporaryRoot = await getTemporaryDirectory();
    final jobDirectory = await Directory(
      '${temporaryRoot.path}${Platform.pathSeparator}'
      'mdr_pdf_images_${DateTime.now().microsecondsSinceEpoch}',
    ).create();
    final temporaryImages = <File>[];
    PdfDocument? document;
    try {
      document = await PdfDocument.openFile(pdfPath);
      final pageCount = document.pages.length;
      final selected = selectedPageNumbers.toSet().toList()..sort();
      if (selected.any((number) => number < 1 || number > pageCount)) {
        throw const FormatException('A selected page number is invalid.');
      }
      final baseName = pdfFileName.replaceFirst(
        RegExp(r'\.pdf$', caseSensitive: false),
        '',
      );
      if (baseName.trim().isEmpty) {
        throw const FormatException('The PDF filename is invalid.');
      }
      final padding = math.max(2, pageCount.toString().length);
      for (var index = 0; index < selected.length; index++) {
        final pageNumber = selected[index];
        final page = document.pages[pageNumber - 1];
        final dimensionScale = math.min(
          2.0,
          4096 / math.max(page.width, page.height),
        );
        final renderWidth = math.max(1, (page.width * dimensionScale).round());
        final renderHeight = math.max(
          1,
          (page.height * dimensionScale).round(),
        );
        final image = await page.renderForDisplay(
          fullWidth: renderWidth.toDouble(),
          fullHeight: renderHeight.toDouble(),
          backgroundColor: 0xFFFFFFFF,
        );
        if (image == null) {
          throw FormatException('Could not render PDF page $pageNumber.');
        }
        try {
          final data = await image.toByteData(
            format: ui.ImageByteFormat.rawRgba,
          );
          if (data == null) {
            throw FormatException('Could not encode PDF page $pageNumber.');
          }
          final rgbaBytes = data.buffer.asUint8List(
            data.offsetInBytes,
            data.lengthInBytes,
          );
          final width = image.width;
          final height = image.height;
          final bytes = await Isolate.run(
            () => _encodePdfPageJpeg((rgbaBytes, width, height)),
          );
          final name =
              '${baseName}_${pageNumber.toString().padLeft(padding, '0')}.jpg';
          final output = File(
            '${jobDirectory.path}${Platform.pathSeparator}$name',
          );
          await output.writeAsBytes(bytes, flush: true);
          temporaryImages.add(output);
        } finally {
          image.dispose();
        }
        onProgress?.call(index + 1, selected.length);
      }

      final fileNames = temporaryImages
          .map((file) => file.uri.pathSegments.last)
          .toList(growable: false);
      final savedPaths = await _channel.invokeListMethod<String>(
        'saveImagesToDownloads',
        <String, Object>{
          'paths': temporaryImages.map((file) => file.path).toList(),
          'fileNames': fileNames,
          'mimeType': _mimeType,
        },
      );
      if (savedPaths == null || savedPaths.length != temporaryImages.length) {
        throw const FileSystemException(
          'Android did not return all saved image paths.',
        );
      }
      return PdfToImageConversionResult(
        paths: List.unmodifiable(savedPaths),
        fileNames: List.unmodifiable(fileNames),
        totalPageCount: document.pages.length,
      );
    } finally {
      if (document != null) await document.dispose();
      if (await jobDirectory.exists()) {
        await jobDirectory.delete(recursive: true);
      }
    }
  }
}

Uint8List _encodePdfPageJpeg((Uint8List rgba, int width, int height) input) {
  final image = img.Image.fromBytes(
    width: input.$2,
    height: input.$3,
    bytes: input.$1.buffer,
    numChannels: 4,
    order: img.ChannelOrder.rgba,
  );
  return Uint8List.fromList(img.encodeJpg(image, quality: 95));
}
