import 'package:flutter/material.dart';

enum PdfFillSignTool { signature, date, check, cross, square, line }

/// A movable mark measured relative to its original PDF page, never the screen.
@immutable
class PdfFillSignItem {
  const PdfFillSignItem({
    required this.id,
    required this.pageIndex,
    required this.tool,
    required this.center,
    required this.width,
    required this.height,
    required this.paths,
    required this.color,
    required this.strokeWidth,
    this.text,
  });

  final String id;
  final int pageIndex;
  final PdfFillSignTool tool;
  final Offset center;
  final double width;
  final double height;
  final List<List<Offset>> paths;
  final Color color;
  final double strokeWidth;
  final String? text;

  PdfFillSignItem copyWith({Offset? center, double? width, double? height}) =>
      PdfFillSignItem(
        id: id,
        pageIndex: pageIndex,
        tool: tool,
        center: center ?? this.center,
        width: width ?? this.width,
        height: height ?? this.height,
        paths: paths,
        color: color,
        strokeWidth: strokeWidth,
        text: text,
      );
}
