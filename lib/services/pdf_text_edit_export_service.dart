import 'dart:convert';
import 'dart:ffi' as ffi;
import 'dart:io';
import 'dart:math' as math;

import 'package:ffi/ffi.dart';
import 'package:flutter/services.dart';
import 'package:masterdocumentreader/models/pdf_editable_text_block.dart';
import 'package:masterdocumentreader/services/image_pdf_generation_service.dart';
import 'package:masterdocumentreader/services/pdfium_text_export_helper.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdfium_dart/pdfium_dart.dart' as pdfium;
import 'package:pdfrx/pdfrx.dart' as pdfrx;

/// Exports modified and deleted text blocks to a brand-new PDF copy using
/// PDFium without altering the original file.
class PdfTextEditExportService {
  PdfTextEditExportService._();

  static Future<String> saveEditedCopy({
    required String sourcePath,
    required int pageCount,
    required List<PdfEditableTextBlock> blocks,
    String outputSuffix = '_Edited',
  }) async {
    final modified = blocks
        .where((block) => block.hasModifications)
        .toList(growable: false);
    if (modified.isEmpty) {
      throw const FormatException('Edit or delete text before saving.');
    }
    if (!await File(sourcePath).exists()) {
      throw FileSystemException('The selected PDF is unavailable.', sourcePath);
    }

    final tempDir = await getTemporaryDirectory();
    final temporaryPath = p.join(
      tempDir.path,
      'mdr-text-edited-${DateTime.now().microsecondsSinceEpoch}.pdf',
    );

    final blocksByPage = List<List<Map<String, Object?>>>.generate(
      pageCount,
      (_) => <Map<String, Object?>>[],
    );
    for (final block in modified) {
      if (block.pageIndex < 0 || block.pageIndex >= pageCount) continue;
      blocksByPage[block.pageIndex].add(<String, Object?>{
        'x': block.x,
        'y': block.y,
        'width': block.width,
        'height': block.height,
        'originalX': block.originalX,
        'originalY': block.originalY,
        'originalWidth': block.originalWidth,
        'originalHeight': block.originalHeight,
        'isDuplicate': block.isDuplicate,
        'text': block.text,
        'fontSize': block.fontSize,
        'color': block.color.toARGB32(),
        'fontFamily': block.fontFamily,
        'bold': block.bold,
        'italic': block.italic,
        'underline': block.underline,
        'strikethrough': block.strikethrough,
        'alignment': block.alignment.name,
        'deleted': block.deleted,
        'canRemoveNativeObjects': block.canRemoveNativeObjects,
        'nativeObjectIndices': block.nativeObjectIndices,
        'reconstructedBgColor': block.reconstructedBgColor.toARGB32(),
        'backgroundPatchPng': block.backgroundPatchPng,
      });
    }

    final payload = <String, Object>{
      'sourcePath': sourcePath,
      'outputPath': temporaryPath,
      'pages': blocksByPage,
    };

    try {
      await pdfrx.pdfrxFlutterInitialize();
      final outputPath = await pdfrx.PdfrxEntryFunctions.instance.compute(
        _writeEditedPdfIsolate,
        payload,
      );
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
        if (validation.pages.length != pageCount) {
          throw const FormatException(
            'The edited PDF failed page-count validation.',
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
          // Best-effort cleanup of temp file.
        }
      }
    }
  }
}

RandomAccessFile? _activePdfiumTextEditOutput;

typedef _WriteBlockNative =
    ffi.Int Function(
      ffi.Pointer<pdfium.FPDF_FILEWRITE_>,
      ffi.Pointer<ffi.Void>,
      ffi.UnsignedLong,
    );

int _appendEditedPdfBlock(
  ffi.Pointer<pdfium.FPDF_FILEWRITE_> _,
  ffi.Pointer<ffi.Void> data,
  int size,
) {
  final output = _activePdfiumTextEditOutput;
  if (output == null || size <= 0) return size == 0 ? 1 : 0;
  output.writeFromSync(data.cast<ffi.Uint8>().asTypedList(size));
  return 1;
}

final _writeBlockCallback = ffi.Pointer.fromFunction<_WriteBlockNative>(
  _appendEditedPdfBlock,
  0,
);

String _writeEditedPdfIsolate(Map<String, Object> payload) {
  if (_activePdfiumTextEditOutput != null) {
    throw StateError('PDF text export is already running.');
  }

  final sourcePath = payload['sourcePath']! as String;
  final outputPath = payload['outputPath']! as String;
  final pages = payload['pages']! as List<Object?>;

  final api = pdfium.getPdfium();

  final pathBytes = utf8.encode(sourcePath);
  final pathPointer = calloc<ffi.Uint8>(pathBytes.length + 1)
    ..asTypedList(pathBytes.length).setAll(0, pathBytes);
  final password = calloc<ffi.Uint8>(1);
  final bbRect = calloc<pdfium.FS_RECTF>();
  final objL = calloc<ffi.Float>();
  final objB = calloc<ffi.Float>();
  final objR = calloc<ffi.Float>();
  final objT = calloc<ffi.Float>();

  pdfium.FPDF_DOCUMENT? document;
  final openPages = <pdfium.FPDF_PAGE>[];
  final outputFile = File(outputPath).openSync(mode: FileMode.write);
  var anyNativeObjectRemoved = false;

  try {
    document = api.FPDF_LoadDocument(
      pathPointer.cast<ffi.Char>(),
      password.cast<ffi.Char>(),
    );
    if (document.address == 0) {
      throw const FormatException(
        'This PDF could not be opened for text editing.',
      );
    }

    final pageCount = api.FPDF_GetPageCount(document);
    if (pageCount != pages.length) {
      throw const FormatException(
        'PDF page count changed before exporting edits.',
      );
    }

    for (var pageIndex = 0; pageIndex < pageCount; pageIndex++) {
      final pageBlocks = pages[pageIndex] as List<Object?>;
      if (pageBlocks.isEmpty) continue;

      final page = api.FPDF_LoadPage(document, pageIndex);
      if (page.address == 0) {
        throw FormatException('Could not load PDF page ${pageIndex + 1}.');
      }
      openPages.add(page);

      final visualW = math.max(1.0, api.FPDF_GetPageWidthF(page));
      final visualH = math.max(1.0, api.FPDF_GetPageHeightF(page));
      final rotation = api.FPDFPage_GetRotation(page).clamp(0, 3);
      var bbLeft = 0.0;
      var bbBottom = 0.0;
      if (api.FPDF_GetPageBoundingBox(page, bbRect) != 0) {
        bbLeft = bbRect.ref.left.toDouble();
        bbBottom = bbRect.ref.bottom.toDouble();
      }
      final coord = PdfPageCoordHelper(
        visualWidth: visualW,
        visualHeight: visualH,
        rotation: rotation,
        bbLeft: bbLeft,
        bbBottom: bbBottom,
      );

      // Snapshot top-level native objects BEFORE modifying/inserting objects.
      final totalPageObjs = api.FPDFPage_CountObjects(page);
      final objectByIndex = <int, pdfium.FPDF_PAGEOBJECT>{};
      for (var i = 0; i < totalPageObjs; i++) {
        objectByIndex[i] = api.FPDFPage_GetObject(page, i);
      }

      final pagePointer = calloc<pdfium.FPDF_PAGE>()..value = page;
      try {
        for (final rawBlock in pageBlocks) {
          final block = rawBlock! as Map<Object?, Object?>;
          final isDuplicate = block['isDuplicate'] == true;
          final canRemoveNative =
              !isDuplicate && block['canRemoveNativeObjects'] == true;
          final nativeIndices = (block['nativeObjectIndices'] as List<Object?>)
              .cast<int>();

          var removedCleanly = isDuplicate;
          if (canRemoveNative && nativeIndices.isNotEmpty) {
            var allRemoved = true;
            for (final idx in nativeIndices.toSet()) {
              final targetObj = objectByIndex.remove(idx);
              if (targetObj == null || targetObj.address == 0) {
                allRemoved = false;
                continue;
              }
              if (api.FPDFPage_RemoveObject(page, targetObj) != 0) {
                api.FPDFPageObj_Destroy(targetObj);
                anyNativeObjectRemoved = true;
              } else {
                allRemoved = false;
              }
            }
            removedCleanly = allRemoved;
          }

          // Reconstruct seamless background patch at original block bounds for
          // OCR text or shared/unremovable native text.
          if (!removedCleanly) {
            final normX = (block['originalX']! as num).toDouble();
            final normY = (block['originalY']! as num).toDouble();
            final normW = (block['originalWidth']! as num).toDouble();
            final normH = (block['originalHeight']! as num).toDouble();

            const marginPts = 1.5;
            final visLeft = math.max(0.0, normX * visualW - marginPts);
            final visTop = math.max(0.0, normY * visualH - marginPts);
            final visRight = math.min(
              visualW,
              (normX + normW) * visualW + marginPts,
            );
            final visBottom = math.min(
              visualH,
              (normY + normH) * visualH + marginPts,
            );
            final visBoxW = math.max(2.0, visRight - visLeft);
            final visBoxH = math.max(2.0, visBottom - visTop);
            final visBottomFromBottom = visualH - visBottom;

            final patchBytes = block['backgroundPatchPng'] as Uint8List?;
            final bgColor = Color(block['reconstructedBgColor']! as int);
            insertPdfBackgroundPatchObject(
              api: api,
              document: document,
              page: page,
              pagePointer: pagePointer,
              coord: coord,
              visLeft: visLeft,
              visBottomFromBottom: visBottomFromBottom,
              visWidth: visBoxW,
              visHeight: visBoxH,
              patchPngBytes: patchBytes,
              fallbackColor: bgColor,
            );
          }

          if (block['deleted'] == true) continue;

          insertFormattedPdfTextBlock(
            api: api,
            document: document,
            page: page,
            coord: coord,
            block: block,
            objL: objL,
            objB: objB,
            objR: objR,
            objT: objT,
          );
        }
      } finally {
        calloc.free(pagePointer);
      }

      if (api.FPDFPage_GenerateContent(page) == 0) {
        throw FormatException('Could not finalize PDF page ${pageIndex + 1}.');
      }
    }

    _activePdfiumTextEditOutput = outputFile;
    final writer = calloc<pdfium.FPDF_FILEWRITE_>();
    try {
      writer.ref
        ..version = 1
        ..WriteBlock = _writeBlockCallback;
      final saveFlags = anyNativeObjectRemoved
          ? pdfium.FPDF_NO_INCREMENTAL
          : pdfium.FPDF_INCREMENTAL;
      if (api.FPDF_SaveAsCopy(document, writer, saveFlags) == 0) {
        throw const FormatException('PDFium could not save the edited PDF.');
      }
      outputFile.flushSync();
    } finally {
      calloc.free(writer);
      _activePdfiumTextEditOutput = null;
    }

    return outputPath;
  } finally {
    for (final page in openPages.reversed) {
      api.FPDF_ClosePage(page);
    }
    if (document != null && document.address != 0) {
      api.FPDF_CloseDocument(document);
    }
    outputFile.closeSync();
    calloc.free(pathPointer);
    calloc.free(password);
    calloc.free(bbRect);
    calloc.free(objL);
    calloc.free(objB);
    calloc.free(objR);
    calloc.free(objT);
  }
}
