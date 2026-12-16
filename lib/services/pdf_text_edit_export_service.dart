import 'dart:convert';
import 'dart:ffi' as ffi;
import 'dart:io';
import 'dart:math' as math;

import 'package:ffi/ffi.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as image_lib;
import 'package:masterdocumentreader/models/pdf_editable_text_block.dart';
import 'package:masterdocumentreader/services/image_pdf_generation_service.dart';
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
      final coord = _PdfPageCoordHelper(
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
          final canRemoveNative = block['canRemoveNativeObjects'] == true;
          final nativeIndices = (block['nativeObjectIndices'] as List<Object?>)
              .cast<int>();

          var removedCleanly = false;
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

          // Reconstruct seamless background patch for OCR text or shared/unremovable native text.
          if (!removedCleanly) {
            final normX = (block['x']! as num).toDouble();
            final normY = (block['y']! as num).toDouble();
            final normW = (block['width']! as num).toDouble();
            final normH = (block['height']! as num).toDouble();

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
            _insertPatchImageObject(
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

          _insertFormattedTextBlock(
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

void _insertPatchImageObject({
  required pdfium.PDFium api,
  required pdfium.FPDF_DOCUMENT document,
  required pdfium.FPDF_PAGE page,
  required ffi.Pointer<pdfium.FPDF_PAGE> pagePointer,
  required _PdfPageCoordHelper coord,
  required double visLeft,
  required double visBottomFromBottom,
  required double visWidth,
  required double visHeight,
  required Uint8List? patchPngBytes,
  required Color fallbackColor,
}) {
  image_lib.Image? patchImg;
  if (patchPngBytes != null && patchPngBytes.isNotEmpty) {
    patchImg = image_lib.decodePng(patchPngBytes);
  }
  if (patchImg == null) {
    patchImg = image_lib.Image(width: 8, height: 8);
    image_lib.fill(
      patchImg,
      color: image_lib.ColorRgba8(
        (fallbackColor.r * 255).round(),
        (fallbackColor.g * 255).round(),
        (fallbackColor.b * 255).round(),
        255,
      ),
    );
  }

  final bgra = patchImg.getBytes(order: image_lib.ChannelOrder.bgra);
  final pixels = calloc<ffi.Uint8>(bgra.length)
    ..asTypedList(bgra.length).setAll(0, bgra);
  final bitmap = api.FPDFBitmap_CreateEx(
    patchImg.width,
    patchImg.height,
    pdfium.FPDFBitmap_BGRA,
    pixels.cast<ffi.Void>(),
    patchImg.width * 4,
  );
  if (bitmap.address == 0) {
    calloc.free(pixels);
    return;
  }
  final imageObj = api.FPDFPageObj_NewImageObj(document);
  if (imageObj.address == 0) {
    api.FPDFBitmap_Destroy(bitmap);
    calloc.free(pixels);
    return;
  }

  try {
    if (api.FPDFImageObj_SetBitmap(pagePointer, 0, imageObj, bitmap) == 0) {
      api.FPDFPageObj_Destroy(imageObj);
      return;
    }
    final m = coord.imageMatrix(
      visLeft: visLeft,
      visBottomFromBottom: visBottomFromBottom,
      visWidth: visWidth,
      visHeight: visHeight,
    );
    if (api.FPDFImageObj_SetMatrix(imageObj, m.$1, m.$2, m.$3, m.$4, m.$5, m.$6) ==
            0 ||
        api.FPDFPage_InsertObject(page, imageObj) == 0) {
      api.FPDFPageObj_Destroy(imageObj);
    }
  } finally {
    api.FPDFBitmap_Destroy(bitmap);
    calloc.free(pixels);
  }
}

void _insertFormattedTextBlock({
  required pdfium.PDFium api,
  required pdfium.FPDF_DOCUMENT document,
  required pdfium.FPDF_PAGE page,
  required _PdfPageCoordHelper coord,
  required Map<Object?, Object?> block,
  required ffi.Pointer<ffi.Float> objL,
  required ffi.Pointer<ffi.Float> objB,
  required ffi.Pointer<ffi.Float> objR,
  required ffi.Pointer<ffi.Float> objT,
}) {
  final rawText = (block['text']! as String).trim();
  if (rawText.isEmpty) return;

  final fontSize = (block['fontSize']! as num).toDouble().clamp(6.0, 96.0);
  final color = Color(block['color']! as int);
  final bold = block['bold'] == true;
  final italic = block['italic'] == true;
  final underline = block['underline'] == true;
  final strikethrough = block['strikethrough'] == true;
  final alignmentName = block['alignment'] as String? ?? 'left';
  final family = block['fontFamily'] as String? ?? 'Roboto';

  final fontName = _resolvePdfiumFontName(family, bold: bold, italic: italic);
  final fontBytes = utf8.encode(fontName);
  final nativeFontName = calloc<ffi.Uint8>(fontBytes.length + 1)
    ..asTypedList(fontBytes.length).setAll(0, fontBytes);

  try {
    final font = api.FPDFText_LoadStandardFont(
      document,
      nativeFontName.cast<ffi.Char>(),
    );
    if (font.address == 0) {
      throw StateError('PDFium could not load font $fontName.');
    }

    final normX = (block['x']! as num).toDouble();
    final normY = (block['y']! as num).toDouble();
    final normW = (block['width']! as num).toDouble();
    final visLeft = normX * coord.visualWidth;
    final visTop = normY * coord.visualHeight;
    final visBoxW = math.max(fontSize * 1.5, normW * coord.visualWidth);
    final lineAdvance = fontSize * 1.24;

    double measureTextWidth(String segment) {
      final sanitized = _sanitizePdfiumText(segment);
      if (sanitized.isEmpty) return 0;
      final probe = api.FPDFPageObj_CreateTextObj(document, font, fontSize);
      if (probe.address == 0) return sanitized.length * fontSize * 0.5;
      final wide = calloc<ffi.Uint16>(sanitized.length + 1)
        ..asTypedList(sanitized.length).setAll(0, sanitized.codeUnits);
      try {
        if (api.FPDFText_SetText(probe, wide.cast<pdfium.FPDF_WCHAR>()) == 0) {
          return sanitized.length * fontSize * 0.5;
        }
        if (api.FPDFPageObj_GetBounds(probe, objL, objB, objR, objT) == 0) {
          return sanitized.length * fontSize * 0.5;
        }
        return math.max(0.0, objR.value - objL.value);
      } finally {
        calloc.free(wide);
        api.FPDFPageObj_Destroy(probe);
      }
    }

    final wrappedLines = _wrapTextToWidth(
      rawText,
      maxWidth: visBoxW,
      measureWidth: measureTextWidth,
    );

    final r = (color.r * 255).round();
    final g = (color.g * 255).round();
    final b = (color.b * 255).round();
    final a = (color.a * 255).round();

    for (var i = 0; i < wrappedLines.length; i++) {
      final lineInfo = wrappedLines[i];
      final lineText = lineInfo.text;
      if (lineText.isEmpty) continue;

      final lineBaselineFromBottom =
          coord.visualHeight - (visTop + fontSize * 0.92 + i * lineAdvance);
      final lineWidth = measureTextWidth(lineText);

      var startVisX = visLeft;
      if (alignmentName == TextAlign.center.name) {
        startVisX = visLeft + math.max(0.0, (visBoxW - lineWidth) / 2);
      } else if (alignmentName == TextAlign.right.name) {
        startVisX = visLeft + math.max(0.0, visBoxW - lineWidth);
      }

      if (alignmentName == TextAlign.justify.name &&
          !lineInfo.isParagraphEnd &&
          lineText.contains(' ')) {
        final words = lineText
            .split(RegExp(r'\s+'))
            .where((w) => w.isNotEmpty)
            .toList(growable: false);
        if (words.length > 1) {
          var wordsWidthSum = 0.0;
          final wordWidths = <double>[];
          for (final w in words) {
            final ww = measureTextWidth(w);
            wordWidths.add(ww);
            wordsWidthSum += ww;
          }
          final totalExtraSpace = math.max(0.0, visBoxW - wordsWidthSum);
          final gapW = totalExtraSpace / (words.length - 1);
          var cursorX = visLeft;
          for (var wi = 0; wi < words.length; wi++) {
            _placePdfiumTextRun(
              api: api,
              document: document,
              page: page,
              font: font,
              fontSize: fontSize,
              text: words[wi],
              r: r,
              g: g,
              b: b,
              a: a,
              coord: coord,
              visX: cursorX,
              visBaselineFromBottom: lineBaselineFromBottom,
            );
            cursorX += wordWidths[wi] + gapW;
          }
          _addDecorationLines(
            api: api,
            page: page,
            coord: coord,
            visLeft: visLeft,
            visRight: visLeft + visBoxW,
            visBaselineFromBottom: lineBaselineFromBottom,
            fontSize: fontSize,
            underline: underline,
            strikethrough: strikethrough,
            r: r,
            g: g,
            b: b,
            a: a,
          );
          continue;
        }
      }

      _placePdfiumTextRun(
        api: api,
        document: document,
        page: page,
        font: font,
        fontSize: fontSize,
        text: lineText,
        r: r,
        g: g,
        b: b,
        a: a,
        coord: coord,
        visX: startVisX,
        visBaselineFromBottom: lineBaselineFromBottom,
      );

      _addDecorationLines(
        api: api,
        page: page,
        coord: coord,
        visLeft: startVisX,
        visRight: startVisX + math.min(lineWidth, visBoxW),
        visBaselineFromBottom: lineBaselineFromBottom,
        fontSize: fontSize,
        underline: underline,
        strikethrough: strikethrough,
        r: r,
        g: g,
        b: b,
        a: a,
      );
    }
  } finally {
    calloc.free(nativeFontName);
  }
}

void _placePdfiumTextRun({
  required pdfium.PDFium api,
  required pdfium.FPDF_DOCUMENT document,
  required pdfium.FPDF_PAGE page,
  required pdfium.FPDF_FONT font,
  required double fontSize,
  required String text,
  required int r,
  required int g,
  required int b,
  required int a,
  required _PdfPageCoordHelper coord,
  required double visX,
  required double visBaselineFromBottom,
}) {
  final sanitized = _sanitizePdfiumText(text);
  if (sanitized.isEmpty) return;
  final textObj = api.FPDFPageObj_CreateTextObj(document, font, fontSize);
  if (textObj.address == 0) return;

  final wideText = calloc<ffi.Uint16>(sanitized.length + 1)
    ..asTypedList(sanitized.length).setAll(0, sanitized.codeUnits);
  try {
    if (api.FPDFText_SetText(textObj, wideText.cast<pdfium.FPDF_WCHAR>()) ==
        0) {
      api.FPDFPageObj_Destroy(textObj);
      return;
    }
    api.FPDFPageObj_SetFillColor(textObj, r, g, b, a);
    final m = coord.textMatrix(
      visX: visX,
      visBaselineFromBottom: visBaselineFromBottom,
    );
    api.FPDFPageObj_Transform(textObj, m.$1, m.$2, m.$3, m.$4, m.$5, m.$6);
    if (api.FPDFPage_InsertObject(page, textObj) == 0) {
      api.FPDFPageObj_Destroy(textObj);
    }
  } finally {
    calloc.free(wideText);
  }
}

void _addDecorationLines({
  required pdfium.PDFium api,
  required pdfium.FPDF_PAGE page,
  required _PdfPageCoordHelper coord,
  required double visLeft,
  required double visRight,
  required double visBaselineFromBottom,
  required double fontSize,
  required bool underline,
  required bool strikethrough,
  required int r,
  required int g,
  required int b,
  required int a,
}) {
  if ((!underline && !strikethrough) || visRight <= visLeft) return;
  final lineWidth = math.max(0.8, fontSize * 0.065);
  final ys = <double>[
    if (underline) visBaselineFromBottom - fontSize * 0.14,
    if (strikethrough) visBaselineFromBottom + fontSize * 0.30,
  ];
  for (final visY in ys) {
    final p1 = coord.visualPointToPdf(visLeft, visY);
    final p2 = coord.visualPointToPdf(visRight, visY);
    final path = api.FPDFPageObj_CreateNewPath(p1.$1, p1.$2);
    if (path.address == 0) continue;
    api.FPDFPath_LineTo(path, p2.$1, p2.$2);
    api.FPDFPageObj_SetStrokeColor(path, r, g, b, a);
    api.FPDFPageObj_SetStrokeWidth(path, lineWidth);
    api.FPDFPath_SetDrawMode(path, pdfium.FPDF_FILLMODE_NONE, 1);
    if (api.FPDFPage_InsertObject(page, path) == 0) {
      api.FPDFPageObj_Destroy(path);
    }
  }
}

String _resolvePdfiumFontName(
  String family, {
  required bool bold,
  required bool italic,
}) {
  if (family == PdfEditableFonts.serif) {
    if (bold && italic) return 'Times-BoldItalic';
    if (bold) return 'Times-Bold';
    if (italic) return 'Times-Italic';
    return 'Times-Roman';
  }
  if (family == PdfEditableFonts.monospace) {
    if (bold && italic) return 'Courier-BoldOblique';
    if (bold) return 'Courier-Bold';
    if (italic) return 'Courier-Oblique';
    return 'Courier';
  }
  if (bold && italic) return 'Helvetica-BoldOblique';
  if (bold) return 'Helvetica-Bold';
  if (italic) return 'Helvetica-Oblique';
  return 'Helvetica';
}

String _sanitizePdfiumText(String input) {
  final buffer = StringBuffer();
  for (final code in input.runes) {
    if (code >= 0x20 && code <= 0xFFFF) {
      buffer.writeCharCode(code);
    } else if (code == 0x09) {
      buffer.write(' ');
    }
  }
  return buffer.toString();
}

class _WrappedLine {
  const _WrappedLine(this.text, {required this.isParagraphEnd});
  final String text;
  final bool isParagraphEnd;
}

List<_WrappedLine> _wrapTextToWidth(
  String text, {
  required double maxWidth,
  required double Function(String) measureWidth,
}) {
  final lines = <_WrappedLine>[];
  final paragraphs = text.split(RegExp(r'\r?\n'));
  for (final paragraph in paragraphs) {
    final trimmed = paragraph.trim();
    if (trimmed.isEmpty) {
      lines.add(const _WrappedLine('', isParagraphEnd: true));
      continue;
    }
    final words = trimmed.split(RegExp(r'\s+'));
    var current = words.first;
    for (var i = 1; i < words.length; i++) {
      final candidate = '$current ${words[i]}';
      if (measureWidth(candidate) <= maxWidth * 1.04) {
        current = candidate;
      } else {
        lines.add(_WrappedLine(current, isParagraphEnd: false));
        current = words[i];
      }
    }
    lines.add(_WrappedLine(current, isParagraphEnd: true));
  }
  return lines;
}

class _PdfPageCoordHelper {
  const _PdfPageCoordHelper({
    required this.visualWidth,
    required this.visualHeight,
    required this.rotation,
    required this.bbLeft,
    required this.bbBottom,
  });

  final double visualWidth;
  final double visualHeight;
  final int rotation;
  final double bbLeft;
  final double bbBottom;

  double get _unrotW => (rotation & 1) == 1 ? visualHeight : visualWidth;
  double get _unrotH => (rotation & 1) == 1 ? visualWidth : visualHeight;

  (double, double) visualPointToPdf(double visX, double visYFromBottom) {
    switch (rotation & 3) {
      case 1:
        return (_unrotW - visYFromBottom + bbLeft, visX + bbBottom);
      case 2:
        return (_unrotW - visX + bbLeft, _unrotH - visYFromBottom + bbBottom);
      case 3:
        return (visYFromBottom + bbLeft, _unrotH - visX + bbBottom);
      default:
        return (visX + bbLeft, visYFromBottom + bbBottom);
    }
  }

  (double, double, double, double, double, double) textMatrix({
    required double visX,
    required double visBaselineFromBottom,
  }) {
    final pos = visualPointToPdf(visX, visBaselineFromBottom);
    return switch (rotation & 3) {
      1 => (0.0, 1.0, -1.0, 0.0, pos.$1, pos.$2),
      2 => (-1.0, 0.0, 0.0, -1.0, pos.$1, pos.$2),
      3 => (0.0, -1.0, 1.0, 0.0, pos.$1, pos.$2),
      _ => (1.0, 0.0, 0.0, 1.0, pos.$1, pos.$2),
    };
  }

  (double, double, double, double, double, double) imageMatrix({
    required double visLeft,
    required double visBottomFromBottom,
    required double visWidth,
    required double visHeight,
  }) {
    final origin = visualPointToPdf(visLeft, visBottomFromBottom);
    return switch (rotation & 3) {
      1 => (0.0, visWidth, -visHeight, 0.0, origin.$1, origin.$2),
      2 => (-visWidth, 0.0, 0.0, -visHeight, origin.$1, origin.$2),
      3 => (0.0, -visWidth, visHeight, 0.0, origin.$1, origin.$2),
      _ => (visWidth, 0.0, 0.0, visHeight, origin.$1, origin.$2),
    };
  }
}
