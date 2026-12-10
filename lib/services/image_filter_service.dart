import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

import 'image_gallery_service.dart';

enum ImageFilterPreset {
  original('Original'),
  auto('Auto'),
  docs('Docs'),
  color('Color'),
  image('Image'),
  superEnhance('Super'),
  enhance('Enhance'),
  enhance2('Enhance2'),
  blackWhite('B&W'),
  blackWhite2('B&W2'),
  gray('Gray'),
  invert('Invert');

  const ImageFilterPreset(this.label);

  final String label;
}

class ProcessedGalleryImage {
  const ProcessedGalleryImage({
    required this.source,
    required this.outputPath,
    required this.filter,
  });

  final GalleryImage source;
  final String outputPath;
  final ImageFilterPreset filter;
}

class ImageCropBounds {
  const ImageCropBounds({
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
    this.rotationTurns = 0,
  });

  final double left;
  final double top;
  final double right;
  final double bottom;
  final int rotationTurns;
}

class ImageFilterService {
  ImageFilterService._();

  static final Map<String, Uint8List> _thumbnailCache = <String, Uint8List>{};
  static final Map<String, Uint8List> _previewCache = <String, Uint8List>{};
  static const int _maxCachedThumbnails = 96;
  static const int _maxCachedPreviews = 4;

  static Future<Uint8List> thumbnail(
    GalleryImage source,
    ImageFilterPreset preset,
  ) async {
    final file = File(source.path);
    final stat = await file.stat();
    final key = _cacheKey(source.path, stat.size, stat.modified, preset);
    final cached = _thumbnailCache.remove(key);
    if (cached != null) {
      _thumbnailCache[key] = cached;
      return cached;
    }
    final result = await processFile(source, preset, maxDimension: 180);
    _thumbnailCache[key] = result;
    while (_thumbnailCache.length > _maxCachedThumbnails) {
      _thumbnailCache.remove(_thumbnailCache.keys.first);
    }
    return result;
  }

  static Future<Uint8List> preview(
    GalleryImage source,
    ImageFilterPreset preset, {
    Uint8List? sourceBytes,
  }) async {
    if (sourceBytes != null) {
      return processEncodedBytes(sourceBytes, preset, maxDimension: 1800);
    }
    final stat = await File(source.path).stat();
    final key = _cacheKey(source.path, stat.size, stat.modified, preset);
    final cached = _previewCache.remove(key);
    if (cached != null) {
      _previewCache[key] = cached;
      return cached;
    }
    final result = await processFile(source, preset, maxDimension: 1800);
    _previewCache[key] = result;
    while (_previewCache.length > _maxCachedPreviews) {
      _previewCache.remove(_previewCache.keys.first);
    }
    return result;
  }

  static String _cacheKey(
    String path,
    int size,
    DateTime modified,
    ImageFilterPreset preset,
  ) => '$path|$size|${modified.millisecondsSinceEpoch}|${preset.name}';

  static Future<ProcessedGalleryImage> processFullResolution(
    GalleryImage source,
    ImageFilterPreset preset, {
    Uint8List? sourceBytes,
  }) async {
    if (preset == ImageFilterPreset.original && sourceBytes == null) {
      return ProcessedGalleryImage(
        source: source,
        outputPath: source.path,
        filter: preset,
      );
    }
    final result = await processFile(source, preset, sourceBytes: sourceBytes);
    final tempDirectory = await getTemporaryDirectory();
    final outputDirectory = Directory(
      '${tempDirectory.path}${Platform.pathSeparator}master_document_reader${Platform.pathSeparator}image_edits',
    );
    await outputDirectory.create(recursive: true);
    final safeName = source.name.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    final outputPath =
        '${outputDirectory.path}${Platform.pathSeparator}${DateTime.now().microsecondsSinceEpoch}_${preset.name}_$safeName.png';
    await File(outputPath).writeAsBytes(result, flush: true);
    return ProcessedGalleryImage(
      source: source,
      outputPath: outputPath,
      filter: preset,
    );
  }

  static Future<Uint8List> processFile(
    GalleryImage source,
    ImageFilterPreset preset, {
    int? maxDimension,
    Uint8List? sourceBytes,
  }) async {
    final encoded = sourceBytes ?? await File(source.path).readAsBytes();
    return processEncodedBytes(encoded, preset, maxDimension: maxDimension);
  }

  static Future<Uint8List> processEncodedBytes(
    Uint8List encoded,
    ImageFilterPreset preset, {
    int? maxDimension,
  }) => Isolate.run(
    () => _processEncodedImage(encoded, preset.index, maxDimension ?? 0),
  );

  static Future<({int width, int height})> imageDimensions(
    GalleryImage source,
  ) async {
    final encoded = await File(source.path).readAsBytes();
    return imageDimensionsFromBytes(encoded);
  }

  static Future<({int width, int height})> imageDimensionsFromBytes(
    Uint8List encoded,
  ) => Isolate.run(() {
    final decoded = img.decodeImage(encoded);
    if (decoded == null) {
      throw const FormatException('Could not decode this image.');
    }
    final oriented = img.bakeOrientation(decoded);
    return (width: oriented.width, height: oriented.height);
  });

  static Future<Uint8List> cropFile(
    GalleryImage source,
    ImageCropBounds bounds,
  ) async {
    final encoded = await File(source.path).readAsBytes();
    return cropBytes(encoded, bounds);
  }

  static Future<Uint8List> cropBytes(
    Uint8List encoded,
    ImageCropBounds bounds,
  ) => Isolate.run(() => _cropEncodedImage(encoded, bounds));
}

Uint8List _cropEncodedImage(Uint8List encoded, ImageCropBounds bounds) {
  final decoded = img.decodeImage(encoded);
  if (decoded == null) {
    throw const FormatException('Could not decode this image.');
  }
  var image = img.bakeOrientation(decoded);
  final turns = bounds.rotationTurns % 4;
  if (turns != 0) image = img.copyRotate(image, angle: turns * 90);
  final x = (image.width * bounds.left).round().clamp(0, image.width - 1);
  final y = (image.height * bounds.top).round().clamp(0, image.height - 1);
  final right = (image.width * bounds.right).round().clamp(x + 1, image.width);
  final bottom = (image.height * bounds.bottom).round().clamp(
    y + 1,
    image.height,
  );
  final cropped = img.copyCrop(
    image,
    x: x,
    y: y,
    width: right - x,
    height: bottom - y,
  );
  return Uint8List.fromList(img.encodePng(cropped));
}

Uint8List _processEncodedImage(
  Uint8List encoded,
  int filterIndex,
  int maxDimension,
) {
  final decoded = img.decodeImage(encoded);
  if (decoded == null) {
    throw const FormatException('Could not decode this image.');
  }

  var image = img.bakeOrientation(decoded);
  if (maxDimension > 0 &&
      (image.width > maxDimension || image.height > maxDimension)) {
    final scale = maxDimension / math.max(image.width, image.height);
    image = img.copyResize(
      image,
      width: math.max(1, (image.width * scale).round()),
      height: math.max(1, (image.height * scale).round()),
      interpolation: img.Interpolation.average,
    );
  }

  final width = image.width;
  final height = image.height;
  final pixels = Uint8List.fromList(
    image.getBytes(order: img.ChannelOrder.rgba),
  );
  final filtered = _applyFilterPixels(pixels, filterIndex, width, height);
  final output = img.Image.fromBytes(
    width: width,
    height: height,
    bytes: filtered.buffer,
    numChannels: 4,
    order: img.ChannelOrder.rgba,
  );
  return Uint8List.fromList(img.encodePng(output));
}

Uint8List _applyFilterPixels(
  Uint8List source,
  int filterIndex,
  int width,
  int height,
) {
  if (filterIndex == ImageFilterPreset.original.index) {
    return Uint8List.fromList(source);
  }

  final needsSharpening =
      filterIndex == 5 || filterIndex == 6 || filterIndex == 7;
  final output = needsSharpening ? Uint8List.fromList(source) : source;
  var minLuma = 255.0;
  var maxLuma = 0.0;
  var sumLuma = 0.0;
  final pixels = source.length ~/ 4;
  for (var i = 0; i < source.length; i += 4) {
    final luma = _luma(source[i], source[i + 1], source[i + 2]);
    if (luma < minLuma) minLuma = luma;
    if (luma > maxLuma) maxLuma = luma;
    sumLuma += luma;
  }
  final averageLuma = pixels == 0 ? 128.0 : sumLuma / pixels;
  final range = (maxLuma - minLuma).clamp(1, 255);

  for (var i = 0; i < source.length; i += 4) {
    final r = source[i].toDouble();
    final g = source[i + 1].toDouble();
    final b = source[i + 2].toDouble();
    final luma = _luma(r, g, b);
    var nr = r;
    var ng = g;
    var nb = b;

    switch (filterIndex) {
      case 1: // Auto: levels normalization plus exposure correction.
        final exposure = averageLuma < 112
            ? 1.12
            : averageLuma > 168
            ? 0.94
            : 1.02;
        nr = ((r - minLuma) * 255 / range) * 0.86 + r * 0.14;
        ng = ((g - minLuma) * 255 / range) * 0.86 + g * 0.14;
        nb = ((b - minLuma) * 255 / range) * 0.86 + b * 0.14;
        nr *= exposure;
        ng *= exposure;
        nb *= exposure;
        break;
      case 2: // Docs: grayscale, brighten paper, darken text.
        final gray = _luma(r, g, b);
        final normalized = ((gray - minLuma) * 255 / range).clamp(0, 255);
        final clean =
            (normalized > 218
                    ? 255.0
                    : normalized < 52
                    ? 0.0
                    : normalized)
                .toDouble();
        nr = clean;
        ng = clean;
        nb = clean;
        break;
      case 3: // Color: boost saturation and contrast.
        nr = luma + (r - luma) * 1.28;
        ng = luma + (g - luma) * 1.28;
        nb = luma + (b - luma) * 1.28;
        nr = (nr - 128) * 1.08 + 128;
        ng = (ng - 128) * 1.08 + 128;
        nb = (nb - 128) * 1.08 + 128;
        break;
      case 4: // Image: gentle contrast, saturation and brightness.
        nr = (r - 128) * 1.06 + 128 + 4;
        ng = (g - 128) * 1.06 + 128 + 4;
        nb = (b - 128) * 1.06 + 128 + 4;
        nr = luma + (nr - luma) * 1.12;
        ng = luma + (ng - luma) * 1.12;
        nb = luma + (nb - luma) * 1.12;
        break;
      case 5: // Super: strong contrast and saturation.
        nr = _sharpenChannel(source, i, width, height, 0, 0.42);
        ng = _sharpenChannel(source, i, width, height, 1, 0.42);
        nb = _sharpenChannel(source, i, width, height, 2, 0.42);
        nr = (luma + (nr - luma) * 1.42 - 128) * 1.22 + 128;
        ng = (luma + (ng - luma) * 1.42 - 128) * 1.22 + 128;
        nb = (luma + (nb - luma) * 1.42 - 128) * 1.22 + 128;
        break;
      case 6: // Enhance: balanced brightness and contrast.
        nr =
            (_sharpenChannel(source, i, width, height, 0, 0.2) - 120) * 1.12 +
            126;
        ng =
            (_sharpenChannel(source, i, width, height, 1, 0.2) - 120) * 1.12 +
            126;
        nb =
            (_sharpenChannel(source, i, width, height, 2, 0.2) - 120) * 1.12 +
            126;
        break;
      case 7: // Enhance2: gamma lift with lower contrast.
        nr =
            255 *
            _pow01(
              _sharpenChannel(source, i, width, height, 0, 0.12) / 255,
              0.88,
            );
        ng =
            255 *
            _pow01(
              _sharpenChannel(source, i, width, height, 1, 0.12) / 255,
              0.88,
            );
        nb =
            255 *
            _pow01(
              _sharpenChannel(source, i, width, height, 2, 0.12) / 255,
              0.88,
            );
        nr = (nr - 128) * 1.04 + 128;
        ng = (ng - 128) * 1.04 + 128;
        nb = (nb - 128) * 1.04 + 128;
        break;
      case 8: // B&W: thresholded grayscale.
        final bw = luma >= 148 ? 255.0 : 0.0;
        nr = bw;
        ng = bw;
        nb = bw;
        break;
      case 9: // B&W2: high contrast threshold adjusted by image exposure.
        final threshold = (averageLuma * 0.9 + 25).clamp(105, 180);
        final bw = luma >= threshold ? 255.0 : 0.0;
        nr = bw;
        ng = bw;
        nb = bw;
        break;
      case 10: // Gray: perceptual grayscale.
        nr = luma;
        ng = luma;
        nb = luma;
        break;
      case 11: // Invert.
        nr = 255 - r;
        ng = 255 - g;
        nb = 255 - b;
        break;
    }

    output[i] = nr.round().clamp(0, 255).toInt();
    output[i + 1] = ng.round().clamp(0, 255).toInt();
    output[i + 2] = nb.round().clamp(0, 255).toInt();
  }
  return output;
}

double _luma(num r, num g, num b) => 0.2126 * r + 0.7152 * g + 0.0722 * b;

double _sharpenChannel(
  Uint8List source,
  int offset,
  int width,
  int height,
  int channel,
  double amount,
) {
  final pixel = offset ~/ 4;
  final x = pixel % width;
  final y = pixel ~/ width;
  var neighborTotal = 0.0;
  var neighborCount = 0;
  if (x > 0) {
    neighborTotal += source[offset - 4 + channel];
    neighborCount++;
  }
  if (x + 1 < width) {
    neighborTotal += source[offset + 4 + channel];
    neighborCount++;
  }
  if (y > 0) {
    neighborTotal += source[offset - width * 4 + channel];
    neighborCount++;
  }
  if (y + 1 < height) {
    neighborTotal += source[offset + width * 4 + channel];
    neighborCount++;
  }
  final current = source[offset + channel].toDouble();
  if (neighborCount == 0) return current;
  return current + amount * (current - neighborTotal / neighborCount);
}

double _pow01(double value, double exponent) =>
    math.pow(value.clamp(0, 1), exponent).toDouble();
