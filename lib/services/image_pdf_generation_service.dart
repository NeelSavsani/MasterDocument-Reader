import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

import 'image_filter_service.dart';

class ImagePdfGenerationService {
  ImagePdfGenerationService._();

  static Future<String> createPdf(
    List<ProcessedGalleryImage> pages, {
    required String fileName,
    bool saveToDownloads = true,
  }) async {
    if (pages.isEmpty) {
      throw ArgumentError.value(
        pages,
        'pages',
        'At least one image is needed.',
      );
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
    final objectCount = 2 + pages.length * 4;
    final offsets = List<int>.filled(objectCount + 1, 0);
    var position = 0;
    var closed = false;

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
      for (var index = 0; index < pages.length; index++) {
        kids.add('${3 + index * 4} 0 R');
      }
      await writeObject(
        2,
        '<< /Type /Pages /Count ${pages.length} /Kids [${kids.join(' ')}] >>',
      );

      for (var index = 0; index < pages.length; index++) {
        final page = pages[index];
        final baseId = 3 + index * 4;
        final imageId = baseId + 1;
        final maskId = baseId + 2;
        final contentId = baseId + 3;
        final sourceBytes = await File(page.outputPath).readAsBytes();
        final raster = await _processImageInIsolate(sourceBytes);
        final pageSize = _a4ForImage(raster.width, raster.height);
        final scale = math.min(
          pageSize.width / raster.width,
          pageSize.height / raster.height,
        );
        final drawWidth = raster.width * scale;
        final drawHeight = raster.height * scale;
        final left = (pageSize.width - drawWidth) / 2;
        final bottom = (pageSize.height - drawHeight) / 2;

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
      await writeRaw(latin1.encode(xref.toString()));
      await file.flush();
      await file.close();
      closed = true;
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
    String fileName,
  ) async {
    final savedPath = await _publishToDownloads(temporaryPath, fileName);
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

String _pdfNumber(double value) => value.toStringAsFixed(3);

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
