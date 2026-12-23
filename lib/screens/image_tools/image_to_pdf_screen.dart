import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:masterdocumentreader/l10n/l10n_extension.dart';

import 'package:masterdocumentreader/services/image_gallery_service.dart';
import 'package:masterdocumentreader/screens/image_tools/image_edit_screen.dart';
import 'package:masterdocumentreader/screens/image_tools/pdf_success_screen.dart';
import 'package:masterdocumentreader/screens/image_tools/scan_to_pdf_camera_screen.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/theme/app_theme.dart';
import 'package:masterdocumentreader/widgets/discard_changes_guard.dart';
import 'package:masterdocumentreader/services/ad_service.dart';
import 'package:masterdocumentreader/widgets/anchored_banner_ad.dart';

class ImageToPdfScreen extends StatefulWidget {
  const ImageToPdfScreen({super.key, this.returnSelectionOnly = false});

  final bool returnSelectionOnly;

  @override
  State<ImageToPdfScreen> createState() => _ImageToPdfScreenState();
}

class _ImageToPdfScreenState extends State<ImageToPdfScreen> {
  List<GalleryAlbum> _albums = const [];
  List<GalleryImage> _images = const [];
  final List<GalleryImage> _cameraImages = <GalleryImage>[];
  GalleryAlbum? _selectedAlbum;
  final Set<String> _selectedImageIds = <String>{};
  bool _loading = true;
  bool _isAlbumDropdownOpen = false;
  bool _completedConversion = false;
  bool _returnedSelection = false;
  NavigatorState? _albumDialogNavigator;
  ModalRoute<dynamic>? _albumDialogRoute;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadAlbums();
  }

  Future<void> _loadAlbums() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final albums = await ImageGalleryService.getAlbums();
      if (!mounted) return;
      final selected = albums.isEmpty
          ? null
          : albums.firstWhere(
              (album) => album.id == _selectedAlbum?.id,
              orElse: () => albums.first,
            );
      setState(() {
        _albums = albums;
        _selectedAlbum = selected;
      });
      await _loadImages(selected?.id ?? 'all');
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = context.l10n.couldNotLoadGalleryImages;
      });
    }
  }

  Future<void> _loadImages(String albumId) async {
    setState(() {
      _loading = true;
      _error = null;
      _selectedImageIds.clear();
    });
    try {
      final images = await ImageGalleryService.getImages(albumId);
      if (!mounted) return;
      setState(() {
        _images = images;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _images = const [];
        _loading = false;
        _error = context.l10n.couldNotLoadGalleryImages;
      });
    }
  }

  Future<void> _chooseAlbum() async {
    if (_isAlbumDropdownOpen) {
      _closeAlbumDropdown();
      return;
    }
    if (_albums.isEmpty) return;
    setState(() => _isAlbumDropdownOpen = true);
    GalleryAlbum? album;
    try {
      album = await showGeneralDialog<GalleryAlbum>(
        context: context,
        barrierDismissible: true,
        barrierLabel: context.l10n.closeAlbums,
        barrierColor: Colors.black.withValues(alpha: 0.58),
        transitionDuration: const Duration(milliseconds: 180),
        pageBuilder: (dialogContext, animation, secondaryAnimation) {
          _albumDialogNavigator = Navigator.of(dialogContext);
          _albumDialogRoute = ModalRoute.of(dialogContext);
          return SafeArea(
            bottom: false,
            child: Align(
              alignment: Alignment.topCenter,
              child: Material(
                color: Colors.transparent,
                child: Container(
                  height: MediaQuery.sizeOf(context).height * 0.65,
                  decoration: BoxDecoration(
                    color: AppTheme.backgroundOf(context),
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(18),
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: _chooseAlbum,
                        child: Container(
                          height: 60,
                          color: AppTheme.cardOf(context),
                          alignment: Alignment.center,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _albumDisplayName,
                                style: TextStyle(
                                  color: AppTheme.textPrimaryOf(context),
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Icon(
                                Icons.arrow_drop_up,
                                color: AppTheme.textPrimaryOf(context),
                                size: 22,
                              ),
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.only(top: 2, bottom: 14),
                          itemCount: _albums.length,
                          itemBuilder: (context, index) {
                            final item = _albums[index];
                            final selected = item.id == _selectedAlbum?.id;
                            return InkWell(
                              onTap: () => _closeAlbumDropdown(item),
                              child: SizedBox(
                                height: 75,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 5,
                                  ),
                                  child: Row(
                                    children: [
                                      _AlbumCover(
                                        path: item.coverPath,
                                        size: 59,
                                        selected: selected,
                                      ),
                                      const SizedBox(width: 19),
                                      Expanded(
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              item.id == 'all'
                                                  ? context.l10n.allImages
                                                  : item.name,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                color: selected
                                                    ? AppColors.selectedBlue
                                                    : AppTheme.textPrimaryOf(
                                                        context,
                                                      ),
                                                fontSize: 14,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                            const SizedBox(height: 5),
                                            Text(
                                              '${item.count}',
                                              style: const TextStyle(
                                                color: AppColors.mainGrey,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (selected)
                                        const Padding(
                                          padding: EdgeInsets.only(right: 2),
                                          child: Icon(
                                            Icons.check,
                                            color: AppColors.selectedBlue,
                                            size: 23,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      );
    } finally {
      _isAlbumDropdownOpen = false;
      _albumDialogNavigator = null;
      _albumDialogRoute = null;
      if (mounted) setState(() {});
    }
    if (album == null || album.id == _selectedAlbum?.id) return;
    setState(() => _selectedAlbum = album);
    await _loadImages(album.id);
  }

  void _closeAlbumDropdown([GalleryAlbum? selectedAlbum]) {
    final navigator = _albumDialogNavigator;
    final route = _albumDialogRoute;
    if (navigator == null ||
        route == null ||
        !navigator.mounted ||
        !route.isActive) {
      return;
    }
    navigator.removeRoute(route, selectedAlbum);
  }

  void _toggleImage(GalleryImage image) {
    _setImageSelected(image, !_selectedImageIds.contains(image.id));
  }

  void _setImageSelected(GalleryImage image, bool selected) {
    setState(() {
      if (selected) {
        _selectedImageIds.add(image.id);
      } else {
        _selectedImageIds.remove(image.id);
      }
    });
  }

  void _openImagePreview(GalleryImage image, int index) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _ImagePreviewScreen(
          image: image,
          albumName: _selectedAlbum?.id == 'all' ? null : _selectedAlbum?.name,
          position: index + 1,
          total: _visibleImages.length,
          initiallySelected: _selectedImageIds.contains(image.id),
          onSelectionChanged: (selected) => _setImageSelected(image, selected),
        ),
      ),
    );
  }

  void _toggleSelectAll() {
    final visibleImages = _visibleImages;
    setState(() {
      if (visibleImages.isNotEmpty &&
          visibleImages.every(
            (image) => _selectedImageIds.contains(image.id),
          )) {
        _selectedImageIds.clear();
      } else {
        _selectedImageIds
          ..clear()
          ..addAll(visibleImages.map((image) => image.id));
      }
    });
  }

  String get _albumDisplayName => _selectedAlbum == null || _selectedAlbum!.id == 'all'
      ? context.l10n.allImages
      : _selectedAlbum!.name;

  List<GalleryImage> get _visibleImages => <GalleryImage>[
    ..._cameraImages,
    ..._images,
  ];

  Future<void> _openCamera() async {
    final capturedImages = await Navigator.of(context).push<List<GalleryImage>>(
      MaterialPageRoute<List<GalleryImage>>(
        builder: (_) =>
            const ScanToPdfCameraScreen(returnCapturedImagesToCaller: true),
      ),
    );
    if (!mounted || capturedImages == null || capturedImages.isEmpty) return;

    final knownIds = _cameraImages.map((image) => image.id).toSet();
    final knownPaths = _cameraImages.map((image) => image.path).toSet();
    final newImages = capturedImages
        .where(
          (image) =>
              !knownIds.contains(image.id) && !knownPaths.contains(image.path),
        )
        .toList(growable: false);
    if (newImages.isNotEmpty) setState(() => _cameraImages.addAll(newImages));
  }

  Future<void> _deleteCameraImages() async {
    final images = List<GalleryImage>.of(_cameraImages);
    _cameraImages.clear();
    _selectedImageIds.removeAll(images.map((image) => image.id));
    for (final image in images) {
      try {
        final file = File(image.path);
        if (await file.exists()) await file.delete();
      } on FileSystemException {
        // Ignore a file already removed by the operating system.
      }
    }
  }

  Future<void> _openEditor(List<GalleryImage> selectedImages) async {
    final albumName = _albumDisplayName;
    final pdfPath = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => ImageEditScreen(
          images: selectedImages,
          albumName: albumName,
          onImageRemoved: (image) => _setImageSelected(image, false),
          onImageAdded: (image) => _setImageSelected(image, true),
        ),
      ),
    );
    if (pdfPath == null || !mounted) return;
    setState(() => _completedConversion = true);
    // The editor and PDF writer have finished reading the camera source files.
    await _deleteCameraImages();
    if (!mounted) return;
    final fileName = pdfPath.split(Platform.pathSeparator).last;
    await AdService.showInterstitial();
    if (!mounted) return;
    await Navigator.of(context).pushAndRemoveUntil<void>(
      MaterialPageRoute<void>(
        builder: (_) => PdfSuccessScreen(filePath: pdfPath, fileName: fileName),
      ),
      (route) => route.isFirst,
    );
  }

  @override
  void dispose() {
    // Keep camera files alive while child editor routes are using them; this
    // cleanup runs when the selection flow itself is finally closed.
    if (!_returnedSelection) unawaited(_deleteCameraImages());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final visibleImages = _visibleImages;
    final allSelected =
        visibleImages.isNotEmpty &&
        visibleImages.every((image) => _selectedImageIds.contains(image.id));
    return DiscardChangesGuard(
      hasChanges:
          !_completedConversion &&
          (_selectedImageIds.isNotEmpty || _cameraImages.isNotEmpty),
      child: Scaffold(
        backgroundColor: AppTheme.backgroundOf(context),
    bottomNavigationBar: const BottomAdBar(),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              Container(
                color: AppTheme.cardOf(context),
                child: SafeArea(
                  bottom: false,
                  child: SizedBox(
                    height: 56,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Row(
                        children: [
                          IconButton(
                            tooltip: context.l10n.close,
                            onPressed: () => Navigator.of(context).maybePop(),
                            icon: Icon(
                              Icons.close,
                              color: AppTheme.textPrimaryOf(context),
                              size: 25,
                            ),
                          ),
                          const Spacer(),
                          InkWell(
                            onTap: _chooseAlbum,
                            borderRadius: BorderRadius.circular(8),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 10,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _albumDisplayName,
                                    style: TextStyle(
                                      color: AppTheme.textPrimaryOf(context),
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  Icon(
                                    Icons.arrow_drop_down,
                                    color: AppTheme.textPrimaryOf(context),
                                    size: 22,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            tooltip: allSelected
                                ? context.l10n.deselectAll
                                : context.l10n.selectAll,
                            onPressed: visibleImages.isEmpty
                                ? null
                                : _toggleSelectAll,
                            icon: Icon(
                              allSelected
                                  ? Icons.check_box
                                  : Icons.check_box_outline_blank,
                              color: AppTheme.textPrimaryOf(context),
                              size: 30,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: _loading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.selectedBlue,
                        ),
                      )
                    : _error != null
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _error!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: AppColors.mainGrey),
                            ),
                            TextButton(
                              onPressed: _loadAlbums,
                              child: Text(context.l10n.retry),
                            ),
                          ],
                        ),
                      )
                    : visibleImages.isEmpty
                    ? GridView.count(
                        padding: const EdgeInsets.all(14),
                        crossAxisCount: 3,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                        children: [
                          _CameraTile(onTap: _openCamera),
                          Center(
                            child: Text(
                              context.l10n.noImagesInAlbum,
                              style: const TextStyle(color: AppColors.mainGrey),
                            ),
                          ),
                        ],
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.all(14),
                        itemCount: visibleImages.length + 1,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              crossAxisSpacing: 8,
                              mainAxisSpacing: 8,
                            ),
                        itemBuilder: (context, index) {
                          if (index == 0) {
                            return _CameraTile(onTap: _openCamera);
                          }
                          final image = visibleImages[index - 1];
                          final selected = _selectedImageIds.contains(image.id);
                          final selectionOrder = selected
                              ? _selectedImageIds.toList().indexOf(image.id) + 1
                              : null;
                          return _ImageTile(
                            image: image,
                            selected: selected,
                            selectionOrder: selectionOrder,
                            onImageTap: () =>
                                _openImagePreview(image, index - 1),
                            onCheckboxTap: () => _toggleImage(image),
                          );
                        },
                      ),
              ),
              if (_selectedImageIds.isNotEmpty)
                Container(
                  height: 86,
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  decoration: BoxDecoration(
                    color: AppTheme.cardOf(context),
                    border: Border(
                      top: BorderSide(color: AppTheme.dividerOf(context)),
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(
                        context.l10n.selectedImagesLabel,
                        style: TextStyle(
                          color: AppTheme.textPrimaryOf(context),
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '${_selectedImageIds.length}',
                        style: const TextStyle(
                          color: AppColors.selectedBlue,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      SizedBox(
                        height: 42,
                        child: FilledButton(
                          onPressed: () {
                            final selectedImages = visibleImages
                                .where(
                                  (image) =>
                                      _selectedImageIds.contains(image.id),
                                )
                                .toList(growable: false);
                            if (selectedImages.isEmpty) return;
                            if (widget.returnSelectionOnly) {
                              _returnedSelection = true;
                              Navigator.of(context).pop(selectedImages);
                              return;
                            }
                            _openEditor(selectedImages);
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.selectedBlue,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 22),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            textStyle: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          child: Text(context.l10n.next),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CameraTile extends StatelessWidget {
  const _CameraTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(9),
    child: Container(
      decoration: BoxDecoration(
        color: AppTheme.cardOf(context),
        border: Border.all(color: AppColors.selectedBlue),
        borderRadius: BorderRadius.circular(9),
      ),
      child: const Center(
        child: Icon(Icons.camera_alt, color: AppColors.selectedBlue, size: 25),
      ),
    ),
  );
}

class _ImageTile extends StatelessWidget {
  const _ImageTile({
    required this.image,
    required this.selected,
    required this.selectionOrder,
    required this.onImageTap,
    required this.onCheckboxTap,
  });

  final GalleryImage image;
  final bool selected;
  final int? selectionOrder;
  final VoidCallback onImageTap;
  final VoidCallback onCheckboxTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onImageTap,
    borderRadius: BorderRadius.circular(9),
    child: Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(9),
        border: Border.all(
          color: selected ? AppColors.selectedBlue : Colors.transparent,
          width: selected ? 1.5 : 0,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Stack(
          fit: StackFit.expand,
          children: [
            _GalleryImage(path: image.path),
            if (selected)
              ColoredBox(color: Colors.black.withValues(alpha: 0.12)),
            Positioned(
              top: 5,
              right: 5,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onCheckboxTap,
                child: SizedBox(
                  width: 36,
                  height: 36,
                  child: Align(
                    alignment: Alignment.topRight,
                    child: Container(
                      width: 26,
                      height: 26,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.selectedBlue
                            : Colors.black.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(4),
                        border: selected
                            ? null
                            : Border.all(color: Colors.white, width: 1.5),
                      ),
                      child: selected
                          ? Text(
                              '$selectionOrder',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            )
                          : null,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _ImagePreviewScreen extends StatefulWidget {
  const _ImagePreviewScreen({
    required this.image,
    required this.albumName,
    required this.position,
    required this.total,
    required this.initiallySelected,
    required this.onSelectionChanged,
  });

  final GalleryImage image;
  final String? albumName;
  final int position;
  final int total;
  final bool initiallySelected;
  final ValueChanged<bool> onSelectionChanged;

  @override
  State<_ImagePreviewScreen> createState() => _ImagePreviewScreenState();
}

class _ImagePreviewScreenState extends State<_ImagePreviewScreen> {
  late bool _selected = widget.initiallySelected;

  void _toggleSelection() {
    setState(() => _selected = !_selected);
    widget.onSelectionChanged(_selected);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppTheme.backgroundOf(context),
    bottomNavigationBar: const BottomAdBar(),
    body: SafeArea(
      top: false,
      child: Column(
        children: [
          Container(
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
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Icon(
                          Icons.arrow_back_ios_new,
                          color: AppTheme.textPrimaryOf(context),
                          size: 22,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          context.l10n.albumImagePosition(
                            widget.albumName ?? context.l10n.allImages,
                            widget.position,
                            widget.total,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppTheme.textPrimaryOf(context),
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: _selected ? context.l10n.deselectImage : context.l10n.selectImage,
                        onPressed: _toggleSelection,
                        icon: Icon(
                          _selected
                              ? Icons.check_box
                              : Icons.check_box_outline_blank,
                          color: AppTheme.textPrimaryOf(context),
                          size: 23,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: InteractiveViewer(
                minScale: 1,
                maxScale: 4,
                child: Image.file(
                  File(widget.image.path),
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => const Icon(
                    Icons.broken_image_outlined,
                    color: AppColors.mainGrey,
                    size: 56,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _AlbumCover extends StatelessWidget {
  const _AlbumCover({
    required this.path,
    required this.size,
    this.selected = false,
  });

  final String path;
  final double size;
  final bool selected;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(8),
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        border: selected
            ? Border.all(color: AppColors.selectedBlue, width: 1.5)
            : null,
        borderRadius: BorderRadius.circular(8),
      ),
      clipBehavior: Clip.antiAlias,
      child: _GalleryImage(path: path),
    ),
  );
}

class _GalleryImage extends StatelessWidget {
  const _GalleryImage({required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    if (path.isEmpty || path.startsWith('content://')) {
      return ColoredBox(color: AppTheme.cardOf(context));
    }
    return Image.file(
      File(path),
      fit: BoxFit.cover,
      cacheWidth: 360,
      errorBuilder: (context, error, stackTrace) => ColoredBox(
        color: AppTheme.cardOf(context),
        child: const Icon(
          Icons.broken_image_outlined,
          color: AppColors.mainGrey,
        ),
      ),
    );
  }
}
