import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

import 'image_filter_service.dart';

class ImagePdfGenerationService {
  ImagePdfGenerationService._();

  static Future<String> createPdf(List<ProcessedGalleryImage> pages) async {
    if (pages.isEmpty) {
      throw ArgumentError.value(
        pages,
        'pages',
        'At least one image is needed.',
      );
    }

    final documents = await getApplicationDocumentsDirectory();
    final outputDirectory = Directory(
      '${documents.path}${Platform.pathSeparator}MasterDocumentReader${Platform.pathSeparator}PDFs',
    );
    await outputDirectory.create(recursive: true);
    final stamp = DateTime.now().toIso8601String().replaceAll(':', '-');
    final output = File(
      '${outputDirectory.path}${Platform.pathSeparator}Images_$stamp.pdf',
    );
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
        final raster = await Isolate.run(() => _encodePdfRaster(sourceBytes));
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
      return output.path;
    } catch (_) {
      await file.close();
      closed = true;
      if (await output.exists()) await output.delete();
      rethrow;
    } finally {
      if (!closed) await file.close();
    }
  }
}

({int width, int height}) _a4ForImage(int width, int height) =>
    width >= height ? (width: 842, height: 595) : (width: 595, height: 842);

String _pdfNumber(double value) => value.toStringAsFixed(3);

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
