import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:masterdocumentreader/l10n/l10n_extension.dart';

import 'package:masterdocumentreader/screens/image_tools/image_crop_screen.dart';
import 'package:masterdocumentreader/screens/image_tools/doodle_editor_screen.dart';
import 'package:masterdocumentreader/screens/image_tools/text_editor_screen.dart';
import 'package:masterdocumentreader/services/image_gallery_service.dart';
import 'package:masterdocumentreader/services/image_filter_service.dart';
import 'package:masterdocumentreader/screens/image_tools/image_to_pdf_sort_screen.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/theme/app_theme.dart';
import 'package:masterdocumentreader/widgets/discard_changes_guard.dart';
import 'package:masterdocumentreader/widgets/anchored_banner_ad.dart';

typedef _ImagePreviewKey = ({
  String imageId,
  ImageFilterPreset filter,
  int sourceRevision,
});

class ImageEditScreen extends StatefulWidget {
  const ImageEditScreen({
    super.key,
    required this.images,
    required this.albumName,
    required this.onImageRemoved,
    required this.onImageAdded,
  });

  final List<GalleryImage> images;
  final String albumName;
  final ValueChanged<GalleryImage> onImageRemoved;
  final ValueChanged<GalleryImage> onImageAdded;

  @override
  State<ImageEditScreen> createState() => _ImageEditScreenState();
}

class _ImageEditScreenState extends State<ImageEditScreen> {
  late final PageController _pageController;
  late final List<GalleryImage> _images;
  final Map<String, Size> _imageSizes = <String, Size>{};
  final Map<String, ImageFilterPreset> _imageFilters =
      <String, ImageFilterPreset>{};
  final Map<String, int> _imageRotationTurns = <String, int>{};
  final Map<String, Uint8List> _imageCrops = <String, Uint8List>{};
  final Map<String, Uint8List> _imageDoodles = <String, Uint8List>{};
  final Map<String, int> _imageSourceRevisions = <String, int>{};
  final Map<_ImagePreviewKey, Uint8List> _imagePreviewCache =
      <_ImagePreviewKey, Uint8List>{};
  final Map<_ImagePreviewKey, Future<Uint8List>> _pendingImagePreviews =
      <_ImagePreviewKey, Future<Uint8List>>{};
  static const int _maxCachedImagePreviews = 8;
  int _currentIndex = 0;
  int _rotationTurns = 0;
  bool _applyToAll = false;
  bool _compareOriginal = false;
  bool _previewLoading = false;
  bool _saving = false;
  String? _previewError;
  int _previewRequest = 0;
  ImageFilterPreset _selectedFilter = ImageFilterPreset.original;

  bool get _hasUncommittedEdits {
    if (_images.length != widget.images.length) return true;
    for (var index = 0; index < _images.length; index++) {
      if (_images[index].id != widget.images[index].id) return true;
    }
    return _imageFilters.values.any(
          (filter) => filter != ImageFilterPreset.original,
        ) ||
        _imageRotationTurns.values.any((turns) => turns % 4 != 0) ||
        _imageCrops.isNotEmpty ||
        _imageDoodles.isNotEmpty;
  }

  Uint8List? _editedSourceBytes(String id) =>
      _imageDoodles[id] ?? _imageCrops[id];

  _ImagePreviewKey _previewKey(String imageId, ImageFilterPreset filter) => (
    imageId: imageId,
    filter: filter,
    sourceRevision: _imageSourceRevisions[imageId] ?? 0,
  );

  Uint8List? _cachedImagePreview(String imageId, ImageFilterPreset filter) {
    final key = _previewKey(imageId, filter);
    final bytes = _imagePreviewCache.remove(key);
    if (bytes != null) _imagePreviewCache[key] = bytes;
    return bytes;
  }

  bool _hasCachedImagePreview(String imageId, ImageFilterPreset filter) =>
      _imagePreviewCache.containsKey(_previewKey(imageId, filter));

  void _invalidateImagePreviews(String imageId) {
    _previewRequest++;
    _imageSourceRevisions[imageId] = (_imageSourceRevisions[imageId] ?? 0) + 1;
    _imagePreviewCache.removeWhere((key, _) => key.imageId == imageId);
  }

  Future<Uint8List> _ensureImagePreview(
    GalleryImage image,
    ImageFilterPreset filter,
  ) async {
    final key = _previewKey(image.id, filter);
    final cached = _cachedImagePreview(image.id, filter);
    if (cached != null) return cached;
    final pending = _pendingImagePreviews[key];
    if (pending != null) return pending;

    final processing = ImageFilterService.preview(
      image,
      filter,
      sourceBytes: _editedSourceBytes(image.id),
    );
    _pendingImagePreviews[key] = processing;
    try {
      final bytes = await processing;
      if ((_imageSourceRevisions[image.id] ?? 0) == key.sourceRevision) {
        _imagePreviewCache[key] = bytes;
        while (_imagePreviewCache.length > _maxCachedImagePreviews) {
          _imagePreviewCache.remove(_imagePreviewCache.keys.first);
        }
        if (mounted) setState(() {});
      }
      return bytes;
    } finally {
      if (identical(_pendingImagePreviews[key], processing)) {
        _pendingImagePreviews.remove(key);
      }
    }
  }

  void _prefetchImagePreview(GalleryImage image, ImageFilterPreset filter) {
    if (_hasCachedImagePreview(image.id, filter) ||
        _pendingImagePreviews.containsKey(_previewKey(image.id, filter))) {
      return;
    }
    unawaited(
      _ensureImagePreview(image, filter).catchError((_) => Uint8List(0)),
    );
  }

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
    _previewRequest++;
    _imageFilters.remove(removed.id);
    _imageRotationTurns.remove(removed.id);
    _imageCrops.remove(removed.id);
    _imageDoodles.remove(removed.id);
    _invalidateImagePreviews(removed.id);
    widget.onImageRemoved(removed);
    if (_images.isEmpty) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      if (_currentIndex >= _images.length) _currentIndex = _images.length - 1;
      _rotationTurns = _imageRotationTurns[_images[_currentIndex].id] ?? 0;
      _compareOriginal = false;
      _selectedFilter = ImageFilterPreset.original;
    });
    _pageController.jumpToPage(_currentIndex);
    _loadImageSize(_images[_currentIndex]);
  }

  Future<void> _loadImageSize(GalleryImage image) async {
    if (_imageSizes.containsKey(image.id)) return;
    ui.ImmutableBuffer? buffer;
    ui.ImageDescriptor? descriptor;
    try {
      buffer = await ui.ImmutableBuffer.fromUint8List(
        await File(image.path).readAsBytes(),
      );
      descriptor = await ui.ImageDescriptor.encoded(buffer);
      final size = Size(
        descriptor.width.toDouble(),
        descriptor.height.toDouble(),
      );
      if (!mounted) return;
      _imageSizes[image.id] = size;
      if (_images.isNotEmpty && _images[_currentIndex].id == image.id) {
        setState(() {});
      }
    } catch (_) {
      // Keep the preview usable if the source image can't be decoded.
    } finally {
      descriptor?.dispose();
      buffer?.dispose();
    }
  }

  Future<void> _selectFilter(ImageFilterPreset preset) async {
    _previewRequest++;
    setState(() {
      _selectedFilter = preset;
      _imageFilters[_images[_currentIndex].id] = preset;
      if (_applyToAll) {
        for (final image in _images) {
          _imageFilters[image.id] = preset;
        }
      }
      _previewError = null;
      _previewLoading =
          preset != ImageFilterPreset.original &&
          !_hasCachedImagePreview(_images[_currentIndex].id, preset);
    });
    if (preset == ImageFilterPreset.original) return;
    await _loadMainPreview(_images[_currentIndex], preset);
  }

  Future<void> _loadMainPreview(
    GalleryImage image,
    ImageFilterPreset preset,
  ) async {
    final request = ++_previewRequest;
    try {
      await _ensureImagePreview(image, preset);
      if (!mounted ||
          request != _previewRequest ||
          _images[_currentIndex].id != image.id ||
          _selectedFilter != preset) {
        return;
      }
      setState(() {
        _previewLoading = false;
        _previewError = null;
      });
    } catch (_) {
      if (!mounted ||
          request != _previewRequest ||
          _images[_currentIndex].id != image.id ||
          _selectedFilter != preset) {
        return;
      }
      setState(() {
        _previewLoading = false;
        _previewError = context.l10n.couldNotProcessImage;
      });
    }
  }

  Future<void> _finishEditing() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final results = <ProcessedGalleryImage>[];
      for (var index = 0; index < _images.length; index++) {
        final image = _images[index];
        final filter = _imageFilters[image.id] ?? ImageFilterPreset.original;
        results.add(
          await ImageFilterService.processFullResolution(
            image,
            filter,
            sourceBytes: _editedSourceBytes(image.id),
            rotationTurns: _imageRotationTurns[image.id] ?? 0,
          ),
        );
      }
      if (!mounted) return;
      final sorted = await Navigator.of(context).push<ImagePdfSortResult>(
        MaterialPageRoute<ImagePdfSortResult>(
          builder: (_) => ImageToPdfSortScreen(pages: results),
        ),
      );
      if (!mounted) return;
      if (sorted == null) {
        setState(() => _saving = false);
        return;
      }
      final sortedIds = sorted.pages.map((page) => page.source.id).toSet();
      for (final image in _images.where(
        (image) => !sortedIds.contains(image.id),
      )) {
        widget.onImageRemoved(image);
      }
      final editingIds = _images.map((image) => image.id).toSet();
      for (final page in sorted.pages) {
        if (!editingIds.contains(page.source.id)) {
          widget.onImageAdded(page.source);
        }
      }
      if (sorted.pdfPath != null) {
        Navigator.of(context).pop(sorted.pdfPath);
        return;
      }

      final keptImages = sorted.pages
          .map((page) => page.source)
          .toList(growable: false);
      final keptIds = keptImages.map((image) => image.id).toSet();
      final previousIndex = _currentIndex;
      final previousId = _images.isNotEmpty && previousIndex < _images.length
          ? _images[previousIndex].id
          : null;
      for (final image in _images.where(
        (image) => !keptIds.contains(image.id),
      )) {
        _imageFilters.remove(image.id);
        _imageSizes.remove(image.id);
        _imageRotationTurns.remove(image.id);
        _imageCrops.remove(image.id);
        _imageDoodles.remove(image.id);
      }
      _images
        ..clear()
        ..addAll(keptImages);
      if (_images.isEmpty) {
        Navigator.of(context).pop();
        return;
      }
      for (final image in _images) {
        _imageFilters.putIfAbsent(image.id, () => ImageFilterPreset.original);
      }
      final restoredIndex = previousId == null
          ? -1
          : _images.indexWhere((image) => image.id == previousId);
      _currentIndex = restoredIndex >= 0
          ? restoredIndex
          : previousIndex.clamp(0, _images.length - 1);
      _rotationTurns = _imageRotationTurns[_images[_currentIndex].id] ?? 0;
      _selectedFilter =
          _imageFilters[_images[_currentIndex].id] ??
          ImageFilterPreset.original;
      setState(() {
        _saving = false;
        _previewLoading =
            _selectedFilter != ImageFilterPreset.original &&
            !_hasCachedImagePreview(_images[_currentIndex].id, _selectedFilter);
        _previewError = null;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _pageController.hasClients) {
          _pageController.jumpToPage(_currentIndex);
        }
      });
      await _loadImageSize(_images[_currentIndex]);
      if (_selectedFilter != ImageFilterPreset.original) {
        await _loadMainPreview(_images[_currentIndex], _selectedFilter);
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.couldNotFinishProcessingImages)),
      );
      setState(() => _saving = false);
    }
  }

  Future<void> _openCrop() async {
    final cropsToEdit = <String, Uint8List>{..._imageCrops, ..._imageDoodles};
    final crops = await Navigator.of(context).push<Map<String, Uint8List>>(
      MaterialPageRoute<Map<String, Uint8List>>(
        builder: (_) => ImageCropScreen(
          images: _images,
          initialIndex: _currentIndex,
          initialRotations: _imageRotationTurns,
          existingCrops: cropsToEdit,
        ),
      ),
    );
    if (!mounted || crops == null || crops.isEmpty) return;
    for (final id in crops.keys) {
      _invalidateImagePreviews(id);
    }
    setState(() {
      _imageCrops.addAll(crops);
      for (final id in crops.keys) {
        _imageDoodles.remove(id);
      }
      for (final id in crops.keys) {
        _imageRotationTurns[id] = 0;
      }
      _rotationTurns = _imageRotationTurns[_images[_currentIndex].id] ?? 0;
      _previewLoading =
          _selectedFilter != ImageFilterPreset.original &&
          !_hasCachedImagePreview(_images[_currentIndex].id, _selectedFilter);
    });
    for (final entry in crops.entries) {
      final dimensions = await ImageFilterService.imageDimensionsFromBytes(
        entry.value,
      );
      if (!mounted) return;
      _imageSizes[entry.key] = Size(
        dimensions.width.toDouble(),
        dimensions.height.toDouble(),
      );
    }
    if (mounted) setState(() {});
    if (_selectedFilter != ImageFilterPreset.original) {
      await _loadMainPreview(_images[_currentIndex], _selectedFilter);
    }
  }

  Future<void> _openDoodle() async {
    final image = _images[_currentIndex];
    try {
      var bytes =
          _editedSourceBytes(image.id) ?? await File(image.path).readAsBytes();
      final rotationTurns = _imageRotationTurns[image.id] ?? 0;
      if (rotationTurns != 0) {
        bytes = await ImageFilterService.rotateEncodedBytes(
          bytes,
          rotationTurns: rotationTurns,
        );
      }
      final dimensions = await ImageFilterService.imageDimensionsFromBytes(
        bytes,
      );
      if (!mounted) return;
      final doodled = await Navigator.of(context).push<Uint8List>(
        MaterialPageRoute<Uint8List>(
          builder: (_) => DoodleEditorScreen(
            imageBytes: bytes,
            imageSize: Size(
              dimensions.width.toDouble(),
              dimensions.height.toDouble(),
            ),
          ),
        ),
      );
      if (!mounted || doodled == null) return;
      _invalidateImagePreviews(image.id);
      setState(() {
        _imageDoodles[image.id] = doodled;
        _imageCrops.remove(image.id);
        _imageRotationTurns[image.id] = 0;
        if (_images[_currentIndex].id == image.id) {
          _rotationTurns = 0;
          _previewLoading =
              _selectedFilter != ImageFilterPreset.original &&
              !_hasCachedImagePreview(image.id, _selectedFilter);
        }
      });
      _imageSizes[image.id] = Size(
        dimensions.width.toDouble(),
        dimensions.height.toDouble(),
      );
      if (_images[_currentIndex].id == image.id &&
          _selectedFilter != ImageFilterPreset.original) {
        await _loadMainPreview(image, _selectedFilter);
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.couldNotOpenDoodleEditor)),
      );
    }
  }

  Future<void> _openTextEditor() async {
    final image = _images[_currentIndex];
    try {
      var bytes =
          _editedSourceBytes(image.id) ?? await File(image.path).readAsBytes();
      final rotationTurns = _imageRotationTurns[image.id] ?? 0;
      if (rotationTurns != 0) {
        bytes = await ImageFilterService.rotateEncodedBytes(
          bytes,
          rotationTurns: rotationTurns,
        );
      }
      final dimensions = await ImageFilterService.imageDimensionsFromBytes(
        bytes,
      );
      if (!mounted) return;
      final edited = await Navigator.of(context).push<Uint8List>(
        MaterialPageRoute<Uint8List>(
          builder: (_) => TextEditorScreen(
            imageBytes: bytes,
            imageSize: Size(
              dimensions.width.toDouble(),
              dimensions.height.toDouble(),
            ),
          ),
        ),
      );
      if (!mounted || edited == null) return;
      _invalidateImagePreviews(image.id);
      setState(() {
        _imageDoodles[image.id] = edited;
        _imageCrops.remove(image.id);
        _imageRotationTurns[image.id] = 0;
        if (_images[_currentIndex].id == image.id) {
          _rotationTurns = 0;
          _previewLoading =
              _selectedFilter != ImageFilterPreset.original &&
              !_hasCachedImagePreview(image.id, _selectedFilter);
          _previewError = null;
        }
      });
      _imageSizes[image.id] = Size(
        dimensions.width.toDouble(),
        dimensions.height.toDouble(),
      );
      if (_images[_currentIndex].id == image.id &&
          _selectedFilter != ImageFilterPreset.original) {
        await _loadMainPreview(image, _selectedFilter);
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.couldNotOpenTextEditor)),
      );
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
    return DiscardChangesGuard(
      hasChanges: _hasUncommittedEdits,
      isBusy: _saving,
      child: Scaffold(
        backgroundColor: AppTheme.backgroundOf(context),
        bottomNavigationBar: const BottomAdBar(),
        body: SafeArea(
          top: false,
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
      ),
    );
  }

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
                onPressed: () => Navigator.of(context).maybePop(),
                icon: Icon(
                  Icons.arrow_back_ios_new,
                  color: AppTheme.textPrimaryOf(context),
                  size: 22,
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: SizedBox(
                  width: 60,
                  height: 34,
                  child: FilledButton(
                    onPressed: _saving ? null : _finishEditing,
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
        ),
      ),
    ),
  );

  Widget _buildImageCarousel() => PageView.builder(
    controller: _pageController,
    itemCount: _images.length,
    onPageChanged: (index) {
      _previewRequest++;
      setState(() {
        _currentIndex = index;
        _rotationTurns = _imageRotationTurns[_images[index].id] ?? 0;
        _compareOriginal = false;
        _selectedFilter =
            _imageFilters[_images[index].id] ?? ImageFilterPreset.original;
        _previewLoading =
            _selectedFilter != ImageFilterPreset.original &&
            !_hasCachedImagePreview(_images[index].id, _selectedFilter);
        _previewError = null;
      });
      _loadImageSize(_images[index]);
      if (_selectedFilter != ImageFilterPreset.original) {
        _loadMainPreview(_images[index], _selectedFilter);
      }
    },
    itemBuilder: (context, index) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final image = _images[index];
          final sourceSize = _imageSizes[image.id];
          final isCurrent = index == _currentIndex;
          final pageFilter =
              _imageFilters[image.id] ?? ImageFilterPreset.original;
          final editedSourceBytes = _editedSourceBytes(image.id);
          final pagePreviewBytes = pageFilter == ImageFilterPreset.original
              ? editedSourceBytes
              : _cachedImagePreview(image.id, pageFilter);
          if (pageFilter != ImageFilterPreset.original &&
              pagePreviewBytes == null &&
              !(isCurrent && _compareOriginal)) {
            _prefetchImagePreview(image, pageFilter);
          }
          final pageRotationTurns = _imageRotationTurns[image.id] ?? 0;
          final displayedSize = sourceSize == null
              ? null
              : pageRotationTurns.isOdd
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
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      RotatedBox(
                        quarterTurns: isCurrent && _compareOriginal
                            ? 0
                            : pageRotationTurns,
                        child: isCurrent && _compareOriginal
                            ? Image.file(
                                File(image.path),
                                cacheWidth: 1200,
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) =>
                                    const Icon(
                                      Icons.broken_image_outlined,
                                      color: AppColors.mainGrey,
                                      size: 56,
                                    ),
                              )
                            : pagePreviewBytes != null
                            ? Image.memory(
                                pagePreviewBytes,
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) =>
                                    const Icon(
                                      Icons.broken_image_outlined,
                                      color: AppColors.mainGrey,
                                      size: 56,
                                    ),
                              )
                            : pageFilter == ImageFilterPreset.original
                            ? Image.file(
                                File(image.path),
                                cacheWidth: 1200,
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) =>
                                    const Icon(
                                      Icons.broken_image_outlined,
                                      color: AppColors.mainGrey,
                                      size: 56,
                                    ),
                              )
                            : ColoredBox(
                                color: AppTheme.backgroundOf(context),
                                child: const SizedBox.expand(),
                              ),
                      ),
                      if (isCurrent && _previewLoading && !_compareOriginal)
                        const Positioned(
                          bottom: 12,
                          child: SizedBox(
                            width: 26,
                            height: 26,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: AppColors.selectedBlue,
                            ),
                          ),
                        ),
                      if (isCurrent &&
                          _previewError != null &&
                          !_compareOriginal)
                        Positioned(
                          bottom: 10,
                          child: Text(
                            _previewError!,
                            style: TextStyle(
                              color: AppTheme.textPrimaryOf(context),
                              fontSize: 12,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              if (isCurrent && !_compareOriginal && displayedWidth > 0)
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

  Widget _buildPageCounter() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Row(
      children: [
        GestureDetector(
          onTap: () => setState(() {
            _rotationTurns = (_rotationTurns + 1) % 4;
            _imageRotationTurns[_images[_currentIndex].id] = _rotationTurns;
          }),
          child: Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.mainGrey,
              borderRadius: BorderRadius.circular(7),
            ),
            child: const Icon(
              Icons.rotate_right,
              color: Colors.white,
              size: 22,
            ),
          ),
        ),
        Expanded(
          child: Center(
            child: Container(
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
                    constraints: const BoxConstraints(
                      minWidth: 20,
                      minHeight: 28,
                    ),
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
                    constraints: const BoxConstraints(
                      minWidth: 24,
                      minHeight: 28,
                    ),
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
          ),
        ),
        GestureDetector(
          onTapDown: (_) => setState(() => _compareOriginal = true),
          onTapUp: (_) => setState(() => _compareOriginal = false),
          onTapCancel: () => setState(() => _compareOriginal = false),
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
    ),
  );

  void _setApplyToAll(bool value) {
    setState(() {
      _applyToAll = value;
      if (value) {
        for (final image in _images) {
          _imageFilters[image.id] = _selectedFilter;
        }
      }
    });
  }

  Widget _buildEditingPanel(double bottomInset) => Container(
    padding: EdgeInsets.fromLTRB(14, 8, 14, 10 + bottomInset),
    decoration: BoxDecoration(
      color: AppTheme.cardOf(context),
      border: Border(top: BorderSide(color: AppTheme.dividerOf(context))),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            SizedBox(
              width: 23,
              height: 23,
              child: Checkbox(
                value: _applyToAll,
                onChanged: (value) => _setApplyToAll(value ?? false),
                side: BorderSide(
                  color: AppTheme.textPrimaryOf(context),
                  width: 2,
                ),
                activeColor: AppColors.selectedBlue,
                checkColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
            const SizedBox(width: 7),
            GestureDetector(
              onTap: () => _setApplyToAll(!_applyToAll),
              child: Text(
                context.l10n.applyToAll,
                style: TextStyle(
                  color: AppTheme.textPrimaryOf(context),
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 64,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: ImageFilterPreset.values.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final filter = ImageFilterPreset.values[index];
              final selected = filter == _selectedFilter;
              return GestureDetector(
                onTap: () => _selectFilter(filter),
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
                            colorFilter: _thumbnailFilterColor(filter),
                            child: Image.file(
                              File(_images[_currentIndex].path),
                              width: double.infinity,
                              cacheWidth: 180,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  ColoredBox(
                                    color: AppTheme.backgroundOf(context),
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
                            : AppTheme.backgroundOf(context),
                        child: Text(
                          _filterLabel(context, filter),
                          maxLines: 1,
                          style: TextStyle(
                            color: selected
                                ? AppColors.textWhite
                                : AppTheme.textPrimaryOf(context),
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
                icon: Icons.crop,
                label: context.l10n.crop,
                onTap: _openCrop,
              ),
            ),
            Expanded(
              child: _BottomAction(
                icon: Icons.draw_outlined,
                label: context.l10n.doodle,
                onTap: _openDoodle,
              ),
            ),
            Expanded(
              child: _BottomAction(
                icon: Icons.text_fields,
                label: context.l10n.textTool,
                onTap: _openTextEditor,
              ),
            ),
          ],
        ),
      ],
    ),
  );

  String _filterLabel(BuildContext context, ImageFilterPreset preset) =>
      switch (preset) {
        ImageFilterPreset.original => context.l10n.filterOriginal,
        ImageFilterPreset.auto => context.l10n.filterAuto,
        ImageFilterPreset.docs => context.l10n.filterDocs,
        ImageFilterPreset.color => context.l10n.filterColor,
        ImageFilterPreset.image => context.l10n.filterImage,
        ImageFilterPreset.superEnhance => context.l10n.filterSuper,
        ImageFilterPreset.enhance => context.l10n.filterEnhance,
        ImageFilterPreset.enhance2 => context.l10n.filterEnhance2,
        ImageFilterPreset.blackWhite => context.l10n.filterBlackWhite,
        ImageFilterPreset.blackWhite2 => context.l10n.filterBlackWhite2,
        ImageFilterPreset.gray => context.l10n.filterGray,
        ImageFilterPreset.invert => context.l10n.filterInvert,
      };

  ColorFilter _thumbnailFilterColor(ImageFilterPreset preset) {
    final matrix = switch (preset) {
      ImageFilterPreset.auto => const <double>[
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
      ImageFilterPreset.docs => const <double>[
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
      ImageFilterPreset.color => const <double>[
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
      ImageFilterPreset.image => const <double>[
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
      ImageFilterPreset.superEnhance => const <double>[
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
      ImageFilterPreset.blackWhite ||
      ImageFilterPreset.blackWhite2 ||
      ImageFilterPreset.gray => const <double>[
        0.2126,
        0.7152,
        0.0722,
        0,
        0,
        0.2126,
        0.7152,
        0.0722,
        0,
        0,
        0.2126,
        0.7152,
        0.0722,
        0,
        0,
        0,
        0,
        0,
        1,
        0,
      ],
      ImageFilterPreset.invert => const <double>[
        -1,
        0,
        0,
        0,
        255,
        0,
        -1,
        0,
        0,
        255,
        0,
        0,
        -1,
        0,
        255,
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
        Icon(icon, color: AppTheme.textPrimaryOf(context), size: 25),
        const SizedBox(height: 4),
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
