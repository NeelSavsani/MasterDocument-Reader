import 'package:flutter/material.dart';
import 'package:masterdocumentreader/models/pdf_ink_stroke.dart';

enum DocumentObjectType { text, image, signature }

@immutable
class DocumentEditorObject {
  const DocumentEditorObject({
    required this.id,
    required this.type,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    this.text = '',
    this.imagePath,
    this.sourceAspectRatio = 1,
    this.rotationQuarterTurns = 0,
    this.paths = const [],
    this.fontSize = 24,
    this.color = Colors.black,
    this.fontFamily = 'Roboto',
    this.bold = false,
    this.italic = false,
    this.underline = false,
    this.strikethrough = false,
    this.alignment = TextAlign.left,
    this.autoWidth = true,
    this.autoHeight = true,
    this.isDate = false,
  });

  final int id;
  final DocumentObjectType type;
  final double x;
  final double y;
  final double width;
  final double height;
  final String text;
  final String? imagePath;
  final double sourceAspectRatio;
  final int rotationQuarterTurns;
  final List<List<Offset>> paths;
  final double fontSize;
  final Color color;
  final String fontFamily;
  final bool bold;
  final bool italic;
  final bool underline;
  final bool strikethrough;
  final TextAlign alignment;
  final bool autoWidth;
  final bool autoHeight;
  final bool isDate;

  DocumentEditorObject copyWith({
    double? x,
    double? y,
    double? width,
    double? height,
    String? text,
    String? imagePath,
    double? sourceAspectRatio,
    int? rotationQuarterTurns,
    List<List<Offset>>? paths,
    double? fontSize,
    Color? color,
    String? fontFamily,
    bool? bold,
    bool? italic,
    bool? underline,
    bool? strikethrough,
    TextAlign? alignment,
    bool? autoWidth,
    bool? autoHeight,
    bool? isDate,
  }) => DocumentEditorObject(
    id: id,
    type: type,
    x: x ?? this.x,
    y: y ?? this.y,
    width: width ?? this.width,
    height: height ?? this.height,
    text: text ?? this.text,
    imagePath: imagePath ?? this.imagePath,
    sourceAspectRatio: sourceAspectRatio ?? this.sourceAspectRatio,
    rotationQuarterTurns: rotationQuarterTurns ?? this.rotationQuarterTurns,
    paths: paths ?? this.paths,
    fontSize: fontSize ?? this.fontSize,
    color: color ?? this.color,
    fontFamily: fontFamily ?? this.fontFamily,
    bold: bold ?? this.bold,
    italic: italic ?? this.italic,
    underline: underline ?? this.underline,
    strikethrough: strikethrough ?? this.strikethrough,
    alignment: alignment ?? this.alignment,
    autoWidth: autoWidth ?? this.autoWidth,
    autoHeight: autoHeight ?? this.autoHeight,
    isDate: isDate ?? this.isDate,
  );

  DocumentEditorObject deepCopy() => copyWith(
    paths: paths.map((path) => List<Offset>.unmodifiable(path)).toList(),
  );
}

@immutable
class DocumentEditorStroke extends PdfInkStroke {
  const DocumentEditorStroke({
    required super.points,
    required super.color,
    required super.width,
  });

  @override
  DocumentEditorStroke deepCopy() => DocumentEditorStroke(
    points: List<Offset>.unmodifiable(points),
    color: color,
    width: width,
  );
}

class DocumentEditorPage {
  DocumentEditorPage({
    List<DocumentEditorObject>? objects,
    List<DocumentEditorStroke>? strokes,
    this.pageWidthMm = 210,
    this.pageHeightMm = 297,
    this.pageColor = Colors.white,
    this.template = 'Blank',
  }) : objects = objects ?? <DocumentEditorObject>[],
       strokes = strokes ?? <DocumentEditorStroke>[];

  final List<DocumentEditorObject> objects;
  final List<DocumentEditorStroke> strokes;
  final double pageWidthMm;
  final double pageHeightMm;
  final Color pageColor;
  final String template;

  double get aspectRatio => pageWidthMm / pageHeightMm;
  double get widthPoints => pageWidthMm * 72 / 25.4;
  double get heightPoints => pageHeightMm * 72 / 25.4;

  DocumentEditorPage deepCopy() => DocumentEditorPage(
    objects: objects.map((object) => object.deepCopy()).toList(),
    strokes: strokes.map((stroke) => stroke.deepCopy()).toList(),
    pageWidthMm: pageWidthMm,
    pageHeightMm: pageHeightMm,
    pageColor: pageColor,
    template: template,
  );
}
