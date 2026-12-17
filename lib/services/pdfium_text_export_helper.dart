import 'dart:convert';
import 'dart:ffi' as ffi;
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:ffi/ffi.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as image_lib;
import 'package:pdfium_dart/pdfium_dart.dart' as pdfium;

/// Visual-to-PDF page coordinate mapper accounting for rotation and CropBox
/// origin offset across Edit Text, Add Text, and Fill & Sign Date exports.
class PdfPageCoordHelper {
  const PdfPageCoordHelper({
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

/// Inserts a background patch bitmap or solid fill into [page].
void insertPdfBackgroundPatchObject({
  required pdfium.PDFium api,
  required pdfium.FPDF_DOCUMENT document,
  required pdfium.FPDF_PAGE page,
  required ffi.Pointer<pdfium.FPDF_PAGE> pagePointer,
  required PdfPageCoordHelper coord,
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

/// Inserts a formatted multiline text block (with wrapping, font family/bold/
/// italic, L/C/R/Justify alignment, and glyph-bounded proportional underline &
/// strikethrough) using PDFium.
void insertFormattedPdfTextBlock({
  required pdfium.PDFium api,
  required pdfium.FPDF_DOCUMENT document,
  required pdfium.FPDF_PAGE page,
  required PdfPageCoordHelper coord,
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

  final fontName = resolvePdfiumFontName(family, bold: bold, italic: italic);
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
    final visBoxW = math.max(fontSize * 1.2, normW * coord.visualWidth);
    final lineAdvance = fontSize * 1.2;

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
  required PdfPageCoordHelper coord,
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
  required PdfPageCoordHelper coord,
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
  final lineWidth = math.max(0.75, (fontSize / 14.0) * 1.2);
  final baselineOffset = math.max(lineWidth * 1.1, fontSize * 0.13);
  final ys = <double>[
    if (underline) visBaselineFromBottom - baselineOffset,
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

String resolvePdfiumFontName(
  String family, {
  required bool bold,
  required bool italic,
}) {
  if (family == 'serif') {
    if (bold && italic) return 'Times-BoldItalic';
    if (bold) return 'Times-Bold';
    if (italic) return 'Times-Italic';
    return 'Times-Roman';
  }
  if (family == 'monospace') {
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
