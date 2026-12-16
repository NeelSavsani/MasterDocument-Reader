import 'dart:convert';
import 'dart:ffi' as ffi;
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:ffi/ffi.dart';
import 'package:flutter/services.dart';
import 'package:masterdocumentreader/models/pdf_editable_text_block.dart';
import 'package:masterdocumentreader/services/pdf_background_reconstructor.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdfium_dart/pdfium_dart.dart' as pdfium;
import 'package:pdfrx/pdfrx.dart' as pdfrx;

class PdfTextDetectionResult {
  const PdfTextDetectionResult({
    required this.blocks,
    required this.pageCount,
    required this.ocrPageCount,
    required this.nativePageCount,
    required this.ocrUnavailable,
  });

  final List<PdfEditableTextBlock> blocks;
  final int pageCount;
  final int ocrPageCount;
  final int nativePageCount;
  final bool ocrUnavailable;

  bool get hasEditableText => blocks.isNotEmpty;
}

class PdfTextDetectionService {
  PdfTextDetectionService._();

  static const MethodChannel _channel = MethodChannel(
    'master_document_reader/sharing',
  );

  static const List<String> _ocrScripts = <String>[
    'latin',
    'chinese',
    'devanagari',
    'japanese',
    'korean',
  ];

  /// Detects editable text blocks across all pages of [pdfPath].
  /// Extracts native digital text first via PDFium and runs ML Kit OCR only
  /// on pages that lack usable digital text.
  static Future<PdfTextDetectionResult> detectEditableBlocks(
    String pdfPath,
  ) async {
    if (!await File(pdfPath).exists()) {
      throw FileSystemException('Selected PDF file was not found.', pdfPath);
    }

    await pdfrx.pdfrxFlutterInitialize();

    // 1. Inspect native digital text on PDFium's shared worker isolate so font
    // callbacks and library state share a single isolate with pdfrx.
    final nativePages = await pdfrx.PdfrxEntryFunctions.instance.compute(
      _extractNativePagesIsolate,
      pdfPath,
    );

    final document = await pdfrx.PdfDocument.openFile(pdfPath);
    final allBlocks = <PdfEditableTextBlock>[];
    var ocrPageCount = 0;
    var nativePageCount = 0;
    var ocrReady = false;
    var ocrUnavailable = false;
    Directory? tempDir;

    try {
      if (document.pages.isEmpty) {
        throw const FormatException('This PDF does not contain any pages.');
      }

      final pagesNeedingOcr = <int>[];
      for (var i = 0; i < document.pages.length; i++) {
        final rawBlocks = i < nativePages.length
            ? nativePages[i]
            : const <_RawNativeBlock>[];
        if (rawBlocks.isEmpty) {
          pagesNeedingOcr.add(i);
        } else {
          nativePageCount++;
        }
      }

      if (pagesNeedingOcr.isNotEmpty) {
        tempDir = await getTemporaryDirectory();
        try {
          await _channel.invokeMethod<void>('initializePdfOcr');
          ocrReady = true;
        } catch (_) {
          ocrUnavailable = true;
        }
      }

      var nextBlockId = 0;
      for (var pageIndex = 0; pageIndex < document.pages.length; pageIndex++) {
        final page = document.pages[pageIndex];
        final rawBlocks = pageIndex < nativePages.length
            ? nativePages[pageIndex]
            : const <_RawNativeBlock>[];

        if (rawBlocks.isNotEmpty) {
          final sampledPage = await _renderPageRgba(page, maxDimension: 1400);
          try {
            for (final raw in rawBlocks) {
              final bgSample = sampledPage == null
                  ? null
                  : PdfBackgroundReconstructor.sampleFromRgba(
                      rgbaBytes: sampledPage.rgba,
                      imageWidth: sampledPage.width,
                      imageHeight: sampledPage.height,
                      normalizedRect: ui.Rect.fromLTWH(
                        raw.x,
                        raw.y,
                        raw.width,
                        raw.height,
                      ),
                      estimateForeground: false,
                    );
              final bgColor =
                  bgSample?.backgroundColor ?? const ui.Color(0xFFFFFFFF);
              final textColor = ui.Color(raw.colorValue);
              allBlocks.add(
                PdfEditableTextBlock(
                  id: 'txt_${nextBlockId++}',
                  pageIndex: pageIndex,
                  x: raw.x,
                  y: raw.y,
                  width: raw.width,
                  height: raw.height,
                  originalText: raw.text,
                  text: raw.text,
                  initialFontSize: raw.fontSize,
                  fontSize: raw.fontSize,
                  initialColor: textColor,
                  color: textColor,
                  initialFontFamily: raw.fontFamily,
                  fontFamily: raw.fontFamily,
                  initialBold: raw.bold,
                  bold: raw.bold,
                  initialItalic: raw.italic,
                  italic: raw.italic,
                  initialUnderline: false,
                  underline: false,
                  initialStrikethrough: false,
                  strikethrough: false,
                  initialAlignment: raw.alignment,
                  alignment: raw.alignment,
                  isOcr: false,
                  confidence: 1.0,
                  reconstructedBgColor: bgColor,
                  backgroundPatchPng: bgSample?.patchPngBytes,
                  nativeObjectIndices: raw.nativeObjectIndices,
                  canRemoveNativeObjects: raw.canRemoveNativeObjects,
                ),
              );
            }
          } finally {
            sampledPage?.dispose();
          }
          continue;
        }

        // OCR fallback for scanned / image-only pages.
        if (!ocrReady || tempDir == null) continue;
        final ocrBlocks = await _detectOcrBlocksOnPage(
          page: page,
          pageIndex: pageIndex,
          tempDir: tempDir,
          nextBlockId: () => 'txt_${nextBlockId++}',
        );
        if (ocrBlocks.isNotEmpty) {
          ocrPageCount++;
          allBlocks.addAll(ocrBlocks);
        }
      }
    } finally {
      await document.dispose();
      if (ocrReady) {
        try {
          await _channel.invokeMethod<void>('closePdfOcr');
        } on Object {
          // Best-effort OCR recognizer teardown.
        }
      }
    }

    return PdfTextDetectionResult(
      blocks: allBlocks,
      pageCount: document.pages.length,
      ocrPageCount: ocrPageCount,
      nativePageCount: nativePageCount,
      ocrUnavailable: ocrUnavailable,
    );
  }

  static Future<List<PdfEditableTextBlock>> _detectOcrBlocksOnPage({
    required pdfrx.PdfPage page,
    required int pageIndex,
    required Directory tempDir,
    required String Function() nextBlockId,
  }) async {
    final renderSize = _ocrRenderSize(page.width, page.height);
    ui.Image? renderedPage;
    File? tempImageFile;
    try {
      renderedPage = await page.renderForDisplay(
        fullWidth: renderSize.width,
        fullHeight: renderSize.height,
        backgroundColor: 0xFFFFFFFF,
      );
      if (renderedPage == null) return const [];

      final rgbaData = await renderedPage.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      );
      final pngData = await renderedPage.toByteData(
        format: ui.ImageByteFormat.png,
      );
      if (rgbaData == null || pngData == null) return const [];

      tempImageFile = File(
        '${tempDir.path}${Platform.pathSeparator}'
        'mdr_edit_ocr_${DateTime.now().microsecondsSinceEpoch}_$pageIndex.png',
      );
      await tempImageFile.writeAsBytes(
        pngData.buffer.asUint8List(
          pngData.offsetInBytes,
          pngData.lengthInBytes,
        ),
        flush: true,
      );

      final imgW = renderedPage.width.toDouble();
      final imgH = renderedPage.height.toDouble();
      final candidates = <_OcrBlockCandidate>[];

      for (final script in _ocrScripts) {
        try {
          final response = await _channel.invokeMapMethod<String, Object?>(
            'recognizePdfPage',
            <String, Object?>{'imagePath': tempImageFile.path, 'script': script},
          );
          if (response == null) continue;
          final rawBlocks = response['blocks'];
          if (rawBlocks is List && rawBlocks.isNotEmpty) {
            for (final item in rawBlocks) {
              if (item is! Map) continue;
              final parsed = _parseOcrBlockMap(item, imgW, imgH, page.height);
              if (parsed != null) candidates.add(parsed);
            }
          } else {
            final rawLines = response['lines'];
            if (rawLines is List) {
              for (final item in rawLines) {
                if (item is! Map) continue;
                final parsed = _parseOcrLineAsBlock(
                  item,
                  imgW,
                  imgH,
                  page.height,
                );
                if (parsed != null) candidates.add(parsed);
              }
            }
          }
          // Skip CJK/Devanagari passes when Latin already yielded high-confidence text
          // across the page, unless there's a reason to check multi-script.
          if (script == 'latin' &&
              candidates.length >= 2 &&
              candidates.every((c) => c.confidence == 0 || c.confidence > 0.72)) {
            // Still check other scripts only if non-ASCII might be missed cleanly?
            // Actually checking all scripts takes ~80-150ms total and ensures mixed scripts aren't missed.
          }
        } catch (_) {
          // Continue with remaining scripts.
        }
      }

      if (candidates.isEmpty) return const [];
      final deduped = _deduplicateOcrCandidates(candidates);
      final rgbaBytes = rgbaData.buffer.asUint8List(
        rgbaData.offsetInBytes,
        rgbaData.lengthInBytes,
      );

      final blocks = <PdfEditableTextBlock>[];
      for (final candidate in deduped) {
        final rect = candidate.normalizedRect;
        final sample = PdfBackgroundReconstructor.sampleFromRgba(
          rgbaBytes: rgbaBytes,
          imageWidth: renderedPage.width,
          imageHeight: renderedPage.height,
          normalizedRect: rect,
          estimateForeground: true,
        );
        blocks.add(
          PdfEditableTextBlock(
            id: nextBlockId(),
            pageIndex: pageIndex,
            x: rect.left,
            y: rect.top,
            width: rect.width,
            height: rect.height,
            originalText: candidate.text,
            text: candidate.text,
            initialFontSize: candidate.estimatedFontSize,
            fontSize: candidate.estimatedFontSize,
            initialColor: sample.foregroundColor,
            color: sample.foregroundColor,
            initialFontFamily: PdfEditableFonts.roboto,
            fontFamily: PdfEditableFonts.roboto,
            initialBold: false,
            bold: false,
            initialItalic: false,
            italic: false,
            initialUnderline: false,
            underline: false,
            initialStrikethrough: false,
            strikethrough: false,
            initialAlignment: TextAlign.left,
            alignment: TextAlign.left,
            isOcr: true,
            confidence: candidate.confidence,
            reconstructedBgColor: sample.backgroundColor,
            backgroundPatchPng: sample.patchPngBytes,
            nativeObjectIndices: const [],
            canRemoveNativeObjects: false,
          ),
        );
      }
      return blocks;
    } finally {
      renderedPage?.dispose();
      if (tempImageFile != null) {
        try {
          if (await tempImageFile.exists()) await tempImageFile.delete();
        } on FileSystemException {
          // Best-effort cleanup.
        }
      }
    }
  }

  static _OcrBlockCandidate? _parseOcrBlockMap(
    Map<Object?, Object?> map,
    double imgW,
    double imgH,
    double visualPageHeight,
  ) {
    final text = (map['text'] as String? ?? '').trim();
    if (!_isReadableEditableText(text)) return null;

    var left = (map['left'] as num?)?.toDouble() ?? 0;
    var top = (map['top'] as num?)?.toDouble() ?? 0;
    var right = (map['right'] as num?)?.toDouble() ?? 0;
    var bottom = (map['bottom'] as num?)?.toDouble() ?? 0;

    final rawLines = map['lines'];
    var confidenceSum = 0.0;
    var confidenceCount = 0;
    var lineHeightSum = 0.0;
    var lineCount = 0;
    if (rawLines is List) {
      for (final line in rawLines) {
        if (line is! Map) continue;
        final lTop = (line['top'] as num?)?.toDouble() ?? 0;
        final lBottom = (line['bottom'] as num?)?.toDouble() ?? 0;
        final lH = lBottom - lTop;
        if (lH > 4) {
          lineHeightSum += lH;
          lineCount++;
        }
        final conf = (line['confidence'] as num?)?.toDouble();
        if (conf != null && conf > 0) {
          confidenceSum += conf;
          confidenceCount++;
        }
      }
    }
    final avgConfidence = confidenceCount > 0
        ? confidenceSum / confidenceCount
        : 0.75;
    if (avgConfidence > 0 && avgConfidence < 0.42) return null;

    if (right <= left || bottom <= top) return null;
    final normX = (left / imgW).clamp(0.0, 0.99);
    final normY = (top / imgH).clamp(0.0, 0.99);
    final normW = ((right - left) / imgW).clamp(0.008, 1.0 - normX);
    final normH = ((bottom - top) / imgH).clamp(0.006, 1.0 - normY);
    if (normW < 0.01 && normH < 0.01) return null;

    final avgLineNormH = lineCount > 0
        ? (lineHeightSum / lineCount) / imgH
        : normH;
    final fontSize = (avgLineNormH * visualPageHeight * 0.78).clamp(8.0, 72.0);

    return _OcrBlockCandidate(
      text: text,
      normalizedRect: ui.Rect.fromLTWH(normX, normY, normW, normH),
      confidence: avgConfidence,
      estimatedFontSize: double.parse(fontSize.toStringAsFixed(1)),
    );
  }

  static _OcrBlockCandidate? _parseOcrLineAsBlock(
    Map<Object?, Object?> line,
    double imgW,
    double imgH,
    double visualPageHeight,
  ) {
    final text = (line['text'] as String? ?? '').trim();
    if (!_isReadableEditableText(text)) return null;
    final left = (line['left'] as num?)?.toDouble() ?? 0;
    final top = (line['top'] as num?)?.toDouble() ?? 0;
    final right = (line['right'] as num?)?.toDouble() ?? 0;
    final bottom = (line['bottom'] as num?)?.toDouble() ?? 0;
    if (right <= left || bottom <= top) return null;
    final conf = (line['confidence'] as num?)?.toDouble() ?? 0.75;
    if (conf > 0 && conf < 0.42) return null;

    final normX = (left / imgW).clamp(0.0, 0.99);
    final normY = (top / imgH).clamp(0.0, 0.99);
    final normW = ((right - left) / imgW).clamp(0.008, 1.0 - normX);
    final normH = ((bottom - top) / imgH).clamp(0.006, 1.0 - normY);
    final fontSize = (normH * visualPageHeight * 0.78).clamp(8.0, 72.0);
    return _OcrBlockCandidate(
      text: text,
      normalizedRect: ui.Rect.fromLTWH(normX, normY, normW, normH),
      confidence: conf,
      estimatedFontSize: double.parse(fontSize.toStringAsFixed(1)),
    );
  }

  static List<_OcrBlockCandidate> _deduplicateOcrCandidates(
    List<_OcrBlockCandidate> input,
  ) {
    final sorted = List<_OcrBlockCandidate>.of(input)
      ..sort((a, b) => b.confidence.compareTo(a.confidence));
    final accepted = <_OcrBlockCandidate>[];
    for (final item in sorted) {
      final overlapsExisting = accepted.any((kept) {
        final intersection = kept.normalizedRect.intersect(item.normalizedRect);
        if (intersection.width <= 0 || intersection.height <= 0) return false;
        final interArea = intersection.width * intersection.height;
        final minArea = math.min(
          kept.normalizedRect.width * kept.normalizedRect.height,
          item.normalizedRect.width * item.normalizedRect.height,
        );
        if (minArea <= 0) return false;
        if (interArea / minArea >= 0.45) return true;
        return kept.text.toLowerCase() == item.text.toLowerCase() &&
            interArea > 0;
      });
      if (!overlapsExisting) accepted.add(item);
    }
    accepted.sort((a, b) {
      final dy = a.normalizedRect.top - b.normalizedRect.top;
      if (dy.abs() > 0.015) return dy.sign.toInt();
      return a.normalizedRect.left.compareTo(b.normalizedRect.left);
    });
    return accepted;
  }

  static bool _isReadableEditableText(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return false;
    // Must contain at least one letter or digit in any Unicode script.
    return RegExp(r'[\p{L}\p{N}]', unicode: true).hasMatch(trimmed);
  }

  static ui.Size _ocrRenderSize(double pageWidth, double pageHeight) {
    const preferredScale = 2.2;
    const maxDimension = 2400.0;
    final scale = math.min(
      preferredScale,
      maxDimension / math.max(1.0, math.max(pageWidth, pageHeight)),
    );
    return ui.Size(
      math.max(1, (pageWidth * scale).round()).toDouble(),
      math.max(1, (pageHeight * scale).round()).toDouble(),
    );
  }

  static Future<_RenderedPageRgba?> _renderPageRgba(
    pdfrx.PdfPage page, {
    required double maxDimension,
  }) async {
    final scale = math.min(
      1.5,
      maxDimension / math.max(1.0, math.max(page.width, page.height)),
    );
    final w = math.max(8, (page.width * scale).round()).toDouble();
    final h = math.max(8, (page.height * scale).round()).toDouble();
    final image = await page.renderForDisplay(
      fullWidth: w,
      fullHeight: h,
      backgroundColor: 0xFFFFFFFF,
    );
    if (image == null) return null;
    try {
      final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      if (bytes == null) return null;
      return _RenderedPageRgba(
        image.width,
        image.height,
        bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
      );
    } finally {
      image.dispose();
    }
  }
}

class _RenderedPageRgba {
  const _RenderedPageRgba(this.width, this.height, this.rgba);
  final int width;
  final int height;
  final Uint8List rgba;
  void dispose() {}
}

class _OcrBlockCandidate {
  const _OcrBlockCandidate({
    required this.text,
    required this.normalizedRect,
    required this.confidence,
    required this.estimatedFontSize,
  });

  final String text;
  final ui.Rect normalizedRect;
  final double confidence;
  final double estimatedFontSize;
}

class _RawNativeBlock {
  const _RawNativeBlock({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    required this.text,
    required this.fontSize,
    required this.colorValue,
    required this.fontFamily,
    required this.bold,
    required this.italic,
    required this.alignment,
    required this.nativeObjectIndices,
    required this.canRemoveNativeObjects,
  });

  final double x;
  final double y;
  final double width;
  final double height;
  final String text;
  final double fontSize;
  final int colorValue;
  final String fontFamily;
  final bool bold;
  final bool italic;
  final TextAlign alignment;
  final List<int> nativeObjectIndices;
  final bool canRemoveNativeObjects;
}

class _NativeChar {
  const _NativeChar({
    required this.unicode,
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
    required this.fontSize,
    required this.fontFamily,
    required this.bold,
    required this.italic,
    required this.colorValue,
    required this.nativeObjectIndex,
  });

  final int unicode;
  final double left;
  final double top;
  final double right;
  final double bottom;
  final double fontSize;
  final String fontFamily;
  final bool bold;
  final bool italic;
  final int colorValue;
  final int nativeObjectIndex;
}

class _NativeLine {
  _NativeLine({
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
    required this.text,
    required this.fontSize,
    required this.fontFamily,
    required this.bold,
    required this.italic,
    required this.colorValue,
    required this.objectIndexCounts,
    required this.hasUnmappedChars,
  });

  final double left;
  final double top;
  final double right;
  final double bottom;
  final String text;
  final double fontSize;
  final String fontFamily;
  final bool bold;
  final bool italic;
  final int colorValue;
  final Map<int, int> objectIndexCounts;
  final bool hasUnmappedChars;

  double get height => math.max(0.004, bottom - top);
  double get width => math.max(0.006, right - left);
}

List<List<_RawNativeBlock>> _extractNativePagesIsolate(String pdfPath) {
  final api = pdfium.getPdfium();

  final pathBytes = utf8.encode(pdfPath);
  final pathPtr = calloc<ffi.Uint8>(pathBytes.length + 1)
    ..asTypedList(pathBytes.length).setAll(0, pathBytes);
  final passwordPtr = calloc<ffi.Uint8>(1);
  final bbRect = calloc<pdfium.FS_RECTF>();
  final charL = calloc<ffi.Double>();
  final charR = calloc<ffi.Double>();
  final charB = calloc<ffi.Double>();
  final charT = calloc<ffi.Double>();
  final rPtr = calloc<ffi.UnsignedInt>();
  final gPtr = calloc<ffi.UnsignedInt>();
  final bPtr = calloc<ffi.UnsignedInt>();
  final aPtr = calloc<ffi.UnsignedInt>();
  final flagsPtr = calloc<ffi.Int>();
  const fontBufLen = 128;
  final fontNameBuf = calloc<ffi.Uint8>(fontBufLen);

  pdfium.FPDF_DOCUMENT? document;
  try {
    document = api.FPDF_LoadDocument(
      pathPtr.cast<ffi.Char>(),
      passwordPtr.cast<ffi.Char>(),
    );
    if (document.address == 0) {
      throw const FormatException(
        'This PDF could not be opened. It may be damaged or password-protected.',
      );
    }

    final pageCount = api.FPDF_GetPageCount(document);
    final result = <List<_RawNativeBlock>>[];

    for (var pageIndex = 0; pageIndex < pageCount; pageIndex++) {
      final page = api.FPDF_LoadPage(document, pageIndex);
      if (page.address == 0) {
        result.add(const []);
        continue;
      }
      pdfium.FPDF_TEXTPAGE? textPage;
      try {
        final visualWidth = math.max(1.0, api.FPDF_GetPageWidthF(page));
        final visualHeight = math.max(1.0, api.FPDF_GetPageHeightF(page));
        final rotation = api.FPDFPage_GetRotation(page).clamp(0, 3);
        var bbLeft = 0.0;
        var bbBottom = 0.0;
        if (api.FPDF_GetPageBoundingBox(page, bbRect) != 0) {
          bbLeft = bbRect.ref.left.toDouble();
          bbBottom = bbRect.ref.bottom.toDouble();
        }

        // Map top-level text object pointers to their page object index.
        final objAddressToIndex = <int, int>{};
        final objCount = api.FPDFPage_CountObjects(page);
        for (var objIdx = 0; objIdx < objCount; objIdx++) {
          final obj = api.FPDFPage_GetObject(page, objIdx);
          if (obj.address != 0 &&
              api.FPDFPageObj_GetType(obj) == pdfium.FPDF_PAGEOBJ_TEXT) {
            objAddressToIndex[obj.address] = objIdx;
          }
        }

        textPage = api.FPDFText_LoadPage(page);
        if (textPage.address == 0) {
          result.add(const []);
          continue;
        }

        final countChars = api.FPDFText_CountChars(textPage);
        if (countChars <= 0) {
          result.add(const []);
          continue;
        }

        final objTotalCharCounts = <int, int>{};
        final chars = <_NativeChar>[];
        final unrotW = (rotation & 1) == 1 ? visualHeight : visualWidth;
        final unrotH = (rotation & 1) == 1 ? visualWidth : visualHeight;

        for (var ci = 0; ci < countChars; ci++) {
          final unicode = api.FPDFText_GetUnicode(textPage, ci);
          if (unicode == 0) continue;

          if (api.FPDFText_GetCharBox(
                textPage,
                ci,
                charL,
                charR,
                charB,
                charT,
              ) ==
              0) {
            continue;
          }
          final rawL = charL.value - bbLeft;
          final rawR = charR.value - bbLeft;
          final rawB = charB.value - bbBottom;
          final rawT = charT.value - bbBottom;
          if (!rawL.isFinite || !rawR.isFinite || !rawB.isFinite || !rawT.isFinite) {
            continue;
          }

          final pdfL = math.min(rawL, rawR);
          final pdfR = math.max(rawL, rawR);
          final pdfB = math.min(rawB, rawT);
          final pdfT = math.max(rawB, rawT);

          // Rotate to visual PDF coordinates using pdfrx's exact PdfRect.rotate math.
          late final double rotL;
          late final double rotT;
          late final double rotR;
          late final double rotB;
          switch (rotation & 3) {
            case 1:
              rotL = pdfB;
              rotT = unrotW - pdfL;
              rotR = pdfT;
              rotB = unrotW - pdfR;
              break;
            case 2:
              rotL = unrotW - pdfR;
              rotT = unrotH - pdfB;
              rotR = unrotW - pdfL;
              rotB = unrotH - pdfT;
              break;
            case 3:
              rotL = unrotH - pdfT;
              rotT = pdfR;
              rotR = unrotH - pdfB;
              rotB = pdfL;
              break;
            default:
              rotL = pdfL;
              rotT = pdfT;
              rotR = pdfR;
              rotB = pdfB;
          }

          final normL = (math.min(rotL, rotR) / visualWidth).clamp(0.0, 1.0);
          final normR = (math.max(rotL, rotR) / visualWidth).clamp(0.0, 1.0);
          // Convert bottom-up PDF Y into top-down visual [0..1].
          final visTop = ((visualHeight - math.max(rotT, rotB)) / visualHeight)
              .clamp(0.0, 1.0);
          final visBottom =
              ((visualHeight - math.min(rotT, rotB)) / visualHeight)
                  .clamp(0.0, 1.0);

          final textObj = api.FPDFText_GetTextObject(textPage, ci);
          final objIndex = objAddressToIndex[textObj.address] ?? -1;
          if (String.fromCharCode(unicode).trim().isNotEmpty && objIndex >= 0) {
            objTotalCharCounts[objIndex] =
                (objTotalCharCounts[objIndex] ?? 0) + 1;
          }

          var fontSize = api.FPDFText_GetFontSize(textPage, ci);
          if (!fontSize.isFinite || fontSize <= 0) fontSize = 12.0;
          fontSize = fontSize.clamp(6.0, 96.0);

          flagsPtr.value = 0;
          var fontName = '';
          final nameBytes = api.FPDFText_GetFontInfo(
            textPage,
            ci,
            fontNameBuf.cast<ffi.Void>(),
            fontBufLen,
            flagsPtr,
          );
          if (nameBytes > 1 && nameBytes <= fontBufLen) {
            fontName = utf8.decode(
              fontNameBuf.asTypedList(nameBytes - 1),
              allowMalformed: true,
            );
          }
          final lowerFont = fontName.toLowerCase();
          final weight = api.FPDFText_GetFontWeight(textPage, ci);
          final fontFlags = flagsPtr.value;
          final bold =
              weight >= 600 ||
              (fontFlags & (1 << 18)) != 0 ||
              lowerFont.contains('bold') ||
              lowerFont.contains('black') ||
              lowerFont.contains('heavy') ||
              lowerFont.contains('semibold') ||
              lowerFont.contains('demi');
          final italic =
              (fontFlags & (1 << 6)) != 0 ||
              lowerFont.contains('italic') ||
              lowerFont.contains('oblique');
          final fontFamily =
              lowerFont.contains('times') ||
                  lowerFont.contains('serif') ||
                  lowerFont.contains('georgia') ||
                  lowerFont.contains('garamond')
              ? PdfEditableFonts.serif
              : lowerFont.contains('courier') ||
                    lowerFont.contains('mono') ||
                    lowerFont.contains('consola')
              ? PdfEditableFonts.monospace
              : PdfEditableFonts.roboto;

          var colorValue = 0xFF111111;
          if (api.FPDFText_GetFillColor(textPage, ci, rPtr, gPtr, bPtr, aPtr) !=
              0) {
            final a = aPtr.value == 0 ? 255 : aPtr.value.clamp(0, 255);
            final r = rPtr.value.clamp(0, 255);
            final g = gPtr.value.clamp(0, 255);
            final b = bPtr.value.clamp(0, 255);
            colorValue = (a << 24) | (r << 16) | (g << 8) | b;
          }

          chars.add(
            _NativeChar(
              unicode: unicode,
              left: normL,
              top: visTop,
              right: normR,
              bottom: visBottom,
              fontSize: fontSize,
              fontFamily: fontFamily,
              bold: bold,
              italic: italic,
              colorValue: colorValue,
              nativeObjectIndex: objIndex,
            ),
          );
        }

        final lines = _buildNativeLines(chars, visualWidth, visualHeight);
        final blocks = _groupNativeLinesIntoBlocks(
          lines: lines,
          objTotalCharCounts: objTotalCharCounts,
        );
        result.add(blocks);
      } finally {
        if (textPage != null && textPage.address != 0) {
          api.FPDFText_ClosePage(textPage);
        }
        api.FPDF_ClosePage(page);
      }
    }

    return result;
  } finally {
    if (document != null && document.address != 0) {
      api.FPDF_CloseDocument(document);
    }
    calloc.free(pathPtr);
    calloc.free(passwordPtr);
    calloc.free(bbRect);
    calloc.free(charL);
    calloc.free(charR);
    calloc.free(charB);
    calloc.free(charT);
    calloc.free(rPtr);
    calloc.free(gPtr);
    calloc.free(bPtr);
    calloc.free(aPtr);
    calloc.free(flagsPtr);
    calloc.free(fontNameBuf);
  }
}

List<_NativeLine> _buildNativeLines(
  List<_NativeChar> chars,
  double visualWidth,
  double visualHeight,
) {
  final lines = <_NativeLine>[];
  var current = <_NativeChar>[];

  void flushLine() {
    if (current.isEmpty) return;
    final trimmed = <_NativeChar>[];
    var started = false;
    for (final ch in current) {
      final isWs = String.fromCharCode(ch.unicode).trim().isEmpty;
      if (!started && isWs) continue;
      started = true;
      trimmed.add(ch);
    }
    while (trimmed.isNotEmpty &&
        String.fromCharCode(trimmed.last.unicode).trim().isEmpty) {
      trimmed.removeLast();
    }
    current.clear();
    if (trimmed.isEmpty) return;

    final buffer = StringBuffer();
    var left = 1.0;
    var top = 1.0;
    var right = 0.0;
    var bottom = 0.0;
    var sizeSum = 0.0;
    var visibleCount = 0;
    var boldCount = 0;
    var italicCount = 0;
    final familyCounts = <String, int>{};
    final colorCounts = <int, int>{};
    final objectCounts = <int, int>{};
    var hasUnmapped = false;

    for (var i = 0; i < trimmed.length; i++) {
      final ch = trimmed[i];
      final glyph = String.fromCharCode(ch.unicode);
      buffer.write(glyph);
      if (glyph.trim().isEmpty) continue;
      if (ch.right > ch.left && ch.bottom > ch.top) {
        left = math.min(left, ch.left);
        top = math.min(top, ch.top);
        right = math.max(right, ch.right);
        bottom = math.max(bottom, ch.bottom);
      }
      visibleCount++;
      sizeSum += ch.fontSize;
      if (ch.bold) boldCount++;
      if (ch.italic) italicCount++;
      familyCounts[ch.fontFamily] = (familyCounts[ch.fontFamily] ?? 0) + 1;
      colorCounts[ch.colorValue] = (colorCounts[ch.colorValue] ?? 0) + 1;
      if (ch.nativeObjectIndex >= 0) {
        objectCounts[ch.nativeObjectIndex] =
            (objectCounts[ch.nativeObjectIndex] ?? 0) + 1;
      } else {
        hasUnmapped = true;
      }
    }

    final text = buffer.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
    if (!PdfTextDetectionService._isReadableEditableText(text) ||
        visibleCount == 0 ||
        right <= left ||
        bottom <= top) {
      return;
    }

    final dominantFamily = familyCounts.entries
        .reduce((a, b) => a.value >= b.value ? a : b)
        .key;
    final dominantColor = colorCounts.entries
        .reduce((a, b) => a.value >= b.value ? a : b)
        .key;

    lines.add(
      _NativeLine(
        left: left.clamp(0.0, 0.99),
        top: top.clamp(0.0, 0.99),
        right: right.clamp(0.01, 1.0),
        bottom: bottom.clamp(0.01, 1.0),
        text: text,
        fontSize: double.parse((sizeSum / visibleCount).toStringAsFixed(1)),
        fontFamily: dominantFamily,
        bold: boldCount > visibleCount / 2,
        italic: italicCount > visibleCount / 2,
        colorValue: dominantColor,
        objectIndexCounts: objectCounts,
        hasUnmappedChars: hasUnmapped,
      ),
    );
  }

  _NativeChar? lastVisible;
  for (final ch in chars) {
    if (ch.unicode == 0x0A || ch.unicode == 0x0D) {
      flushLine();
      lastVisible = null;
      continue;
    }
    final isSpace = String.fromCharCode(ch.unicode).trim().isEmpty;
    if (isSpace) {
      if (current.isNotEmpty) current.add(ch);
      continue;
    }

    if (lastVisible != null) {
      final prevCY = (lastVisible.top + lastVisible.bottom) / 2 * visualHeight;
      final curCY = (ch.top + ch.bottom) / 2 * visualHeight;
      final prevH = math.max(4.0, (lastVisible.bottom - lastVisible.top) * visualHeight);
      final curH = math.max(4.0, (ch.bottom - ch.top) * visualHeight);
      final maxH = math.max(prevH, curH);

      final sameVerticalBand = (curCY - prevCY).abs() <= maxH * 0.58;
      final gapPts = (ch.left - lastVisible.right) * visualWidth;
      final largeHorizontalJump =
          gapPts > math.max(lastVisible.fontSize, ch.fontSize) * 2.2 ||
          gapPts < -math.max(lastVisible.fontSize, ch.fontSize) * 1.5;
      final sizeRatio =
          math.max(lastVisible.fontSize, ch.fontSize) /
          math.min(lastVisible.fontSize, ch.fontSize);

      if (!sameVerticalBand || largeHorizontalJump || sizeRatio > 1.45) {
        flushLine();
        lastVisible = null;
      }
    }

    current.add(ch);
    lastVisible = ch;
  }
  flushLine();
  return lines;
}

List<_RawNativeBlock> _groupNativeLinesIntoBlocks({
  required List<_NativeLine> lines,
  required Map<int, int> objTotalCharCounts,
}) {
  if (lines.isEmpty) return const [];
  final sorted = List<_NativeLine>.of(lines)
    ..sort((a, b) {
      final dy = a.top - b.top;
      if (dy.abs() > 0.004) return dy.sign.toInt();
      return a.left.compareTo(b.left);
    });

  final groups = <List<_NativeLine>>[];
  for (final line in sorted) {
    List<_NativeLine>? targetGroup;
    for (final group in groups.reversed) {
      final prev = group.last;
      if (group.length >= 12) continue;

      final sizeRatio =
          math.max(prev.fontSize, line.fontSize) /
          math.min(prev.fontSize, line.fontSize);
      if (sizeRatio > 1.25 ||
          prev.fontFamily != line.fontFamily ||
          prev.bold != line.bold ||
          prev.italic != line.italic ||
          prev.colorValue != line.colorValue) {
        continue;
      }

      final lineH = math.max(prev.height, line.height);
      final verticalGap = line.top - prev.bottom;
      if (verticalGap < -lineH * 0.35 || verticalGap > lineH * 0.9) {
        continue;
      }

      final overlapLeft = math.max(prev.left, line.left);
      final overlapRight = math.min(prev.right, line.right);
      final horizOverlap = overlapRight - overlapLeft;
      final minW = math.min(prev.width, line.width);
      final alignedLeft = (prev.left - line.left).abs() <= 0.025;
      final alignedCenter =
          (((prev.left + prev.right) / 2) - ((line.left + line.right) / 2))
              .abs() <=
          0.025;
      final alignedRight = (prev.right - line.right).abs() <= 0.025;

      if ((horizOverlap >= minW * 0.35 ||
              alignedLeft ||
              alignedCenter ||
              alignedRight) &&
          horizOverlap > -0.05) {
        targetGroup = group;
        break;
      }
    }

    if (targetGroup != null) {
      targetGroup.add(line);
    } else {
      groups.add(<_NativeLine>[line]);
    }
  }

  final blocks = <_RawNativeBlock>[];
  for (final group in groups) {
    final blockObjCounts = <int, int>{};
    var hasUnmapped = false;
    var left = 1.0;
    var top = 1.0;
    var right = 0.0;
    var bottom = 0.0;
    for (final line in group) {
      left = math.min(left, line.left);
      top = math.min(top, line.top);
      right = math.max(right, line.right);
      bottom = math.max(bottom, line.bottom);
      if (line.hasUnmappedChars) hasUnmapped = true;
      for (final entry in line.objectIndexCounts.entries) {
        blockObjCounts[entry.key] =
            (blockObjCounts[entry.key] ?? 0) + entry.value;
      }
    }

    final ownsAllObjects =
        !hasUnmapped &&
        blockObjCounts.isNotEmpty &&
        blockObjCounts.entries.every(
          (e) => (objTotalCharCounts[e.key] ?? 0) == e.value,
        );

    final first = group.first;
    final alignment = _inferAlignment(group, left, right);
    blocks.add(
      _RawNativeBlock(
        x: left.clamp(0.0, 0.99),
        y: top.clamp(0.0, 0.99),
        width: (right - left).clamp(0.01, 1.0 - left.clamp(0.0, 0.99)),
        height: (bottom - top).clamp(0.008, 1.0 - top.clamp(0.0, 0.99)),
        text: group.map((l) => l.text).join('\n'),
        fontSize: first.fontSize,
        colorValue: first.colorValue,
        fontFamily: first.fontFamily,
        bold: first.bold,
        italic: first.italic,
        alignment: alignment,
        nativeObjectIndices: ownsAllObjects
            ? blockObjCounts.keys.toList(growable: false)
            : const [],
        canRemoveNativeObjects: ownsAllObjects,
      ),
    );
  }

  return blocks;
}

TextAlign _inferAlignment(
  List<_NativeLine> lines,
  double blockLeft,
  double blockRight,
) {
  if (lines.length < 2) return TextAlign.left;
  final blockCenter = (blockLeft + blockRight) / 2;
  var leftErr = 0.0;
  var centerErr = 0.0;
  var rightErr = 0.0;
  for (final l in lines) {
    leftErr += (l.left - blockLeft).abs();
    centerErr += (((l.left + l.right) / 2) - blockCenter).abs();
    rightErr += (l.right - blockRight).abs();
  }
  if (centerErr < leftErr * 0.55 && centerErr < rightErr * 0.55) {
    return TextAlign.center;
  }
  if (rightErr < leftErr * 0.55 && rightErr < centerErr * 0.55) {
    return TextAlign.right;
  }
  return TextAlign.left;
}
