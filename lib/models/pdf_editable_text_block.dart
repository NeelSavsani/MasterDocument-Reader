import 'dart:typed_data';

import 'package:flutter/material.dart';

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
  });

  final String id;
  final int pageIndex;

  /// Visual normalized [0..1] coordinates relative to the rotated page size.
  final double x;
  final double y;
  final double width;
  final double height;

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

  bool get hasModifications =>
      deleted ||
      text != originalText ||
      (fontSize - initialFontSize).abs() > 0.01 ||
      color.toARGB32() != initialColor.toARGB32() ||
      fontFamily != initialFontFamily ||
      bold != initialBold ||
      italic != initialItalic ||
      underline != initialUnderline ||
      strikethrough != initialStrikethrough ||
      alignment != initialAlignment;

  PdfEditableTextBlock copyWith({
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
    x: x,
    y: y,
    width: width,
    height: height,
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

  PdfEditableTextBlock deepCopy() => PdfEditableTextBlock(
    id: id,
    pageIndex: pageIndex,
    x: x,
    y: y,
    width: width,
    height: height,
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
