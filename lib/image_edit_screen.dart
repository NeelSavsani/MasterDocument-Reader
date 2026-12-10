import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'services/image_gallery_service.dart';
import 'theme/app_colors.dart';

class ImageEditScreen extends StatefulWidget {
  const ImageEditScreen({
    super.key,
    required this.images,
    required this.albumName,
    required this.onImageRemoved,
  });

  final List<GalleryImage> images;
  final String albumName;
  final ValueChanged<GalleryImage> onImageRemoved;

  @override
  State<ImageEditScreen> createState() => _ImageEditScreenState();
}

class _ImageEditScreenState extends State<ImageEditScreen> {
  late final PageController _pageController;
  late final List<GalleryImage> _images;
  final Map<String, Size> _imageSizes = <String, Size>{};
  int _currentIndex = 0;
  int _rotationTurns = 0;
  bool _applyToAll = false;
  bool _compareOriginal = false;
  String _selectedFilter = 'Original';

  static const _filters = [
    'Original',
    'Auto',
    'Docs',
    'Color',
    'Image',
    'Super',
    'Enhance',
    'Enhance2',
    'B&W',
    'B&W2',
    'Gray',
    'Invert'
  ];

  @override
  void initState() {
    super.initState();
    _images = List.of(widget.images);
    _pageController = PageController(viewportFraction: 0.88);
    _loadImageSize(_images.first);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _removeCurrentImage() {
    final removed = _images.removeAt(_currentIndex);
    widget.onImageRemoved(removed);
    if (_images.isEmpty) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      if (_currentIndex >= _images.length) _currentIndex = _images.length - 1;
      _rotationTurns = 0;
      _compareOriginal = false;
    });
    _pageController.jumpToPage(_currentIndex);
    _loadImageSize(_images[_currentIndex]);
  }

  Future<void> _loadImageSize(GalleryImage image) async {
    if (_imageSizes.containsKey(image.id)) return;
    try {
      final decoded = await decodeImageFromList(
        await File(image.path).readAsBytes(),
      );
      final size = Size(decoded.width.toDouble(), decoded.height.toDouble());
      decoded.dispose();
      if (!mounted) return;
      _imageSizes[image.id] = size;
      if (_images.isNotEmpty && _images[_currentIndex].id == image.id) {
        setState(() {});
      }
    } catch (_) {
      // Keep the preview usable if the source image can't be decoded.
    }
  }

  void _goToImage(int index) {
    if (index < 0 || index >= _images.length) return;
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Scaffold(
      backgroundColor: AppColors.mainBackground,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(child: _buildImageCarousel()),
            _buildPageCounter(),
            const SizedBox(height: 22),
            _buildEditingPanel(bottomInset),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() => Container(
    height: 56,
    color: AppColors.cardBackground,
    padding: const EdgeInsets.symmetric(horizontal: 4),
    child: Row(
      children: [
        IconButton(
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.white,
            size: 22,
          ),
        ),
        const Spacer(),
        IconButton(
          tooltip: 'Add images',
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.add_circle_outline, color: Colors.white),
        ),
      ],
    ),
  );

  Widget _buildImageCarousel() => PageView.builder(
    controller: _pageController,
    itemCount: _images.length,
    onPageChanged: (index) {
      setState(() {
        _currentIndex = index;
        _rotationTurns = 0;
        _compareOriginal = false;
      });
      _loadImageSize(_images[index]);
    },
    itemBuilder: (context, index) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final sourceSize = _imageSizes[_images[index].id];
          final isCurrent = index == _currentIndex;
          final displayedSize = sourceSize == null
              ? null
              : _rotationTurns.isOdd && isCurrent
              ? Size(sourceSize.height, sourceSize.width)
              : sourceSize;
          var displayedWidth = 0.0;
          var displayedHeight = 0.0;
          if (displayedSize != null && displayedSize.width > 0) {
            final scale = math.min(
              constraints.maxWidth / displayedSize.width,
              constraints.maxHeight / displayedSize.height,
            );
            displayedWidth = displayedSize.width * scale;
            displayedHeight = displayedSize.height * scale;
          }

          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: Center(
                  child: ColorFiltered(
                    colorFilter: _compareOriginal || !isCurrent
                        ? _filterColor('Original')
                        : _filterColor(_selectedFilter),
                    child: RotatedBox(
                      quarterTurns: _compareOriginal || !isCurrent
                          ? 0
                          : _rotationTurns,
                      child: Image.file(
                        File(_images[index].path),
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(
                              Icons.broken_image_outlined,
                              color: AppColors.mainGrey,
                              size: 56,
                            ),
                      ),
                    ),
                  ),
                ),
              ),
              if (isCurrent && displayedWidth > 0)
                Positioned(
                  left: (constraints.maxWidth - displayedWidth) / 2 - 10,
                  top: (constraints.maxHeight - displayedHeight) / 2 - 10,
                  child: GestureDetector(
                    onTap: _removeCurrentImage,
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: const BoxDecoration(
                        color: AppColors.mainGrey,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    ),
  );

  Widget _buildPageCounter() => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Container(
        height: 34,
        padding: const EdgeInsets.symmetric(horizontal: 9),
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
              onPressed: _currentIndex > 0
                  ? () => _goToImage(_currentIndex - 1)
                  : null,
              icon: Icon(
                Icons.chevron_left,
                color: _currentIndex > 0 ? Colors.white : Colors.white38,
                size: 24,
              ),
            ),
            Text(
              '${_currentIndex + 1}/${_images.length}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 24, minHeight: 28),
              onPressed: _currentIndex + 1 < _images.length
                  ? () => _goToImage(_currentIndex + 1)
                  : null,
              icon: Icon(
                Icons.chevron_right,
                color: _currentIndex + 1 < _images.length
                    ? Colors.white
                    : Colors.white38,
                size: 24,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(width: 70),
      GestureDetector(
        onLongPressStart: (_) => setState(() => _compareOriginal = true),
        onLongPressEnd: (_) => setState(() => _compareOriginal = false),
        onLongPressCancel: () => setState(() => _compareOriginal = false),
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: AppColors.mainGrey,
            borderRadius: BorderRadius.circular(7),
          ),
          child: const Icon(Icons.compare, color: Colors.white, size: 22),
        ),
      ),
    ],
  );

  Widget _buildEditingPanel(double bottomInset) => Container(
    padding: EdgeInsets.fromLTRB(14, 8, 14, 10 + bottomInset),
    decoration: const BoxDecoration(
      color: AppColors.cardBackground,
      border: Border(top: BorderSide(color: Color(0xFF292E38))),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: () => setState(() => _applyToAll = !_applyToAll),
          child: Row(
            children: [
              SizedBox(
                width: 23,
                height: 23,
                child: Checkbox(
                  value: _applyToAll,
                  onChanged: (value) =>
                      setState(() => _applyToAll = value ?? false),
                  side: const BorderSide(color: Colors.white, width: 2),
                  activeColor: AppColors.selectedBlue,
                  checkColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5),
                  ),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
              const SizedBox(width: 7),
              const Text(
                'Apply to all',
                style: TextStyle(color: Colors.white, fontSize: 13),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 64,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _filters.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final filter = _filters[index];
              final selected = filter == _selectedFilter;
              return GestureDetector(
                onTap: () => setState(() => _selectedFilter = filter),
                child: Container(
                  width: 60,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: selected
                          ? AppColors.selectedBlue
                          : AppColors.mainGrey,
                      width: selected ? 1.5 : 1,
                    ),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Column(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(5),
                          ),
                          child: ColorFiltered(
                            colorFilter: _filterColor(filter),
                            child: Image.file(
                              File(_images[_currentIndex].path),
                              width: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  const ColoredBox(
                                    color: AppColors.mainBackground,
                                  ),
                            ),
                          ),
                        ),
                      ),
                      Container(
                        height: 17,
                        alignment: Alignment.center,
                        color: selected
                            ? AppColors.selectedBlue
                            : AppColors.mainBackground,
                        child: Text(
                          filter,
                          maxLines: 1,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _BottomAction(
                icon: Icons.rotate_right,
                label: 'Rotate',
                onTap: () =>
                    setState(() => _rotationTurns = (_rotationTurns + 1) % 4),
              ),
            ),
            Expanded(
              child: _BottomAction(
                icon: Icons.crop,
                label: 'Crop',
                onTap: () {},
              ),
            ),
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: SizedBox(
                  height: 40,
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.selectedBlue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 22),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      textStyle: const TextStyle(fontSize: 16),
                    ),
                    child: const Text('Done'),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  );

  ColorFilter _filterColor(String filter) {
    final matrix = switch (filter) {
      'Auto' => const <double>[
        1.12,
        0,
        0,
        0,
        8,
        0,
        1.12,
        0,
        0,
        8,
        0,
        0,
        1.12,
        0,
        8,
        0,
        0,
        0,
        1,
        0,
      ],
      'Docs' => const <double>[
        0.75,
        0,
        0,
        0,
        55,
        0,
        0.75,
        0,
        0,
        55,
        0,
        0,
        0.75,
        0,
        55,
        0,
        0,
        0,
        1,
        0,
      ],
      'Color' => const <double>[
        1.35,
        0,
        0,
        0,
        0,
        0,
        1.35,
        0,
        0,
        0,
        0,
        0,
        1.35,
        0,
        0,
        0,
        0,
        0,
        1,
        0,
      ],
      'Image' => const <double>[
        0.95,
        0,
        0,
        0,
        0,
        0,
        0.98,
        0,
        0,
        0,
        0,
        0,
        1.05,
        0,
        0,
        0,
        0,
        0,
        1,
        0,
      ],
      'Super' => const <double>[
        1.25,
        0,
        0,
        0,
        0,
        0,
        1.25,
        0,
        0,
        0,
        0,
        0,
        1.25,
        0,
        0,
        0,
        0,
        0,
        1,
        0,
      ],
      _ => const <double>[
        1,
        0,
        0,
        0,
        0,
        0,
        1,
        0,
        0,
        0,
        0,
        0,
        1,
        0,
        0,
        0,
        0,
        0,
        1,
        0,
      ],
    };
    return ColorFilter.matrix(matrix);
  }
}

class _BottomAction extends StatelessWidget {
  const _BottomAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white, size: 25),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 14)),
      ],
    ),
  );
}
