import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'services/image_filter_service.dart';
import 'services/image_gallery_service.dart';
import 'theme/app_colors.dart';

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
  final Map<String, Rect> _bounds = <String, Rect>{};
  final Map<String, Size> _sizes = <String, Size>{};
  final Set<String> _changed = <String>{};
  bool _saving = false;

  GalleryImage get _image => widget.images[_index];
  String get _id => _image.id;
  int get _turns => _rotations[_id] ?? 0;
  Rect get _normalizedBounds => _bounds[_id] ?? const Rect.fromLTRB(0, 0, 1, 1);

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
    _rotations = Map<String, int>.of(widget.initialRotations);
    _loadSize(_image);
  }

  Future<void> _loadSize(GalleryImage image) async {
    try {
      final existing = widget.existingCrops[image.id];
      final dimensions = existing == null
          ? await ImageFilterService.imageDimensions(image)
          : await ImageFilterService.imageDimensionsFromBytes(existing);
      if (!mounted || _image.id != image.id) return;
      setState(
        () => _sizes[image.id] = Size(
          dimensions.width.toDouble(),
          dimensions.height.toDouble(),
        ),
      );
    } catch (_) {
      if (mounted && _image.id == image.id) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not load this image.')),
        );
      }
    }
  }

  void _goTo(int next) {
    if (next < 0 || next >= widget.images.length || next == _index) return;
    setState(() => _index = next);
    _loadSize(_image);
  }

  void _moveHandle(_CropHandle handle, Offset delta, Size imageSize) {
    final old = _normalizedBounds;
    final dx = delta.dx / imageSize.width;
    final dy = delta.dy / imageSize.height;
    var left = old.left;
    var top = old.top;
    var right = old.right;
    var bottom = old.bottom;
    const minimum = 0.06;

    if (handle == _CropHandle.topLeft ||
        handle == _CropHandle.left ||
        handle == _CropHandle.bottomLeft) {
      left = (left + dx).clamp(0.0, right - minimum);
    }
    if (handle == _CropHandle.topRight ||
        handle == _CropHandle.right ||
        handle == _CropHandle.bottomRight) {
      right = (right + dx).clamp(left + minimum, 1.0);
    }
    if (handle == _CropHandle.topLeft ||
        handle == _CropHandle.top ||
        handle == _CropHandle.topRight) {
      top = (top + dy).clamp(0.0, bottom - minimum);
    }
    if (handle == _CropHandle.bottomLeft ||
        handle == _CropHandle.bottom ||
        handle == _CropHandle.bottomRight) {
      bottom = (bottom + dy).clamp(top + minimum, 1.0);
    }
    setState(() {
      _bounds[_id] = Rect.fromLTRB(left, top, right, bottom);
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
        final bounds = _bounds[image.id] ?? const Rect.fromLTRB(0, 0, 1, 1);
        final existing = widget.existingCrops[image.id];
        final encoded = existing ?? await File(image.path).readAsBytes();
        crops[image.id] = await ImageFilterService.cropBytes(
          encoded,
          ImageCropBounds(
            left: bounds.left,
            top: bounds.top,
            right: bounds.right,
            bottom: bounds.bottom,
            rotationTurns: _rotations[image.id] ?? 0,
          ),
        );
      }
      if (mounted) Navigator.of(context).pop(crops);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not crop the selected images.')),
      );
    }
  }

  void _rotate(int delta) {
    setState(() {
      _rotations[_id] = (_turns + delta) % 4;
      _changed.add(_id);
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.mainBackground,
    body: SafeArea(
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
  );

  Widget _buildHeader() => Container(
    height: 56,
    color: AppColors.cardBackground,
    padding: const EdgeInsets.symmetric(horizontal: 4),
    child: Row(
      children: [
        IconButton(
          tooltip: 'Back',
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
        ),
        const Spacer(),
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: SizedBox(
            width: 60,
            height: 34,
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
      ],
    ),
  );

  Widget _buildImageArea() => LayoutBuilder(
    builder: (context, constraints) {
      final sourceSize = _sizes[_id];
      if (sourceSize == null) {
        return const Center(
          child: CircularProgressIndicator(color: AppColors.selectedBlue),
        );
      }
      final rotatedSize = _turns.isOdd
          ? Size(sourceSize.height, sourceSize.width)
          : sourceSize;
      final scale = math.min(
        constraints.maxWidth / rotatedSize.width,
        constraints.maxHeight / rotatedSize.height,
      );
      final width = rotatedSize.width * scale;
      final height = rotatedSize.height * scale;
      final imageRect = Rect.fromLTWH(
        (constraints.maxWidth - width) / 2,
        (constraints.maxHeight - height) / 2,
        width,
        height,
      );
      final normalized = _normalizedBounds;
      final cropRect = Rect.fromLTRB(
        imageRect.left + normalized.left * imageRect.width,
        imageRect.top + normalized.top * imageRect.height,
        imageRect.left + normalized.right * imageRect.width,
        imageRect.top + normalized.bottom * imageRect.height,
      );
      return Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fromRect(
            rect: imageRect,
            child: RotatedBox(
              quarterTurns: _turns,
              child: widget.existingCrops[_id] == null
                  ? Image.file(
                      File(_image.path),
                      fit: BoxFit.fill,
                      filterQuality: FilterQuality.medium,
                    )
                  : Image.memory(
                      widget.existingCrops[_id]!,
                      fit: BoxFit.fill,
                      filterQuality: FilterQuality.medium,
                    ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _CropOverlayPainter(imageRect, cropRect),
              ),
            ),
          ),
          for (final handle in _CropHandle.values)
            _buildHandle(handle, cropRect, imageRect.size),
        ],
      );
    },
  );

  Widget _buildHandle(_CropHandle handle, Rect cropRect, Size imageSize) {
    final isCorner = switch (handle) {
      _CropHandle.topLeft ||
      _CropHandle.topRight ||
      _CropHandle.bottomLeft ||
      _CropHandle.bottomRight => true,
      _ => false,
    };
    final isHorizontal =
        handle == _CropHandle.top || handle == _CropHandle.bottom;
    final handleSize = isCorner
        ? const Size(20, 20)
        : isHorizontal
        ? const Size(70, 13)
        : const Size(13, 70);
    final center = switch (handle) {
      _CropHandle.topLeft => cropRect.topLeft,
      _CropHandle.top => Offset(cropRect.center.dx, cropRect.top),
      _CropHandle.topRight => cropRect.topRight,
      _CropHandle.right => Offset(cropRect.right, cropRect.center.dy),
      _CropHandle.bottomRight => cropRect.bottomRight,
      _CropHandle.bottom => Offset(cropRect.center.dx, cropRect.bottom),
      _CropHandle.bottomLeft => cropRect.bottomLeft,
      _CropHandle.left => Offset(cropRect.left, cropRect.center.dy),
    };
    return Positioned(
      left: center.dx - handleSize.width / 2,
      top: center.dy - handleSize.height / 2,
      width: handleSize.width,
      height: handleSize.height,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onPanUpdate: (details) => _moveHandle(handle, details.delta, imageSize),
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
    );
  }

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
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 20, minHeight: 28),
          onPressed: _index > 0 ? () => _goTo(_index - 1) : null,
          icon: Icon(
            Icons.chevron_left,
            color: _index > 0 ? Colors.white : Colors.white38,
            size: 24,
          ),
        ),
        Text(
          '${_index + 1}/${widget.images.length}',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        IconButton(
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
    color: AppColors.cardBackground,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _RotationButton(
          icon: Icons.rotate_left,
          label: 'Left',
          onTap: _saving ? null : () => _rotate(-1),
        ),
        _RotationButton(
          icon: Icons.rotate_right,
          label: 'Right',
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
  final Rect cropRect;

  @override
  void paint(Canvas canvas, Size size) {
    final mask = Path.combine(
      PathOperation.difference,
      Path()..addRect(imageRect),
      Path()..addRect(cropRect),
    );
    canvas.drawPath(
      mask,
      Paint()..color = Colors.black.withValues(alpha: 0.46),
    );
    canvas.drawRect(
      cropRect,
      Paint()
        ..color = AppColors.selectedBlue
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
  }

  @override
  bool shouldRepaint(covariant _CropOverlayPainter oldDelegate) =>
      imageRect != oldDelegate.imageRect || cropRect != oldDelegate.cropRect;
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
        Icon(icon, color: Colors.white, size: 25),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 14)),
      ],
    ),
  );
}
