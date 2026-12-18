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

  /// Removes only the portions of a stroke covered by the eraser. The stroke
  /// points and [center] are normalized, while [pageSize], [eraserRadius], and
  /// [strokeWidth] use the same page coordinate units.
  ///
  /// Returns `null` when the stroke is untouched and an empty or split list
  /// when any part of it was erased.
  static List<PdfInkStroke>? eraseStroke({
    required PdfInkStroke stroke,
    required Offset center,
    required double eraserRadius,
    required double strokeWidth,
    required Size pageSize,
  }) {
    if (stroke.points.isEmpty) return null;

    final centerPixels = Offset(
      center.dx * pageSize.width,
      center.dy * pageSize.height,
    );
    final radius = eraserRadius + strokeWidth / 2;
    final radiusSquared = radius * radius;
    Offset toPixels(Offset point) =>
        Offset(point.dx * pageSize.width, point.dy * pageSize.height);
    Offset toNormalized(Offset point) =>
        Offset(point.dx / pageSize.width, point.dy / pageSize.height);

    if (stroke.points.length == 1) {
      if ((toPixels(stroke.points.single) - centerPixels).distanceSquared >
          radiusSquared) {
        return null;
      }
      return const <PdfInkStroke>[];
    }

    final fragments = <PdfInkStroke>[];
    var fragment = <Offset>[];
    var erased = false;

    void append(Offset point) {
      if (fragment.isEmpty || fragment.last != point) fragment.add(point);
    }

    void finishFragment() {
      if (fragment.length >= 2) {
        fragments.add(
          PdfInkStroke(
            points: List<Offset>.unmodifiable(fragment),
            color: stroke.color,
            width: stroke.width,
          ),
        );
      }
      fragment = <Offset>[];
    }

    for (var index = 0; index < stroke.points.length - 1; index++) {
      final start = toPixels(stroke.points[index]);
      final end = toPixels(stroke.points[index + 1]);
      final delta = end - start;
      final lengthSquared = delta.distanceSquared;

      if (lengthSquared <= 1e-12) {
        if ((start - centerPixels).distanceSquared <= radiusSquared) {
          erased = true;
          finishFragment();
        } else {
          append(stroke.points[index]);
          append(stroke.points[index + 1]);
        }
        continue;
      }

      final fromCenter = start - centerPixels;
      final b = 2 * (fromCenter.dx * delta.dx + fromCenter.dy * delta.dy);
      final c = fromCenter.distanceSquared - radiusSquared;
      final discriminant = b * b - 4 * lengthSquared * c;
      final cuts = <double>[0, 1];
      if (discriminant > 0) {
        final root = math.sqrt(discriminant);
        final first = (-b - root) / (2 * lengthSquared);
        final second = (-b + root) / (2 * lengthSquared);
        if (first > 0 && first < 1) cuts.add(first);
        if (second > 0 && second < 1) cuts.add(second);
      }
      cuts.sort();
      Offset pointAt(double t) {
        if (t <= 0) return stroke.points[index];
        if (t >= 1) return stroke.points[index + 1];
        return toNormalized(start + delta * t);
      }

      for (var cutIndex = 0; cutIndex < cuts.length - 1; cutIndex++) {
        final from = cuts[cutIndex];
        final to = cuts[cutIndex + 1];
        final middle = (from + to) / 2;
        final midpoint = start + delta * middle;
        if ((midpoint - centerPixels).distanceSquared < radiusSquared) {
          erased = true;
          finishFragment();
          continue;
        }
        append(pointAt(from));
        append(pointAt(to));
      }
    }

    if (!erased) return null;
    finishFragment();
    return List<PdfInkStroke>.unmodifiable(fragments);
  }
}
