import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:masterdocumentreader/l10n/l10n_extension.dart';

import 'package:masterdocumentreader/services/image_filter_service.dart';
import 'package:masterdocumentreader/services/image_gallery_service.dart';
import 'package:masterdocumentreader/services/perspective_crop_transform.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/theme/app_theme.dart';
import 'package:masterdocumentreader/widgets/discard_changes_guard.dart';
import 'package:masterdocumentreader/widgets/anchored_banner_ad.dart';

class ImageCropScreen extends StatefulWidget {
  const ImageCropScreen({
    super.key,
    required this.images,
    required this.initialIndex,
    required this.initialRotations,
    required this.existingCrops,
  });

  final List<GalleryImage> images;
  final int initialIndex;
  final Map<String, int> initialRotations;
  final Map<String, Uint8List> existingCrops;

  @override
  State<ImageCropScreen> createState() => _ImageCropScreenState();
}

class _ImageCropScreenState extends State<ImageCropScreen> {
  late int _index;
  late final Map<String, int> _rotations;
  final Map<String, List<Offset>> _corners = <String, List<Offset>>{};
  final Map<String, Size> _sizes = <String, Size>{};
  final Map<String, Uint8List> _previews = <String, Uint8List>{};
  final Map<String, int> _previewRequests = <String, int>{};
  final Set<String> _changed = <String>{};
  bool _saving = false;
  Offset? _activeHandleGlobalPosition;

  GalleryImage get _image => widget.images[_index];
  String get _id => _image.id;
  int get _turns => _rotations[_id] ?? 0;
  List<Offset> get _normalizedCorners =>
      _corners[_id] ??
      const <Offset>[Offset(0, 0), Offset(1, 0), Offset(1, 1), Offset(0, 1)];

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
    _rotations = Map<String, int>.of(widget.initialRotations);
    _loadSize(_image);
  }

  Future<void> _loadSize(GalleryImage image) async {
    final turns = _rotations[image.id] ?? 0;
    final request = (_previewRequests[image.id] ?? 0) + 1;
    _previewRequests[image.id] = request;
    try {
      final existing = widget.existingCrops[image.id];
      final encoded = existing ?? await File(image.path).readAsBytes();
      final preview = await ImageFilterService.cropPreview(
        encoded,
        rotationTurns: turns,
      );
      if (!mounted ||
          _image.id != image.id ||
          _previewRequests[image.id] != request ||
          (_rotations[image.id] ?? 0) != turns) {
        return;
      }
      setState(() {
        _previews[image.id] = preview.bytes;
        _sizes[image.id] = Size(
          preview.width.toDouble(),
          preview.height.toDouble(),
        );
        if (!_corners.containsKey(image.id)) {
          final detected = preview.detectedCorners;
          final normalized = detected ?? const <double>[0, 0, 1, 0, 1, 1, 0, 1];
          _corners[image.id] = List<Offset>.generate(
            4,
            (index) => Offset(normalized[index * 2], normalized[index * 2 + 1]),
          );
        }
      });
    } catch (_) {
      if (mounted && _image.id == image.id) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.couldNotLoadImage)));
      }
    }
  }

  void _goTo(int next) {
    if (next < 0 || next >= widget.images.length || next == _index) return;
    setState(() => _index = next);
    _loadSize(_image);
  }

  void _moveHandle(_CropHandle handle, Offset delta, Size imageSize) {
    final points = List<Offset>.of(_normalizedCorners);
    final dx = delta.dx / imageSize.width;
    final dy = delta.dy / imageSize.height;
    final cornerIndex = switch (handle) {
      _CropHandle.topLeft => 0,
      _CropHandle.topRight => 1,
      _CropHandle.bottomRight => 2,
      _CropHandle.bottomLeft => 3,
      _ => null,
    };
    if (cornerIndex != null) {
      final moved = movePerspectiveCorner(
        points.expand((point) => <double>[point.dx, point.dy]).toList(),
        cornerIndex,
        dx,
        dy,
      );
      setState(() {
        _corners[_id] = List<Offset>.generate(
          4,
          (index) => Offset(moved[index * 2], moved[index * 2 + 1]),
        );
        _changed.add(_id);
      });
      return;
    }
    final edge = switch (handle) {
      _CropHandle.top => (0, 1),
      _CropHandle.right => (1, 2),
      _CropHandle.bottom => (3, 2),
      _CropHandle.left => (0, 3),
      _ => null,
    };
    if (edge == null) return;

    final (first, second) = edge;
    final start = Offset(
      points[first].dx * imageSize.width,
      points[first].dy * imageSize.height,
    );
    final end = Offset(
      points[second].dx * imageSize.width,
      points[second].dy * imageSize.height,
    );
    final tangent = end - start;
    final length = tangent.distance;
    if (length <= 0) return;
    var outward = Offset(tangent.dy, -tangent.dx) / length;
    final midpoint = (start + end) / 2;
    final oppositeMidpoint = switch (handle) {
      _CropHandle.top => Offset(
        (points[2].dx + points[3].dx) * imageSize.width / 2,
        (points[2].dy + points[3].dy) * imageSize.height / 2,
      ),
      _CropHandle.right => Offset(
        (points[0].dx + points[3].dx) * imageSize.width / 2,
        (points[0].dy + points[3].dy) * imageSize.height / 2,
      ),
      _CropHandle.bottom => Offset(
        (points[0].dx + points[1].dx) * imageSize.width / 2,
        (points[0].dy + points[1].dy) * imageSize.height / 2,
      ),
      _CropHandle.left => Offset(
        (points[1].dx + points[2].dx) * imageSize.width / 2,
        (points[1].dy + points[2].dy) * imageSize.height / 2,
      ),
      _ => midpoint,
    };
    if ((oppositeMidpoint - midpoint).dx * outward.dx +
            (oppositeMidpoint - midpoint).dy * outward.dy >
        0) {
      outward = -outward;
    }
    final movement = delta.dx * outward.dx + delta.dy * outward.dy;
    final availableInward = math.max(
      0.0,
      (oppositeMidpoint - midpoint).dx * -outward.dx +
          (oppositeMidpoint - midpoint).dy * -outward.dy -
          math.min(24.0, (oppositeMidpoint - midpoint).distance),
    );
    var distance = movement
        .clamp(-availableInward, double.infinity)
        .toDouble();
    final normalizedMovement = Offset(
      outward.dx * distance / imageSize.width,
      outward.dy * distance / imageSize.height,
    );
    // Keep both endpoints within the image while preserving the edge shape.
    var boundaryScale = 1.0;
    for (final index in <int>[first, second]) {
      final point = points[index];
      final move = normalizedMovement;
      if (move.dx > 0) {
        boundaryScale = math
            .min(boundaryScale, (1 - point.dx) / move.dx)
            .toDouble();
      } else if (move.dx < 0) {
        boundaryScale = math.min(boundaryScale, -point.dx / move.dx)
            .toDouble();
      }
      if (move.dy > 0) {
        boundaryScale = math
            .min(boundaryScale, (1 - point.dy) / move.dy)
            .toDouble();
      } else if (move.dy < 0) {
        boundaryScale = math.min(boundaryScale, -point.dy / move.dy)
            .toDouble();
      }
    }
    distance *= boundaryScale.clamp(0.0, 1.0).toDouble();
    final normalizedDelta = Offset(
      outward.dx * distance / imageSize.width,
      outward.dy * distance / imageSize.height,
    );
    points[first] = points[first] + normalizedDelta;
    points[second] = points[second] + normalizedDelta;

    // Edge endpoints move together along the edge's outward screen normal.
    // This keeps rotated images and perspective quadrilaterals consistent.
    if (!isValidPerspectiveQuadrilateral(
      points.expand((point) => <double>[point.dx, point.dy]).toList(),
    )) {
      return;
    }
    setState(() {
      _corners[_id] = points;
      _changed.add(_id);
    });
  }

  Future<void> _confirmCrop() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final crops = <String, Uint8List>{};
      for (final image in widget.images) {
        if (!_changed.contains(image.id)) continue;
        final points =
            _corners[image.id] ??
            const <Offset>[
              Offset(0, 0),
              Offset(1, 0),
              Offset(1, 1),
              Offset(0, 1),
            ];
        final existing = widget.existingCrops[image.id];
        final encoded = existing ?? await File(image.path).readAsBytes();
        crops[image.id] = await ImageFilterService.cropBytes(
          encoded,
          ImageCropQuadrilateral(
            topLeftX: points[0].dx,
            topLeftY: points[0].dy,
            topRightX: points[1].dx,
            topRightY: points[1].dy,
            bottomRightX: points[2].dx,
            bottomRightY: points[2].dy,
            bottomLeftX: points[3].dx,
            bottomLeftY: points[3].dy,
            rotationTurns: _rotations[image.id] ?? 0,
          ),
        );
      }
      if (mounted) Navigator.of(context).pop(crops);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.couldNotCropImages)));
    }
  }

  void _rotate(int delta) {
    setState(() {
      var points = List<Offset>.of(_normalizedCorners);
      if (delta > 0) {
        points = <Offset>[
          _rotateClockwise(points[3]),
          _rotateClockwise(points[0]),
          _rotateClockwise(points[1]),
          _rotateClockwise(points[2]),
        ];
      } else {
        points = <Offset>[
          _rotateCounterClockwise(points[1]),
          _rotateCounterClockwise(points[2]),
          _rotateCounterClockwise(points[3]),
          _rotateCounterClockwise(points[0]),
        ];
      }
      _corners[_id] = points;
      _rotations[_id] = (_turns + delta) % 4;
      _changed.add(_id);
      _previews.remove(_id);
      _sizes.remove(_id);
    });
    _loadSize(_image);
  }

  Offset _rotateClockwise(Offset point) => Offset(1 - point.dy, point.dx);

  Offset _rotateCounterClockwise(Offset point) =>
      Offset(point.dy, 1 - point.dx);

  @override
  Widget build(BuildContext context) => DiscardChangesGuard(
    hasChanges: _changed.isNotEmpty,
    isBusy: _saving,
    child: Scaffold(
      backgroundColor: AppTheme.backgroundOf(context),
      bottomNavigationBar: const BottomAdBar(),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            _buildHeader(),
            Expanded(child: _buildImageArea()),
            _buildPageCounter(),
            const SizedBox(height: 26),
            _buildRotationControls(),
          ],
        ),
      ),
    ),
  );

  Widget _buildHeader() => Container(
    color: AppTheme.cardOf(context),
    child: SafeArea(
      bottom: false,
      child: SizedBox(
        height: 56,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            children: [
              IconButton(
                tooltip: context.l10n.back,
                onPressed: _saving
                    ? null
                    : () => Navigator.of(context).maybePop(),
                icon: Icon(
                  Icons.arrow_back_ios_new,
                  color: AppTheme.textPrimaryOf(context),
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: SizedBox(
                  width: 60,
                  height: 34,
                  child: Tooltip(
                    message: context.l10n.done,
                    child: FilledButton(
                      onPressed: _saving ? null : _confirmCrop,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.selectedBlue,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: _saving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.check, size: 24),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _buildImageArea() {
    final media = MediaQuery.of(context);
    final horizontalInset = math
        .max(
          math.max(
            media.systemGestureInsets.left,
            media.systemGestureInsets.right,
          ),
          media.size.width * 0.06,
        )
        .toDouble();
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalInset),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final sourceSize = _sizes[_id];
          if (sourceSize == null) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.selectedBlue),
            );
          }
          final scale = math.min(
            constraints.maxWidth / sourceSize.width,
            constraints.maxHeight / sourceSize.height,
          );
          final width = sourceSize.width * scale;
          final height = sourceSize.height * scale;
          final imageRect = Rect.fromLTWH(
            (constraints.maxWidth - width) / 2,
            (constraints.maxHeight - height) / 2,
            width,
            height,
          );
          final polygon = _normalizedCorners
              .map(
                (point) => Offset(
                  imageRect.left + point.dx * imageRect.width,
                  imageRect.top + point.dy * imageRect.height,
                ),
              )
              .toList(growable: false);
          final preview = _previews[_id];
          if (preview == null) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.selectedBlue),
            );
          }
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fromRect(
                rect: imageRect,
                child: Image.memory(
                  preview,
                  fit: BoxFit.fill,
                  filterQuality: FilterQuality.medium,
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _CropOverlayPainter(imageRect, polygon),
                  ),
                ),
              ),
              for (final handle in _CropHandle.values)
                _buildHandle(handle, polygon, imageRect.size),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHandle(
    _CropHandle handle,
    List<Offset> polygon,
    Size imageSize,
  ) {
    final isCorner = switch (handle) {
      _CropHandle.topLeft ||
      _CropHandle.topRight ||
      _CropHandle.bottomLeft ||
      _CropHandle.bottomRight => true,
      _ => false,
    };
    final handleSize = isCorner ? const Size(20, 20) : const Size(70, 13);
    final center = switch (handle) {
      _CropHandle.topLeft => polygon[0],
      _CropHandle.top => (polygon[0] + polygon[1]) / 2,
      _CropHandle.topRight => polygon[1],
      _CropHandle.right => (polygon[1] + polygon[2]) / 2,
      _CropHandle.bottomRight => polygon[2],
      _CropHandle.bottom => (polygon[2] + polygon[3]) / 2,
      _CropHandle.bottomLeft => polygon[3],
      _CropHandle.left => (polygon[3] + polygon[0]) / 2,
    };
    final edgeAngle = switch (handle) {
      _CropHandle.top => _edgeAngle(polygon[0], polygon[1]),
      _CropHandle.right => _edgeAngle(polygon[1], polygon[2]),
      _CropHandle.bottom => _edgeAngle(polygon[3], polygon[2]),
      _CropHandle.left => _edgeAngle(polygon[0], polygon[3]),
      _ => 0.0,
    };
    return Positioned(
      left: center.dx - handleSize.width / 2,
      top: center.dy - handleSize.height / 2,
      width: handleSize.width,
      height: handleSize.height,
      child: Transform.rotate(
        angle: edgeAngle,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onPanStart: (details) {
            _activeHandleGlobalPosition = details.globalPosition;
          },
          onPanUpdate: (details) {
            final previous = _activeHandleGlobalPosition;
            _activeHandleGlobalPosition = details.globalPosition;
            if (previous != null) {
              _moveHandle(
                handle,
                details.globalPosition - previous,
                imageSize,
              );
            }
          },
          onPanEnd: (_) => _activeHandleGlobalPosition = null,
          onPanCancel: () => _activeHandleGlobalPosition = null,
          child: Center(
            child: Container(
              width: handleSize.width,
              height: handleSize.height,
              decoration: BoxDecoration(
                color: isCorner ? Colors.white : AppColors.selectedBlue,
                border: Border.all(color: AppColors.selectedBlue, width: 2.5),
                borderRadius: BorderRadius.circular(isCorner ? 20 : 8),
              ),
            ),
          ),
        ),
      ),
    );
  }

  double _edgeAngle(Offset start, Offset end) =>
      math.atan2(end.dy - start.dy, end.dx - start.dx);

  Widget _buildPageCounter() => Container(
    height: 34,
    padding: const EdgeInsets.symmetric(horizontal: 8),
    decoration: BoxDecoration(
      color: AppColors.mainGrey,
      borderRadius: BorderRadius.circular(9),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: context.l10n.back,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 20, minHeight: 28),
          onPressed: _index > 0 ? () => _goTo(_index - 1) : null,
          icon: Icon(
            Icons.chevron_left,
            color: _index > 0 ? Colors.white : Colors.white38,
            size: 24,
          ),
        ),
        Semantics(
          label: context.l10n.imageOfTotal(_index + 1, widget.images.length),
          excludeSemantics: true,
          child: Text(
            '${_index + 1}/${widget.images.length}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        IconButton(
          tooltip: context.l10n.next,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 24, minHeight: 28),
          onPressed: _index + 1 < widget.images.length
              ? () => _goTo(_index + 1)
              : null,
          icon: Icon(
            Icons.chevron_right,
            color: _index + 1 < widget.images.length
                ? Colors.white
                : Colors.white38,
            size: 24,
          ),
        ),
      ],
    ),
  );

  Widget _buildRotationControls() => Container(
    height: 70,
    width: double.infinity,
    color: AppTheme.cardOf(context),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _RotationButton(
          icon: Icons.rotate_left,
          label: context.l10n.leftLabel,
          onTap: _saving ? null : () => _rotate(-1),
        ),
        _RotationButton(
          icon: Icons.rotate_right,
          label: context.l10n.rightLabel,
          onTap: _saving ? null : () => _rotate(1),
        ),
      ],
    ),
  );
}

enum _CropHandle {
  topLeft,
  top,
  topRight,
  right,
  bottomRight,
  bottom,
  bottomLeft,
  left,
}

class _CropOverlayPainter extends CustomPainter {
  const _CropOverlayPainter(this.imageRect, this.cropRect);

  final Rect imageRect;
  final List<Offset> cropRect;

  @override
  void paint(Canvas canvas, Size size) {
    final cropPath = Path()
      ..moveTo(cropRect[0].dx, cropRect[0].dy)
      ..lineTo(cropRect[1].dx, cropRect[1].dy)
      ..lineTo(cropRect[2].dx, cropRect[2].dy)
      ..lineTo(cropRect[3].dx, cropRect[3].dy)
      ..close();
    // Even-odd fill makes the crop polygon a true transparent hole in the
    // uniform dimming path, including when its edges touch the image bounds.
    final outsideMask = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(imageRect)
      ..addPath(cropPath, Offset.zero);
    canvas.drawPath(
      outsideMask,
      Paint()..color = Colors.black.withValues(alpha: 0.5),
    );
    canvas.drawPath(
      cropPath,
      Paint()
        ..color = AppColors.selectedBlue
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
  }

  @override
  bool shouldRepaint(covariant _CropOverlayPainter oldDelegate) =>
      imageRect != oldDelegate.imageRect ||
      !_samePoints(cropRect, oldDelegate.cropRect);

  bool _samePoints(List<Offset> a, List<Offset> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

class _RotationButton extends StatelessWidget {
  const _RotationButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: AppTheme.textPrimaryOf(context), size: 25),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            color: AppTheme.textPrimaryOf(context),
            fontSize: 14,
          ),
        ),
      ],
    ),
  );
}
