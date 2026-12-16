import 'package:flutter/material.dart';

@immutable
class PdfTextImageItem {
  const PdfTextImageItem({
    required this.id,
    required this.pageIndex,
    required this.isImage,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    required this.color,
    this.text = '',
    this.imagePath,
    this.fontSize = 20,
    this.bold = false,
    this.italic = false,
    this.underline = false,
    this.strikethrough = false,
    this.fontFamily = 'Roboto',
    this.alignment = TextAlign.left,
    this.opacity = 1,
  });

  final String id;
  final int pageIndex;
  final bool isImage;
  final double x;
  final double y;
  final double width;
  final double height;
  final Color color;
  final String text;
  final String? imagePath;
  final double fontSize;
  final bool bold;
  final bool italic;
  final bool underline;
  final bool strikethrough;
  final String fontFamily;
  final TextAlign alignment;
  final double opacity;

  PdfTextImageItem copyWith({
    double? x,
    double? y,
    double? width,
    double? height,
    Color? color,
    double? fontSize,
    bool? bold,
    bool? italic,
    bool? underline,
    bool? strikethrough,
    String? fontFamily,
    TextAlign? alignment,
    double? opacity,
  }) => PdfTextImageItem(
    id: id,
    pageIndex: pageIndex,
    isImage: isImage,
    x: x ?? this.x,
    y: y ?? this.y,
    width: width ?? this.width,
    height: height ?? this.height,
    color: color ?? this.color,
    text: text,
    imagePath: imagePath,
    fontSize: fontSize ?? this.fontSize,
    bold: bold ?? this.bold,
    italic: italic ?? this.italic,
    underline: underline ?? this.underline,
    strikethrough: strikethrough ?? this.strikethrough,
    fontFamily: fontFamily ?? this.fontFamily,
    alignment: alignment ?? this.alignment,
    opacity: opacity ?? this.opacity,
  );
}
