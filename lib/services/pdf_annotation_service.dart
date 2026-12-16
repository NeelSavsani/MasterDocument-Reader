import 'dart:convert';
import 'dart:ffi' as ffi;
import 'dart:io';

import 'package:ffi/ffi.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as image_lib;
import 'package:masterdocumentreader/models/pdf_ink_stroke.dart';
import 'package:masterdocumentreader/services/image_pdf_generation_service.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdfium_dart/pdfium_dart.dart' as pdfium;
import 'package:pdfrx/pdfrx.dart' as pdfrx;

/// Adds native text and image page objects, plus Ink annotations, using PDFium.
/// The source PDF is opened read-only and an edited copy is saved to a
/// temporary file before being published under a unique name in Downloads.
class PdfAnnotationService {
  PdfAnnotationService._();

  static Future<String> saveAnnotatedCopy({
    required String sourcePath,
    required List<List<PdfInkStroke>> pageStrokes,
    String outputSuffix = '_Edited',
    List<List<Map<String, Object>>> pageTexts = const [],
    List<List<Map<String, Object>>> pageImages = const [],
  }) async {
    final hasPageContent =
        pageStrokes.any((strokes) => strokes.isNotEmpty) ||
        pageTexts.any((texts) => texts.isNotEmpty) ||
        pageImages.any((images) => images.isNotEmpty);
    if (!hasPageContent) {
      throw const FormatException('Add an annotation before saving.');
    }
    if (!await File(sourcePath).exists()) {
      throw FileSystemException('The selected PDF is unavailable.', sourcePath);
    }

    final temp = await getTemporaryDirectory();
    final temporaryPath = p.join(
      temp.path,
      'mdr-annotated-${DateTime.now().microsecondsSinceEpoch}.pdf',
    );
    final payload = <String, Object>{
      'sourcePath': sourcePath,
      'outputPath': temporaryPath,
      'texts': pageTexts,
      'images': pageImages,
      'pages': pageStrokes
          .map(
            (strokes) => strokes
                .map(
                  (stroke) => <String, Object>{
                    'points': stroke.points
                        .map((point) => <double>[point.dx, point.dy])
                        .toList(growable: false),
                    'color': stroke.color.toARGB32(),
                    'width': stroke.width,
                  },
                )
                .toList(growable: false),
          )
          .toList(growable: false),
    };

    try {
      final outputPath = await compute(_writePdfiumAnnotations, payload);
      final file = File(outputPath);
      if (!await file.exists() || await file.length() < 8) {
        throw const FormatException('PDFium did not create a valid PDF.');
      }
      final verification = file.openSync();
      try {
        if (String.fromCharCodes(verification.readSync(5)) != '%PDF-') {
          throw const FormatException('PDFium did not create a valid PDF.');
        }
      } finally {
        verification.closeSync();
      }
      await pdfrx.pdfrxFlutterInitialize();
      final validation = await pdfrx.PdfDocument.openFile(
        outputPath,
        useProgressiveLoading: false,
      );
      try {
        if (validation.pages.length != pageStrokes.length) {
          throw const FormatException(
            'The annotated PDF failed page-count validation.',
          );
        }
      } finally {
        await validation.dispose();
      }

      final sourceName = p.basenameWithoutExtension(sourcePath);
      final baseName = '$sourceName$outputSuffix';
      for (var suffix = 0; suffix < 100; suffix++) {
        final candidate = suffix == 0 ? baseName : '${baseName}_$suffix';
        try {
          return await ImagePdfGenerationService.publishTemporaryPdf(
            outputPath,
            '$candidate.pdf',
          );
        } on PlatformException catch (error) {
          if (error.code != 'FILE_EXISTS' || suffix == 99) rethrow;
        }
      }
      throw StateError('Could not choose a unique output filename.');
    } finally {
      final file = File(temporaryPath);
      if (await file.exists()) {
        try {
          await file.delete();
        } on FileSystemException {
          // Keep the save result if cleanup alone fails.
        }
      }
    }
  }
}

typedef _WriteBlockNative = ffi.Int Function(
  ffi.Pointer<pdfium.FPDF_FILEWRITE_>,
  ffi.Pointer<ffi.Void>,
  ffi.UnsignedLong,
);

RandomAccessFile? _activePdfiumOutput;

int _appendPdfiumBlock(
  ffi.Pointer<pdfium.FPDF_FILEWRITE_> _,
  ffi.Pointer<ffi.Void> data,
  int size,
) {
  final output = _activePdfiumOutput;
  if (output == null || size < 0) return 0;
  try {
    output.writeFromSync(data.cast<ffi.Uint8>().asTypedList(size));
    return 1;
  } on FileSystemException {
    return 0;
  }
}

final _writeBlockCallback = ffi.Pointer.fromFunction<_WriteBlockNative>(
  _appendPdfiumBlock,
  0,
);

String _writePdfiumAnnotations(Map<String, Object> payload) {
  if (_activePdfiumOutput != null) {
    throw StateError('PDF annotation export is already running.');
  }
  final sourcePath = payload['sourcePath']! as String;
  final outputPath = payload['outputPath']! as String;
  final pageEntries = payload['pages']! as List<Object?>;
  final textEntries = (payload['texts'] as List<Object?>?) ?? const [];
  final imageEntries = (payload['images'] as List<Object?>?) ?? const [];
  final api = pdfium.getPdfium();
  api.FPDF_InitLibrary();

  final encodedPath = utf8.encode(sourcePath);
  final pathPointer = calloc<ffi.Uint8>(encodedPath.length + 1);
  final password = calloc<ffi.Uint8>(1);
  pdfium.FPDF_DOCUMENT? document;
  final openPages = <pdfium.FPDF_PAGE>[];
  final openAnnotations = <pdfium.FPDF_ANNOTATION>[];
  final outputFile = File(outputPath).openSync(mode: FileMode.write);
  try {
    pathPointer.asTypedList(encodedPath.length).setAll(0, encodedPath);
    document = api.FPDF_LoadDocument(
      pathPointer.cast<ffi.Char>(),
      password.cast<ffi.Char>(),
    );
    if (document.address == 0) {
      throw const FormatException(
        'This PDF could not be opened for annotation. It may be protected or damaged.',
      );
    }
    final pageCount = api.FPDF_GetPageCount(document);
    if (pageCount != pageEntries.length) {
      throw const FormatException(
        'The PDF pages changed while the annotation editor was open.',
      );
    }

    for (var pageIndex = 0; pageIndex < pageCount; pageIndex++) {
      final entry = pageEntries[pageIndex] as List<Object?>;
      final texts = pageIndex < textEntries.length
          ? textEntries[pageIndex] as List<Object?>
          : const <Object?>[];
      final images = pageIndex < imageEntries.length
          ? imageEntries[pageIndex] as List<Object?>
          : const <Object?>[];
      if (entry.isEmpty && texts.isEmpty && images.isEmpty) continue;
      final page = api.FPDF_LoadPage(document, pageIndex);
      if (page.address == 0) {
        throw FormatException('Could not load PDF page ${pageIndex + 1}.');
      }
      openPages.add(page);
      final pageWidth = api.FPDF_GetPageWidthF(page);
      final pageHeight = api.FPDF_GetPageHeightF(page);

      for (final textValue in texts) {
        final value = textValue! as Map<Object?, Object?>;
        final bold = value['bold'] == true;
        final italic = value['italic'] == true;
        final family = value['fontFamily'] as String? ?? 'Roboto';
        final fontPrefix = family == 'serif'
            ? 'Times'
            : family == 'monospace'
            ? 'Courier'
            : 'Helvetica';
        final fontName = fontPrefix == 'Times'
            ? bold && italic
                  ? 'Times-BoldItalic'
                  : bold
                  ? 'Times-Bold'
                  : italic
                  ? 'Times-Italic'
                  : 'Times-Roman'
            : fontPrefix == 'Courier'
            ? bold && italic
                  ? 'Courier-BoldOblique'
                  : bold
                  ? 'Courier-Bold'
                  : italic
                  ? 'Courier-Oblique'
                  : 'Courier'
            : bold && italic
            ? 'Helvetica-BoldOblique'
            : bold
            ? 'Helvetica-Bold'
            : italic
            ? 'Helvetica-Oblique'
            : 'Helvetica';
        final fontBytes = utf8.encode(fontName);
        final nativeFontName = calloc<ffi.Uint8>(fontBytes.length + 1);
        try {
          nativeFontName.asTypedList(fontBytes.length).setAll(0, fontBytes);
          final font = api.FPDFText_LoadStandardFont(
            document,
            nativeFontName.cast<ffi.Char>(),
          );
          if (font.address == 0) {
            throw StateError('PDFium could not load a text font.');
          }
          final size = (value['fontSize']! as num).toDouble();
          final object = api.FPDFPageObj_CreateTextObj(document, font, size);
          if (object.address == 0) {
            throw StateError('PDFium could not create text.');
          }
          final text = value['text']! as String;
          final wideText = calloc<ffi.Uint16>(text.length + 1);
          try {
            wideText.asTypedList(text.length).setAll(0, text.codeUnits);
            if (api.FPDFText_SetText(
                  object,
                  wideText.cast<pdfium.FPDF_WCHAR>(),
                ) ==
                0) {
              api.FPDFPageObj_Destroy(object);
              throw StateError('PDFium could not set the inserted text.');
            }
            final color = Color(value['color']! as int);
            api.FPDFPageObj_SetFillColor(
              object,
              (color.r * 255).round(),
              (color.g * 255).round(),
              (color.b * 255).round(),
              (color.a * 255).round(),
            );
            final boxWidth = (value['width']! as num).toDouble() * pageWidth;
            var x = (value['x']! as num).toDouble() * pageWidth;
            final objectLeft = calloc<ffi.Float>();
            final objectBottom = calloc<ffi.Float>();
            final objectRight = calloc<ffi.Float>();
            final objectTop = calloc<ffi.Float>();
            try {
              if (api.FPDFPageObj_GetBounds(
                    object,
                    objectLeft,
                    objectBottom,
                    objectRight,
                    objectTop,
                  ) !=
                  0) {
                final textWidth = objectRight.value - objectLeft.value;
                if (value['alignment'] == 'center') {
                  x += (boxWidth - textWidth) / 2;
                } else if (value['alignment'] == 'right') {
                  x += boxWidth - textWidth;
                }
              }
            } finally {
              calloc.free(objectLeft);
              calloc.free(objectBottom);
              calloc.free(objectRight);
              calloc.free(objectTop);
            }
            final top = (value['y']! as num).toDouble() * pageHeight;
            final baseline = pageHeight - top - size;
            api.FPDFPageObj_Transform(object, 1, 0, 0, 1, x, baseline);
            if (api.FPDFPage_InsertObject(page, object) == 0) {
              api.FPDFPageObj_Destroy(object);
              throw StateError('PDFium could not insert text on the page.');
            }
          } finally {
            calloc.free(wideText);
          }
        } finally {
          calloc.free(nativeFontName);
        }
      }

      final pagePointer = calloc<pdfium.FPDF_PAGE>()..value = page;
      try {
        for (final imageValue in images) {
          final value = imageValue! as Map<Object?, Object?>;
          final bytes = File(value['path']! as String).readAsBytesSync();
          final decoded = image_lib.decodeImage(bytes);
          if (decoded == null) {
            throw const FormatException(
              'An inserted image could not be decoded.',
            );
          }
          final oriented = image_lib.bakeOrientation(decoded);
          final rgba = oriented.getBytes(order: image_lib.ChannelOrder.bgra);
          final pixels = calloc<ffi.Uint8>(rgba.length)
            ..asTypedList(rgba.length).setAll(0, rgba);
          final bitmap = api.FPDFBitmap_CreateEx(
            oriented.width,
            oriented.height,
            pdfium.FPDFBitmap_BGRA,
            pixels.cast<ffi.Void>(),
            oriented.width * 4,
          );
          if (bitmap.address == 0) {
            calloc.free(pixels);
            throw StateError('PDFium could not prepare an inserted image.');
          }
          final object = api.FPDFPageObj_NewImageObj(document);
          if (object.address == 0) {
            api.FPDFBitmap_Destroy(bitmap);
            calloc.free(pixels);
            throw StateError('PDFium could not create an image object.');
          }
          try {
            if (api.FPDFImageObj_SetBitmap(pagePointer, 0, object, bitmap) ==
                0) {
              api.FPDFPageObj_Destroy(object);
              throw StateError('PDFium could not set the inserted image.');
            }
            final width = (value['width']! as num).toDouble() * pageWidth;
            final height = (value['height']! as num).toDouble() * pageHeight;
            final x = (value['x']! as num).toDouble() * pageWidth;
            final top = (value['y']! as num).toDouble() * pageHeight;
            final y = pageHeight - top - height;
            if (api.FPDFImageObj_SetMatrix(object, width, 0, 0, height, x, y) ==
                    0 ||
                api.FPDFPage_InsertObject(page, object) == 0) {
              api.FPDFPageObj_Destroy(object);
              throw StateError('PDFium could not place the inserted image.');
            }
          } finally {
            api.FPDFBitmap_Destroy(bitmap);
            calloc.free(pixels);
          }
        }
      } finally {
        calloc.free(pagePointer);
      }

      for (final strokeValue in entry) {
        final stroke = strokeValue! as Map<Object?, Object?>;
        final rawPoints = stroke['points']! as List<Object?>;
        if (rawPoints.isEmpty) continue;
        final strokePoints = rawPoints.length == 1
            ? <Object?>[rawPoints.single, rawPoints.single]
            : rawPoints;
        final color = stroke['color']! as int;
        final width = (stroke['width']! as num).toDouble();
        final annotation = api.FPDFPage_CreateAnnot(
          page,
          pdfium.FPDF_ANNOT_INK,
        );
        if (annotation.address == 0) {
          throw StateError('PDFium could not create an ink annotation.');
        }
        openAnnotations.add(annotation);
        final points = calloc<pdfium.FS_POINTF>(strokePoints.length);
        var left = pageWidth;
        var right = 0.0;
        var bottom = pageHeight;
        var top = 0.0;
        try {
          for (var i = 0; i < strokePoints.length; i++) {
            final pair = strokePoints[i]! as List<Object?>;
            final x = (pair[0]! as num).toDouble().clamp(0.0, 1.0) * pageWidth;
            final y =
                (1 - (pair[1]! as num).toDouble().clamp(0.0, 1.0)) * pageHeight;
            points[i]
              ..x = x
              ..y = y;
            if (x < left) left = x;
            if (x > right) right = x;
            if (y < bottom) bottom = y;
            if (y > top) top = y;
          }
          final rgba = Color(color);
          if (api.FPDFAnnot_SetColor(
                annotation,
                pdfium.FPDFANNOT_COLORTYPE.FPDFANNOT_COLORTYPE_Color,
                (rgba.r * 255).round().clamp(0, 255).toInt(),
                (rgba.g * 255).round().clamp(0, 255).toInt(),
                (rgba.b * 255).round().clamp(0, 255).toInt(),
                (rgba.a * 255).round().clamp(0, 255).toInt(),
              ) ==
              0) {
            throw StateError('PDFium could not set annotation color.');
          }
          api.FPDFAnnot_SetBorder(annotation, 0, 0, width.clamp(0.5, 300));
          if (api.FPDFAnnot_AddInkStroke(
                annotation,
                points,
                strokePoints.length,
              ) <
              0) {
            throw StateError('PDFium could not add an ink stroke.');
          }
          final rect = calloc<pdfium.FS_RECTF>();
          try {
            final pad = width.clamp(0.5, 300) * 2;
            rect.ref
              ..left = (left - pad).clamp(0, pageWidth)
              ..top = (top + pad).clamp(0, pageHeight)
              ..right = (right + pad).clamp(0, pageWidth)
              ..bottom = (bottom - pad).clamp(0, pageHeight);
            if (api.FPDFAnnot_SetRect(annotation, rect) == 0) {
              throw StateError('PDFium could not position an ink stroke.');
            }
          } finally {
            calloc.free(rect);
          }
        } finally {
          calloc.free(points);
        }
        api.FPDFPage_CloseAnnot(annotation);
        openAnnotations.removeLast();
      }
      if (api.FPDFPage_GenerateContent(page) == 0) {
        throw FormatException('Could not finalize page ${pageIndex + 1}.');
      }
    }

    _activePdfiumOutput = outputFile;
    final writer = calloc<pdfium.FPDF_FILEWRITE_>();
    try {
      writer.ref
        ..version = 1
        ..WriteBlock = _writeBlockCallback;
      if (api.FPDF_SaveAsCopy(document, writer, pdfium.FPDF_INCREMENTAL) == 0) {
        throw const FormatException(
          'PDFium could not save the annotated copy.',
        );
      }
      outputFile.flushSync();
    } finally {
      calloc.free(writer);
      _activePdfiumOutput = null;
    }
    return outputPath;
  } finally {
    for (final annotation in openAnnotations.reversed) {
      api.FPDFPage_CloseAnnot(annotation);
    }
    for (final page in openPages.reversed) {
      api.FPDF_ClosePage(page);
    }
    if (document != null && document.address != 0) {
      api.FPDF_CloseDocument(document);
    }
    outputFile.closeSync();
    calloc.free(password);
    calloc.free(pathPointer);
  }
}
