import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:masterdocumentreader/models/pdf_ink_stroke.dart';

/// Coordinate and hit-test helpers shared by both PDF annotation workflows.
/// Stroke points and widths are normalized to the page width/height.
abstract final class PdfAnnotationDrawing {
  static Offset normalizedPoint(Offset localPosition, Size pageSize) => Offset(
    (localPosition.dx / pageSize.width).clamp(0.0, 1.0),
    (localPosition.dy / pageSize.height).clamp(0.0, 1.0),
  );

  static List<Offset> interpolateEraserPath({
    required Offset from,
    required Offset to,
    required Size pageSize,
    required double eraserSize,
  }) {
    final distance = Offset(
      (to.dx - from.dx) * pageSize.width,
      (to.dy - from.dy) * pageSize.height,
    ).distance;
    final step = math.max(1.0, eraserSize / 400 * pageSize.width);
    final steps = (distance / step).ceil().clamp(1, 256);
    return List<Offset>.generate(
      steps,
      (index) => Offset.lerp(from, to, (index + 1) / steps)!,
      growable: false,
    );
  }

  static bool strokeIntersectsEraser({
    required PdfInkStroke stroke,
    required Offset center,
    required double eraserRadius,
    required Size pageSize,
  }) {
    if (stroke.points.isEmpty) return false;
    final hitRadius = eraserRadius + stroke.width * pageSize.width / 2;
    final hitRadiusSquared = hitRadius * hitRadius;
    Offset toPixels(Offset point) =>
        Offset(point.dx * pageSize.width, point.dy * pageSize.height);

    final points = stroke.points.map(toPixels).toList(growable: false);
    if (points.length == 1) {
      return (points.single - center).distanceSquared <= hitRadiusSquared;
    }
    for (var i = 0; i < points.length - 1; i++) {
      final start = points[i];
      final segment = points[i + 1] - start;
      final lengthSquared = segment.distanceSquared;
      final projection = lengthSquared == 0
          ? 0.0
          : (((center - start).dx * segment.dx +
                        (center - start).dy * segment.dy) /
                    lengthSquared)
                .clamp(0.0, 1.0)
                .toDouble();
      final closest = start + segment * projection;
      if ((closest - center).distanceSquared <= hitRadiusSquared) return true;
    }
    return false;
  }
}
