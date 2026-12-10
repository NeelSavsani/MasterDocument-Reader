import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:masterdocumentreader/services/image_filter_service.dart';
import 'package:masterdocumentreader/services/image_gallery_service.dart';
import 'package:masterdocumentreader/services/image_pdf_generation_service.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';

class ImagePdfSortResult {
  const ImagePdfSortResult({this.pdfPath, required this.pages});

  final String? pdfPath;
  final List<ProcessedGalleryImage> pages;
}

class ImageToPdfSortScreen extends StatefulWidget {
  const ImageToPdfSortScreen({super.key, required this.pages});

  final List<ProcessedGalleryImage> pages;

  @override
  State<ImageToPdfSortScreen> createState() => _ImageToPdfSortScreenState();
}

class _ImageToPdfSortScreenState extends State<ImageToPdfSortScreen> {
  late final List<ProcessedGalleryImage> _pages = List.of(widget.pages);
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

  static const _gridAnimationDuration = Duration(milliseconds: 220);
  static const _autoScrollEdgeZone = 82.0;
  static const _maxAutoScrollSpeed = 680.0;

  void _returnToEditor() {
    Navigator.of(context).pop(
      ImagePdfSortResult(
        pages: List<ProcessedGalleryImage>.unmodifiable(_pages),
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
      _pageKeys.remove(page.source.id);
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
        final renderObject = _pageKeys[page.source.id]?.currentContext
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
    final itemKey = _pageKeys.putIfAbsent(page.source.id, GlobalKey.new);
    final thumbnail = _PdfPageTile(
      key: ValueKey(page.source.id),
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
    super.dispose();
  }

  Future<void> _addPages() async {
    final existingIds = _pages.map((page) => page.source.id).toSet();
    final added = await Navigator.of(context).push<List<GalleryImage>>(
      MaterialPageRoute<List<GalleryImage>>(
        builder: (_) => _AddPdfPagesScreen(existingIds: existingIds),
      ),
    );
    if (!mounted || added == null || added.isEmpty) return;
    final grid = _gridKey.currentState;
    var insertedAny = false;
    for (final image in added) {
      if (_pages.any((page) => page.source.id == image.id)) continue;
      final page = ProcessedGalleryImage(
        source: image,
        outputPath: image.path,
        filter: ImageFilterPreset.original,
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
      builder: (_) => _PdfFileNameDialog(onCreate: _createPdf),
    );
    if (!mounted || pdfPath == null) return;
    Navigator.of(context).pop(
      ImagePdfSortResult(
        pdfPath: pdfPath,
        pages: List<ProcessedGalleryImage>.unmodifiable(_pages),
      ),
    );
  }

  Future<String> _createPdf(String fileName) async {
    setState(() => _converting = true);
    try {
      return await ImagePdfGenerationService.createPdf(
        _pages,
        fileName: fileName,
      );
    } finally {
      if (mounted) setState(() => _converting = false);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope<ImagePdfSortResult>(
    canPop: false,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop && !_converting) _returnToEditor();
    },
    child: Scaffold(
      backgroundColor: AppColors.mainBackground,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              height: 56,
              color: AppColors.cardBackground,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Back',
                    onPressed: _converting ? null : _returnToEditor,
                    icon: const Icon(
                      Icons.arrow_back_ios_new,
                      color: Colors.white,
                    ),
                  ),
                  const Text(
                    'Image to PDF',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 14, 16, 10),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Long press to sort manually',
                  style: TextStyle(color: AppColors.mainGrey, fontSize: 14),
                ),
              ),
            ),
            if (_pages.isEmpty)
              const Padding(
                padding: EdgeInsets.only(bottom: 10),
                child: Text(
                  'Add at least one image to create a PDF.',
                  style: TextStyle(color: AppColors.mainGrey, fontSize: 13),
                ),
              ),
            Expanded(
              child: SizedBox.expand(
                key: _gridViewportKey,
                child: AnimatedGrid(
                  key: _gridKey,
                  controller: _gridScrollController,
                  padding: const EdgeInsets.fromLTRB(14, 2, 14, 14),
                  initialItemCount: _pages.length + 1,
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
                      disabledBackgroundColor: AppColors.cardBackground,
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
                        : const Text(
                            'Convert to PDF',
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

class _PdfFileNameDialog extends StatefulWidget {
  const _PdfFileNameDialog({required this.onCreate});

  final Future<String> Function(String fileName) onCreate;

  @override
  State<_PdfFileNameDialog> createState() => _PdfFileNameDialogState();
}

class _PdfFileNameDialogState extends State<_PdfFileNameDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: _defaultFileName(DateTime.now()),
  );
  String? _error;
  bool _creating = false;

  String _defaultFileName(DateTime now) =>
      'MDR_${now.year.toString().padLeft(4, '0')}'
      '${now.month.toString().padLeft(2, '0')}'
      '${now.day.toString().padLeft(2, '0')}_'
      '${now.hour.toString().padLeft(2, '0')}'
      '${now.minute.toString().padLeft(2, '0')}';

  String? _validatedName() {
    var name = _controller.text.trim();
    if (name.toLowerCase().endsWith('.pdf')) {
      name = name.substring(0, name.length - 4).trim();
    }
    if (name.isEmpty || name == '.' || name == '..') {
      return 'Enter a file name.';
    }
    if (RegExp(r'[<>:"/\\|?*\x00-\x1F]').hasMatch(name) ||
        name.endsWith('.') ||
        name.endsWith(' ')) {
      return 'Use a valid file name without \\ / : * ? " < > | characters.';
    }
    return null;
  }

  Future<void> _create() async {
    if (_creating) return;
    final validationError = _validatedName();
    if (validationError != null) {
      setState(() => _error = validationError);
      return;
    }
    if (_controller.text.trim().isEmpty) {
      setState(() => _error = 'Select at least one image first.');
      return;
    }
    var name = _controller.text.trim();
    if (name.toLowerCase().endsWith('.pdf')) {
      name = name.substring(0, name.length - 4).trim();
    }
    setState(() {
      _creating = true;
      _error = null;
    });
    try {
      final path = await widget.onCreate(name);
      if (mounted) Navigator.of(context).pop(path);
    } on PlatformException catch (error) {
      debugPrint('PDF creation failed: $error');
      if (!mounted) return;
      setState(() {
        _creating = false;
        _error = error.code == 'FILE_EXISTS'
            ? 'A PDF with this name already exists. Choose another name.'
            : (error.message ?? 'Could not create the PDF. Please try again.');
      });
    } on FileSystemException catch (error) {
      if (!mounted) return;
      debugPrint('PDF creation failed: $error');
      setState(() {
        _creating = false;
        _error =
            error.osError?.errorCode == 17 ||
                error.message.toLowerCase().contains('exists')
            ? 'A PDF with this name already exists. Choose another name.'
            : 'Could not create the PDF. Please try again.';
      });
    } catch (error, stackTrace) {
      debugPrint('PDF creation failed: $error\n$stackTrace');
      if (!mounted) return;
      setState(() {
        _creating = false;
        _error = error is FormatException
            ? 'One of the selected images could not be read.'
            : error is StateError
            ? 'Image processing failed. Please try again.'
            : 'Could not create the PDF. Please try again.';
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: AppColors.cardBackground,
    surfaceTintColor: Colors.transparent,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    title: const Text('File Name', style: TextStyle(color: Colors.white)),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _controller,
          enabled: !_creating,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          textInputAction: TextInputAction.done,
          onChanged: (_) {
            if (_error != null) setState(() => _error = null);
          },
          onSubmitted: (_) => _create(),
          decoration: InputDecoration(
            hintText: 'Enter file name',
            hintStyle: const TextStyle(color: AppColors.mainGrey),
            filled: true,
            fillColor: AppColors.mainBackground,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
            suffixIcon: ValueListenableBuilder<TextEditingValue>(
              valueListenable: _controller,
              builder: (_, value, _) => value.text.isEmpty
                  ? const SizedBox.shrink()
                  : IconButton(
                      tooltip: 'Clear filename',
                      onPressed: _creating
                          ? null
                          : () {
                              _controller.clear();
                              setState(() => _error = null);
                            },
                      icon: const Icon(Icons.close, color: AppColors.mainGrey),
                    ),
            ),
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 8),
          Text(
            _error!,
            style: const TextStyle(color: Color(0xFFFF7676), fontSize: 12),
          ),
        ],
      ],
    ),
    actions: [
      OutlinedButton(
        onPressed: _creating ? null : () => Navigator.of(context).pop(),
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.white,
          side: const BorderSide(color: AppColors.mainGrey),
        ),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: _creating ? null : _create,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.selectedBlue,
          foregroundColor: Colors.white,
        ),
        child: _creating
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Text('Create'),
      ),
    ],
  );
}

class _PdfPageTile extends StatelessWidget {
  const _PdfPageTile({
    super.key,
    required this.page,
    this.onRemove,
    this.highlighted = false,
  });

  final ProcessedGalleryImage page;
  final VoidCallback? onRemove;
  final bool highlighted;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(12),
      border: Border.all(
        color: highlighted ? AppColors.selectedBlue : AppColors.cardBackground,
        width: highlighted ? 2 : 1,
      ),
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(11),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.file(
            File(page.outputPath),
            cacheWidth: 600,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => const ColoredBox(
              color: AppColors.cardBackground,
              child: Icon(
                Icons.broken_image_outlined,
                color: AppColors.mainGrey,
              ),
            ),
          ),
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
                page.source.name,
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
                tooltip: 'Remove page',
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
        color: AppColors.cardBackground,
        border: Border.all(color: AppColors.mainGrey.withValues(alpha: 0.55)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.add_photo_alternate_outlined,
            color: AppColors.selectedBlue,
            size: 34,
          ),
          SizedBox(height: 8),
          Text(
            'Add Pages',
            style: TextStyle(color: Colors.white, fontSize: 14),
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
        _error = 'Could not load photos. Check photo access and retry.';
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
        _error = 'Could not load photos. Check photo access and retry.';
      });
    }
  }

  Future<void> _chooseAlbum() async {
    if (_albums.isEmpty) return;
    final selected = await showModalBottomSheet<GalleryAlbum>(
      context: context,
      backgroundColor: AppColors.mainBackground,
      builder: (context) => SafeArea(
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: _albums.length,
          itemBuilder: (context, index) {
            final album = _albums[index];
            return ListTile(
              title: Text(
                album.name,
                style: const TextStyle(color: Colors.white),
              ),
              subtitle: Text(
                '${album.count} images',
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
    backgroundColor: AppColors.mainBackground,
    body: SafeArea(
      child: Column(
        children: [
          Container(
            height: 56,
            color: AppColors.cardBackground,
            child: Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(
                    Icons.arrow_back_ios_new,
                    color: Colors.white,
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
                            _album?.name ?? 'All Images',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const Icon(Icons.arrow_drop_down, color: Colors.white),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 48),
              ],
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
                          child: const Text('Retry'),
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
                                errorBuilder: (_, _, _) => const ColoredBox(
                                  color: AppColors.cardBackground,
                                ),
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
                  child: Text('Add ${_selected.length} page(s)'),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
