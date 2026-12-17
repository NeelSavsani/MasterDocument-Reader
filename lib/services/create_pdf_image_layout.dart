import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:masterdocumentreader/models/document_editor_objects.dart';

/// Shared geometry and scaling helpers for rectangular objects (images,
/// shapes, symbols, signatures) and 2-point lines so corner/endpoint handle
/// dragging and the Size slider `[8, 48]` stay synchronized on one source of truth.
class CreatePdfImageLayout {
  CreatePdfImageLayout._();

  static const double sliderMin = 8.0;
  static const double sliderMax = 48.0;
  static const double minNormalizedWidth = 0.08;
  static const double minNormalizedHeight = 0.06;
  static const double minLineNormalizedLength = 0.06;
  static const double maxLineNormalizedLength = 0.92;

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
  static ({double minWidth, double maxWidth}) widthBoundsForRatio({
    required double aspectRatio,
    required double pageAspectRatio,
    double minWidthFloor = minNormalizedWidth,
    double minHeightFloor = minNormalizedHeight,
  }) {
    final ratio = aspectRatio > 0 ? aspectRatio : 1.0;
    final safePageAspect = pageAspectRatio > 0 ? pageAspectRatio : 1.0;
    final heightForFullWidth = safePageAspect / ratio;
    final maxWidth = heightForFullWidth <= 1.0
        ? 1.0
        : (ratio / safePageAspect).clamp(0.01, 1.0);
    final rawMinWidth = math.max(
      minWidthFloor,
      minHeightFloor * ratio / safePageAspect,
    );
    final minWidth = math.min(rawMinWidth, maxWidth);
    return (minWidth: minWidth, maxWidth: maxWidth);
  }

  static ({double minWidth, double maxWidth}) widthBoundsForImage(
    DocumentEditorObject image, {
    required double pageAspectRatio,
  }) => widthBoundsForRatio(
    aspectRatio: effectiveAspectRatio(image),
    pageAspectRatio: pageAspectRatio,
  );

  /// Maps any proportional rectangle's width onto the `[8, 48]` slider range.
  static double sliderValueForRect({
    required double width,
    required double aspectRatio,
    required double pageAspectRatio,
    double minWidthFloor = minNormalizedWidth,
    double minHeightFloor = minNormalizedHeight,
  }) {
    final bounds = widthBoundsForRatio(
      aspectRatio: aspectRatio,
      pageAspectRatio: pageAspectRatio,
      minWidthFloor: minWidthFloor,
      minHeightFloor: minHeightFloor,
    );
    final span = bounds.maxWidth - bounds.minWidth;
    if (span <= 1e-6) return (sliderMin + sliderMax) / 2;
    final fraction = ((width - bounds.minWidth) / span).clamp(0.0, 1.0);
    return sliderMin + fraction * (sliderMax - sliderMin);
  }

  /// Applies [sliderValue] in `[8, 48]` to `(x, y, width, height)` while
  /// preserving aspect ratio, keeping the center stable, and clamping inside `[0, 1]`.
  static Rect applySliderValueToRect({
    required Rect current,
    required double sliderValue,
    required double aspectRatio,
    required double pageAspectRatio,
    double minWidthFloor = minNormalizedWidth,
    double minHeightFloor = minNormalizedHeight,
  }) {
    final safePageAspect = pageAspectRatio > 0 ? pageAspectRatio : 1.0;
    final ratio = aspectRatio > 0 ? aspectRatio : 1.0;
    final bounds = widthBoundsForRatio(
      aspectRatio: ratio,
      pageAspectRatio: safePageAspect,
      minWidthFloor: minWidthFloor,
      minHeightFloor: minHeightFloor,
    );
    final fraction = ((sliderValue - sliderMin) / (sliderMax - sliderMin))
        .clamp(0.0, 1.0);
    var width = bounds.minWidth + fraction * (bounds.maxWidth - bounds.minWidth);
    var height = width / ratio * safePageAspect;
    if (height > 1.0) {
      height = 1.0;
      width = (height * ratio / safePageAspect).clamp(0.01, 1.0);
    }

    final centerX = current.left + current.width / 2;
    final centerY = current.top + current.height / 2;
    final nextX = (centerX - width / 2)
        .clamp(0.0, math.max(0.0, 1.0 - width))
        .toDouble();
    final nextY = (centerY - height / 2)
        .clamp(0.0, math.max(0.0, 1.0 - height))
        .toDouble();

    return Rect.fromLTWH(nextX, nextY, width, height);
  }

  static double sliderValueForImage(
    DocumentEditorObject image, {
    required double pageAspectRatio,
  }) => sliderValueForRect(
    width: image.width,
    aspectRatio: effectiveAspectRatio(image),
    pageAspectRatio: pageAspectRatio,
  );

  static DocumentEditorObject applySliderValue(
    DocumentEditorObject image,
    double sliderValue, {
    required double pageAspectRatio,
  }) {
    final rect = applySliderValueToRect(
      current: Rect.fromLTWH(image.x, image.y, image.width, image.height),
      sliderValue: sliderValue,
      aspectRatio: effectiveAspectRatio(image),
      pageAspectRatio: pageAspectRatio,
    );
    return image.copyWith(
      x: rect.left,
      y: rect.top,
      width: rect.width,
      height: rect.height,
    );
  }

  /// Moves [start] inside `[0, 1] x [0, 1]` page bounds.
  static Rect moveRect({
    required Rect start,
    required Offset delta,
    required Size pageSize,
  }) {
    final safeW = pageSize.width > 0 ? pageSize.width : 1.0;
    final safeH = pageSize.height > 0 ? pageSize.height : 1.0;
    final x = (start.left + delta.dx / safeW)
        .clamp(0.0, math.max(0.0, 1.0 - start.width))
        .toDouble();
    final y = (start.top + delta.dy / safeH)
        .clamp(0.0, math.max(0.0, 1.0 - start.height))
        .toDouble();
    return Rect.fromLTWH(x, y, start.width, start.height);
  }

  /// Resizes a normalized rectangle proportionally from one of its four corners
  /// anchored at the opposite corner while clamping inside `[0, 1]`.
  static Rect resizeRectFromCorner({
    required Rect start,
    required double aspectRatio,
    required Offset delta,
    required Size pageSize,
    required bool fromLeft,
    required bool fromTop,
    bool lockAspectRatio = true,
  }) {
    final safePageW = pageSize.width > 0 ? pageSize.width : 1.0;
    final safePageH = pageSize.height > 0 ? pageSize.height : 1.0;
    final pageRatio = safePageW / safePageH;
    final ratio = aspectRatio > 0 ? aspectRatio : 1.0;
    final right = start.right;
    final bottom = start.bottom;
    final maxW = (fromLeft ? right : 1.0 - start.left).clamp(0.01, 1.0);
    final maxH = (fromTop ? bottom : 1.0 - start.top).clamp(0.01, 1.0);

    final dxNorm = (fromLeft ? -delta.dx : delta.dx) / safePageW;
    final dyNorm = (fromTop ? -delta.dy : delta.dy) / safePageH;

    if (!lockAspectRatio) {
      final minW = math.min(minNormalizedWidth, maxW);
      final minH = math.min(minNormalizedHeight, maxH);
      final width = (start.width + dxNorm).clamp(minW, maxW).toDouble();
      final height = (start.height + dyNorm).clamp(minH, maxH).toDouble();
      final x = (fromLeft ? right - width : start.left)
          .clamp(0.0, math.max(0.0, 1.0 - width))
          .toDouble();
      final y = (fromTop ? bottom - height : start.top)
          .clamp(0.0, math.max(0.0, 1.0 - height))
          .toDouble();
      return Rect.fromLTWH(x, y, width, height);
    }

    final baseMinW = math.min(minNormalizedWidth, maxW);
    final baseMinH = math.min(minNormalizedHeight, maxH);
    final effectiveMinW = math
        .max(baseMinW, baseMinH * ratio / pageRatio)
        .clamp(0.01, maxW)
        .toDouble();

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

    final x = (fromLeft ? right - width : start.left)
        .clamp(0.0, math.max(0.0, 1.0 - width))
        .toDouble();
    final y = (fromTop ? bottom - height : start.top)
        .clamp(0.0, math.max(0.0, 1.0 - height))
        .toDouble();
    return Rect.fromLTWH(x, y, width, height);
  }

  static DocumentEditorObject resizeFromCorner({
    required DocumentEditorObject start,
    required Offset delta,
    required Size pageSize,
    required bool fromLeft,
    required bool fromTop,
  }) {
    final rect = resizeRectFromCorner(
      start: Rect.fromLTWH(start.x, start.y, start.width, start.height),
      aspectRatio: effectiveAspectRatio(start),
      delta: delta,
      pageSize: pageSize,
      fromLeft: fromLeft,
      fromTop: fromTop,
    );
    return start.copyWith(
      x: rect.left,
      y: rect.top,
      width: rect.width,
      height: rect.height,
    );
  }

  /// Visual length of a normalized line measured in units of page width
  /// (so a horizontal line of `0.5` and a vertical line of equal visual pixels
  /// both report length `0.5`).
  static double lineVisualLengthNormalized(
    Offset a,
    Offset b, {
    required double pageAspectRatio,
  }) {
    final safeAspect = pageAspectRatio > 0 ? pageAspectRatio : 1.0;
    final dx = b.dx - a.dx;
    final dy = (b.dy - a.dy) / safeAspect;
    return math.sqrt(dx * dx + dy * dy);
  }

  static double sliderValueForLine(
    Offset a,
    Offset b, {
    required double pageAspectRatio,
  }) {
    final len = lineVisualLengthNormalized(
      a,
      b,
      pageAspectRatio: pageAspectRatio,
    );
    const span = maxLineNormalizedLength - minLineNormalizedLength;
    final fraction = ((len - minLineNormalizedLength) / span).clamp(0.0, 1.0);
    return sliderMin + fraction * (sliderMax - sliderMin);
  }

  static ({Offset start, Offset end}) applySliderValueToLine({
    required Offset start,
    required Offset end,
    required double sliderValue,
    required double pageAspectRatio,
  }) {
    final safeAspect = pageAspectRatio > 0 ? pageAspectRatio : 1.0;
    final fraction = ((sliderValue - sliderMin) / (sliderMax - sliderMin))
        .clamp(0.0, 1.0);
    var targetLen =
        minLineNormalizedLength +
        fraction * (maxLineNormalizedLength - minLineNormalizedLength);
    final dx = end.dx - start.dx;
    final dyPageW = (end.dy - start.dy) / safeAspect;
    var currentLen = math.sqrt(dx * dx + dyPageW * dyPageW);
    final dirX = currentLen > 1e-6 ? dx / currentLen : 1.0;
    final dirYPageW = currentLen > 1e-6 ? dyPageW / currentLen : 0.0;

    final mid = Offset((start.dx + end.dx) / 2, (start.dy + end.dy) / 2);
    // Prevent endpoints from distorting line angle by capping half-length at bounds when needed.
    var nextStart = Offset(
      mid.dx - dirX * targetLen / 2,
      mid.dy - dirYPageW * targetLen * safeAspect / 2,
    );
    var nextEnd = Offset(
      mid.dx + dirX * targetLen / 2,
      mid.dy + dirYPageW * targetLen * safeAspect / 2,
    );

    // Shift midpoint inward first to stay inside [0, 1] without rotating angle.
    var shiftX = 0.0;
    final minX = math.min(nextStart.dx, nextEnd.dx);
    final maxX = math.max(nextStart.dx, nextEnd.dx);
    if (minX < 0.0) {
      shiftX = -minX;
    } else if (maxX > 1.0) {
      shiftX = 1.0 - maxX;
    }
    var shiftY = 0.0;
    final minY = math.min(nextStart.dy, nextEnd.dy);
    final maxY = math.max(nextStart.dy, nextEnd.dy);
    if (minY < 0.0) {
      shiftY = -minY;
    } else if (maxY > 1.0) {
      shiftY = 1.0 - maxY;
    }
    nextStart = Offset(
      (nextStart.dx + shiftX).clamp(0.0, 1.0),
      (nextStart.dy + shiftY).clamp(0.0, 1.0),
    );
    nextEnd = Offset(
      (nextEnd.dx + shiftX).clamp(0.0, 1.0),
      (nextEnd.dy + shiftY).clamp(0.0, 1.0),
    );
    return (start: nextStart, end: nextEnd);
  }

  static ({Offset start, Offset end}) moveLine({
    required Offset start,
    required Offset end,
    required Offset delta,
    required Size pageSize,
  }) {
    final safeW = pageSize.width > 0 ? pageSize.width : 1.0;
    final safeH = pageSize.height > 0 ? pageSize.height : 1.0;
    var dx = delta.dx / safeW;
    var dy = delta.dy / safeH;
    final minX = math.min(start.dx, end.dx);
    final maxX = math.max(start.dx, end.dx);
    final minY = math.min(start.dy, end.dy);
    final maxY = math.max(start.dy, end.dy);
    dx = dx.clamp(-minX, 1.0 - maxX).toDouble();
    dy = dy.clamp(-minY, 1.0 - maxY).toDouble();
    return (
      start: Offset(start.dx + dx, start.dy + dy),
      end: Offset(end.dx + dx, end.dy + dy),
    );
  }

  static ({Offset start, Offset end}) moveLineEndpoint({
    required Offset start,
    required Offset end,
    required bool isEnd,
    required Offset delta,
    required Size pageSize,
  }) {
    final safeW = pageSize.width > 0 ? pageSize.width : 1.0;
    final safeH = pageSize.height > 0 ? pageSize.height : 1.0;
    final pageAspect = safeW / safeH;
    final anchor = isEnd ? start : end;
    final moving = isEnd ? end : start;
    var moved = Offset(
      (moving.dx + delta.dx / safeW).clamp(0.0, 1.0),
      (moving.dy + delta.dy / safeH).clamp(0.0, 1.0),
    );
    final len = lineVisualLengthNormalized(
      anchor,
      moved,
      pageAspectRatio: pageAspect,
    );
    if (len < minLineNormalizedLength) {
      final dx = moved.dx - anchor.dx;
      final dyW = (moved.dy - anchor.dy) / pageAspect;
      final ux = len > 1e-6 ? dx / len : (isEnd ? 1.0 : -1.0);
      final uy = len > 1e-6 ? dyW / len : 0.0;
      moved = Offset(
        (anchor.dx + ux * minLineNormalizedLength).clamp(0.0, 1.0),
        (anchor.dy + uy * minLineNormalizedLength * pageAspect).clamp(0.0, 1.0),
      );
    }
    return isEnd ? (start: anchor, end: moved) : (start: moved, end: anchor);
  }

  static ({Offset start, Offset end}) rotateLineBy({
    required Offset start,
    required Offset end,
    required double radians,
    required double pageAspectRatio,
  }) {
    final safeAspect = pageAspectRatio > 0 ? pageAspectRatio : 1.0;
    final mid = Offset((start.dx + end.dx) / 2, (start.dy + end.dy) / 2);
    final halfVx = (end.dx - start.dx) / 2;
    final halfVy = (end.dy - start.dy) / (2 * safeAspect);
    final c = math.cos(radians);
    final s = math.sin(radians);
    final rx = halfVx * c - halfVy * s;
    final ry = halfVx * s + halfVy * c;
    return applySliderValueToLine(
      start: Offset(mid.dx - rx, mid.dy - ry * safeAspect),
      end: Offset(mid.dx + rx, mid.dy + ry * safeAspect),
      sliderValue: sliderValueForLine(
        start,
        end,
        pageAspectRatio: safeAspect,
      ),
      pageAspectRatio: safeAspect,
    );
  }
}
