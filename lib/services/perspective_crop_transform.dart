import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

typedef PerspectiveCropPreview = ({
  Uint8List bytes,
  int width,
  int height,
  List<double>? detectedCorners,
});

PerspectiveCropPreview preparePerspectiveCropPreview(
  Uint8List encoded,
  int rotationTurns,
) {
  final decoded = img.decodeImage(encoded);
  if (decoded == null) {
    throw const FormatException('Could not decode this image.');
  }
  var oriented = img.bakeOrientation(decoded);
  final turns = rotationTurns % 4;
  if (turns != 0) oriented = img.copyRotate(oriented, angle: turns * 90);
  return (
    bytes: Uint8List.fromList(img.encodePng(oriented)),
    width: oriented.width,
    height: oriented.height,
    detectedCorners: detectDocumentCorners(oriented),
  );
}

List<double>? detectDocumentCorners(img.Image original) {
  const maxSide = 520;
  final ratio = math.min(
    1.0,
    maxSide / math.max(original.width, original.height),
  );
  final work = ratio < 1
      ? img.copyResize(
          original,
          width: math.max(2, (original.width * ratio).round()),
          height: math.max(2, (original.height * ratio).round()),
          interpolation: img.Interpolation.average,
        )
      : original;
  final width = work.width;
  final height = work.height;
  if (width < 24 || height < 24) return null;

  final gray = List<double>.filled(width * height, 0);
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      final pixel = work.getPixel(x, y);
      gray[y * width + x] = 0.299 * pixel.r + 0.587 * pixel.g + 0.114 * pixel.b;
    }
  }

  final gxMap = List<double>.filled(width * height, 0);
  final gyMap = List<double>.filled(width * height, 0);
  final magnitude = List<double>.filled(width * height, 0);
  final harris = List<double>.filled(width * height, 0);
  var maxMagnitude = 0.0;
  for (var y = 1; y < height - 1; y++) {
    for (var x = 1; x < width - 1; x++) {
      final i = y * width + x;
      final gx =
          -gray[i - width - 1] +
          gray[i - width + 1] -
          2 * gray[i - 1] +
          2 * gray[i + 1] -
          gray[i + width - 1] +
          gray[i + width + 1];
      final gy =
          -gray[i - width - 1] -
          2 * gray[i - width] -
          gray[i - width + 1] +
          gray[i + width - 1] +
          2 * gray[i + width] +
          gray[i + width + 1];
      gxMap[i] = gx;
      gyMap[i] = gy;
      final strength = math.sqrt(gx * gx + gy * gy);
      magnitude[i] = strength;
      if (strength > maxMagnitude) maxMagnitude = strength;
    }
  }

  var maxHarris = 0.0;
  for (var y = 4; y < height - 4; y++) {
    for (var x = 4; x < width - 4; x++) {
      final i = y * width + x;
      var xx = 0.0;
      var yy = 0.0;
      var xy = 0.0;
      for (var wy = -2; wy <= 2; wy++) {
        for (var wx = -2; wx <= 2; wx++) {
          final sample = (y + wy) * width + x + wx;
          final sx = gxMap[sample];
          final sy = gyMap[sample];
          xx += sx * sx;
          yy += sy * sy;
          xy += sx * sy;
        }
      }
      final trace = xx + yy;
      final response = xx * yy - xy * xy - 0.045 * trace * trace;
      harris[i] = response;
      if (response > maxHarris) maxHarris = response;
    }
  }
  if (maxHarris <= 0 || maxMagnitude <= 0) return null;

  final candidates = List.generate(4, (_) => <_CornerCandidate>[]);
  final separation = math.max(6, (math.min(width, height) * 0.035).round());
  final threshold = maxHarris * 0.012;
  for (var y = 4; y < height - 4; y++) {
    for (var x = 4; x < width - 4; x++) {
      final response = harris[y * width + x];
      if (response < threshold) continue;
      var localMaximum = true;
      for (var oy = -2; oy <= 2 && localMaximum; oy++) {
        for (var ox = -2; ox <= 2; ox++) {
          if ((ox != 0 || oy != 0) &&
              harris[(y + oy) * width + x + ox] > response) {
            localMaximum = false;
            break;
          }
        }
      }
      if (!localMaximum) continue;
      final quadrant = (y < height / 2 ? 0 : 2) + (x < width / 2 ? 0 : 1);
      final list = candidates[quadrant];
      if (list.any(
        (candidate) =>
            (candidate.x - x).abs() < separation &&
            (candidate.y - y).abs() < separation,
      )) {
        continue;
      }
      list.add(_CornerCandidate(x, y, response / maxHarris));
      list.sort((a, b) => b.response.compareTo(a.response));
      if (list.length > 9) list.removeLast();
    }
  }
  if (candidates.any((list) => list.isEmpty)) return null;

  List<_CornerCandidate>? best;
  var bestScore = 0.0;
  final edgeThreshold = math.max(26.0, maxMagnitude * 0.07);
  for (final tl in candidates[0]) {
    for (final tr in candidates[1]) {
      for (final br in candidates[3]) {
        for (final bl in candidates[2]) {
          final quad = <_CornerCandidate>[tl, tr, br, bl];
          if (!_isConvexCandidates(quad)) continue;
          final area = _quadArea(quad) / (width * height);
          // A crop target must have evidence along all four edges. A strong
          // cluster of unrelated object corners is not enough to initialize
          // the selection; uncertain images use the full-image fallback.
          if (area < 0.16 || area > 0.985) continue;
          final edgeSupports = _edgeSupports(
            quad,
            gxMap,
            gyMap,
            width,
            height,
            edgeThreshold,
          );
          final support = edgeSupports.reduce((a, b) => a + b) / 4;
          if (edgeSupports.any((value) => value < 0.48) || support < 0.62) {
            continue;
          }
          final cornerScore =
              quad.fold<double>(0, (sum, point) => sum + point.response) / 4;
          final weakestEdge = edgeSupports.reduce(math.min);
          final score =
              area * support * weakestEdge * (0.75 + cornerScore * 0.25);
          if (score > bestScore) {
            bestScore = score;
            best = quad;
          }
        }
      }
    }
  }
  if (best == null || bestScore < 0.075) return null;

  return <double>[
    best[0].x / (work.width - 1),
    best[0].y / (work.height - 1),
    best[1].x / (work.width - 1),
    best[1].y / (work.height - 1),
    best[2].x / (work.width - 1),
    best[2].y / (work.height - 1),
    best[3].x / (work.width - 1),
    best[3].y / (work.height - 1),
  ];
}

bool _isConvexCandidates(List<_CornerCandidate> points) {
  var sign = 0;
  for (var i = 0; i < 4; i++) {
    final a = points[i];
    final b = points[(i + 1) % 4];
    final c = points[(i + 2) % 4];
    final cross = (b.x - a.x) * (c.y - b.y) - (b.y - a.y) * (c.x - b.x);
    if (cross == 0) return false;
    final currentSign = cross.sign.toInt();
    if (sign != 0 && currentSign != sign) return false;
    sign = currentSign;
  }
  return true;
}

double _quadArea(List<_CornerCandidate> points) {
  var area = 0.0;
  for (var i = 0; i < 4; i++) {
    final next = points[(i + 1) % 4];
    area += points[i].x * next.y - next.x * points[i].y;
  }
  return area.abs() / 2;
}

List<double> _edgeSupports(
  List<_CornerCandidate> points,
  List<double> gx,
  List<double> gy,
  int width,
  int height,
  double threshold,
) {
  final supportByEdge = <double>[];
  for (var edge = 0; edge < 4; edge++) {
    var supported = 0;
    var samples = 0;
    final a = points[edge];
    final b = points[(edge + 1) % 4];
    final length = math.sqrt(math.pow(b.x - a.x, 2) + math.pow(b.y - a.y, 2));
    final count = math.max(12, (length / 5).round());
    for (var i = 0; i <= count; i++) {
      final t = i / count;
      final x = (a.x + (b.x - a.x) * t).round();
      final y = (a.y + (b.y - a.y) * t).round();
      var strength = 0.0;
      for (var oy = -2; oy <= 2; oy++) {
        for (var ox = -2; ox <= 2; ox++) {
          final sx = x + ox;
          final sy = y + oy;
          if (sx < 0 || sx >= width || sy < 0 || sy >= height) continue;
          final index = sy * width + sx;
          strength = math.max(
            strength,
            math.sqrt(gx[index] * gx[index] + gy[index] * gy[index]),
          );
        }
      }
      samples++;
      if (strength >= threshold) supported++;
    }
    supportByEdge.add(samples == 0 ? 0 : supported / samples);
  }
  return supportByEdge;
}

class _CornerCandidate {
  const _CornerCandidate(this.x, this.y, this.response);

  final int x;
  final int y;
  final double response;
}

bool isValidPerspectiveQuadrilateral(List<double> points) {
  if (points.length != 8) return false;
  var sign = 0;
  for (var i = 0; i < 4; i++) {
    final next = (i + 1) % 4;
    final after = (i + 2) % 4;
    final ax = points[i * 2];
    final ay = points[i * 2 + 1];
    final bx = points[next * 2];
    final by = points[next * 2 + 1];
    final cx = points[after * 2];
    final cy = points[after * 2 + 1];
    if ([ax, ay, bx, by, cx, cy].any((value) => value < 0 || value > 1)) {
      return false;
    }
    final cross = (bx - ax) * (cy - by) - (by - ay) * (cx - bx);
    if (cross.abs() < 0.00001) return false;
    final nextSign = cross.sign.toInt();
    if (sign != 0 && nextSign != sign) return false;
    sign = nextSign;
  }
  return true;
}

List<double> movePerspectiveCorner(
  List<double> points,
  int cornerIndex,
  double dx,
  double dy,
) {
  if (points.length != 8 || cornerIndex < 0 || cornerIndex > 3) {
    throw ArgumentError('A quadrilateral has four corners.');
  }
  final moved = List<double>.of(points);
  final offset = cornerIndex * 2;
  moved[offset] = (moved[offset] + dx).clamp(0.0, 1.0);
  moved[offset + 1] = (moved[offset + 1] + dy).clamp(0.0, 1.0);
  return isValidPerspectiveQuadrilateral(moved) ? moved : points;
}

Uint8List rectifyPerspectiveImage(
  Uint8List encoded,
  List<double> normalizedPoints,
  int rotationTurns,
) {
  if (normalizedPoints.length != 8) {
    throw ArgumentError.value(
      normalizedPoints.length,
      'normalizedPoints',
      'Expected 4 x/y corner pairs.',
    );
  }
  final decoded = img.decodeImage(encoded);
  if (decoded == null) {
    throw const FormatException('Could not decode this image.');
  }
  var image = img.bakeOrientation(decoded);
  final turns = rotationTurns % 4;
  if (turns != 0) image = img.copyRotate(image, angle: turns * 90);

  final points = <(double, double)>[];
  for (var i = 0; i < normalizedPoints.length; i += 2) {
    points.add((
      normalizedPoints[i].clamp(0.0, 1.0) * (image.width - 1),
      normalizedPoints[i + 1].clamp(0.0, 1.0) * (image.height - 1),
    ));
  }
  final topLeft = points[0];
  final topRight = points[1];
  final bottomRight = points[2];
  final bottomLeft = points[3];
  final outputWidth = math.max(
    2,
    math
        .max(_distance(topLeft, topRight), _distance(bottomLeft, bottomRight))
        .round(),
  );
  final outputHeight = math.max(
    2,
    math
        .max(_distance(topLeft, bottomLeft), _distance(topRight, bottomRight))
        .round(),
  );
  final homography = _solveHomography(
    <(double, double)>[
      (0, 0),
      (outputWidth - 1.0, 0),
      (outputWidth - 1.0, outputHeight - 1.0),
      (0, outputHeight - 1.0),
    ],
    <(double, double)>[topLeft, topRight, bottomRight, bottomLeft],
  );

  final output = img.Image(
    width: outputWidth,
    height: outputHeight,
    numChannels: 4,
  );
  for (var y = 0; y < outputHeight; y++) {
    for (var x = 0; x < outputWidth; x++) {
      final denominator = homography[6] * x + homography[7] * y + 1;
      if (denominator.abs() < 1e-12) {
        throw const FormatException('Invalid perspective crop selection.');
      }
      final sourceX =
          (homography[0] * x + homography[1] * y + homography[2]) / denominator;
      final sourceY =
          (homography[3] * x + homography[4] * y + homography[5]) / denominator;
      final pixel = image.getPixelInterpolate(
        sourceX.clamp(0.0, image.width - 1.0),
        sourceY.clamp(0.0, image.height - 1.0),
        interpolation: img.Interpolation.cubic,
      );
      output.setPixelRgba(x, y, pixel.r, pixel.g, pixel.b, pixel.a);
    }
  }
  return Uint8List.fromList(img.encodePng(output));
}

double _distance((double, double) a, (double, double) b) =>
    math.sqrt(math.pow(a.$1 - b.$1, 2) + math.pow(a.$2 - b.$2, 2));

List<double> _solveHomography(
  List<(double, double)> destination,
  List<(double, double)> source,
) {
  final matrix = List.generate(8, (_) => List<double>.filled(9, 0));
  for (var i = 0; i < 4; i++) {
    final (u, v) = destination[i];
    final (x, y) = source[i];
    final rowX = i * 2;
    final rowY = rowX + 1;
    matrix[rowX] = <double>[u, v, 1, 0, 0, 0, -x * u, -x * v, x];
    matrix[rowY] = <double>[0, 0, 0, u, v, 1, -y * u, -y * v, y];
  }
  for (var column = 0; column < 8; column++) {
    var pivot = column;
    for (var row = column + 1; row < 8; row++) {
      if (matrix[row][column].abs() > matrix[pivot][column].abs()) {
        pivot = row;
      }
    }
    if (matrix[pivot][column].abs() < 1e-10) {
      throw const FormatException('Crop corners do not form a valid shape.');
    }
    final swap = matrix[column];
    matrix[column] = matrix[pivot];
    matrix[pivot] = swap;
    final divisor = matrix[column][column];
    for (var j = column; j <= 8; j++) {
      matrix[column][j] /= divisor;
    }
    for (var row = 0; row < 8; row++) {
      if (row == column) continue;
      final factor = matrix[row][column];
      for (var j = column; j <= 8; j++) {
        matrix[row][j] -= factor * matrix[column][j];
      }
    }
  }
  return List<double>.generate(8, (index) => matrix[index][8]);
}
