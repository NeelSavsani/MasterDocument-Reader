import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:masterdocumentreader/l10n/l10n_extension.dart';
import 'package:flutter/services.dart';

import 'package:masterdocumentreader/services/image_filter_service.dart';
import 'package:masterdocumentreader/services/image_gallery_service.dart';
import 'package:masterdocumentreader/services/image_pdf_generation_service.dart';
import 'package:masterdocumentreader/services/pdf_page_management_service.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/theme/app_theme.dart';
import 'package:masterdocumentreader/theme/document_file_name_dialog.dart';
import 'package:masterdocumentreader/widgets/anchored_banner_ad.dart';

class ImagePdfSortResult {
  const ImagePdfSortResult({this.pdfPath, required this.pages});

  final String? pdfPath;
  final List<ProcessedGalleryImage> pages;
}

class ImageToPdfSortScreen extends StatefulWidget {
  const ImageToPdfSortScreen({
    super.key,
    this.pages = const [],
    this.pdfSource,
  });

  final List<ProcessedGalleryImage> pages;
  final PdfPageSortSource? pdfSource;

  @override
  State<ImageToPdfSortScreen> createState() => _ImageToPdfSortScreenState();
}

class _ImageToPdfSortScreenState extends State<ImageToPdfSortScreen> {
  late final List<_SortablePage> _pages = widget.pdfSource == null
      ? widget.pages.map(_SortablePage.image).toList()
      : List<_SortablePage>.generate(
          widget.pdfSource!.pageCount,
          (index) => _SortablePage.pdf(widget.pdfSource!, index),
        );
  final GlobalKey<AnimatedGridState> _gridKey = GlobalKey<AnimatedGridState>();
  final GlobalKey _gridViewportKey = GlobalKey();
  final ScrollController _gridScrollController = ScrollController();
  final Map<String, GlobalKey> _pageKeys = <String, GlobalKey>{};
  Timer? _autoScrollTimer;
  Offset? _dragPointerGlobal;
  int? _draggedIndex;
  double _autoScrollVelocity = 0;
  bool _dragging = false;
  bool _dropTargetRefreshPending = false;
  int? _hoveredIndex;
  bool _converting = false;

  bool get _isManagingPdf => widget.pdfSource != null;

  static const _gridAnimationDuration = Duration(milliseconds: 220);
  static const _autoScrollEdgeZone = 82.0;
  static const _maxAutoScrollSpeed = 680.0;

  void _returnToEditor() {
    Navigator.of(context).pop(
      ImagePdfSortResult(
        pages: List<ProcessedGalleryImage>.unmodifiable(
          _pages.map((page) => page.image).whereType<ProcessedGalleryImage>(),
        ),
      ),
    );
  }

  void _movePage(int oldIndex, int newIndex) {
    if (oldIndex == newIndex ||
        oldIndex < 0 ||
        oldIndex >= _pages.length ||
        newIndex < 0 ||
        newIndex >= _pages.length) {
      return;
    }
    final grid = _gridKey.currentState;
    final page = _pages[oldIndex];
    if (grid == null) {
      setState(() {
        _pages.removeAt(oldIndex);
        _pages.insert(newIndex, page);
        _hoveredIndex = null;
      });
      return;
    }
    grid.removeItem(
      oldIndex,
      (context, animation) => _animateGridItem(
        _PdfPageTile(page: page, highlighted: false),
        animation,
      ),
      duration: _gridAnimationDuration,
    );
    setState(() {
      _pages.removeAt(oldIndex);
      _hoveredIndex = null;
    });
    grid.insertItem(newIndex, duration: _gridAnimationDuration);
    setState(() => _pages.insert(newIndex, page));
  }

  void _removePage(int index) {
    if (index < 0 || index >= _pages.length) return;
    final page = _pages[index];
    _gridKey.currentState?.removeItem(
      index,
      (context, animation) => _animateGridItem(
        _PdfPageTile(page: page, highlighted: false),
        animation,
      ),
      duration: _gridAnimationDuration,
    );
    setState(() {
      _pages.removeAt(index);
      _pageKeys.remove(page.id);
    });
  }

  void _startDrag(int index) {
    _stopAutoScroll();
    _draggedIndex = index;
    _dragPointerGlobal = null;
    _dragging = true;
  }

  void _updateDragPointer(Offset globalPosition) {
    _dragPointerGlobal = globalPosition;
    final viewport = _gridViewportRect;
    if (!_dragging || viewport == null || !viewport.contains(globalPosition)) {
      _setAutoScrollVelocity(0);
      return;
    }

    final topDistance = globalPosition.dy - viewport.top;
    final bottomDistance = viewport.bottom - globalPosition.dy;
    if (topDistance < _autoScrollEdgeZone) {
      final proximity = (1 - topDistance / _autoScrollEdgeZone)
          .clamp(0.0, 1.0)
          .toDouble();
      _setAutoScrollVelocity(-_maxAutoScrollSpeed * proximity * proximity);
    } else if (bottomDistance < _autoScrollEdgeZone) {
      final proximity = (1 - bottomDistance / _autoScrollEdgeZone)
          .clamp(0.0, 1.0)
          .toDouble();
      _setAutoScrollVelocity(_maxAutoScrollSpeed * proximity * proximity);
    } else {
      _setAutoScrollVelocity(0);
    }
  }

  Rect? get _gridViewportRect {
    final renderObject = _gridViewportKey.currentContext?.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) return null;
    return renderObject.localToGlobal(Offset.zero) & renderObject.size;
  }

  void _setAutoScrollVelocity(double velocity) {
    _autoScrollVelocity = velocity;
    if (velocity == 0 || !_gridScrollController.hasClients) {
      _stopAutoScroll();
      return;
    }
    final position = _gridScrollController.position;
    if ((velocity < 0 && position.pixels <= position.minScrollExtent) ||
        (velocity > 0 && position.pixels >= position.maxScrollExtent)) {
      _stopAutoScroll();
      return;
    }
    _autoScrollTimer ??= Timer.periodic(
      const Duration(milliseconds: 16),
      (_) => _autoScrollTick(),
    );
  }

  void _autoScrollTick() {
    if (!_dragging ||
        _autoScrollVelocity == 0 ||
        !_gridScrollController.hasClients) {
      _stopAutoScroll();
      return;
    }
    final position = _gridScrollController.position;
    final nextOffset = (position.pixels + _autoScrollVelocity / 60)
        .clamp(position.minScrollExtent, position.maxScrollExtent)
        .toDouble();
    if (nextOffset == position.pixels) {
      _stopAutoScroll();
      return;
    }
    _gridScrollController.jumpTo(nextOffset);
    _scheduleDropTargetRefresh();
  }

  void _scheduleDropTargetRefresh() {
    if (_dropTargetRefreshPending) return;
    _dropTargetRefreshPending = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _dropTargetRefreshPending = false;
      if (!_dragging || _dragPointerGlobal == null || !mounted) return;
      final pointer = _dragPointerGlobal!;
      final viewport = _gridViewportRect;
      if (viewport == null || !viewport.contains(pointer)) return;
      var targetIndex = -1;
      for (var index = 0; index < _pages.length; index++) {
        final page = _pages[index];
        final renderObject = _pageKeys[page.id]?.currentContext
            ?.findRenderObject();
        if (renderObject is RenderBox &&
            renderObject.hasSize &&
            (renderObject.localToGlobal(Offset.zero) & renderObject.size)
                .contains(pointer)) {
          targetIndex = index;
          break;
        }
      }
      final nextTargetIndex = targetIndex >= 0 ? targetIndex : null;
      if (nextTargetIndex != _hoveredIndex) {
        setState(() => _hoveredIndex = nextTargetIndex);
      }
    });
  }

  void _endDrag(DraggableDetails details) {
    _stopAutoScroll();
    final oldIndex = _draggedIndex;
    final pointer = _dragPointerGlobal;
    final viewport = _gridViewportRect;
    final targetIndex = _hoveredIndex;
    if (!details.wasAccepted &&
        oldIndex != null &&
        targetIndex != null &&
        viewport != null &&
        pointer != null &&
        viewport.contains(pointer)) {
      _movePage(oldIndex, targetIndex);
    }
    _dragging = false;
    _dragPointerGlobal = null;
    _draggedIndex = null;
    if (mounted) setState(() => _hoveredIndex = null);
  }

  void _stopAutoScroll() {
    _autoScrollVelocity = 0;
    _autoScrollTimer?.cancel();
    _autoScrollTimer = null;
  }

  Widget _animateGridItem(Widget child, Animation<double> animation) =>
      FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.96, end: 1).animate(animation),
          child: child,
        ),
      );

  Widget _buildGridItem(
    BuildContext context,
    int index,
    Animation<double> animation,
  ) {
    if (index >= _pages.length) {
      return _animateGridItem(
        _AddPagesTile(onTap: _converting ? null : _addPages),
        animation,
      );
    }
    final page = _pages[index];
    final itemKey = _pageKeys.putIfAbsent(page.id, GlobalKey.new);
    final thumbnail = _PdfPageTile(
      key: ValueKey(page.id),
      page: page,
      onRemove: _converting ? null : () => _removePage(index),
      highlighted: _hoveredIndex == index,
    );
    final target = DragTarget<int>(
      onWillAcceptWithDetails: (details) {
        if (details.data == index) return false;
        if (_hoveredIndex != index) setState(() => _hoveredIndex = index);
        return true;
      },
      onLeave: (_) {
        if (_hoveredIndex == index) setState(() => _hoveredIndex = null);
      },
      onAcceptWithDetails: (details) => _movePage(details.data, index),
      builder: (context, candidates, rejected) => LongPressDraggable<int>(
        data: index,
        maxSimultaneousDrags: _converting ? 0 : 1,
        onDragStarted: () => _startDrag(index),
        onDragUpdate: (details) => _updateDragPointer(details.globalPosition),
        onDragEnd: _endDrag,
        feedback: Material(
          color: Colors.transparent,
          elevation: 9,
          shadowColor: Colors.black54,
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            width: (MediaQuery.sizeOf(context).width - 40) / 2,
            height: ((MediaQuery.sizeOf(context).width - 40) / 2) / 0.92,
            child: Transform.scale(
              scale: 1.035,
              child: Opacity(
                opacity: 0.96,
                child: _PdfPageTile(page: page, highlighted: true),
              ),
            ),
          ),
        ),
        childWhenDragging: Opacity(opacity: 0.24, child: thumbnail),
        child: thumbnail,
      ),
    );
    return _animateGridItem(
      KeyedSubtree(key: itemKey, child: target),
      animation,
    );
  }

  @override
  void dispose() {
    _stopAutoScroll();
    _gridScrollController.dispose();
    final pdfSource = widget.pdfSource;
    if (pdfSource != null) unawaited(pdfSource.dispose());
    super.dispose();
  }

  Future<void> _addPages() async {
    if (_isManagingPdf) return;
    final existingIds = _pages.map((page) => page.image!.source.id).toSet();
    final added = await Navigator.of(context).push<List<GalleryImage>>(
      MaterialPageRoute<List<GalleryImage>>(
        builder: (_) => _AddPdfPagesScreen(existingIds: existingIds),
      ),
    );
    if (!mounted || added == null || added.isEmpty) return;
    final grid = _gridKey.currentState;
    var insertedAny = false;
    for (final image in added) {
      if (_pages.any((page) => page.image?.source.id == image.id)) continue;
      final page = _SortablePage.image(
        ProcessedGalleryImage(
          source: image,
          outputPath: image.path,
          filter: ImageFilterPreset.original,
        ),
      );
      final insertionIndex = _pages.length;
      grid?.insertItem(insertionIndex, duration: _gridAnimationDuration);
      _pages.add(page);
      insertedAny = true;
    }
    if (insertedAny) setState(() {});
  }

  Future<void> _convert() async {
    if (_converting || _pages.isEmpty) return;
    final pdfPath = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => DocumentFileNameDialog(
        initialName: _isManagingPdf
            ? _managedPdfFileName(widget.pdfSource!.fileName)
            : _defaultPdfFileName(DateTime.now()),
        extension: '.pdf',
        onCreate: _createPdf,
        onError: _pdfCreationError,
      ),
    );
    if (!mounted || pdfPath == null) return;
    Navigator.of(context).pop(
      ImagePdfSortResult(
        pdfPath: pdfPath,
        pages: List<ProcessedGalleryImage>.unmodifiable(
          _pages.map((page) => page.image).whereType<ProcessedGalleryImage>(),
        ),
      ),
    );
  }

  Future<String> _createPdf(String fileName) async {
    setState(() => _converting = true);
    try {
      if (_isManagingPdf) {
        return await PdfPageManagementService.reorderAndSave(
          sourcePath: widget.pdfSource!.path,
          outputName: fileName,
          pageOrder: _pages.map((page) => page.originalPageIndex!).toList(),
        );
      }
      return await ImagePdfGenerationService.createPdf(
        _pages.map((page) => page.image!).toList(growable: false),
        fileName: fileName,
      );
    } finally {
      if (mounted) setState(() => _converting = false);
    }
  }

  String _defaultPdfFileName(DateTime now) =>
      'MDR_${now.year.toString().padLeft(4, '0')}'
      '${now.month.toString().padLeft(2, '0')}'
      '${now.day.toString().padLeft(2, '0')}_'
      '${now.hour.toString().padLeft(2, '0')}'
      '${now.minute.toString().padLeft(2, '0')}';

  String _managedPdfFileName(String name) =>
      '${name.replaceFirst(RegExp(r'(?:\.pdf)+$', caseSensitive: false), '')}_managed';

  String _pdfCreationError(Object error) {
    debugPrint('PDF creation failed: $error');
    if (error is PlatformException && error.code == 'FILE_EXISTS') {
      return context.l10n.pdfNameAlreadyExists;
    }
    if (error is FileSystemException &&
        (error.osError?.errorCode == 17 ||
            error.message.toLowerCase().contains('exists'))) {
      return context.l10n.pdfNameAlreadyExists;
    }
    if (error is FormatException) {
      if (_isManagingPdf) {
        return switch (error.message) {
          'Keep at least one page in the PDF.' => context.l10n.keepOnePage,
          'The selected page order is invalid.' => context.l10n.invalidPageOrder,
          'The selected PDF contains no pages.' ||
          'The PDF contains no pages.' => context.l10n.pdfHasNoPages,
          'Enter a valid PDF filename.' => context.l10n.validPdfFilename,
          'This PDF could not be safely reordered. The original was not changed.' ||
          'The reordered PDF failed page validation. The original was not changed.' =>
            context.l10n.couldNotSafelyReorderPdf,
          _ => context.l10n.couldNotSavePdf,
        };
      }
      return context.l10n.couldNotLoadImage;
    }
    if (error is StateError) {
      return _isManagingPdf
          ? context.l10n.couldNotSavePdf
          : context.l10n.couldNotFinishProcessingImages;
    }
    if (error is PlatformException && error.code == 'FILE_NOT_FOUND') {
      return context.l10n.pdfUnavailable;
    }
    return _isManagingPdf
        ? context.l10n.couldNotSavePdf
        : context.l10n.couldNotSaveConvertedPdf;
  }

  @override
  Widget build(BuildContext context) => PopScope<ImagePdfSortResult>(
    canPop: false,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop && !_converting) _returnToEditor();
    },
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
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Row(
                      children: [
                        IconButton(
                          tooltip: context.l10n.back,
                          onPressed: _converting ? null : _returnToEditor,
                          icon: Icon(
                            Icons.arrow_back_ios_new,
                            color: AppTheme.textPrimaryOf(context),
                          ),
                        ),
                        Text(
                          _isManagingPdf
                              ? context.l10n.toolManagePages
                              : context.l10n.toolImageToPdf,
                          style: TextStyle(
                            color: AppTheme.textPrimaryOf(context),
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(16, 14, 16, 10),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  context.l10n.longPressToSort,
                  style: TextStyle(color: AppColors.mainGrey, fontSize: 14),
                ),
              ),
            ),
            if (_pages.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  _isManagingPdf
                      ? context.l10n.keepOnePage
                      : context.l10n.addOneImage,
                  style: const TextStyle(
                    color: AppColors.mainGrey,
                    fontSize: 13,
                  ),
                ),
              ),
            Expanded(
              child: SizedBox.expand(
                key: _gridViewportKey,
                child: AnimatedGrid(
                  key: _gridKey,
                  controller: _gridScrollController,
                  padding: const EdgeInsets.fromLTRB(14, 2, 14, 14),
                  initialItemCount: _pages.length + (_isManagingPdf ? 0 : 1),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.92,
                  ),
                  itemBuilder: _buildGridItem,
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton(
                    onPressed: _pages.isEmpty || _converting ? null : _convert,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.selectedBlue,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: AppTheme.cardOf(context),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _converting
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            _isManagingPdf
                                ? context.l10n.saveChanges
                                : context.l10n.convertToPdf,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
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

class _SortablePage {
  const _SortablePage.image(this.image)
    : pdfSource = null,
      originalPageIndex = null;

  const _SortablePage.pdf(this.pdfSource, this.originalPageIndex)
    : image = null;

  final ProcessedGalleryImage? image;
  final PdfPageSortSource? pdfSource;
  final int? originalPageIndex;

  String get id =>
      image?.source.id ?? '${pdfSource!.path}#page-$originalPageIndex';
  String name(BuildContext context) =>
      image?.source.name ?? context.l10n.pageNumber(originalPageIndex! + 1);
}

class _PdfPageTile extends StatelessWidget {
  const _PdfPageTile({
    super.key,
    required this.page,
    this.onRemove,
    this.highlighted = false,
  });

  final _SortablePage page;
  final VoidCallback? onRemove;
  final bool highlighted;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(12),
      border: Border.all(
        color: highlighted ? AppColors.selectedBlue : AppTheme.cardOf(context),
        width: highlighted ? 2 : 1,
      ),
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(11),
      child: Stack(
        fit: StackFit.expand,
        children: [
          _buildPagePreview(context),
          Positioned(
            left: 8,
            bottom: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                page.name(context),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontSize: 11),
              ),
            ),
          ),
          Positioned(
            top: 5,
            right: 5,
            child: Material(
              color: Colors.black54,
              shape: const CircleBorder(),
              child: IconButton(
                tooltip: context.l10n.removePage,
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints.tightFor(
                  width: 32,
                  height: 32,
                ),
                padding: EdgeInsets.zero,
                onPressed: onRemove,
                icon: const Icon(Icons.close, color: Colors.white, size: 18),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _buildPagePreview(BuildContext context) {
    final image = page.image;
    if (image != null) {
      return Image.file(
        File(image.outputPath),
        cacheWidth: 600,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _brokenPreview(context),
      );
    }
    return FutureBuilder<Uint8List?>(
      future: page.pdfSource!.thumbnail(page.originalPageIndex!),
      builder: (context, snapshot) {
        final bytes = snapshot.data;
        if (bytes != null) {
          return Image.memory(
            bytes,
            cacheWidth: 260,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) =>
                _brokenPreview(context),
          );
        }
        if (snapshot.hasError) return _brokenPreview(context);
        return ColoredBox(
          color: AppTheme.cardOf(context),
          child: const Center(
            child: SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.selectedBlue,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _brokenPreview(BuildContext context) => ColoredBox(
    color: AppTheme.cardOf(context),
    child: const Icon(Icons.broken_image_outlined, color: AppColors.mainGrey),
  );
}

class _AddPagesTile extends StatelessWidget {
  const _AddPagesTile({required this.onTap});
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(12),
    child: Container(
      decoration: BoxDecoration(
        color: AppTheme.cardOf(context),
        border: Border.all(color: AppColors.mainGrey.withValues(alpha: 0.55)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.add_photo_alternate_outlined,
            color: AppColors.selectedBlue,
            size: 34,
          ),
          const SizedBox(height: 8),
          Text(
            context.l10n.addPages,
            style: TextStyle(
              color: AppTheme.textPrimaryOf(context),
              fontSize: 14,
            ),
          ),
        ],
      ),
    ),
  );
}

class _AddPdfPagesScreen extends StatefulWidget {
  const _AddPdfPagesScreen({required this.existingIds});
  final Set<String> existingIds;

  @override
  State<_AddPdfPagesScreen> createState() => _AddPdfPagesScreenState();
}

class _AddPdfPagesScreenState extends State<_AddPdfPagesScreen> {
  List<GalleryAlbum> _albums = const <GalleryAlbum>[];
  List<GalleryImage> _images = const <GalleryImage>[];
  final Set<String> _selected = <String>{};
  GalleryAlbum? _album;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadAlbums();
  }

  Future<void> _loadAlbums() async {
    try {
      final albums = await ImageGalleryService.getAlbums();
      if (!mounted) return;
      setState(() {
        _albums = albums;
        _album = albums.isEmpty ? null : albums.first;
      });
      await _loadImages(_album?.id ?? 'all');
    } catch (_) {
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
    });
    try {
      final images = await ImageGalleryService.getImages(albumId);
      if (!mounted) return;
      setState(() {
        _images = images;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _images = const <GalleryImage>[];
        _loading = false;
        _error = context.l10n.couldNotLoadGalleryImages;
      });
    }
  }

  Future<void> _chooseAlbum() async {
    if (_albums.isEmpty) return;
    final selected = await showModalBottomSheet<GalleryAlbum>(
      context: context,
      backgroundColor: AppTheme.cardOf(context),
      builder: (context) => SafeArea(
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: _albums.length,
          itemBuilder: (context, index) {
            final album = _albums[index];
            return ListTile(
              title: Text(
                album.id == 'all' ? context.l10n.allImages : album.name,
                style: TextStyle(color: AppTheme.textPrimaryOf(context)),
              ),
              subtitle: Text(
                context.l10n.galleryImageCount(album.count),
                style: const TextStyle(color: AppColors.mainGrey),
              ),
              trailing: album.id == _album?.id
                  ? const Icon(Icons.check, color: AppColors.selectedBlue)
                  : null,
              onTap: () => Navigator.of(context).pop(album),
            );
          },
        ),
      ),
    );
    if (selected == null || selected.id == _album?.id) return;
    setState(() => _album = selected);
    await _loadImages(selected.id);
  }

  void _finish() {
    final selected = _images
        .where((image) => _selected.contains(image.id))
        .toList(growable: false);
    Navigator.of(context).pop(selected);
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
                child: Row(
                  children: [
                    IconButton(
                      tooltip: context.l10n.back,
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icon(
                        Icons.arrow_back_ios_new,
                        color: AppTheme.textPrimaryOf(context),
                      ),
                    ),
                    Expanded(
                      child: InkWell(
                        onTap: _chooseAlbum,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: Text(
                                _album == null || _album!.id == 'all'
                                    ? context.l10n.allImages
                                    : _album!.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: AppTheme.textPrimaryOf(context),
                                  fontSize: 17,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.arrow_drop_down,
                              color: AppTheme.textPrimaryOf(context),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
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
                : GridView.builder(
                    padding: const EdgeInsets.all(14),
                    itemCount: _images.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                    itemBuilder: (context, index) {
                      final image = _images[index];
                      final alreadyAdded = widget.existingIds.contains(
                        image.id,
                      );
                      final selected = _selected.contains(image.id);
                      return InkWell(
                        onTap: alreadyAdded
                            ? null
                            : () => setState(() {
                                if (selected) {
                                  _selected.remove(image.id);
                                } else {
                                  _selected.add(image.id);
                                }
                              }),
                        borderRadius: BorderRadius.circular(9),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(9),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.file(
                                File(image.path),
                                cacheWidth: 360,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) =>
                                    ColoredBox(color: AppTheme.cardOf(context)),
                              ),
                              if (alreadyAdded || selected)
                                ColoredBox(
                                  color: Colors.black.withValues(alpha: 0.35),
                                ),
                              Positioned(
                                right: 5,
                                top: 5,
                                child: Icon(
                                  alreadyAdded || selected
                                      ? Icons.check_box
                                      : Icons.check_box_outline_blank,
                                  size: 21,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  onPressed: _selected.isEmpty ? null : _finish,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.selectedBlue,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(context.l10n.addPagesCount(_selected.length)),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
