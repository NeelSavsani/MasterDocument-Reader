import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:image/image.dart' as image_lib;

/// Samples page pixels around a detected text block to estimate background and
/// foreground colors and synthesize seamless edge-interpolated cover patches.
class PdfBackgroundSample {
  const PdfBackgroundSample({
    required this.backgroundColor,
    required this.foregroundColor,
    required this.patchPngBytes,
  });

  final ui.Color backgroundColor;
  final ui.Color foregroundColor;
  final Uint8List patchPngBytes;
}

abstract final class PdfBackgroundReconstructor {
  /// Reconstructs background color, foreground ink color (when OCR needs it),
  /// and an edge-interpolated PNG patch from raw RGBA page pixels.
  static PdfBackgroundSample sampleFromRgba({
    required Uint8List rgbaBytes,
    required int imageWidth,
    required int imageHeight,
    required ui.Rect normalizedRect,
    bool estimateForeground = false,
  }) {
    if (imageWidth <= 0 || imageHeight <= 0 || rgbaBytes.length < imageWidth * imageHeight * 4) {
      return PdfBackgroundSample(
        backgroundColor: const ui.Color(0xFFFFFFFF),
        foregroundColor: const ui.Color(0xFF111111),
        patchPngBytes: _solidPng(8, 8, const ui.Color(0xFFFFFFFF)),
      );
    }

    final left = (normalizedRect.left * imageWidth).floor().clamp(0, imageWidth - 1);
    final top = (normalizedRect.top * imageHeight).floor().clamp(0, imageHeight - 1);
    final right = (normalizedRect.right * imageWidth).ceil().clamp(left + 1, imageWidth);
    final bottom = (normalizedRect.bottom * imageHeight).ceil().clamp(top + 1, imageHeight);

    const ringThickness = 4;
    const gap = 2;

    final outerSamples = <int>[];
    final topStrip = <_Rgb>[];
    final bottomStrip = <_Rgb>[];
    final leftStrip = <_Rgb>[];
    final rightStrip = <_Rgb>[];

    _Rgb readPixel(int x, int y) {
      final px = x.clamp(0, imageWidth - 1);
      final py = y.clamp(0, imageHeight - 1);
      final i = (py * imageWidth + px) * 4;
      return _Rgb(rgbaBytes[i], rgbaBytes[i + 1], rgbaBytes[i + 2]);
    }

    void addRingSample(_Rgb rgb) {
      outerSamples.add((rgb.r << 16) | (rgb.g << 8) | rgb.b);
    }

    // Sample top & bottom exterior bands for horizontal strips.
    for (var x = left; x < right; x++) {
      final topBand = <_Rgb>[];
      for (var d = gap; d < gap + ringThickness; d++) {
        final py = top - d;
        if (py >= 0) {
          final c = readPixel(x, py);
          topBand.add(c);
          addRingSample(c);
        }
      }
      final bottomBand = <_Rgb>[];
      for (var d = gap; d < gap + ringThickness; d++) {
        final py = bottom + d - 1;
        if (py < imageHeight) {
          final c = readPixel(x, py);
          bottomBand.add(c);
          addRingSample(c);
        }
      }
      if (topBand.isNotEmpty) topStrip.add(_medianRgb(topBand));
      if (bottomBand.isNotEmpty) bottomStrip.add(_medianRgb(bottomBand));
    }

    // Sample left & right exterior bands for vertical strips.
    for (var y = top; y < bottom; y++) {
      final leftBand = <_Rgb>[];
      for (var d = gap; d < gap + ringThickness; d++) {
        final px = left - d;
        if (px >= 0) {
          final c = readPixel(px, y);
          leftBand.add(c);
          addRingSample(c);
        }
      }
      final rightBand = <_Rgb>[];
      for (var d = gap; d < gap + ringThickness; d++) {
        final px = right + d - 1;
        if (px < imageWidth) {
          final c = readPixel(px, y);
          rightBand.add(c);
          addRingSample(c);
        }
      }
      if (leftBand.isNotEmpty) leftStrip.add(_medianRgb(leftBand));
      if (rightBand.isNotEmpty) rightStrip.add(_medianRgb(rightBand));
    }

    final dominant = outerSamples.isEmpty
        ? const _Rgb(255, 255, 255)
        : _robustBackgroundRgb(outerSamples);
    final bgColor = ui.Color.fromARGB(255, dominant.r, dominant.g, dominant.b);

    var fgColor = _luminance(dominant) < 120
        ? const ui.Color(0xFFFFFFFF)
        : const ui.Color(0xFF111111);

    if (estimateForeground) {
      final inkPixels = <_Rgb>[];
      final stepX = math.max(1, ((right - left) / 60).floor());
      final stepY = math.max(1, ((bottom - top) / 30).floor());
      for (var y = top; y < bottom; y += stepY) {
        for (var x = left; x < right; x += stepX) {
          final c = readPixel(x, y);
          final dist =
              (c.r - dominant.r).abs() +
              (c.g - dominant.g).abs() +
              (c.b - dominant.b).abs();
          if (dist > 60) {
            inkPixels.add(c);
          }
        }
      }
      if (inkPixels.length >= 4) {
        final ink = _medianRgb(inkPixels);
        fgColor = ui.Color.fromARGB(255, ink.r, ink.g, ink.b);
      }
    }

    final boxW = math.max(4, right - left);
    final boxH = math.max(4, bottom - top);
    final maxSide = math.max(boxW, boxH);
    final downScale = maxSide > 220 ? 220.0 / maxSide : 1.0;
    final patchW = math.max(4, (boxW * downScale).round());
    final patchH = math.max(4, (boxH * downScale).round());

    final patchImg = image_lib.Image(width: patchW, height: patchH);
    final safeTop = topStrip.isEmpty ? [dominant] : topStrip;
    final safeBottom = bottomStrip.isEmpty ? safeTop : bottomStrip;
    final safeLeft = leftStrip.isEmpty ? [dominant] : leftStrip;
    final safeRight = rightStrip.isEmpty ? safeLeft : rightStrip;

    // Smooth edge strips to prevent adjacent text speckles leaking into the fill.
    final cleanTop = _clampStripToBackground(safeTop, dominant);
    final cleanBottom = _clampStripToBackground(safeBottom, dominant);
    final cleanLeft = _clampStripToBackground(safeLeft, dominant);
    final cleanRight = _clampStripToBackground(safeRight, dominant);

    for (var py = 0; py < patchH; py++) {
      final v = patchH <= 1 ? 0.5 : py / (patchH - 1);
      final leftEdge = cleanLeft[(v * (cleanLeft.length - 1)).round()];
      final rightEdge = cleanRight[(v * (cleanRight.length - 1)).round()];

      for (var px = 0; px < patchW; px++) {
        final u = patchW <= 1 ? 0.5 : px / (patchW - 1);
        final topEdge = cleanTop[(u * (cleanTop.length - 1)).round()];
        final bottomEdge = cleanBottom[(u * (cleanBottom.length - 1)).round()];

        final horizR = leftEdge.r * (1 - u) + rightEdge.r * u;
        final horizG = leftEdge.g * (1 - u) + rightEdge.g * u;
        final horizB = leftEdge.b * (1 - u) + rightEdge.b * u;

        final vertR = topEdge.r * (1 - v) + bottomEdge.r * v;
        final vertG = topEdge.g * (1 - v) + bottomEdge.g * v;
        final vertB = topEdge.b * (1 - v) + bottomEdge.b * v;

        // Weight vertical interpolation stronger near top/bottom and horizontal near left/right.
        final edgeProximityU = (0.5 - u).abs();
        final edgeProximityV = (0.5 - v).abs();
        final wH = 0.25 + edgeProximityU;
        final wV = 0.25 + edgeProximityV;
        final wSum = wH + wV;

        final r = ((horizR * wH + vertR * wV) / wSum).round().clamp(0, 255);
        final g = ((horizG * wH + vertG * wV) / wSum).round().clamp(0, 255);
        final b = ((horizB * wH + vertB * wV) / wSum).round().clamp(0, 255);
        patchImg.setPixelRgba(px, py, r, g, b, 255);
      }
    }

    return PdfBackgroundSample(
      backgroundColor: bgColor,
      foregroundColor: fgColor,
      patchPngBytes: Uint8List.fromList(image_lib.encodePng(patchImg)),
    );
  }

  static List<_Rgb> _clampStripToBackground(List<_Rgb> strip, _Rgb dominant) {
    return strip.map((c) {
      final diff =
          (c.r - dominant.r).abs() +
          (c.g - dominant.g).abs() +
          (c.b - dominant.b).abs();
      // Reject high-contrast glyphs/borders near edge by blending toward median background.
      return diff > 90 ? dominant : c;
    }).toList(growable: false);
  }

  static _Rgb _robustBackgroundRgb(List<int> packedColors) {
    // Cluster using quantized 16-step buckets to find mode color, then take median near mode.
    final counts = <int, int>{};
    for (final packed in packedColors) {
      final r = ((packed >> 16) & 0xFF) >> 4;
      final g = ((packed >> 8) & 0xFF) >> 4;
      final b = (packed & 0xFF) >> 4;
      final bucket = (r << 8) | (g << 4) | b;
      counts[bucket] = (counts[bucket] ?? 0) + 1;
    }
    var bestBucket = 0xFFF;
    var bestCount = -1;
    for (final entry in counts.entries) {
      if (entry.value > bestCount) {
        bestCount = entry.value;
        bestBucket = entry.key;
      }
    }
    final modeR = ((bestBucket >> 8) & 0xF) * 16 + 8;
    final modeG = ((bestBucket >> 4) & 0xF) * 16 + 8;
    final modeB = (bestBucket & 0xF) * 16 + 8;

    final filtered = <_Rgb>[];
    for (final packed in packedColors) {
      final c = _Rgb((packed >> 16) & 0xFF, (packed >> 8) & 0xFF, packed & 0xFF);
      final diff = (c.r - modeR).abs() + (c.g - modeG).abs() + (c.b - modeB).abs();
      if (diff <= 75) filtered.add(c);
    }
    if (filtered.isNotEmpty) return _medianRgb(filtered);
    return _medianRgb(
      packedColors
          .map((p) => _Rgb((p >> 16) & 0xFF, (p >> 8) & 0xFF, p & 0xFF))
          .toList(growable: false),
    );
  }

  static _Rgb _medianRgb(List<_Rgb> values) {
    final rs = values.map((c) => c.r).toList()..sort();
    final gs = values.map((c) => c.g).toList()..sort();
    final bs = values.map((c) => c.b).toList()..sort();
    final mid = values.length ~/ 2;
    return _Rgb(rs[mid], gs[mid], bs[mid]);
  }

  static double _luminance(_Rgb c) => 0.299 * c.r + 0.587 * c.g + 0.114 * c.b;

  static Uint8List _solidPng(int w, int h, ui.Color color) {
    final img = image_lib.Image(width: w, height: h);
    image_lib.fill(
      img,
      color: image_lib.ColorRgba8(
        (color.r * 255).round(),
        (color.g * 255).round(),
        (color.b * 255).round(),
        255,
      ),
    );
    return Uint8List.fromList(image_lib.encodePng(img));
  }
}

class _Rgb {
  const _Rgb(this.r, this.g, this.b);
  final int r;
  final int g;
  final int b;
}
