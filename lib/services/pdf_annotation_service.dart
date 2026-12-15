import 'dart:convert';
import 'dart:ffi' as ffi;
import 'dart:io';

import 'package:ffi/ffi.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:masterdocumentreader/models/pdf_ink_stroke.dart';
import 'package:masterdocumentreader/services/image_pdf_generation_service.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdfium_dart/pdfium_dart.dart' as pdfium;
import 'package:pdfrx/pdfrx.dart' as pdfrx;

/// Embeds freehand marks as native PDF Ink annotations using PDFium.
/// The source PDF is opened read-only and the annotated copy is saved to a
/// temporary file before being published under a unique name in Downloads.
class PdfAnnotationService {
  PdfAnnotationService._();

  static Future<String> saveAnnotatedCopy({
    required String sourcePath,
    required List<List<PdfInkStroke>> pageStrokes,
    String outputSuffix = '_Edited',
  }) async {
    if (pageStrokes.every((strokes) => strokes.isEmpty)) {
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
      if (entry.isEmpty) continue;
      final page = api.FPDF_LoadPage(document, pageIndex);
      if (page.address == 0) {
        throw FormatException('Could not load PDF page ${pageIndex + 1}.');
      }
      openPages.add(page);
      final pageWidth = api.FPDF_GetPageWidthF(page);
      final pageHeight = api.FPDF_GetPageHeightF(page);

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
          api.FPDFAnnot_SetBorder(annotation, 0, 0, width.clamp(0.5, 30));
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
            final pad = width.clamp(0.5, 30) * 2;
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
