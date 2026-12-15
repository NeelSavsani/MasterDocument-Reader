import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_symbols_icons/symbols.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:masterdocumentreader/models/create_pdf_configuration.dart';
import 'package:masterdocumentreader/models/document_editor_objects.dart';
import 'package:masterdocumentreader/screens/image_tools/pdf_success_screen.dart';
import 'package:masterdocumentreader/screens/image_tools/text_editor_screen.dart'
    show ImageEditorTextInputDialog;
import 'package:masterdocumentreader/services/image_gallery_service.dart';
import 'package:masterdocumentreader/services/image_pdf_generation_service.dart';
import 'package:masterdocumentreader/services/page_template_geometry.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/widgets/document_template_page.dart';
import 'package:masterdocumentreader/widgets/editor_value_slider_row.dart';

enum _EditorTool { text, addText, image, annotate, sign }

enum _TextResizeAxes { horizontal, vertical, both }

class _CanvasPointer {
  const _CanvasPointer(this.pageIndex, this.position);

  final int pageIndex;
  final Offset position;
}

class CreatePdfEditorScreen extends StatefulWidget {
  const CreatePdfEditorScreen({super.key, required this.configuration});

  final CreatePdfConfiguration configuration;

  @override
  State<CreatePdfEditorScreen> createState() => _CreatePdfEditorScreenState();
}

class _CreatePdfEditorScreenState extends State<CreatePdfEditorScreen> {
  static const _palette = <Color>[
    Colors.black,
    Colors.white,
    Colors.red,
    Colors.green,
    Colors.blue,
    Colors.cyan,
    Color(0xFFE91E63),
    Colors.orange,
    Color(0xFF795548),
  ];

  late final List<DocumentEditorPage> _pages;
  late final List<ValueNotifier<int>> _pageRevisions;
  late final List<ValueNotifier<int>> _annotationRevisions;
  final ScrollController _pageScroll = ScrollController();
  final List<List<DocumentEditorPage>> _undoHistory = [];
  final List<List<DocumentEditorPage>> _redoHistory = [];
  final List<List<List<Offset>>> _savedSignatures = [];
  final Set<int> _objectPointerIds = <int>{};
  final Set<int> _annotationPointerIds = <int>{};
  final Set<int> _zoomPanPointerIds = <int>{};
  final Map<int, _CanvasPointer> _canvasPointers = <int, _CanvasPointer>{};
  final Set<int> _pagesWithCancelledObjectGesture = <int>{};
  late final List<double> _pageZoomScales;
  late final List<Offset> _pageZoomOffsets;
  int? _pinchingPageIndex;
  double _pinchStartDistance = 0;
  double _pinchStartScale = 1;
  Offset _pinchContentFocal = Offset.zero;
  int? _canvasPanPageIndex;
  Offset? _canvasPanStartPosition;
  Offset _canvasPanStartOffset = Offset.zero;
  List<Offset> _activeStrokePoints = [];
  Offset? _transformStartGlobalPosition;
  DocumentEditorObject? _transformStartObject;
  int _nextObjectId = 0;
  int? _selectedObjectId;
  int _activePage = 0;
  bool _saving = false;
  bool _dirty = false;
  _EditorTool _tool = _EditorTool.text;
  Color _brushColor = const Color(0xFFE53935);
  double _brushSize = 4;
  bool _eraseMode = false;
  bool _eraseUndoRecorded = false;
  Offset? _lastErasePoint;

  CreatePdfConfiguration get _config => widget.configuration;
  DocumentEditorPage get _currentPage => _pages[_activePage];

  DocumentEditorObject? get _selectedObject {
    for (final object in _currentPage.objects) {
      if (object.id == _selectedObjectId) return object;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _pages = List<DocumentEditorPage>.generate(
      _config.pageCount,
      (_) => DocumentEditorPage(),
    );
    _pageRevisions = List<ValueNotifier<int>>.generate(
      _config.pageCount,
      (_) => ValueNotifier<int>(0),
    );
    _annotationRevisions = List<ValueNotifier<int>>.generate(
      _config.pageCount,
      (_) => ValueNotifier<int>(0),
    );
    _pageZoomScales = List<double>.filled(_config.pageCount, 1);
    _pageZoomOffsets = List<Offset>.filled(_config.pageCount, Offset.zero);
    _pageScroll.addListener(_updateActivePageFromScroll);
  }

  @override
  void dispose() {
    _pageScroll
      ..removeListener(_updateActivePageFromScroll)
      ..dispose();
    for (final revision in _pageRevisions) {
      revision.dispose();
    }
    for (final revision in _annotationRevisions) {
      revision.dispose();
    }
    super.dispose();
  }

  List<DocumentEditorPage> _copyPages(List<DocumentEditorPage> pages) =>
      pages.map((page) => page.deepCopy()).toList();

  void _recordChange() {
    _undoHistory.add(_copyPages(_pages));
    _redoHistory.clear();
    _dirty = true;
  }

  void _undo() {
    if (_undoHistory.isEmpty || _saving) return;
    _redoHistory.add(_copyPages(_pages));
    final previous = _undoHistory.removeLast();
    setState(() {
      for (var i = 0; i < _pages.length; i++) {
        _pages[i].objects
          ..clear()
          ..addAll(previous[i].objects);
        _pages[i].strokes
          ..clear()
          ..addAll(previous[i].strokes);
        _annotationRevisions[i].value++;
      }
      _selectedObjectId = null;
      _dirty = _undoHistory.isNotEmpty;
    });
  }

  void _redo() {
    if (_redoHistory.isEmpty || _saving) return;
    _undoHistory.add(_copyPages(_pages));
    final next = _redoHistory.removeLast();
    setState(() {
      for (var i = 0; i < _pages.length; i++) {
        _pages[i].objects
          ..clear()
          ..addAll(next[i].objects);
        _pages[i].strokes
          ..clear()
          ..addAll(next[i].strokes);
        _annotationRevisions[i].value++;
      }
      _selectedObjectId = null;
      _dirty = true;
    });
  }

  void _updateActivePageFromScroll() {
    if (!_pageScroll.hasClients) return;
    final screenWidth = MediaQuery.sizeOf(context).width - 32;
    final pageHeight =
        screenWidth / (_config.pageWidthMm / _config.pageHeightMm);
    final pageIndex = ((_pageScroll.offset + 1) / (pageHeight + 20))
        .floor()
        .clamp(0, _pages.length - 1);
    if (pageIndex != _activePage && mounted) {
      setState(() {
        _activePage = pageIndex;
        _selectedObjectId = null;
      });
    }
  }

  Future<String?> _requestText({required String initialText}) =>
      showDialog<String>(
        context: context,
        builder: (_) => ImageEditorTextInputDialog(initial: initialText),
      );

  Future<void> _addText() async {
    if (_saving) return;
    _recordChange();
    setState(() {
      final object = DocumentEditorObject(
        id: _nextObjectId++,
        type: DocumentObjectType.text,
        text: 'Tap to edit',
        x: .12,
        y: .14,
        width: .72,
        height: .16,
        fontSize: 24,
        color: _config.pageColor.computeLuminance() > .45
            ? Colors.black
            : Colors.white,
      );
      _currentPage.objects.add(object);
      _selectedObjectId = object.id;
      _tool = _EditorTool.text;
    });
  }

  Future<void> _editSelectedText() async {
    final selected = _selectedObject;
    if (selected == null || selected.type != DocumentObjectType.text) return;
    await _editTextObject(selected, _activePage);
  }

  Future<void> _editTextObject(
    DocumentEditorObject object,
    int pageIndex,
  ) async {
    if (object.type != DocumentObjectType.text || _saving) return;
    if (pageIndex < 0 || pageIndex >= _pages.length) return;
    setState(() {
      _activePage = pageIndex;
      _selectedObjectId = object.id;
      _tool = _EditorTool.text;
    });
    final updatedText = await _requestText(initialText: object.text);
    if (!mounted || updatedText == null || updatedText.trim().isEmpty) return;
    DocumentEditorObject? current;
    for (final page in _pages) {
      for (final item in page.objects) {
        if (item.id == object.id) {
          current = item;
          break;
        }
      }
      if (current != null) break;
    }
    if (current == null) return;
    _recordChange();
    _replaceObject(current.copyWith(text: updatedText.trim()));
  }

  void _replaceObject(DocumentEditorObject updated, {bool pageOnly = false}) {
    for (var pageIndex = 0; pageIndex < _pages.length; pageIndex++) {
      final page = _pages[pageIndex];
      final index = page.objects.indexWhere(
        (object) => object.id == updated.id,
      );
      if (index < 0) continue;
      if (pageOnly) {
        page.objects[index] = updated;
        _pageRevisions[pageIndex].value++;
        return;
      }
      setState(() => page.objects[index] = updated);
      return;
    }
  }

  void _selectObject(DocumentEditorObject object, int pageIndex) {
    setState(() {
      _activePage = pageIndex;
      _selectedObjectId = object.id;
      _tool = object.type == DocumentObjectType.text ? _EditorTool.text : _tool;
    });
  }

  void _beginObjectTransform(
    DocumentEditorObject object,
    int pageIndex,
    Offset globalPosition,
  ) {
    if (_pinchingPageIndex == pageIndex ||
        _pagesWithCancelledObjectGesture.contains(pageIndex)) {
      return;
    }
    _recordChange();
    _transformStartGlobalPosition = globalPosition;
    _transformStartObject = object;
    setState(() {
      _activePage = pageIndex;
      _selectedObjectId = object.id;
    });
  }

  void _endObjectTransform() {
    _transformStartGlobalPosition = null;
    _transformStartObject = null;
  }

  void _lockObjectPointer(PointerDownEvent event) {
    if (_objectPointerIds.add(event.pointer)) setState(() {});
  }

  void _unlockObjectPointer(PointerEvent event) {
    if (_objectPointerIds.remove(event.pointer) && mounted) setState(() {});
  }

  void _handleCanvasPointerDown(PointerDownEvent event, int pageIndex) {
    _lockAnnotationPointer(event);
    final selected = _selectedObject;
    if (pageIndex == _activePage &&
        selected?.type == DocumentObjectType.text &&
        _isNearTextResizeHandle(
          _toCanvasPosition(event.localPosition, pageIndex),
          selected!,
        )) {
      _objectPointerIds.add(event.pointer);
    }
    _canvasPointers[event.pointer] = _CanvasPointer(
      pageIndex,
      event.localPosition,
    );
    final pagePointers = _canvasPointers.entries
        .where((entry) => entry.value.pageIndex == pageIndex)
        .take(2)
        .toList();
    if (pagePointers.length == 2) {
      if (_activePage != pageIndex) {
        _activePage = pageIndex;
        _selectedObjectId = null;
      }
      final first = pagePointers[0].value.position;
      final second = pagePointers[1].value.position;
      final scale = _pageZoomScales[pageIndex];
      final focal = (first + second) / 2;
      _pinchingPageIndex = pageIndex;
      _pinchStartDistance = (second - first).distance;
      _pinchStartScale = scale;
      _pinchContentFocal = (focal - _pageZoomOffsets[pageIndex]) / scale;
      _pagesWithCancelledObjectGesture.add(pageIndex);
      _endObjectTransform();
      if (_tool == _EditorTool.annotate) _finishAnnotation();
      _canvasPanPageIndex = null;
      _canvasPanStartPosition = null;
    } else if (_pageZoomScales[pageIndex] > 1) {
      _zoomPanPointerIds.add(event.pointer);
    }
    if (_pinchingPageIndex == pageIndex ||
        _zoomPanPointerIds.contains(event.pointer) ||
        _objectPointerIds.isNotEmpty ||
        _annotationPointerIds.isNotEmpty) {
      if (mounted) setState(() {});
    }
  }

  void _handleCanvasPointerMove(PointerMoveEvent event, int pageIndex) {
    final pointer = _canvasPointers[event.pointer];
    if (pointer == null || pointer.pageIndex != pageIndex) return;
    _canvasPointers[event.pointer] = _CanvasPointer(
      pageIndex,
      event.localPosition,
    );
    if (_pinchingPageIndex != pageIndex) return;
    final pagePointers = _canvasPointers.values
        .where((item) => item.pageIndex == pageIndex)
        .take(2)
        .toList();
    if (pagePointers.length < 2 || _pinchStartDistance <= 0) return;
    final first = pagePointers[0].position;
    final second = pagePointers[1].position;
    final focal = (first + second) / 2;
    final distance = (second - first).distance;
    final scale = (_pinchStartScale * distance / _pinchStartDistance)
        .clamp(1.0, 4.0)
        .toDouble();
    final screenWidth = MediaQuery.sizeOf(context).width;
    final pageWidth = screenWidth - 32;
    final pageHeight = pageWidth / (_config.pageWidthMm / _config.pageHeightMm);
    final offset = _clampPageOffset(
      focal - _pinchContentFocal * scale,
      Size(pageWidth, pageHeight),
      scale,
    );
    setState(() {
      _pageZoomScales[pageIndex] = scale;
      _pageZoomOffsets[pageIndex] = offset;
    });
  }

  void _handleCanvasPointerUp(PointerEvent event, int pageIndex) {
    _canvasPointers.remove(event.pointer);
    _zoomPanPointerIds.remove(event.pointer);
    _objectPointerIds.remove(event.pointer);
    _unlockAnnotationPointer(event);
    final remainingOnPage = _canvasPointers.values.any(
      (pointer) => pointer.pageIndex == pageIndex,
    );
    if (!remainingOnPage) {
      _pagesWithCancelledObjectGesture.remove(pageIndex);
      if (_pinchingPageIndex == pageIndex) _pinchingPageIndex = null;
      if (_canvasPanPageIndex == pageIndex) {
        _canvasPanPageIndex = null;
        _canvasPanStartPosition = null;
      }
    }
    if (mounted) setState(() {});
  }

  Offset _clampPageOffset(Offset offset, Size size, double scale) => Offset(
    offset.dx.clamp(size.width * (1 - scale), 0.0).toDouble(),
    offset.dy.clamp(size.height * (1 - scale), 0.0).toDouble(),
  );

  Offset _toCanvasPosition(Offset position, int pageIndex) =>
      (position - _pageZoomOffsets[pageIndex]) / _pageZoomScales[pageIndex];

  bool _isNearTextResizeHandle(Offset point, DocumentEditorObject object) {
    final pageWidth = MediaQuery.sizeOf(context).width - 32;
    final pageHeight = pageWidth / (_config.pageWidthMm / _config.pageHeightMm);
    final rect = Rect.fromLTWH(
      object.x * pageWidth,
      object.y * pageHeight,
      object.width * pageWidth,
      object.height * pageHeight,
    );
    const hitRadius = 22.0;
    final withinHorizontal =
        point.dx >= rect.left - hitRadius && point.dx <= rect.right + hitRadius;
    final withinVertical =
        point.dy >= rect.top - hitRadius && point.dy <= rect.bottom + hitRadius;
    final nearTop = (point.dy - rect.top).abs() <= hitRadius;
    final nearBottom = (point.dy - rect.bottom).abs() <= hitRadius;
    final nearLeft = (point.dx - rect.left).abs() <= hitRadius;
    final nearRight = (point.dx - rect.right).abs() <= hitRadius;
    return (withinHorizontal && (nearTop || nearBottom)) ||
        (withinVertical && (nearLeft || nearRight));
  }

  void _startCanvasPan(int pageIndex, DragStartDetails details) {
    if (_pinchingPageIndex == pageIndex ||
        _pageZoomScales[pageIndex] <= 1 ||
        _objectPointerIds.isNotEmpty) {
      return;
    }
    _canvasPanPageIndex = pageIndex;
    _canvasPanStartPosition = details.localPosition;
    _canvasPanStartOffset = _pageZoomOffsets[pageIndex];
  }

  void _updateCanvasPan(
    int pageIndex,
    DragUpdateDetails details,
    Size pageSize,
  ) {
    if (_canvasPanPageIndex != pageIndex || _canvasPanStartPosition == null) {
      return;
    }
    final delta = details.localPosition - _canvasPanStartPosition!;
    setState(() {
      _pageZoomOffsets[pageIndex] = _clampPageOffset(
        _canvasPanStartOffset + delta,
        pageSize,
        _pageZoomScales[pageIndex],
      );
    });
  }

  void _lockAnnotationPointer(PointerDownEvent event) {
    if (_tool == _EditorTool.annotate &&
        _annotationPointerIds.add(event.pointer)) {
      setState(() {});
    }
  }

  void _unlockAnnotationPointer(PointerEvent event) {
    if (_annotationPointerIds.remove(event.pointer) && mounted) {
      setState(() {});
    }
  }

  void _moveObject(
    DocumentEditorObject object,
    DragUpdateDetails details,
    Size pageSize,
    int pageIndex,
  ) {
    if (_pinchingPageIndex != null ||
        _pagesWithCancelledObjectGesture.isNotEmpty) {
      return;
    }
    final start = _transformStartObject ?? object;
    final pointerStart =
        _transformStartGlobalPosition ?? details.globalPosition;
    final delta =
        (details.globalPosition - pointerStart) / _pageZoomScales[pageIndex];
    final x = (start.x + delta.dx / pageSize.width)
        .clamp(0.0, 1 - start.width)
        .toDouble();
    final y = (start.y + delta.dy / pageSize.height)
        .clamp(0.0, 1 - start.height)
        .toDouble();
    _replaceObject(start.copyWith(x: x, y: y), pageOnly: true);
  }

  void _resizeObject(
    DocumentEditorObject object,
    DragUpdateDetails details,
    Size pageSize, {
    required int pageIndex,
    _TextResizeAxes axes = _TextResizeAxes.both,
    bool fromLeft = false,
    bool fromTop = false,
  }) {
    if (_pinchingPageIndex != null ||
        _pagesWithCancelledObjectGesture.isNotEmpty) {
      return;
    }
    final start = _transformStartObject ?? object;
    final pointerStart =
        _transformStartGlobalPosition ?? details.globalPosition;
    final delta =
        (details.globalPosition - pointerStart) / _pageZoomScales[pageIndex];
    final minWidth = math.min(.08, 1 - start.x);
    final minHeight = math.min(.06, 1 - start.y);
    var width = (start.width + delta.dx / pageSize.width)
        .clamp(minWidth, 1 - start.x)
        .toDouble();
    var height = (start.height + delta.dy / pageSize.height)
        .clamp(minHeight, 1 - start.y)
        .toDouble();

    if (start.type == DocumentObjectType.image ||
        start.type == DocumentObjectType.signature) {
      final sourceRatio = start.sourceAspectRatio > 0
          ? start.sourceAspectRatio
          : 1.0;
      final ratio =
          start.type == DocumentObjectType.image &&
              start.rotationQuarterTurns.isOdd
          ? 1 / sourceRatio
          : sourceRatio;
      final widthFromHeight =
          (start.height + delta.dy / pageSize.height) *
          ratio *
          pageSize.height /
          pageSize.width;
      final horizontalSizeChange = delta.dx.abs();
      final verticalSizeChangeAsWidth =
          delta.dy.abs() * ratio * pageSize.height / pageSize.width;
      width =
          (verticalSizeChangeAsWidth > horizontalSizeChange
                  ? widthFromHeight
                  : start.width + delta.dx / pageSize.width)
              .clamp(minWidth, 1 - start.x)
              .toDouble();
      height = width / ratio * pageSize.width / pageSize.height;
      if (height > 1 - start.y) {
        height = 1 - start.y;
        width = height * ratio * pageSize.height / pageSize.width;
      }
    } else {
      const minTextWidth = .08;
      const minTextHeight = .05;
      final right = start.x + start.width;
      final bottom = start.y + start.height;
      var left = start.x;
      var top = start.y;
      var nextRight = right;
      var nextBottom = bottom;
      if (axes != _TextResizeAxes.vertical) {
        if (fromLeft) {
          left = (start.x + delta.dx / pageSize.width)
              .clamp(0.0, right - minTextWidth)
              .toDouble();
        } else {
          nextRight = (right + delta.dx / pageSize.width)
              .clamp(start.x + minTextWidth, 1.0)
              .toDouble();
        }
      }
      if (axes != _TextResizeAxes.horizontal) {
        if (fromTop) {
          top = (start.y + delta.dy / pageSize.height)
              .clamp(0.0, bottom - minTextHeight)
              .toDouble();
        } else {
          nextBottom = (bottom + delta.dy / pageSize.height)
              .clamp(start.y + minTextHeight, 1.0)
              .toDouble();
        }
      }
      width = nextRight - left;
      height = nextBottom - top;
      _replaceObject(
        start.copyWith(x: left, y: top, width: width, height: height),
        pageOnly: true,
      );
      return;
    }
    _replaceObject(
      start.copyWith(width: width, height: height),
      pageOnly: true,
    );
  }

  void _duplicateSelected() {
    final selected = _selectedObject;
    if (selected == null) return;
    _recordChange();
    setState(() {
      final copy = selected.copyWith(
        x: (selected.x + .04).clamp(0.0, 1 - selected.width),
        y: (selected.y + .04).clamp(0.0, 1 - selected.height),
      );
      final duplicate = DocumentEditorObject(
        id: _nextObjectId++,
        type: copy.type,
        x: copy.x,
        y: copy.y,
        width: copy.width,
        height: copy.height,
        text: copy.text,
        imagePath: copy.imagePath,
        sourceAspectRatio: copy.sourceAspectRatio,
        rotationQuarterTurns: copy.rotationQuarterTurns,
        paths: copy.paths,
        fontSize: copy.fontSize,
        color: copy.color,
        fontFamily: copy.fontFamily,
        bold: copy.bold,
        italic: copy.italic,
        underline: copy.underline,
        strikethrough: copy.strikethrough,
        alignment: copy.alignment,
      );
      _currentPage.objects.add(duplicate);
      _selectedObjectId = duplicate.id;
    });
  }

  void _rotateSelectedImage() {
    final selected = _selectedObject;
    if (selected == null || selected.type != DocumentObjectType.image) return;

    _recordChange();
    final pageAspect = _config.pageWidthMm / _config.pageHeightMm;
    var width = selected.height / pageAspect;
    var height = selected.width * pageAspect;

    // Keep the rotated image inside the page while preserving its center and
    // aspect ratio if the new orientation would cross a page edge.
    final scale = math.min(1.0, math.min(1 / width, 1 / height));
    width *= scale;
    height *= scale;
    final centerX = selected.x + selected.width / 2;
    final centerY = selected.y + selected.height / 2;
    final x = (centerX - width / 2).clamp(0.0, 1 - width).toDouble();
    final y = (centerY - height / 2).clamp(0.0, 1 - height).toDouble();

    _replaceObject(
      selected.copyWith(
        x: x,
        y: y,
        width: width,
        height: height,
        rotationQuarterTurns: (selected.rotationQuarterTurns + 1) % 4,
      ),
    );
  }

  void _deleteSelected() {
    final selected = _selectedObject;
    if (selected == null) return;
    _recordChange();
    setState(() {
      _currentPage.objects.removeWhere((object) => object.id == selected.id);
      _selectedObjectId = null;
    });
  }

  void _clearAnnotations() {
    if (_currentPage.strokes.isEmpty) return;
    _recordChange();
    setState(_currentPage.strokes.clear);
    _annotationRevisions[_activePage].value++;
  }

  Future<void> _pickImages() async {
    try {
      final albums = await ImageGalleryService.getAlbums();
      if (!mounted) return;
      if (albums.isEmpty) {
        _showMessage('No images were found in the gallery.');
        return;
      }
      final selectedAlbum = await showModalBottomSheet<GalleryAlbum>(
        context: context,
        backgroundColor: AppColors.cardBackground,
        builder: (context) => SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              const ListTile(
                title: Text(
                  'Choose an album',
                  style: TextStyle(color: Colors.white),
                ),
              ),
              for (final album in albums)
                ListTile(
                  leading: const Icon(
                    Icons.photo_album_outlined,
                    color: AppColors.selectedBlue,
                  ),
                  title: Text(
                    album.name,
                    style: const TextStyle(color: Colors.white),
                  ),
                  subtitle: Text(
                    '${album.count} images',
                    style: const TextStyle(color: AppColors.mainGrey),
                  ),
                  onTap: () => Navigator.pop(context, album),
                ),
            ],
          ),
        ),
      );
      if (selectedAlbum == null || !mounted) return;
      final images = await ImageGalleryService.getImages(selectedAlbum.id);
      if (!mounted || images.isEmpty) return;
      final selectedPaths = await _chooseGalleryImages(images);
      if (!mounted || selectedPaths == null || selectedPaths.isEmpty) return;
      for (final path in selectedPaths) {
        final bytes = await File(path).readAsBytes();
        final codec = await ui.instantiateImageCodec(bytes);
        final frame = await codec.getNextFrame();
        final ratio = frame.image.width / frame.image.height;
        frame.image.dispose();
        codec.dispose();
        final pageRatio = _config.pageWidthMm / _config.pageHeightMm;
        final width = math.min(.54, .65 * ratio * pageRatio);
        final height = width / ratio * pageRatio;
        _recordChange();
        setState(() {
          final object = DocumentEditorObject(
            id: _nextObjectId++,
            type: DocumentObjectType.image,
            imagePath: path,
            sourceAspectRatio: ratio,
            x: .18,
            y: .18,
            width: width,
            height: height,
          );
          _currentPage.objects.add(object);
          _selectedObjectId = object.id;
          _tool = _EditorTool.text;
        });
      }
    } on PlatformException catch (error) {
      _showMessage(error.message ?? 'Could not open the image gallery.');
    } catch (error) {
      _showMessage('Could not add the selected image: $error');
    }
  }

  Future<List<String>?> _chooseGalleryImages(List<GalleryImage> images) =>
      showDialog<List<String>>(
        context: context,
        builder: (dialogContext) => _GalleryImagePickerDialog(images: images),
      );

  Future<void> _createSignature() async {
    final paths = await showDialog<List<List<Offset>>>(
      context: context,
      barrierDismissible: false,
      builder: (context) => const _SignatureCreationDialog(),
    );
    if (!mounted || paths == null || paths.isEmpty) return;
    _savedSignatures.add(paths);
    _placeSignature(paths);
  }

  Future<void> _fillAndSign() async {
    setState(() => _tool = _EditorTool.sign);
    if (_savedSignatures.isEmpty) {
      await _createSignature();
      return;
    }
    final action = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: AppColors.cardBackground,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(
              title: Text('Fill & Sign', style: TextStyle(color: Colors.white)),
            ),
            for (var index = 0; index < _savedSignatures.length; index++)
              ListTile(
                leading: const Icon(Icons.draw, color: AppColors.selectedBlue),
                title: Text(
                  'Signature ${index + 1}',
                  style: const TextStyle(color: Colors.white),
                ),
                onTap: () => Navigator.pop(context, index),
              ),
            ListTile(
              leading: const Icon(Icons.add, color: AppColors.selectedBlue),
              title: const Text(
                'Create new signature',
                style: TextStyle(color: Colors.white),
              ),
              onTap: () => Navigator.pop(context, -1),
            ),
          ],
        ),
      ),
    );
    if (!mounted || action == null) return;
    if (action < 0) {
      await _createSignature();
    } else {
      _placeSignature(_savedSignatures[action]);
    }
  }

  void _placeSignature(List<List<Offset>> paths) {
    _recordChange();
    setState(() {
      final signature = DocumentEditorObject(
        id: _nextObjectId++,
        type: DocumentObjectType.signature,
        x: .34,
        y: .42,
        width: .32,
        height: .16,
        color: Colors.black,
        paths: paths.map((path) => List<Offset>.unmodifiable(path)).toList(),
        sourceAspectRatio: 2,
      );
      _currentPage.objects.add(signature);
      _selectedObjectId = signature.id;
      _tool = _EditorTool.text;
    });
  }

  Offset _pagePoint(Offset local, Size pageSize) => Offset(
    (local.dx / pageSize.width).clamp(0.0, 1.0),
    (local.dy / pageSize.height).clamp(0.0, 1.0),
  );

  void _startAnnotation(DragStartDetails details, Size pageSize) {
    if (_tool != _EditorTool.annotate) return;
    final point = _pagePoint(details.localPosition, pageSize);
    if (_eraseMode) {
      _eraseUndoRecorded = false;
      _lastErasePoint = point;
      _eraseAt(point, pageSize);
      return;
    }
    _recordChange();
    _activeStrokePoints = [point];
    _currentPage.strokes.add(
      DocumentEditorStroke(
        points: _activeStrokePoints,
        color: _brushColor,
        width: _brushSize / 100,
      ),
    );
    setState(() {});
    _annotationRevisions[_activePage].value++;
  }

  void _updateAnnotation(DragUpdateDetails details, Size pageSize) {
    if (_tool != _EditorTool.annotate) return;
    if (_eraseMode) {
      final point = _pagePoint(details.localPosition, pageSize);
      final previous = _lastErasePoint ?? point;
      final distance = Offset(
        (point.dx - previous.dx) * pageSize.width,
        (point.dy - previous.dy) * pageSize.height,
      ).distance;
      final step = math.max(1.0, _brushSize / 400 * pageSize.width);
      final steps = (distance / step).ceil().clamp(1, 256);
      for (var i = 1; i <= steps; i++) {
        final progress = i / steps;
        _eraseAt(Offset.lerp(previous, point, progress)!, pageSize);
      }
      _lastErasePoint = point;
      return;
    }
    _activeStrokePoints.add(_pagePoint(details.localPosition, pageSize));
    _annotationRevisions[_activePage].value++;
  }

  void _eraseAt(Offset point, Size pageSize) {
    final eraserCenter = Offset(
      point.dx * pageSize.width,
      point.dy * pageSize.height,
    );
    final radius = _brushSize / 200 * pageSize.width;
    final hitStrokes = _currentPage.strokes
        .where(
          (stroke) => _strokeIntersectsEraser(
            stroke,
            eraserCenter,
            radius,
            pageSize.width,
            pageSize.height,
          ),
        )
        .toList();
    if (hitStrokes.isEmpty) return;

    if (!_eraseUndoRecorded) {
      _recordChange();
      _eraseUndoRecorded = true;
      setState(() {});
    }
    _currentPage.strokes.removeWhere(hitStrokes.contains);
    _annotationRevisions[_activePage].value++;
  }

  bool _strokeIntersectsEraser(
    DocumentEditorStroke stroke,
    Offset center,
    double eraserRadius,
    double pageWidth,
    double pageHeight,
  ) {
    if (stroke.points.isEmpty) return false;
    final hitRadius = eraserRadius + stroke.width * pageWidth / 2;
    final hitRadiusSquared = hitRadius * hitRadius;
    Offset toPixels(Offset point) =>
        Offset(point.dx * pageWidth, point.dy * pageHeight);

    final points = stroke.points.map(toPixels).toList(growable: false);
    if (points.length == 1) {
      return (points.single - center).distanceSquared <= hitRadiusSquared;
    }
    for (var i = 0; i < points.length - 1; i++) {
      final start = points[i];
      final segment = points[i + 1] - start;
      final lengthSquared = segment.distanceSquared;
      final projection = lengthSquared == 0
          ? 0.0
          : (((center - start).dx * segment.dx +
                        (center - start).dy * segment.dy) /
                    lengthSquared)
                .clamp(0.0, 1.0)
                .toDouble();
      final closest = start + segment * projection;
      if ((closest - center).distanceSquared <= hitRadiusSquared) return true;
    }
    return false;
  }

  void _finishAnnotation() {
    _activeStrokePoints = [];
    _eraseUndoRecorded = false;
    _lastErasePoint = null;
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _closeEditor() async {
    if (!_dirty) {
      Navigator.of(context).pop();
      return;
    }
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        title: const Text(
          'Discard changes?',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Your document edits have not been saved.',
          style: TextStyle(color: AppColors.mainGrey),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep editing'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    if (discard == true && mounted) Navigator.of(context).pop();
  }

  Future<void> _showHelp() => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: AppColors.cardBackground,
      title: const Text('Editor tips', style: TextStyle(color: Colors.white)),
      content: const Text(
        'Use the toolbar to add text, images, freehand annotations or a signature. Tap an object to select it, drag it to move, and use its corner handle to resize. Undo and redo are in the top bar. Confirm to create your PDF.',
        style: TextStyle(color: AppColors.mainGrey),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Got it'),
        ),
      ],
    ),
  );

  Future<void> _confirmDocument() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final baseName = _config.fileName.replaceFirst(
        RegExp(r'\.pdf$', caseSensitive: false),
        '',
      );
      final path = await ImagePdfGenerationService.createConfiguredPdf(
        fileName: baseName,
        pageCount: _config.pageCount,
        pageWidthMm: _config.pageWidthMm,
        pageHeightMm: _config.pageHeightMm,
        backgroundRed: (_config.pageColor.r * 255).round(),
        backgroundGreen: (_config.pageColor.g * 255).round(),
        backgroundBlue: (_config.pageColor.b * 255).round(),
        template: _config.template,
        pageImageLoader: _renderPagePng,
      );
      if (!mounted) return;
      _dirty = false;
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) =>
              PdfSuccessScreen(filePath: path, fileName: '$baseName.pdf'),
        ),
      );
    } on PlatformException catch (error) {
      if (mounted) {
        _showMessage(
          error.code == 'FILE_EXISTS'
              ? 'A PDF with this name already exists in Downloads. Choose another name.'
              : 'Could not create the PDF. Please try again.',
        );
      }
    } catch (error) {
      _showMessage('Could not create the PDF: $error');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<Uint8List> _renderPagePng(int pageIndex) async {
    final width = (_config.pageWidthMm * 180 / 25.4).round();
    final height = (_config.pageHeightMm * 180 / 25.4).round();
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final pageRect = Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble());
    canvas.drawRect(pageRect, Paint()..color = _config.pageColor);
    _drawTemplate(canvas, width.toDouble(), height.toDouble());

    final page = _pages[pageIndex];
    for (final stroke in page.strokes) {
      _drawNormalizedPath(
        canvas,
        stroke.points,
        Size(width.toDouble(), height.toDouble()),
        Paint()
          ..color = stroke.color
          ..strokeWidth = stroke.width * width
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..style = PaintingStyle.stroke,
      );
    }

    final widthInPoints = _config.pageWidthMm * 72 / 25.4;
    for (final object in page.objects) {
      final rect = Rect.fromLTWH(
        object.x * width,
        object.y * height,
        object.width * width,
        object.height * height,
      );
      if (object.type == DocumentObjectType.image && object.imagePath != null) {
        final bytes = await File(object.imagePath!).readAsBytes();
        final codec = await ui.instantiateImageCodec(bytes);
        final frame = await codec.getNextFrame();
        final turns = object.rotationQuarterTurns % 4;
        final source = Rect.fromLTWH(
          0,
          0,
          frame.image.width.toDouble(),
          frame.image.height.toDouble(),
        );
        final paint = Paint()..filterQuality = FilterQuality.high;
        if (turns == 0) {
          canvas.drawImageRect(frame.image, source, rect, paint);
        } else {
          canvas.save();
          canvas.translate(rect.center.dx, rect.center.dy);
          canvas.rotate(turns * math.pi / 2);
          final drawRect = Rect.fromCenter(
            center: Offset.zero,
            width: turns.isOdd ? rect.height : rect.width,
            height: turns.isOdd ? rect.width : rect.height,
          );
          canvas.drawImageRect(frame.image, source, drawRect, paint);
          canvas.restore();
        }
        frame.image.dispose();
        codec.dispose();
      } else if (object.type == DocumentObjectType.signature) {
        final signatureSize = Size(rect.width, rect.height);
        for (final path in object.paths) {
          _drawNormalizedPath(
            canvas,
            path,
            signatureSize,
            Paint()
              ..color = object.color
              ..strokeWidth = math.max(2, width * .002)
              ..strokeCap = StrokeCap.round
              ..strokeJoin = StrokeJoin.round
              ..style = PaintingStyle.stroke,
            offset: rect.topLeft,
          );
        }
      } else if (object.type == DocumentObjectType.text) {
        final decorations = <TextDecoration>[];
        if (object.underline) decorations.add(TextDecoration.underline);
        if (object.strikethrough) decorations.add(TextDecoration.lineThrough);
        final text = TextPainter(
          text: TextSpan(
            text: object.text,
            style: TextStyle(
              color: object.color,
              fontSize: object.fontSize * width / widthInPoints,
              fontFamily: object.fontFamily,
              fontWeight: object.bold ? FontWeight.bold : FontWeight.normal,
              fontStyle: object.italic ? FontStyle.italic : FontStyle.normal,
              decoration: decorations.isEmpty
                  ? TextDecoration.none
                  : TextDecoration.combine(decorations),
            ),
          ),
          textDirection: TextDirection.ltr,
          textAlign: object.alignment,
        )..layout(maxWidth: rect.width);
        canvas.save();
        canvas.clipRect(rect);
        text.paint(canvas, rect.topLeft);
        canvas.restore();
      }
    }

    final picture = recorder.endRecording();
    final image = await picture.toImage(width, height);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    picture.dispose();
    if (data == null) {
      throw const FormatException('Could not render a PDF page.');
    }
    return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  }

  void _drawTemplate(Canvas canvas, double width, double height) {
    for (final segment in PageTemplateGeometry.segmentsFor(_config.template)) {
      final paint = Paint()
        ..color = switch (segment.stroke) {
          PageTemplateStroke.rule => const Color(0xFFC9CDD1),
          PageTemplateStroke.divider => const Color(0xFF9CA1A6),
          PageTemplateStroke.margin => const Color(0xFFE67C84),
        }
        ..strokeWidth = segment.stroke == PageTemplateStroke.rule ? 1.4 : 1.7;
      canvas.drawLine(
        Offset(segment.x1 * width, segment.y1 * height),
        Offset(segment.x2 * width, segment.y2 * height),
        paint,
      );
    }
  }

  void _drawNormalizedPath(
    Canvas canvas,
    List<Offset> points,
    Size size,
    Paint paint, {
    Offset offset = Offset.zero,
  }) {
    if (points.isEmpty) return;
    final path = Path()
      ..moveTo(
        offset.dx + points.first.dx * size.width,
        offset.dy + points.first.dy * size.height,
      );
    for (final point in points.skip(1)) {
      path.lineTo(
        offset.dx + point.dx * size.width,
        offset.dy + point.dy * size.height,
      );
    }
    if (points.length == 1) {
      canvas.drawCircle(
        Offset(
          offset.dx + points.first.dx * size.width,
          offset.dy + points.first.dy * size.height,
        ),
        paint.strokeWidth / 2,
        paint,
      );
    } else {
      canvas.drawPath(path, paint);
    }
  }

  @override
  Widget build(BuildContext context) {
    final aspectRatio = _config.pageWidthMm / _config.pageHeightMm;
    final pageWidth = MediaQuery.sizeOf(context).width - 32;
    final pageHeight = pageWidth / aspectRatio;
    return Scaffold(
      backgroundColor: AppColors.mainBackground,
      appBar: AppBar(
        backgroundColor: AppColors.cardBackground,
        leading: IconButton(
          tooltip: 'Close editor',
          onPressed: _saving ? null : _closeEditor,
          icon: const Icon(Icons.close),
        ),
        title: Text(
          _config.fileName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 15, color: Colors.white),
        ),
        actions: [
          IconButton(
            tooltip: 'Help',
            onPressed: _showHelp,
            icon: const Icon(Icons.help_outline),
          ),
          IconButton(
            tooltip: 'Undo',
            onPressed: _undoHistory.isEmpty || _saving ? null : _undo,
            icon: const Icon(Icons.undo),
          ),
          IconButton(
            tooltip: 'Redo',
            onPressed: _redoHistory.isEmpty || _saving ? null : _redo,
            icon: const Icon(Icons.redo),
          ),
          IconButton(
            tooltip: 'Create PDF',
            onPressed: _saving ? null : _confirmDocument,
            color: AppColors.selectedBlue,
            icon: _saving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.check_circle),
          ),
        ],
      ),
      body: ListView.separated(
        controller: _pageScroll,
        physics:
            _objectPointerIds.isNotEmpty ||
                _annotationPointerIds.isNotEmpty ||
                _zoomPanPointerIds.isNotEmpty ||
                _pinchingPageIndex != null
            ? const NeverScrollableScrollPhysics()
            : const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 30),
        itemCount: _pages.length,
        separatorBuilder: (_, _) => const SizedBox(height: 20),
        itemBuilder: (context, pageIndex) =>
            _buildPage(pageIndex, pageWidth, pageHeight, aspectRatio),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_selectedObject?.type == DocumentObjectType.text)
              _buildTextFormatPanel(_selectedObject!),
            if (_selectedObject != null) _buildObjectActions(),
            if (_tool == _EditorTool.annotate) _buildAnnotationControls(),
            _buildBottomToolbar(),
          ],
        ),
      ),
    );
  }

  Widget _buildPage(int pageIndex, double width, double height, double ratio) {
    final page = _pages[pageIndex];
    final size = Size(width, height);
    return Listener(
      key: ValueKey('page-canvas-$pageIndex'),
      behavior: HitTestBehavior.opaque,
      onPointerDown: (event) => _handleCanvasPointerDown(event, pageIndex),
      onPointerMove: (event) => _handleCanvasPointerMove(event, pageIndex),
      onPointerUp: (event) => _handleCanvasPointerUp(event, pageIndex),
      onPointerCancel: (event) => _handleCanvasPointerUp(event, pageIndex),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (_pinchingPageIndex == pageIndex ||
              _pagesWithCancelledObjectGesture.contains(pageIndex)) {
            return;
          }
          setState(() {
            _activePage = pageIndex;
            _selectedObjectId = null;
          });
        },
        onPanStart: _tool == _EditorTool.annotate
            ? (details) {
                if (_pinchingPageIndex == pageIndex) return;
                _activePage = pageIndex;
                _startAnnotation(
                  DragStartDetails(
                    globalPosition: details.globalPosition,
                    localPosition: _toCanvasPosition(
                      details.localPosition,
                      pageIndex,
                    ),
                  ),
                  size,
                );
              }
            : _pageZoomScales[pageIndex] > 1
            ? (details) => _startCanvasPan(pageIndex, details)
            : null,
        onPanUpdate: _tool == _EditorTool.annotate
            ? (details) {
                if (_pinchingPageIndex == pageIndex) return;
                _updateAnnotation(
                  DragUpdateDetails(
                    globalPosition: details.globalPosition,
                    delta: details.delta / _pageZoomScales[pageIndex],
                    primaryDelta: details.primaryDelta,
                    localPosition: _toCanvasPosition(
                      details.localPosition,
                      pageIndex,
                    ),
                  ),
                  size,
                );
              }
            : _pageZoomScales[pageIndex] > 1
            ? (details) => _updateCanvasPan(pageIndex, details, size)
            : null,
        onPanEnd: _tool == _EditorTool.annotate
            ? (_) => _finishAnnotation()
            : _pageZoomScales[pageIndex] > 1
            ? (_) {
                _canvasPanPageIndex = null;
                _canvasPanStartPosition = null;
              }
            : null,
        onPanCancel: _tool == _EditorTool.annotate
            ? _finishAnnotation
            : _pageZoomScales[pageIndex] > 1
            ? () {
                _canvasPanPageIndex = null;
                _canvasPanStartPosition = null;
              }
            : null,
        child: AspectRatio(
          aspectRatio: ratio,
          child: ValueListenableBuilder<int>(
            valueListenable: _pageRevisions[pageIndex],
            builder: (context, _, _) => ClipRect(
              child: Transform(
                alignment: Alignment.topLeft,
                transform: Matrix4.identity()
                  ..translateByDouble(
                    _pageZoomOffsets[pageIndex].dx,
                    _pageZoomOffsets[pageIndex].dy,
                    0,
                    1,
                  )
                  ..scaleByDouble(
                    _pageZoomScales[pageIndex],
                    _pageZoomScales[pageIndex],
                    1,
                    1,
                  ),
                child: SizedBox(
                  width: width,
                  height: height,
                  child: Stack(
                    clipBehavior: Clip.hardEdge,
                    children: [
                      Positioned.fill(
                        child: DocumentTemplatePage(
                          template: _config.template,
                          pageColor: _config.pageColor,
                        ),
                      ),
                      Positioned.fill(
                        child: IgnorePointer(
                          child: CustomPaint(
                            painter: _AnnotationPainter(
                              page.strokes,
                              _annotationRevisions[pageIndex],
                            ),
                          ),
                        ),
                      ),
                      for (final object in page.objects)
                        _buildObject(object, size, pageIndex),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildObject(
    DocumentEditorObject object,
    Size pageSize,
    int pageIndex,
  ) {
    final selected = pageIndex == _activePage && object.id == _selectedObjectId;
    final width = pageSize.width * object.width;
    final height = pageSize.height * object.height;
    Widget child;
    if (object.type == DocumentObjectType.image && object.imagePath != null) {
      child = RotatedBox(
        quarterTurns: object.rotationQuarterTurns % 4,
        child: Image.file(
          File(object.imagePath!),
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) =>
              const Center(child: Icon(Icons.broken_image)),
        ),
      );
    } else if (object.type == DocumentObjectType.signature) {
      child = CustomPaint(
        painter: _SignatureObjectPainter(object.paths, object.color),
        child: const SizedBox.expand(),
      );
    } else {
      final decorations = <TextDecoration>[];
      if (object.underline) decorations.add(TextDecoration.underline);
      if (object.strikethrough) decorations.add(TextDecoration.lineThrough);
      child = Align(
        alignment: Alignment.topLeft,
        child: Text(
          object.text,
          textAlign: object.alignment,
          style: TextStyle(
            color: object.color,
            fontSize:
                object.fontSize *
                pageSize.width /
                (_config.pageWidthMm * 72 / 25.4),
            fontFamily: object.fontFamily,
            fontWeight: object.bold ? FontWeight.bold : FontWeight.normal,
            fontStyle: object.italic ? FontStyle.italic : FontStyle.normal,
            decoration: decorations.isEmpty
                ? TextDecoration.none
                : TextDecoration.combine(decorations),
          ),
        ),
      );
    }
    return Positioned(
      left: pageSize.width * object.x,
      top: pageSize.height * object.y,
      width: width,
      height: height,
      child: RepaintBoundary(
        child: Listener(
          key: ValueKey('object-${object.id}'),
          onPointerDown: _tool == _EditorTool.annotate
              ? null
              : _lockObjectPointer,
          onPointerUp: _tool == _EditorTool.annotate
              ? null
              : _unlockObjectPointer,
          onPointerCancel: _tool == _EditorTool.annotate
              ? null
              : _unlockObjectPointer,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () async {
              _selectObject(object, pageIndex);
              if (object.type == DocumentObjectType.text) {
                await _editTextObject(object, pageIndex);
              }
            },
            onPanStart: _tool == _EditorTool.annotate
                ? null
                : (details) => _beginObjectTransform(
                    object,
                    pageIndex,
                    details.globalPosition,
                  ),
            onPanUpdate: _tool == _EditorTool.annotate
                ? null
                : (details) =>
                      _moveObject(object, details, pageSize, pageIndex),
            onPanEnd: _tool == _EditorTool.annotate
                ? null
                : (_) => _endObjectTransform(),
            onPanCancel: _tool == _EditorTool.annotate
                ? null
                : _endObjectTransform,
            child: DecoratedBox(
              decoration: selected
                  ? BoxDecoration(
                      border: Border.all(
                        color: AppColors.selectedBlue,
                        width: 1.5,
                      ),
                    )
                  : const BoxDecoration(),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(child: child),
                  if (selected && object.type == DocumentObjectType.text) ...[
                    _textResizeHandle(
                      object,
                      pageIndex,
                      pageSize,
                      left: -22,
                      top: height / 2 - 22,
                      axes: _TextResizeAxes.horizontal,
                      fromLeft: true,
                    ),
                    _textResizeHandle(
                      object,
                      pageIndex,
                      pageSize,
                      right: -22,
                      top: height / 2 - 22,
                      axes: _TextResizeAxes.horizontal,
                    ),
                    _textResizeHandle(
                      object,
                      pageIndex,
                      pageSize,
                      left: width / 2 - 22,
                      top: -22,
                      axes: _TextResizeAxes.vertical,
                      fromTop: true,
                    ),
                    _textResizeHandle(
                      object,
                      pageIndex,
                      pageSize,
                      left: width / 2 - 22,
                      bottom: -22,
                      axes: _TextResizeAxes.vertical,
                    ),
                    _textResizeHandle(
                      object,
                      pageIndex,
                      pageSize,
                      left: -22,
                      top: -22,
                      axes: _TextResizeAxes.both,
                      fromLeft: true,
                      fromTop: true,
                    ),
                    _textResizeHandle(
                      object,
                      pageIndex,
                      pageSize,
                      right: -22,
                      top: -22,
                      axes: _TextResizeAxes.both,
                      fromTop: true,
                    ),
                    _textResizeHandle(
                      object,
                      pageIndex,
                      pageSize,
                      left: -22,
                      bottom: -22,
                      axes: _TextResizeAxes.both,
                      fromLeft: true,
                    ),
                    _textResizeHandle(
                      object,
                      pageIndex,
                      pageSize,
                      right: -22,
                      bottom: -22,
                      axes: _TextResizeAxes.both,
                    ),
                  ] else if (selected)
                    Positioned(
                      right: -11,
                      bottom: -11,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onPanStart: (details) => _beginObjectTransform(
                          object,
                          pageIndex,
                          details.globalPosition,
                        ),
                        onPanUpdate: (details) => _resizeObject(
                          object,
                          details,
                          pageSize,
                          pageIndex: pageIndex,
                        ),
                        onPanEnd: (_) => _endObjectTransform(),
                        onPanCancel: _endObjectTransform,
                        child: SizedBox(
                          width: 24,
                          height: 24,
                          child: Center(child: _resizeHandleVisual(16)),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _textResizeHandle(
    DocumentEditorObject object,
    int pageIndex,
    Size pageSize, {
    double? left,
    double? right,
    double? top,
    double? bottom,
    required _TextResizeAxes axes,
    bool fromLeft = false,
    bool fromTop = false,
  }) => Positioned(
    left: left,
    right: right,
    top: top,
    bottom: bottom,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onPanStart: (details) =>
          _beginObjectTransform(object, pageIndex, details.globalPosition),
      onPanUpdate: (details) => _resizeObject(
        object,
        details,
        pageSize,
        pageIndex: pageIndex,
        axes: axes,
        fromLeft: fromLeft,
        fromTop: fromTop,
      ),
      onPanEnd: (_) => _endObjectTransform(),
      onPanCancel: _endObjectTransform,
      child: SizedBox(
        width: 44,
        height: 44,
        child: Center(child: _resizeHandleVisual(12)),
      ),
    ),
  );

  Widget _resizeHandleVisual(double size) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: AppColors.selectedBlue,
      shape: BoxShape.circle,
      border: Border.all(color: Colors.white, width: 1.5),
    ),
  );

  Widget _buildObjectActions() {
    final canEditText = _selectedObject?.type == DocumentObjectType.text;
    final canRotateImage = _selectedObject?.type == DocumentObjectType.image;
    return Container(
      height: 46,
      color: AppColors.cardBackground,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (canEditText)
            _contextAction(Icons.edit_outlined, 'Edit', _editSelectedText),
          if (canRotateImage)
            _contextAction(Icons.rotate_right, 'Rotate', _rotateSelectedImage),
          _contextAction(Icons.copy_outlined, 'Duplicate', _duplicateSelected),
          _contextAction(Icons.delete_outline, 'Delete', _deleteSelected),
        ],
      ),
    );
  }

  Widget _contextAction(IconData icon, String label, VoidCallback onPressed) =>
      TextButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 17),
        label: Text(label, style: const TextStyle(fontSize: 12)),
      );

  Widget _buildTextFormatPanel(DocumentEditorObject selected) => Container(
    padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
    color: AppColors.cardBackground,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 36,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _palette.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final color = _palette[index];
              return InkWell(
                onTap: () {
                  _recordChange();
                  _replaceObject(selected.copyWith(color: color));
                },
                child: Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: selected.color == color
                          ? AppColors.selectedBlue
                          : Colors.white54,
                      width: selected.color == color ? 2.5 : 1,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        Row(
          children: [
            const Text(
              'Size',
              style: TextStyle(color: Colors.white70, fontSize: 12),
            ),
            Expanded(
              child: Slider(
                min: 8,
                max: 48,
                value: selected.fontSize.clamp(8, 48),
                activeColor: AppColors.selectedBlue,
                onChangeStart: (_) => _recordChange(),
                onChanged: (value) =>
                    _replaceObject(selected.copyWith(fontSize: value)),
              ),
            ),
            Text(
              selected.fontSize.toStringAsFixed(0),
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
            const SizedBox(width: 6),
            DropdownButton<String>(
              value: selected.fontFamily,
              dropdownColor: AppColors.cardBackground,
              underline: const SizedBox.shrink(),
              style: const TextStyle(color: Colors.white, fontSize: 12),
              items: const [
                DropdownMenuItem(value: 'Roboto', child: Text('Roboto')),
                DropdownMenuItem(value: 'serif', child: Text('Serif')),
                DropdownMenuItem(value: 'monospace', child: Text('Mono')),
              ],
              onChanged: (family) {
                if (family == null) return;
                _recordChange();
                _replaceObject(selected.copyWith(fontFamily: family));
              },
            ),
          ],
        ),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 4,
          children: [
            _formatToggle(
              Icons.format_bold,
              selected.bold,
              () => selected.copyWith(bold: !selected.bold),
              selected,
            ),
            _formatToggle(
              Icons.format_italic,
              selected.italic,
              () => selected.copyWith(italic: !selected.italic),
              selected,
            ),
            _formatToggle(
              Icons.format_underline,
              selected.underline,
              () => selected.copyWith(underline: !selected.underline),
              selected,
            ),
            _formatToggle(
              Icons.format_strikethrough,
              selected.strikethrough,
              () => selected.copyWith(strikethrough: !selected.strikethrough),
              selected,
            ),
            for (final entry in <(TextAlign, IconData)>[
              (TextAlign.left, Icons.format_align_left),
              (TextAlign.center, Icons.format_align_center),
              (TextAlign.right, Icons.format_align_right),
              (TextAlign.justify, Icons.format_align_justify),
            ])
              IconButton(
                visualDensity: VisualDensity.compact,
                color: selected.alignment == entry.$1
                    ? AppColors.selectedBlue
                    : Colors.white70,
                onPressed: () {
                  _recordChange();
                  _replaceObject(selected.copyWith(alignment: entry.$1));
                },
                icon: Icon(entry.$2, size: 18),
              ),
          ],
        ),
      ],
    ),
  );

  Widget _formatToggle(
    IconData icon,
    bool active,
    DocumentEditorObject Function() update,
    DocumentEditorObject selected,
  ) => IconButton(
    visualDensity: VisualDensity.compact,
    color: active ? AppColors.selectedBlue : Colors.white70,
    onPressed: () {
      _recordChange();
      _replaceObject(update());
    },
    icon: Icon(icon, size: 18),
  );

  Widget _buildAnnotationControls() => Container(
    color: AppColors.cardBackground,
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 44,
          child: Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final color in _palette.take(8))
                        GestureDetector(
                          onTap: () => setState(() {
                            _brushColor = color;
                            _eraseMode = false;
                          }),
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: 23,
                            height: 23,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white54,
                                width: !_eraseMode && color == _brushColor
                                    ? 1.5
                                    : 1,
                              ),
                            ),
                            child: !_eraseMode && color == _brushColor
                                ? Icon(
                                    Icons.check,
                                    size: 14,
                                    color: color.computeLuminance() > .5
                                        ? Colors.black
                                        : Colors.white,
                                  )
                                : null,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: () => setState(() => _eraseMode = true),
                style: TextButton.styleFrom(
                  foregroundColor: _eraseMode
                      ? AppColors.selectedBlue
                      : Colors.white70,
                  backgroundColor: _eraseMode
                      ? AppColors.selectedBlue.withValues(alpha: .14)
                      : Colors.transparent,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  visualDensity: VisualDensity.compact,
                ),
                icon: const Icon(Symbols.ink_eraser, size: 18),
                label: const Text('Eraser', style: TextStyle(fontSize: 12)),
              ),
              IconButton(
                tooltip: 'Clear annotations on this page',
                onPressed: _clearAnnotations,
                icon: const Icon(Icons.delete_outline, color: Colors.white70),
              ),
            ],
          ),
        ),
        EditorValueSliderRow(
          label: 'Brush size',
          value: _brushSize,
          min: 2,
          max: 20,
          onChanged: (value) => setState(() => _brushSize = value),
        ),
      ],
    ),
  );

  Widget _buildBottomToolbar() => Container(
    color: AppColors.cardBackground,
    padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
    child: Row(
      children: [
        _toolButton(
          _EditorTool.text,
          Icons.edit_note,
          'Edit Text',
          _editSelectedText,
        ),
        _toolButton(
          _EditorTool.addText,
          Icons.text_fields,
          'Add Text',
          _addText,
        ),
        _toolButton(
          _EditorTool.image,
          Icons.image_outlined,
          'Add Image',
          _pickImages,
        ),
        _toolButton(
          _EditorTool.annotate,
          Icons.draw_outlined,
          'Annotate',
          () async {
            setState(() {
              _tool = _EditorTool.annotate;
              _selectedObjectId = null;
            });
          },
        ),
        _toolButton(
          _EditorTool.sign,
          Icons.gesture,
          'Fill & Sign',
          _fillAndSign,
        ),
      ],
    ),
  );

  Widget _toolButton(
    _EditorTool tool,
    IconData icon,
    String label,
    Future<void> Function() onTap,
  ) {
    final active = _tool == tool;
    return Expanded(
      child: InkWell(
        onTap: _saving ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: active ? AppColors.selectedBlue : Colors.white70,
                size: 22,
              ),
              const SizedBox(height: 3),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: TextStyle(
                    color: active ? AppColors.selectedBlue : Colors.white70,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnnotationPainter extends CustomPainter {
  _AnnotationPainter(this.strokes, this.revision) : super(repaint: revision);

  final List<DocumentEditorStroke> strokes;
  final ValueNotifier<int> revision;

  @override
  void paint(Canvas canvas, Size size) {
    for (final stroke in strokes) {
      if (stroke.points.isEmpty) continue;
      final paint = Paint()
        ..color = stroke.color
        ..strokeWidth = stroke.width * size.width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;
      final path = Path()
        ..moveTo(
          stroke.points.first.dx * size.width,
          stroke.points.first.dy * size.height,
        );
      for (final point in stroke.points.skip(1)) {
        path.lineTo(point.dx * size.width, point.dy * size.height);
      }
      if (stroke.points.length == 1) {
        canvas.drawCircle(
          Offset(
            stroke.points.first.dx * size.width,
            stroke.points.first.dy * size.height,
          ),
          paint.strokeWidth / 2,
          paint,
        );
      } else {
        canvas.drawPath(path, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _AnnotationPainter oldDelegate) =>
      !identical(strokes, oldDelegate.strokes) ||
      !identical(revision, oldDelegate.revision);
}

class _SignatureObjectPainter extends CustomPainter {
  const _SignatureObjectPainter(this.paths, this.color);
  final List<List<Offset>> paths;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = math.max(1.5, size.width * .012)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    for (final points in paths) {
      if (points.isEmpty) continue;
      final path = Path()
        ..moveTo(points.first.dx * size.width, points.first.dy * size.height);
      for (final point in points.skip(1)) {
        path.lineTo(point.dx * size.width, point.dy * size.height);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SignatureObjectPainter oldDelegate) =>
      paths != oldDelegate.paths || color != oldDelegate.color;
}

class _GalleryImagePickerDialog extends StatefulWidget {
  const _GalleryImagePickerDialog({required this.images});
  final List<GalleryImage> images;

  @override
  State<_GalleryImagePickerDialog> createState() =>
      _GalleryImagePickerDialogState();
}

class _GalleryImagePickerDialogState extends State<_GalleryImagePickerDialog> {
  final Set<String> _selected = {};

  @override
  Widget build(BuildContext context) => Dialog(
    backgroundColor: AppColors.mainBackground,
    insetPadding: const EdgeInsets.all(16),
    child: SizedBox(
      height: MediaQuery.sizeOf(context).height * .72,
      child: Column(
        children: [
          ListTile(
            title: const Text(
              'Add images',
              style: TextStyle(color: Colors.white),
            ),
            subtitle: Text(
              '${_selected.length} selected',
              style: const TextStyle(color: AppColors.mainGrey),
            ),
            trailing: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close, color: Colors.white70),
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: widget.images.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 7,
                mainAxisSpacing: 7,
              ),
              itemBuilder: (context, index) {
                final image = widget.images[index];
                final selected = _selected.contains(image.path);
                return GestureDetector(
                  onTap: () => setState(
                    () => selected
                        ? _selected.remove(image.path)
                        : _selected.add(image.path),
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.file(
                        File(image.path),
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) =>
                            const ColoredBox(color: AppColors.cardBackground),
                      ),
                      if (selected)
                        Container(
                          color: AppColors.selectedBlue.withValues(alpha: .35),
                        ),
                      Positioned(
                        right: 5,
                        top: 5,
                        child: Icon(
                          selected
                              ? Icons.check_circle
                              : Icons.radio_button_unchecked,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.pop(context, _selected.toList()),
                child: const Text('Add selected images'),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _SignatureCreationDialog extends StatefulWidget {
  const _SignatureCreationDialog();

  @override
  State<_SignatureCreationDialog> createState() =>
      _SignatureCreationDialogState();
}

class _SignatureCreationDialogState extends State<_SignatureCreationDialog> {
  final List<List<Offset>> _paths = [];

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: AppColors.cardBackground,
    title: const Text(
      'Create signature',
      style: TextStyle(color: Colors.white),
    ),
    content: SizedBox(
      width: 320,
      height: 180,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          return GestureDetector(
            onPanStart: (details) => setState(
              () => _paths.add([
                Offset(
                  details.localPosition.dx / size.width,
                  details.localPosition.dy / size.height,
                ),
              ]),
            ),
            onPanUpdate: (details) => setState(
              () => _paths.last.add(
                Offset(
                  (details.localPosition.dx / size.width).clamp(0.0, 1.0),
                  (details.localPosition.dy / size.height).clamp(0.0, 1.0),
                ),
              ),
            ),
            child: ColoredBox(
              color: Colors.white,
              child: CustomPaint(
                painter: _SignatureDialogPainter(_paths),
                child: const SizedBox.expand(),
              ),
            ),
          );
        },
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => setState(_paths.clear),
        child: const Text('Clear'),
      ),
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: _paths.isEmpty
            ? null
            : () =>
                  Navigator.pop(context, _paths.map(List<Offset>.of).toList()),
        child: const Text('Use signature'),
      ),
    ],
  );
}

class _SignatureDialogPainter extends CustomPainter {
  const _SignatureDialogPainter(this.paths);
  final List<List<Offset>> paths;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    for (final points in paths) {
      if (points.isEmpty) continue;
      final path = Path()
        ..moveTo(points.first.dx * size.width, points.first.dy * size.height);
      for (final point in points.skip(1)) {
        path.lineTo(point.dx * size.width, point.dy * size.height);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SignatureDialogPainter oldDelegate) => true;
}
