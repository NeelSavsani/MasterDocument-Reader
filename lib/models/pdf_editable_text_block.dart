import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:masterdocumentreader/models/document_editor_objects.dart';

/// Supported font family identifiers shared between preview and PDFium export.
abstract final class PdfEditableFonts {
  static const String roboto = 'Roboto';
  static const String serif = 'serif';
  static const String monospace = 'monospace';

  static const List<String> all = <String>[roboto, serif, monospace];

  static String displayName(String family) => switch (family) {
    serif => 'Serif',
    monospace => 'Mono',
    _ => 'Roboto',
  };
}

/// Predefined horizontal color swatches matching MDR's Format palette.
abstract final class PdfTextEditPalette {
  static const List<Color> swatches = <Color>[
    Color(0xFF111111), // Black
    Color(0xFFFFFFFF), // White
    Color(0xFF8E939D), // Gray
    Color(0xFFE53935), // Red
    Color(0xFF43A047), // Green
    Color(0xFF1E88E5), // Blue
    Color(0xFFD81B60), // Magenta
    Color(0xFF00ACC1), // Cyan
    Color(0xFFFB8C00), // Orange
    Color(0xFFFDD835), // Yellow
  ];
}

/// Represents an existing detected (native or OCR) text block on a PDF page.
@immutable
class PdfEditableTextBlock {
  const PdfEditableTextBlock({
    required this.id,
    required this.pageIndex,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    required this.originalText,
    required this.text,
    required this.initialFontSize,
    required this.fontSize,
    required this.initialColor,
    required this.color,
    required this.initialFontFamily,
    required this.fontFamily,
    required this.initialBold,
    required this.bold,
    required this.initialItalic,
    required this.italic,
    required this.initialUnderline,
    required this.underline,
    required this.initialStrikethrough,
    required this.strikethrough,
    required this.initialAlignment,
    required this.alignment,
    required this.isOcr,
    required this.confidence,
    required this.reconstructedBgColor,
    this.backgroundPatchPng,
    this.nativeObjectIndices = const <int>[],
    this.canRemoveNativeObjects = false,
    this.deleted = false,
    double? originalX,
    double? originalY,
    double? originalWidth,
    double? originalHeight,
    this.autoWidth = true,
    this.autoHeight = true,
    this.isDuplicate = false,
  }) : originalX = originalX ?? x,
       originalY = originalY ?? y,
       originalWidth = originalWidth ?? width,
       originalHeight = originalHeight ?? height;

  final String id;
  final int pageIndex;

  /// Visual normalized [0..1] coordinates relative to the rotated page size.
  final double x;
  final double y;
  final double width;
  final double height;
  final double originalX;
  final double originalY;
  final double originalWidth;
  final double originalHeight;
  final bool autoWidth;
  final bool autoHeight;
  final bool isDuplicate;

  final String originalText;
  final String text;

  final double initialFontSize;
  final double fontSize;

  final Color initialColor;
  final Color color;

  final String initialFontFamily;
  final String fontFamily;

  final bool initialBold;
  final bool bold;

  final bool initialItalic;
  final bool italic;

  final bool initialUnderline;
  final bool underline;

  final bool initialStrikethrough;
  final bool strikethrough;

  final TextAlign initialAlignment;
  final TextAlign alignment;

  final bool isOcr;
  final double confidence;
  final Color reconstructedBgColor;
  final Uint8List? backgroundPatchPng;
  final List<int> nativeObjectIndices;
  final bool canRemoveNativeObjects;
  final bool deleted;

  Rect get normalizedRect => Rect.fromLTWH(x, y, width, height);
  Rect get originalNormalizedRect =>
      Rect.fromLTWH(originalX, originalY, originalWidth, originalHeight);

  bool get hasModifications =>
      deleted ||
      isDuplicate ||
      (x - originalX).abs() > 0.001 ||
      (y - originalY).abs() > 0.001 ||
      (width - originalWidth).abs() > 0.001 ||
      (height - originalHeight).abs() > 0.001 ||
      text != originalText ||
      (fontSize - initialFontSize).abs() > 0.01 ||
      color.toARGB32() != initialColor.toARGB32() ||
      fontFamily != initialFontFamily ||
      bold != initialBold ||
      italic != initialItalic ||
      underline != initialUnderline ||
      strikethrough != initialStrikethrough ||
      alignment != initialAlignment;

  DocumentEditorObject toDocumentEditorObject([int numericId = 0]) =>
      DocumentEditorObject(
        id: numericId,
        type: DocumentObjectType.text,
        x: x,
        y: y,
        width: width,
        height: height,
        text: text,
        fontSize: fontSize,
        color: color,
        fontFamily: fontFamily,
        bold: bold,
        italic: italic,
        underline: underline,
        strikethrough: strikethrough,
        alignment: alignment,
        autoWidth: autoWidth,
        autoHeight: autoHeight,
      );

  PdfEditableTextBlock applyDocumentEditorObject(DocumentEditorObject object) =>
      copyWith(
        x: object.x,
        y: object.y,
        width: object.width,
        height: object.height,
        text: object.text,
        fontSize: object.fontSize,
        color: object.color,
        fontFamily: object.fontFamily,
        bold: object.bold,
        italic: object.italic,
        underline: object.underline,
        strikethrough: object.strikethrough,
        alignment: object.alignment,
        autoWidth: object.autoWidth,
        autoHeight: object.autoHeight,
      );

  PdfEditableTextBlock copyWith({
    double? x,
    double? y,
    double? width,
    double? height,
    bool? autoWidth,
    bool? autoHeight,
    String? text,
    double? fontSize,
    Color? color,
    String? fontFamily,
    bool? bold,
    bool? italic,
    bool? underline,
    bool? strikethrough,
    TextAlign? alignment,
    Color? reconstructedBgColor,
    Uint8List? backgroundPatchPng,
    bool? deleted,
  }) => PdfEditableTextBlock(
    id: id,
    pageIndex: pageIndex,
    x: x ?? this.x,
    y: y ?? this.y,
    width: width ?? this.width,
    height: height ?? this.height,
    originalX: originalX,
    originalY: originalY,
    originalWidth: originalWidth,
    originalHeight: originalHeight,
    autoWidth: autoWidth ?? this.autoWidth,
    autoHeight: autoHeight ?? this.autoHeight,
    isDuplicate: isDuplicate,
    originalText: originalText,
    text: text ?? this.text,
    initialFontSize: initialFontSize,
    fontSize: fontSize ?? this.fontSize,
    initialColor: initialColor,
    color: color ?? this.color,
    initialFontFamily: initialFontFamily,
    fontFamily: fontFamily ?? this.fontFamily,
    initialBold: initialBold,
    bold: bold ?? this.bold,
    initialItalic: initialItalic,
    italic: italic ?? this.italic,
    initialUnderline: initialUnderline,
    underline: underline ?? this.underline,
    initialStrikethrough: initialStrikethrough,
    strikethrough: strikethrough ?? this.strikethrough,
    initialAlignment: initialAlignment,
    alignment: alignment ?? this.alignment,
    isOcr: isOcr,
    confidence: confidence,
    reconstructedBgColor: reconstructedBgColor ?? this.reconstructedBgColor,
    backgroundPatchPng: backgroundPatchPng ?? this.backgroundPatchPng,
    nativeObjectIndices: nativeObjectIndices,
    canRemoveNativeObjects: canRemoveNativeObjects,
    deleted: deleted ?? this.deleted,
  );

  PdfEditableTextBlock duplicateWithId(String newId) => PdfEditableTextBlock(
    id: newId,
    pageIndex: pageIndex,
    x: (x + 0.04).clamp(0.0, math.max(0.0, 1.0 - width)).toDouble(),
    y: (y + 0.04).clamp(0.0, math.max(0.0, 1.0 - height)).toDouble(),
    width: width,
    height: height,
    originalText: '',
    text: text,
    initialFontSize: initialFontSize,
    fontSize: fontSize,
    initialColor: initialColor,
    color: color,
    initialFontFamily: initialFontFamily,
    fontFamily: fontFamily,
    initialBold: initialBold,
    bold: bold,
    initialItalic: initialItalic,
    italic: italic,
    initialUnderline: initialUnderline,
    underline: underline,
    initialStrikethrough: initialStrikethrough,
    strikethrough: strikethrough,
    initialAlignment: initialAlignment,
    alignment: alignment,
    isOcr: false,
    confidence: 1.0,
    reconstructedBgColor: reconstructedBgColor,
    backgroundPatchPng: null,
    nativeObjectIndices: const <int>[],
    canRemoveNativeObjects: false,
    deleted: false,
    autoWidth: autoWidth,
    autoHeight: autoHeight,
    isDuplicate: true,
  );

  PdfEditableTextBlock deepCopy() => PdfEditableTextBlock(
    id: id,
    pageIndex: pageIndex,
    x: x,
    y: y,
    width: width,
    height: height,
    originalX: originalX,
    originalY: originalY,
    originalWidth: originalWidth,
    originalHeight: originalHeight,
    autoWidth: autoWidth,
    autoHeight: autoHeight,
    isDuplicate: isDuplicate,
    originalText: originalText,
    text: text,
    initialFontSize: initialFontSize,
    fontSize: fontSize,
    initialColor: initialColor,
    color: color,
    initialFontFamily: initialFontFamily,
    fontFamily: fontFamily,
    initialBold: initialBold,
    bold: bold,
    initialItalic: initialItalic,
    italic: italic,
    initialUnderline: initialUnderline,
    underline: underline,
    initialStrikethrough: initialStrikethrough,
    strikethrough: strikethrough,
    initialAlignment: initialAlignment,
    alignment: alignment,
    isOcr: isOcr,
    confidence: confidence,
    reconstructedBgColor: reconstructedBgColor,
    backgroundPatchPng: backgroundPatchPng,
    nativeObjectIndices: List<int>.unmodifiable(nativeObjectIndices),
    canRemoveNativeObjects: canRemoveNativeObjects,
    deleted: deleted,
  );
}
