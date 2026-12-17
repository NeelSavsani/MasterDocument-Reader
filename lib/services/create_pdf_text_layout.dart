import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:masterdocumentreader/models/document_editor_objects.dart';

/// Describes a single underline stroke segment derived from laid-out text lines.
@immutable
class UnderlineSegment {
  const UnderlineSegment({
    required this.left,
    required this.right,
    required this.y,
    required this.thickness,
  });

  final double left;
  final double right;
  final double y;
  final double thickness;
}

/// Shared text layout, auto-fit sizing, alignment, and underline metrics used by
/// both the Create PDF editing preview and PNG/PDF export.
abstract final class CreatePdfTextLayout {
  /// Multiplier applied to the font's proportional default decoration thickness
  /// (`~fontSize / 14`) so underlines scale naturally from small to large sizes.
  static const double underlineThicknessScale = 1.2;

  static double underlineThickness(double renderedFontSize) =>
      math.max(0.75, (renderedFontSize / 14.0) * underlineThicknessScale);

  static double underlineBaselineOffset(
    double renderedFontSize,
    double thickness,
  ) => math.max(thickness * 1.1, renderedFontSize * 0.13);

  static TextStyle buildTextStyle(
    DocumentEditorObject object, {
    required double renderedFontSize,
  }) {
    final decorations = <TextDecoration>[
      if (object.underline) TextDecoration.underline,
      if (object.strikethrough) TextDecoration.lineThrough,
    ];
    return TextStyle(
      inherit: false,
      color: object.color,
      fontSize: renderedFontSize,
      fontFamily: object.fontFamily,
      fontWeight: object.bold ? FontWeight.bold : FontWeight.normal,
      fontStyle: object.italic ? FontStyle.italic : FontStyle.normal,
      height: 1.2,
      letterSpacing: 0,
      decoration: decorations.isEmpty
          ? TextDecoration.none
          : TextDecoration.combine(decorations),
      decorationColor: object.color,
      decorationThickness: underlineThicknessScale,
    );
  }

  static TextPainter buildTextPainter(
    DocumentEditorObject object, {
    required double containerWidthPx,
    required double renderedFontSize,
  }) => TextPainter(
    text: TextSpan(
      text: object.text,
      style: buildTextStyle(object, renderedFontSize: renderedFontSize),
    ),
    textDirection: TextDirection.ltr,
    textAlign: object.alignment,
    textScaler: TextScaler.noScaling,
  )..layout(minWidth: containerWidthPx, maxWidth: containerWidthPx);

  /// Computes per-line underline bounds strictly covering visible characters
  /// (never trailing spaces or empty container width).
  static List<UnderlineSegment> computeUnderlineSegments(
    TextPainter painter, {
    required double renderedFontSize,
    Offset origin = Offset.zero,
  }) {
    final text = painter.text?.toPlainText() ?? '';
    if (text.isEmpty) return const [];

    final thickness = underlineThickness(renderedFontSize);
    final baselineOffset = underlineBaselineOffset(renderedFontSize, thickness);
    final lines = painter.computeLineMetrics();
    if (lines.isEmpty) return const [];

    final wordBoxes = RegExp(r'\S+')
        .allMatches(text)
        .expand(
          (m) => painter.getBoxesForSelection(
            TextSelection(baseOffset: m.start, extentOffset: m.end),
          ),
        )
        .toList(growable: false);
    final segments = <UnderlineSegment>[];

    for (final line in lines) {
      if (line.width <= 0.5) continue;
      final lineTop = line.baseline - line.ascent;
      final lineBottom = line.baseline + line.descent;

      var minLeft = double.infinity;
      var maxRight = double.negativeInfinity;
      for (final box in wordBoxes) {
        final midY = (box.top + box.bottom) / 2;
        if (midY >= lineTop - 1 && midY <= lineBottom + 1) {
          if (box.right > box.left) {
            minLeft = math.min(minLeft, box.left);
            maxRight = math.max(maxRight, box.right);
          }
        }
      }

      if (!minLeft.isFinite || !maxRight.isFinite || maxRight <= minLeft) {
        continue;
      }

      segments.add(
        UnderlineSegment(
          left: origin.dx + minLeft,
          right: origin.dx + maxRight,
          y: origin.dy + line.baseline + baselineOffset,
          thickness: thickness,
        ),
      );
    }
    return segments;
  }

  /// Resolves normalized `[x, y, width, height]` in PDF page space according
  /// to independent `autoWidth` and `autoHeight` modes.
  static DocumentEditorObject resolveTextBox(
    DocumentEditorObject object, {
    required double pageWidthPoints,
    required double pageHeightPoints,
  }) {
    if (object.type != DocumentObjectType.text) return object;

    final safePageW = math.max(100.0, pageWidthPoints);
    final safePageH = math.max(100.0, pageHeightPoints);
    final minManualW = safePageW * 0.08;
    final minManualH = safePageH * 0.04;
    final minAutoW = math.min(safePageW * 0.05, 24.0);
    final minAutoH = math.max(object.fontSize * 1.2, 14.0);

    final clampedX = object.x.clamp(0.0, 0.96).toDouble();
    final maxAvailW = math.max(minAutoW, (1.0 - clampedX) * safePageW);

    late final double resolvedWidthPts;
    if (object.autoWidth) {
      final intrinsic = TextPainter(
        text: TextSpan(
          text: object.text.isEmpty ? ' ' : object.text,
          style: buildTextStyle(object, renderedFontSize: object.fontSize),
        ),
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.left,
        textScaler: TextScaler.noScaling,
      )..layout(minWidth: 0, maxWidth: maxAvailW);
      resolvedWidthPts = (intrinsic.width + 2.0).clamp(minAutoW, maxAvailW);
    } else {
      resolvedWidthPts = (object.width * safePageW).clamp(
        math.min(minManualW, maxAvailW),
        maxAvailW,
      );
    }

    late final double resolvedHeightPts;
    if (object.autoHeight) {
      final wrapped = TextPainter(
        text: TextSpan(
          text: object.text.isEmpty ? ' ' : object.text,
          style: buildTextStyle(object, renderedFontSize: object.fontSize),
        ),
        textDirection: TextDirection.ltr,
        textAlign: object.alignment,
        textScaler: TextScaler.noScaling,
      )..layout(minWidth: resolvedWidthPts, maxWidth: resolvedWidthPts);
      final underlineExtra = object.underline
          ? underlineBaselineOffset(
                  object.fontSize,
                  underlineThickness(object.fontSize),
                ) +
                underlineThickness(object.fontSize) +
                2.0
          : 2.0;
      resolvedHeightPts = math
          .max(minAutoH, wrapped.height + underlineExtra)
          .clamp(minAutoH, safePageH);
    } else {
      resolvedHeightPts = (object.height * safePageH).clamp(
        minManualH,
        safePageH,
      );
    }

    final normWidth = (resolvedWidthPts / safePageW).clamp(0.02, 1.0 - clampedX);
    final normHeight = (resolvedHeightPts / safePageH).clamp(0.02, 1.0);
    final clampedY = object.y.clamp(0.0, math.max(0.0, 1.0 - normHeight));

    return object.copyWith(
      x: clampedX,
      y: clampedY.toDouble(),
      width: normWidth.toDouble(),
      height: normHeight.toDouble(),
    );
  }
}
