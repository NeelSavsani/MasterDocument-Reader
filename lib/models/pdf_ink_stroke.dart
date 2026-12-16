import 'package:flutter/material.dart';

/// A freehand mark stored in normalized, top-left-origin page coordinates.
/// Coordinates stay independent of the viewer zoom and viewport dimensions.
@immutable
class PdfInkStroke {
  const PdfInkStroke({
    required this.points,
    required this.color,
    required this.width,
  });

  final List<Offset> points;
  final Color color;
  final double width;

  PdfInkStroke deepCopy() => PdfInkStroke(
    points: List<Offset>.unmodifiable(points),
    color: color,
    width: width,
  );
}
