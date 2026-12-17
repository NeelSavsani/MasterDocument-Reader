import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:masterdocumentreader/services/create_pdf_image_layout.dart';

enum PdfFillSignTool { signature, date, check, cross, square, circle, line }

/// A movable, proportionally resizable mark measured relative to its original
/// PDF page, never the screen.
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
    this.sourceAspectRatio = 1.0,
    this.lockAspectRatio = true,
    this.lineStart,
    this.lineEnd,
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
  final double sourceAspectRatio;
  final bool lockAspectRatio;
  final Offset? lineStart;
  final Offset? lineEnd;

  bool get isLine => tool == PdfFillSignTool.line;
  bool get supportsRotate => isLine;

  double effectiveAspectRatio(double pageAspectRatio) {
    if (sourceAspectRatio > 0) return sourceAspectRatio;
    final safePageAspect = pageAspectRatio > 0 ? pageAspectRatio : 1.0;
    return height > 0 ? width * safePageAspect / height : 1.0;
  }

  PdfFillSignItem copyWithLineEndpoints(Offset start, Offset end) =>
      _withLineEndpoints(start, end);

  PdfFillSignItem copyWithNormalizedRect(Rect rect) => copyWith(
    center: rect.center,
    width: rect.width,
    height: rect.height,
  );

  Offset get effectiveLineStart =>
      lineStart ?? Offset((center.dx - width / 2).clamp(0.0, 1.0), center.dy);

  Offset get effectiveLineEnd =>
      lineEnd ?? Offset((center.dx + width / 2).clamp(0.0, 1.0), center.dy);

  Rect get normalizedRect => Rect.fromLTWH(
    (center.dx - width / 2).clamp(0.0, 1.0),
    (center.dy - height / 2).clamp(0.0, 1.0),
    width,
    height,
  );

  double sliderValue({required double pageAspectRatio}) {
    if (isLine) {
      return CreatePdfImageLayout.sliderValueForLine(
        effectiveLineStart,
        effectiveLineEnd,
        pageAspectRatio: pageAspectRatio,
      );
    }
    return CreatePdfImageLayout.sliderValueForRect(
      width: width,
      aspectRatio: sourceAspectRatio,
      pageAspectRatio: pageAspectRatio,
    );
  }

  PdfFillSignItem applySliderValue(
    double value, {
    required double pageAspectRatio,
  }) {
    if (isLine) {
      final pts = CreatePdfImageLayout.applySliderValueToLine(
        start: effectiveLineStart,
        end: effectiveLineEnd,
        sliderValue: value,
        pageAspectRatio: pageAspectRatio,
      );
      return _withLineEndpoints(pts.start, pts.end);
    }
    final rect = CreatePdfImageLayout.applySliderValueToRect(
      current: normalizedRect,
      sliderValue: value,
      aspectRatio: sourceAspectRatio,
      pageAspectRatio: pageAspectRatio,
    );
    return copyWith(
      center: rect.center,
      width: rect.width,
      height: rect.height,
    );
  }

  PdfFillSignItem moveBy(Offset delta, Size pageSize) {
    if (isLine) {
      final pts = CreatePdfImageLayout.moveLine(
        start: effectiveLineStart,
        end: effectiveLineEnd,
        delta: delta,
        pageSize: pageSize,
      );
      return _withLineEndpoints(pts.start, pts.end);
    }
    final rect = CreatePdfImageLayout.moveRect(
      start: normalizedRect,
      delta: delta,
      pageSize: pageSize,
    );
    return copyWith(
      center: rect.center,
      width: rect.width,
      height: rect.height,
    );
  }

  PdfFillSignItem resizeFromCorner({
    required Offset delta,
    required Size pageSize,
    required bool fromLeft,
    required bool fromTop,
  }) {
    final rect = CreatePdfImageLayout.resizeRectFromCorner(
      start: normalizedRect,
      aspectRatio: sourceAspectRatio,
      delta: delta,
      pageSize: pageSize,
      fromLeft: fromLeft,
      fromTop: fromTop,
      lockAspectRatio: lockAspectRatio,
    );
    return copyWith(
      center: rect.center,
      width: rect.width,
      height: rect.height,
    );
  }

  PdfFillSignItem moveLineEndpoint({
    required bool isEnd,
    required Offset delta,
    required Size pageSize,
  }) {
    final pts = CreatePdfImageLayout.moveLineEndpoint(
      start: effectiveLineStart,
      end: effectiveLineEnd,
      isEnd: isEnd,
      delta: delta,
      pageSize: pageSize,
    );
    return _withLineEndpoints(pts.start, pts.end);
  }

  PdfFillSignItem rotateLine45({required double pageAspectRatio}) {
    if (!isLine) return this;
    final pts = CreatePdfImageLayout.rotateLineBy(
      start: effectiveLineStart,
      end: effectiveLineEnd,
      radians: math.pi / 4,
      pageAspectRatio: pageAspectRatio,
    );
    return _withLineEndpoints(pts.start, pts.end);
  }

  PdfFillSignItem _withLineEndpoints(Offset start, Offset end) {
    final minX = math.min(start.dx, end.dx);
    final maxX = math.max(start.dx, end.dx);
    final minY = math.min(start.dy, end.dy);
    final maxY = math.max(start.dy, end.dy);
    return copyWith(
      center: Offset((minX + maxX) / 2, (minY + maxY) / 2),
      width: math.max(0.02, maxX - minX),
      height: math.max(0.02, maxY - minY),
      lineStart: start,
      lineEnd: end,
    );
  }

  PdfFillSignItem duplicateWithId(String newId) {
    if (isLine) {
      final a = effectiveLineStart;
      final b = effectiveLineEnd;
      final shiftX = math.min(0.04, 1.0 - math.max(a.dx, b.dx));
      final shiftY = math.min(0.04, 1.0 - math.max(a.dy, b.dy));
      final nextStart = Offset(a.dx + shiftX, a.dy + shiftY);
      final nextEnd = Offset(b.dx + shiftX, b.dy + shiftY);
      return PdfFillSignItem(
        id: newId,
        pageIndex: pageIndex,
        tool: tool,
        center: Offset(
          (nextStart.dx + nextEnd.dx) / 2,
          (nextStart.dy + nextEnd.dy) / 2,
        ),
        width: width,
        height: height,
        paths: paths.map((p) => List<Offset>.unmodifiable(p)).toList(),
        color: color,
        strokeWidth: strokeWidth,
        text: text,
        sourceAspectRatio: sourceAspectRatio,
        lockAspectRatio: lockAspectRatio,
        lineStart: nextStart,
        lineEnd: nextEnd,
      );
    }
    return PdfFillSignItem(
      id: newId,
      pageIndex: pageIndex,
      tool: tool,
      center: Offset(
        (center.dx + 0.04).clamp(width / 2, 1.0 - width / 2),
        (center.dy + 0.04).clamp(height / 2, 1.0 - height / 2),
      ),
      width: width,
      height: height,
      paths: paths.map((p) => List<Offset>.unmodifiable(p)).toList(),
      color: color,
      strokeWidth: strokeWidth,
      text: text,
      sourceAspectRatio: sourceAspectRatio,
      lockAspectRatio: lockAspectRatio,
    );
  }

  /// Exports normalized `[0, 1]` polyline paths for vector PDF ink serialization.
  List<List<Offset>> toExportNormalizedPaths() {
    if (isLine) {
      return <List<Offset>>[
        <Offset>[effectiveLineStart, effectiveLineEnd],
      ];
    }
    if (tool == PdfFillSignTool.circle) {
      const steps = 36;
      final points = List<Offset>.generate(steps + 1, (i) {
        final angle = 2 * math.pi * (i % steps) / steps;
        final x = (center.dx + (width / 2) * math.cos(angle)).clamp(0.0, 1.0);
        final y = (center.dy + (height / 2) * math.sin(angle)).clamp(0.0, 1.0);
        return Offset(x, y);
      });
      return <List<Offset>>[List<Offset>.unmodifiable(points)];
    }
    return paths
        .where((p) => p.isNotEmpty)
        .map(
          (path) => List<Offset>.unmodifiable(
            path.map(
              (point) => Offset(
                (center.dx + (point.dx - .5) * width).clamp(0.0, 1.0),
                (center.dy + (point.dy - .5) * height).clamp(0.0, 1.0),
              ),
            ),
          ),
        )
        .toList(growable: false);
  }

  PdfFillSignItem copyWith({
    Offset? center,
    double? width,
    double? height,
    Offset? lineStart,
    Offset? lineEnd,
  }) => PdfFillSignItem(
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
    sourceAspectRatio: sourceAspectRatio,
    lockAspectRatio: lockAspectRatio,
    lineStart: lineStart ?? this.lineStart,
    lineEnd: lineEnd ?? this.lineEnd,
  );
}
