import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

import 'image_filter_service.dart';
import 'page_template_geometry.dart';

typedef PdfRawPage = ({int width, int height, Uint8List rgba});

class ImagePdfGenerationService {
  ImagePdfGenerationService._();

  /// Creates a vector-based PDF from the blank-paper templates. All geometry
  /// is written as PDF drawing commands, so the chosen page size and color are
  /// preserved without rasterizing the page.
  static Future<String> createConfiguredPdf({
    required String fileName,
    required int pageCount,
    required double pageWidthMm,
    required double pageHeightMm,
    required int backgroundRed,
    required int backgroundGreen,
    required int backgroundBlue,
    required String template,
    List<({double widthMm, double heightMm})>? pageDimensionsMm,
    Future<Uint8List> Function(int pageIndex)? pageImageLoader,
  }) async {
    if (pageCount < 1) throw ArgumentError.value(pageCount, 'pageCount');
    final baseName = fileName.trim().replaceFirst(
      RegExp(r'\.pdf$', caseSensitive: false),
      '',
    );
    if (baseName.isEmpty ||
        RegExp(r'[<>:"/\\|?*\x00-\x1F]').hasMatch(baseName)) {
      throw ArgumentError.value(fileName, 'fileName', 'Invalid PDF filename.');
    }

    final defaultPageWidth = pageWidthMm * 72 / 25.4;
    final defaultPageHeight = pageHeightMm * 72 / 25.4;
    final tempDirectory = await getTemporaryDirectory();
    final output = File(
      '${tempDirectory.path}${Platform.pathSeparator}'
      '${baseName}_${DateTime.now().microsecondsSinceEpoch}.pdf',
    );
    await output.create(exclusive: true);
    final file = await output.open(mode: FileMode.write);
    final objectsPerPage = pageImageLoader == null ? 2 : 4;
    final objectCount = 2 + pageCount * objectsPerPage;
    final offsets = List<int>.filled(objectCount + 1, 0);
    var position = 0;
    var closed = false;

    Future<void> writeBytes(List<int> bytes) async {
      await file.writeFrom(bytes);
      position += bytes.length;
    }

    Future<void> writeObject(int id, String body) async {
      offsets[id] = position;
      await writeBytes(latin1.encode('$id 0 obj\n$body\nendobj\n'));
    }

    Future<void> writeStreamObject(
      int id,
      String dictionary,
      Uint8List stream,
    ) async {
      offsets[id] = position;
      await writeBytes(latin1.encode('$id 0 obj\n$dictionary\nstream\n'));
      await writeBytes(stream);
      await writeBytes(latin1.encode('\nendstream\nendobj\n'));
    }

    try {
      await writeBytes(<int>[
        ...latin1.encode('%PDF-1.4\n%'),
        0xE2,
        0xE3,
        0xCF,
        0xD3,
        0x0A,
      ]);
      await writeObject(1, '<< /Type /Catalog /Pages 2 0 R >>');
      final kids = List<String>.generate(pageCount, (index) {
        return '${3 + index * objectsPerPage} 0 R';
      });
      await writeObject(
        2,
        '<< /Type /Pages /Count $pageCount /Kids [${kids.join(' ')}] >>',
      );

      for (var index = 0; index < pageCount; index++) {
        final dims = (pageDimensionsMm != null && index < pageDimensionsMm.length)
            ? pageDimensionsMm[index]
            : null;
        final pageWidth = dims != null
            ? dims.widthMm * 72 / 25.4
            : defaultPageWidth;
        final pageHeight = dims != null
            ? dims.heightMm * 72 / 25.4
            : defaultPageHeight;
        final pageId = 3 + index * objectsPerPage;
        if (pageImageLoader == null) {
          final contentId = pageId + 1;
          final content = _templatePageContent(
            template: template,
            width: pageWidth,
            height: pageHeight,
            red: backgroundRed,
            green: backgroundGreen,
            blue: backgroundBlue,
          );
          await writeObject(
            pageId,
            '<< /Type /Page /Parent 2 0 R '
            '/MediaBox [0 0 ${_pdfNumber(pageWidth)} ${_pdfNumber(pageHeight)}] '
            '/Resources << >> /Contents $contentId 0 R >>',
          );
          offsets[contentId] = position;
          await writeBytes(
            latin1.encode(
              '$contentId 0 obj\n<< /Length ${content.length} >>\nstream\n',
            ),
          );
          await writeBytes(content);
          await writeBytes(latin1.encode('\nendstream\nendobj\n'));
          continue;
        }

        final imageId = pageId + 1;
        final maskId = pageId + 2;
        final contentId = pageId + 3;
        final raster = await _processImageInIsolate(
          await pageImageLoader(index),
        );
        await writeObject(
          pageId,
          '<< /Type /Page /Parent 2 0 R '
          '/MediaBox [0 0 ${_pdfNumber(pageWidth)} ${_pdfNumber(pageHeight)}] '
          '/Resources << /XObject << /Im0 $imageId 0 R >> >> '
          '/Contents $contentId 0 R >>',
        );
        await writeStreamObject(
          imageId,
          '<< /Type /XObject /Subtype /Image /Width ${raster.width} '
          '/Height ${raster.height} /ColorSpace /DeviceRGB '
          '/BitsPerComponent 8 /Filter /FlateDecode /SMask $maskId 0 R '
          '/Length ${raster.rgb.length} >>',
          raster.rgb,
        );
        await writeStreamObject(
          maskId,
          '<< /Type /XObject /Subtype /Image /Width ${raster.width} '
          '/Height ${raster.height} /ColorSpace /DeviceGray '
          '/BitsPerComponent 8 /Filter /FlateDecode '
          '/Length ${raster.alpha.length} >>',
          raster.alpha,
        );
        final content = latin1.encode(
          'q\n${_pdfNumber(pageWidth)} 0 0 ${_pdfNumber(pageHeight)} '
          '0 0 cm\n/Im0 Do\nQ',
        );
        await writeStreamObject(
          contentId,
          '<< /Length ${content.length} >>',
          Uint8List.fromList(content),
        );
      }

      final xrefOffset = position;
      final xref = StringBuffer()
        ..write('xref\n0 ${objectCount + 1}\n')
        ..write('0000000000 65535 f \n');
      for (var id = 1; id <= objectCount; id++) {
        xref.write('${offsets[id].toString().padLeft(10, '0')} 00000 n \n');
      }
      xref
        ..write('trailer\n<< /Size ${objectCount + 1} /Root 1 0 R >>\n')
        ..write('startxref\n$xrefOffset\n%%EOF\n');
      await writeBytes(latin1.encode(xref.toString()));
      await file.flush();
      await file.close();
      closed = true;
      return await publishTemporaryPdf(output.path, '$baseName.pdf');
    } catch (_) {
      if (!closed) {
        await file.close();
        closed = true;
      }
      try {
        if (await output.exists()) await output.delete();
      } on FileSystemException {
        // Keep the original PDF generation or publishing error.
      }
      rethrow;
    } finally {
      if (!closed) await file.close();
    }
  }

  static Future<String> createPdf(
    List<ProcessedGalleryImage> pages, {
    required String fileName,
    bool saveToDownloads = true,
    bool preservePageAspectRatio = false,
    int? pageCount,
    Future<PdfRawPage> Function(int pageIndex)? pageLoader,
    String? profilingTag,
  }) async {
    final outputPageCount = pageLoader == null ? pages.length : pageCount ?? 0;
    if (outputPageCount <= 0) {
      throw ArgumentError.value(
        pages,
        'pages',
        'At least one image is needed.',
      );
    }
    if (pageLoader != null && pageCount == null) {
      throw ArgumentError.notNull('pageCount');
    }

    final baseName = fileName.trim().replaceFirst(
      RegExp(r'\.pdf$', caseSensitive: false),
      '',
    );
    if (baseName.isEmpty ||
        RegExp(r'[<>:"/\\|?*\x00-\x1F]').hasMatch(baseName)) {
      throw ArgumentError.value(fileName, 'fileName', 'Invalid PDF filename.');
    }
    // Build privately first; Android then publishes it to public Downloads
    // through MediaStore, which works with scoped storage and indexes the PDF.
    final tempDirectory = await getTemporaryDirectory();
    final output = File(
      '${tempDirectory.path}${Platform.pathSeparator}'
      '${baseName}_${DateTime.now().microsecondsSinceEpoch}.pdf',
    );
    await output.create(exclusive: true);
    final file = await output.open(mode: FileMode.write);
    final objectCount = 2 + outputPageCount * 4;
    final offsets = List<int>.filled(objectCount + 1, 0);
    var position = 0;
    var closed = false;
    _PersistentPdfRasterProcessor? rawPageProcessor;

    Future<void> writeRaw(List<int> bytes) async {
      await file.writeFrom(bytes);
      position += bytes.length;
    }

    Future<void> writeObject(int id, String body) async {
      offsets[id] = position;
      await writeRaw(latin1.encode('$id 0 obj\n$body\nendobj\n'));
    }

    Future<void> writeStreamObject(
      int id,
      String dictionary,
      Uint8List stream,
    ) async {
      offsets[id] = position;
      await writeRaw(latin1.encode('$id 0 obj\n$dictionary\nstream\n'));
      await writeRaw(stream);
      await writeRaw(latin1.encode('\nendstream\nendobj\n'));
    }

    try {
      if (pageLoader != null) {
        final processorInitialization = Stopwatch()..start();
        rawPageProcessor = await _PersistentPdfRasterProcessor.start();
        processorInitialization.stop();
        if (profilingTag != null) {
          developer.log(
            'Image processing worker initialization: '
            '${processorInitialization.elapsedMilliseconds} ms',
            name: profilingTag,
          );
        }
      }
      await writeRaw(<int>[
        ...latin1.encode('%PDF-1.4\n%'),
        0xE2,
        0xE3,
        0xCF,
        0xD3,
        0x0A,
      ]);
      await writeObject(1, '<< /Type /Catalog /Pages 2 0 R >>');
      final kids = <String>[];
      for (var index = 0; index < outputPageCount; index++) {
        kids.add('${3 + index * 4} 0 R');
      }
      await writeObject(
        2,
        '<< /Type /Pages /Count $outputPageCount /Kids [${kids.join(' ')}] >>',
      );

      var imageProcessingTotalMs = 0;
      var pageWritingTotalMs = 0;
      for (var index = 0; index < outputPageCount; index++) {
        final baseId = 3 + index * 4;
        final imageId = baseId + 1;
        final maskId = baseId + 2;
        final contentId = baseId + 3;
        final imageProcessing = Stopwatch()..start();
        final raster = pageLoader == null
            ? await _processImageInIsolate(
                await File(pages[index].outputPath).readAsBytes(),
              )
            : await rawPageProcessor!.process(await pageLoader(index));
        imageProcessing.stop();
        imageProcessingTotalMs += imageProcessing.elapsedMilliseconds;
        if (profilingTag != null) {
          developer.log(
            'Page ${index + 1} image processing: ${imageProcessing.elapsedMilliseconds} ms',
            name: profilingTag,
          );
        }
        final pageSize = preservePageAspectRatio
            ? _pageSizeForImage(raster.width, raster.height)
            : _a4ForImage(raster.width, raster.height);
        final scale = math.min(
          pageSize.width / raster.width,
          pageSize.height / raster.height,
        );
        final drawWidth = raster.width * scale;
        final drawHeight = raster.height * scale;
        final left = (pageSize.width - drawWidth) / 2;
        final bottom = (pageSize.height - drawHeight) / 2;

        final pageWriting = Stopwatch()..start();
        await writeObject(
          baseId,
          '<< /Type /Page /Parent 2 0 R '
          '/MediaBox [0 0 ${_pdfNumber(pageSize.width.toDouble())} ${_pdfNumber(pageSize.height.toDouble())}] '
          '/Resources << /XObject << /Im0 $imageId 0 R >> >> '
          '/Contents $contentId 0 R >>',
        );
        await writeStreamObject(
          imageId,
          '<< /Type /XObject /Subtype /Image /Width ${raster.width} '
          '/Height ${raster.height} /ColorSpace /DeviceRGB '
          '/BitsPerComponent 8 /Filter /FlateDecode /SMask $maskId 0 R '
          '/Length ${raster.rgb.length} >>',
          raster.rgb,
        );
        await writeStreamObject(
          maskId,
          '<< /Type /XObject /Subtype /Image /Width ${raster.width} '
          '/Height ${raster.height} /ColorSpace /DeviceGray '
          '/BitsPerComponent 8 /Filter /FlateDecode '
          '/Length ${raster.alpha.length} >>',
          raster.alpha,
        );
        final content = latin1.encode(
          'q\n${_pdfNumber(drawWidth)} 0 0 ${_pdfNumber(drawHeight)} '
          '${_pdfNumber(left)} ${_pdfNumber(bottom)} cm\n/Im0 Do\nQ',
        );
        await writeStreamObject(
          contentId,
          '<< /Length ${content.length} >>',
          Uint8List.fromList(content),
        );
        pageWriting.stop();
        pageWritingTotalMs += pageWriting.elapsedMilliseconds;
        if (profilingTag != null) {
          developer.log(
            'Page ${index + 1} PDF object writing: ${pageWriting.elapsedMilliseconds} ms',
            name: profilingTag,
          );
        }
      }

      final xrefOffset = position;
      final xref = StringBuffer()
        ..write('xref\n0 ${objectCount + 1}\n')
        ..write('0000000000 65535 f \n');
      for (var id = 1; id <= objectCount; id++) {
        xref.write('${offsets[id].toString().padLeft(10, '0')} 00000 n \n');
      }
      xref
        ..write('trailer\n<< /Size ${objectCount + 1} /Root 1 0 R >>\n')
        ..write('startxref\n$xrefOffset\n%%EOF\n');
      final pdfSerialization = Stopwatch()..start();
      await writeRaw(latin1.encode(xref.toString()));
      await file.flush();
      await file.close();
      closed = true;
      pdfSerialization.stop();
      if (profilingTag != null) {
        developer.log(
          'PDF final serialization and flush: ${pdfSerialization.elapsedMilliseconds} ms',
          name: profilingTag,
        );
        developer.log(
          'Total PDF image processing: $imageProcessingTotalMs ms',
          name: profilingTag,
        );
        developer.log(
          'Total PDF page object writing: $pageWritingTotalMs ms',
          name: profilingTag,
        );
      }
      final generatedLength = await output.length();
      if (profilingTag != null) {
        developer.log(
          'Generated PDF size: $generatedLength bytes',
          name: profilingTag,
        );
      }
      if (!saveToDownloads) return output.path;
      return await publishTemporaryPdf(output.path, '$baseName.pdf');
    } catch (_) {
      if (!closed) {
        await file.close();
        closed = true;
      }
      try {
        if (await output.exists()) await output.delete();
      } on FileSystemException {
        // Preserve the original generation or publish error.
      }
      rethrow;
    } finally {
      rawPageProcessor?.dispose();
      if (!closed) await file.close();
    }
  }

  static const _storageChannel = MethodChannel(
    'master_document_reader/sharing',
  );

  /// Publishes a completed temporary PDF in Downloads and removes the
  /// temporary copy only after Android confirms the save.
  static Future<String> publishTemporaryPdf(
    String temporaryPath,
    String fileName, {
    String? profilingTag,
  }) async {
    final temporaryFile = File(temporaryPath);
    final generatedBytes = await temporaryFile.length();
    final saveWatch = Stopwatch()..start();
    final savedPath = await _publishToDownloads(temporaryPath, fileName);
    saveWatch.stop();
    if (profilingTag != null) {
      developer.log(
        'Saving final PDF to Downloads: ${saveWatch.elapsedMilliseconds} ms',
        name: profilingTag,
      );
      developer.log(
        'Generated PDF size: $generatedBytes bytes',
        name: profilingTag,
      );
      try {
        final savedFile = File(savedPath);
        if (await savedFile.exists()) {
          developer.log(
            'Saved PDF size: ${await savedFile.length()} bytes',
            name: profilingTag,
          );
        }
      } on FileSystemException {
        // MediaStore can return a URI that cannot be inspected as a file.
      }
    }
    try {
      await File(temporaryPath).delete();
    } on FileSystemException {
      // The published Downloads copy is already complete.
    }
    return savedPath;
  }

  static Future<String> _publishToDownloads(
    String temporaryPath,
    String fileName,
  ) async {
    final path = await _storageChannel.invokeMethod<String>(
      'savePdfToDownloads',
      <String, String>{'path': temporaryPath, 'fileName': fileName},
    );
    if (path == null || path.isEmpty) {
      throw StateError('Android did not return the saved PDF path.');
    }
    return path;
  }
}

({int width, int height}) _a4ForImage(int width, int height) =>
    width >= height ? (width: 842, height: 595) : (width: 595, height: 842);

({int width, int height}) _pageSizeForImage(int width, int height) {
  const longestSide = 842.0;
  final scale = longestSide / math.max(width, height);
  return (width: (width * scale).round(), height: (height * scale).round());
}

String _pdfNumber(double value) => value.toStringAsFixed(3);

Uint8List _templatePageContent({
  required String template,
  required double width,
  required double height,
  required int red,
  required int green,
  required int blue,
}) {
  final commands = StringBuffer();
  commands.write(
    '${_pdfNumber(red / 255)} ${_pdfNumber(green / 255)} '
    '${_pdfNumber(blue / 255)} rg\n',
  );
  commands.write('0 0 ${_pdfNumber(width)} ${_pdfNumber(height)} re f\n');
  for (final segment in PageTemplateGeometry.segmentsFor(template)) {
    final (red, green, blue, strokeWidth) = switch (segment.stroke) {
      PageTemplateStroke.rule => (0.79, 0.80, 0.82, 0.8),
      PageTemplateStroke.divider => (0.61, 0.63, 0.65, 1.0),
      PageTemplateStroke.margin => (0.90, 0.49, 0.52, 1.0),
    };
    final startX = segment.x1 * width;
    final startY = (1 - segment.y1) * height;
    final endX = segment.x2 * width;
    final endY = (1 - segment.y2) * height;
    commands.write(
      '${_pdfNumber(red)} ${_pdfNumber(green)} ${_pdfNumber(blue)} RG\n'
      '${_pdfNumber(strokeWidth)} w\n'
      '${_pdfNumber(startX)} ${_pdfNumber(startY)} m '
      '${_pdfNumber(endX)} ${_pdfNumber(endY)} l S\n',
    );
  }
  return Uint8List.fromList(latin1.encode(commands.toString()));
}

Future<({int width, int height, Uint8List rgb, Uint8List alpha})>
_processImageInIsolate(Uint8List sourceBytes) async {
  final responsePort = ReceivePort();
  final errorPort = ReceivePort();
  try {
    await Isolate.spawn<List<Object?>>(
      _pdfRasterWorker,
      <Object?>[
        responsePort.sendPort,
        TransferableTypedData.fromList(<Uint8List>[sourceBytes]),
      ],
      onError: errorPort.sendPort,
      errorsAreFatal: true,
    );

    final response = await Future.any<Object?>([
      responsePort.first,
      errorPort.first.then<Object?>((error) {
        throw StateError('Image processing isolate failed: $error');
      }),
    ]);
    if (response is! Map<Object?, Object?>) {
      throw const FormatException('Image processing returned invalid data.');
    }
    if (response['error'] != null) {
      throw FormatException(response['error'].toString());
    }
    return (
      width: response['width'] as int,
      height: response['height'] as int,
      rgb: (response['rgb'] as TransferableTypedData)
          .materialize()
          .asUint8List(),
      alpha: (response['alpha'] as TransferableTypedData)
          .materialize()
          .asUint8List(),
    );
  } finally {
    responsePort.close();
    errorPort.close();
  }
}

/// Runs as a top-level isolate entry point. The message contains only a
/// SendPort and transferable image bytes, never the PDF writer's open file.
void _pdfRasterWorker(List<Object?> message) {
  final sendPort = message[0] as SendPort;
  try {
    final encoded = (message[1] as TransferableTypedData)
        .materialize()
        .asUint8List();
    final raster = _encodePdfRaster(encoded);
    sendPort.send(<String, Object>{
      'width': raster.width,
      'height': raster.height,
      'rgb': TransferableTypedData.fromList(<Uint8List>[raster.rgb]),
      'alpha': TransferableTypedData.fromList(<Uint8List>[raster.alpha]),
    });
  } catch (error, stackTrace) {
    sendPort.send(<String, String>{
      'error': error.toString(),
      'stackTrace': stackTrace.toString(),
    });
  }
}

/// One worker is reused for every slide in a conversion. Messages contain only
/// send ports, primitive dimensions, and transferable pixel buffers.
void _pdfRawRasterWorker(SendPort readyPort) {
  final requestPort = ReceivePort();
  readyPort.send(requestPort.sendPort);
  requestPort.listen((dynamic message) {
    if (message == null) {
      requestPort.close();
      return;
    }
    final sendPort = (message as List<Object?>)[0] as SendPort;
    try {
      final width = message[1] as int;
      final height = message[2] as int;
      final rgba = (message[3] as TransferableTypedData)
          .materialize()
          .asUint8List();
      if (width <= 0 ||
          height <= 0 ||
          rgba.lengthInBytes != width * height * 4) {
        throw const FormatException('Invalid slide pixel buffer.');
      }
      final rgb = Uint8List(width * height * 3);
      final alpha = Uint8List(width * height);
      var rgbIndex = 0;
      var alphaIndex = 0;
      for (var pixelIndex = 0; pixelIndex < rgba.length; pixelIndex += 4) {
        rgb[rgbIndex++] = rgba[pixelIndex];
        rgb[rgbIndex++] = rgba[pixelIndex + 1];
        rgb[rgbIndex++] = rgba[pixelIndex + 2];
        alpha[alphaIndex++] = rgba[pixelIndex + 3];
      }
      sendPort.send(<String, Object>{
        'width': width,
        'height': height,
        'rgb': TransferableTypedData.fromList(<Uint8List>[
          Uint8List.fromList(ZLibEncoder(level: 6).convert(rgb)),
        ]),
        'alpha': TransferableTypedData.fromList(<Uint8List>[
          Uint8List.fromList(ZLibEncoder(level: 6).convert(alpha)),
        ]),
      });
    } catch (error, stackTrace) {
      sendPort.send(<String, String>{
        'error': error.toString(),
        'stackTrace': stackTrace.toString(),
      });
    }
  });
}

class _PersistentPdfRasterProcessor {
  _PersistentPdfRasterProcessor(this._isolate, this._sendPort);

  final Isolate _isolate;
  final SendPort _sendPort;

  static Future<_PersistentPdfRasterProcessor> start() async {
    final readyPort = ReceivePort();
    final errorPort = ReceivePort();
    try {
      final isolate = await Isolate.spawn<SendPort>(
        _pdfRawRasterWorker,
        readyPort.sendPort,
        onError: errorPort.sendPort,
        errorsAreFatal: true,
      );
      final sendPort = await Future.any<Object?>([
        readyPort.first,
        errorPort.first.then<Object?>((error) {
          throw StateError('PDF processing worker failed: $error');
        }),
      ]);
      if (sendPort is! SendPort) {
        isolate.kill(priority: Isolate.immediate);
        throw StateError('PDF processing worker did not initialize.');
      }
      return _PersistentPdfRasterProcessor(isolate, sendPort);
    } finally {
      readyPort.close();
      errorPort.close();
    }
  }

  Future<({int width, int height, Uint8List rgb, Uint8List alpha})> process(
    PdfRawPage page,
  ) async {
    if (page.width <= 0 ||
        page.height <= 0 ||
        page.rgba.lengthInBytes != page.width * page.height * 4) {
      throw const FormatException(
        'The slide renderer returned invalid pixels.',
      );
    }
    final responsePort = ReceivePort();
    try {
      _sendPort.send(<Object?>[
        responsePort.sendPort,
        page.width,
        page.height,
        TransferableTypedData.fromList(<Uint8List>[page.rgba]),
      ]);
      final response = await responsePort.first;
      if (response is! Map<Object?, Object?>) {
        throw const FormatException('Image processing returned invalid data.');
      }
      if (response['error'] != null) {
        throw FormatException(response['error'].toString());
      }
      return (
        width: response['width'] as int,
        height: response['height'] as int,
        rgb: (response['rgb'] as TransferableTypedData)
            .materialize()
            .asUint8List(),
        alpha: (response['alpha'] as TransferableTypedData)
            .materialize()
            .asUint8List(),
      );
    } finally {
      responsePort.close();
    }
  }

  void dispose() {
    _sendPort.send(null);
    _isolate.kill(priority: Isolate.immediate);
  }
}

({int width, int height, Uint8List rgb, Uint8List alpha}) _encodePdfRaster(
  Uint8List bytes,
) {
  final decoded = img.decodeImage(bytes);
  if (decoded == null) {
    throw const FormatException('Could not decode an image for the PDF.');
  }
  final image = img.bakeOrientation(decoded);
  final rgb = Uint8List(image.width * image.height * 3);
  final alpha = Uint8List(image.width * image.height);
  var rgbIndex = 0;
  var alphaIndex = 0;
  for (var y = 0; y < image.height; y++) {
    for (var x = 0; x < image.width; x++) {
      final pixel = image.getPixel(x, y);
      rgb[rgbIndex++] = pixel.r.toInt();
      rgb[rgbIndex++] = pixel.g.toInt();
      rgb[rgbIndex++] = pixel.b.toInt();
      alpha[alphaIndex++] = pixel.a.toInt();
    }
  }
  return (
    width: image.width,
    height: image.height,
    rgb: Uint8List.fromList(ZLibEncoder(level: 6).convert(rgb)),
    alpha: Uint8List.fromList(ZLibEncoder(level: 6).convert(alpha)),
  );
}
