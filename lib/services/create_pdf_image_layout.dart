import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:masterdocumentreader/models/document_editor_objects.dart';

/// Shared geometry and scaling helpers for Create PDF image objects so corner
/// handle dragging and the Size slider stay synchronized on one model.
class CreatePdfImageLayout {
  CreatePdfImageLayout._();

  static const double sliderMin = 8.0;
  static const double sliderMax = 48.0;
  static const double minNormalizedWidth = 0.08;
  static const double minNormalizedHeight = 0.06;

  static double effectiveAspectRatio(DocumentEditorObject object) {
    final sourceRatio = object.sourceAspectRatio > 0
        ? object.sourceAspectRatio
        : 1.0;
    return object.type == DocumentObjectType.image &&
            object.rotationQuarterTurns.isOdd
        ? 1 / sourceRatio
        : sourceRatio;
  }

  /// Returns proportional normalized width bounds `(minWidth, maxWidth)` that
  /// fit cleanly inside a page with [pageAspectRatio].
  static ({double minWidth, double maxWidth}) widthBoundsForImage(
    DocumentEditorObject image, {
    required double pageAspectRatio,
  }) {
    final ratio = effectiveAspectRatio(image);
    final safePageAspect = pageAspectRatio > 0 ? pageAspectRatio : 1.0;
    final heightForFullWidth = safePageAspect / ratio;
    final maxWidth = heightForFullWidth <= 1.0
        ? 1.0
        : (ratio / safePageAspect).clamp(0.01, 1.0);
    final rawMinWidth = math.max(
      minNormalizedWidth,
      minNormalizedHeight * ratio / safePageAspect,
    );
    final minWidth = math.min(rawMinWidth, maxWidth);
    return (minWidth: minWidth, maxWidth: maxWidth);
  }

  /// Maps the image's normalized width onto the Font Size slider `[8, 48]`.
  static double sliderValueForImage(
    DocumentEditorObject image, {
    required double pageAspectRatio,
  }) {
    final bounds = widthBoundsForImage(image, pageAspectRatio: pageAspectRatio);
    final span = bounds.maxWidth - bounds.minWidth;
    if (span <= 1e-6) return (sliderMin + sliderMax) / 2;
    final fraction = ((image.width - bounds.minWidth) / span).clamp(0.0, 1.0);
    return sliderMin + fraction * (sliderMax - sliderMin);
  }

  /// Applies [sliderValue] in `[8, 48]` to [image] while preserving aspect
  /// ratio, keeping its center stable, and keeping it inside `[0, 1] x [0, 1]`.
  static DocumentEditorObject applySliderValue(
    DocumentEditorObject image,
    double sliderValue, {
    required double pageAspectRatio,
  }) {
    final safePageAspect = pageAspectRatio > 0 ? pageAspectRatio : 1.0;
    final ratio = effectiveAspectRatio(image);
    final bounds = widthBoundsForImage(image, pageAspectRatio: safePageAspect);
    final fraction = ((sliderValue - sliderMin) / (sliderMax - sliderMin))
        .clamp(0.0, 1.0);
    var width = bounds.minWidth + fraction * (bounds.maxWidth - bounds.minWidth);
    var height = width / ratio * safePageAspect;
    if (height > 1.0) {
      height = 1.0;
      width = (height * ratio / safePageAspect).clamp(0.01, 1.0);
    }

    final centerX = image.x + image.width / 2;
    final centerY = image.y + image.height / 2;
    final nextX = (centerX - width / 2)
        .clamp(0.0, math.max(0.0, 1.0 - width))
        .toDouble();
    final nextY = (centerY - height / 2)
        .clamp(0.0, math.max(0.0, 1.0 - height))
        .toDouble();

    return image.copyWith(
      x: nextX,
      y: nextY,
      width: width,
      height: height,
    );
  }

  /// Resizes [start] from one of its four corners anchored at the opposite
  /// corner, preserving aspect ratio and page bounds.
  static DocumentEditorObject resizeFromCorner({
    required DocumentEditorObject start,
    required Offset delta,
    required Size pageSize,
    required bool fromLeft,
    required bool fromTop,
  }) {
    final safePageW = pageSize.width > 0 ? pageSize.width : 1.0;
    final safePageH = pageSize.height > 0 ? pageSize.height : 1.0;
    final pageRatio = safePageW / safePageH;
    final ratio = effectiveAspectRatio(start);
    final right = start.x + start.width;
    final bottom = start.y + start.height;
    final maxW = (fromLeft ? right : 1.0 - start.x).clamp(0.01, 1.0);
    final maxH = (fromTop ? bottom : 1.0 - start.y).clamp(0.01, 1.0);
    final baseMinW = math.min(minNormalizedWidth, maxW);
    final baseMinH = math.min(minNormalizedHeight, maxH);
    final effectiveMinW = math
        .max(baseMinW, baseMinH * ratio / pageRatio)
        .clamp(0.01, maxW)
        .toDouble();

    final dxNorm = (fromLeft ? -delta.dx : delta.dx) / safePageW;
    final dyNorm = (fromTop ? -delta.dy : delta.dy) / safePageH;
    final widthFromWidth = start.width + dxNorm;
    final widthFromHeight = (start.height + dyNorm) * ratio / pageRatio;
    final horizontalSizeChange = delta.dx.abs();
    final verticalSizeChangeAsWidth = delta.dy.abs() * ratio / pageRatio;

    var width =
        (verticalSizeChangeAsWidth > horizontalSizeChange
                ? widthFromHeight
                : widthFromWidth)
            .clamp(effectiveMinW, maxW)
            .toDouble();
    var height = width / ratio * pageRatio;
    if (height > maxH) {
      height = maxH;
      width = (height * ratio / pageRatio).clamp(effectiveMinW, maxW);
    }

    final x = (fromLeft ? right - width : start.x)
        .clamp(0.0, math.max(0.0, 1.0 - width))
        .toDouble();
    final y = (fromTop ? bottom - height : start.y)
        .clamp(0.0, math.max(0.0, 1.0 - height))
        .toDouble();
    return start.copyWith(x: x, y: y, width: width, height: height);
  }
}
