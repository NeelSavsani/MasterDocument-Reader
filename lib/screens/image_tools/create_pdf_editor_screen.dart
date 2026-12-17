import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:masterdocumentreader/models/create_pdf_configuration.dart';
import 'package:masterdocumentreader/models/document_editor_objects.dart';
import 'package:masterdocumentreader/screens/image_tools/pdf_success_screen.dart';
import 'package:masterdocumentreader/screens/image_tools/text_editor_screen.dart'
    show ImageEditorTextInputDialog;
import 'package:masterdocumentreader/services/create_pdf_image_layout.dart';
import 'package:masterdocumentreader/services/create_pdf_text_layout.dart';
import 'package:masterdocumentreader/services/image_gallery_service.dart';
import 'package:masterdocumentreader/services/image_pdf_generation_service.dart';
import 'package:masterdocumentreader/services/pdf_annotation_drawing.dart';
import 'package:masterdocumentreader/services/page_template_geometry.dart';
import 'package:masterdocumentreader/services/pdf_interaction_controller.dart';
import 'package:masterdocumentreader/services/pdf_live_annotation_controller.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/widgets/create_pdf_page_setup.dart';
import 'package:masterdocumentreader/widgets/document_template_page.dart';
import 'package:masterdocumentreader/widgets/pdf_annotation_controls.dart';

enum _EditorTool { addPage, text, addText, image, annotate, sign }

enum _TextResizeAxes { horizontal, vertical, both }

class CreatePdfEditorScreen extends StatefulWidget {
  const CreatePdfEditorScreen({super.key, required this.configuration});

  final CreatePdfConfiguration configuration;

  @override
  State<CreatePdfEditorScreen> createState() => _CreatePdfEditorScreenState();
}

class _CreatePdfEditorScreenState extends State<CreatePdfEditorScreen> {
  static const _palette = PdfAnnotationControls.palette;
  static const double _imageHandleHitSize = 36.0;
  static const double _imageHandlePad = _imageHandleHitSize / 2;
  static const double _imageHandleVisualSize = 22.0;

  late final List<DocumentEditorPage> _pages;
  late final List<ValueNotifier<int>> _pageRevisions;
  final PdfInteractionController _interaction = PdfInteractionController();
  final PdfLiveAnnotationController _liveAnnotations =
      PdfLiveAnnotationController();
  final TransformationController _viewController = TransformationController();
  final List<List<DocumentEditorPage>> _undoHistory = [];
  final List<List<DocumentEditorPage>> _redoHistory = [];
  final List<List<List<Offset>>> _savedSignatures = [];
  final Set<int> _objectPointerIds = <int>{};
  final Set<int> _objectOriginatedPointers = <int>{};
  final Set<int> _canvasPointers = <int>{};
  final Map<int, Offset> _tapDownPositions = <int, Offset>{};
  bool _multiTouchTapCancelled = false;
  Offset? _doubleTapLocalPosition;
  double _lastViewportWidth = 0;
  double _lastViewportHeight = 0;
  Offset? _transformStartGlobalPosition;
  DocumentEditorObject? _transformStartObject;
  int _nextObjectId = 0;
  int? _selectedObjectId;
  int _activePage = 0;
  bool _suppressViewportPageSync = false;
  bool _saving = false;
  bool _dirty = false;
  _EditorTool _tool = _EditorTool.text;
  Color _brushColor = const Color(0xFFE53935);
  double _brushSize = 4;
  double _eraserSize = 4;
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
      (_) => DocumentEditorPage(
        pageWidthMm: _config.pageWidthMm,
        pageHeightMm: _config.pageHeightMm,
        pageColor: _config.pageColor,
        template: _config.template,
      ),
    );
    _pageRevisions = List<ValueNotifier<int>>.generate(
      _config.pageCount,
      (_) => ValueNotifier<int>(0),
    );
    _interaction.addListener(_onInteractionModeChanged);
    _viewController.addListener(_updateActivePageFromViewport);
  }

  @override
  void dispose() {
    _interaction
      ..removeListener(_onInteractionModeChanged)
      ..dispose();
    _viewController
      ..removeListener(_updateActivePageFromViewport)
      ..dispose();
    _liveAnnotations.dispose();
    for (final revision in _pageRevisions) {
      revision.dispose();
    }
    super.dispose();
  }

  void _onInteractionModeChanged() {
    if (!_interaction.canDraw) {
      _liveAnnotations.cancelActive();
      _eraseUndoRecorded = false;
      _lastErasePoint = null;
    }
  }

  List<DocumentEditorPage> _copyPages(List<DocumentEditorPage> pages) =>
      pages.map((page) => page.deepCopy()).toList();

  void _recordChange() {
    _undoHistory.add(_copyPages(_pages));
    _redoHistory.clear();
    _dirty = true;
  }

  void _syncRevisionsToPages() {
    while (_pageRevisions.length < _pages.length) {
      _pageRevisions.add(ValueNotifier<int>(0));
    }
    while (_pageRevisions.length > _pages.length) {
      final removed = _pageRevisions.removeLast();
      WidgetsBinding.instance.addPostFrameCallback((_) => removed.dispose());
    }
    for (final revision in _pageRevisions) {
      revision.value++;
    }
  }

  void _undo() {
    if (_undoHistory.isEmpty || _saving) return;
    _redoHistory.add(_copyPages(_pages));
    final prevCount = _pages.length;
    final previous = _copyPages(_undoHistory.removeLast());
    setState(() {
      _pages
        ..clear()
        ..addAll(previous);
      _syncRevisionsToPages();
      if (_pages.isNotEmpty) {
        _activePage = _activePage.clamp(0, _pages.length - 1);
      }
      _selectedObjectId = null;
      _dirty = _undoHistory.isNotEmpty;
    });
    _liveAnnotations.bumpRevision();
    if (_pages.length != prevCount) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _scrollToPage(_activePage);
      });
    }
  }

  void _redo() {
    if (_redoHistory.isEmpty || _saving) return;
    _undoHistory.add(_copyPages(_pages));
    final prevCount = _pages.length;
    final next = _copyPages(_redoHistory.removeLast());
    setState(() {
      _pages
        ..clear()
        ..addAll(next);
      _syncRevisionsToPages();
      if (_pages.isNotEmpty) {
        _activePage = next.length > prevCount
            ? _pages.length - 1
            : _activePage.clamp(0, _pages.length - 1);
      }
      _selectedObjectId = null;
      _dirty = true;
    });
    _liveAnnotations.bumpRevision();
    if (_pages.length != prevCount) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _scrollToPage(_activePage);
      });
    }
  }

  double _pageHeightForViewport(DocumentEditorPage page, double pageWidth) =>
      pageWidth / page.aspectRatio;

  double _pageTopInContent(int index, double pageWidth) {
    var y = 20.0;
    for (var i = 0; i < index; i++) {
      y += _pageHeightForViewport(_pages[i], pageWidth) + 20.0;
    }
    return y;
  }

  double _totalContentHeight(double pageWidth) {
    var total = 20.0 + math.max(0, _pages.length - 1) * 20.0 + 30.0;
    for (final page in _pages) {
      total += _pageHeightForViewport(page, pageWidth);
    }
    return total;
  }

  void _scrollToPage(int pageIndex) {
    if (_lastViewportWidth <= 0 ||
        _lastViewportHeight <= 0 ||
        pageIndex < 0 ||
        pageIndex >= _pages.length) {
      return;
    }
    final pageWidth = math.max(120.0, _lastViewportWidth - 32);
    final contentHeight = _totalContentHeight(pageWidth);
    final scale = _currentViewScale;
    final minX = _lastViewportWidth * (1 - scale);
    final minY = math.min(0.0, _lastViewportHeight - contentHeight * scale);
    final tx = _viewController.value.getTranslation().x.clamp(minX, 0.0);
    final pageTop = _pageTopInContent(pageIndex, pageWidth);
    final ty = (-(pageTop - 16.0) * scale).clamp(minY, 0.0);
    _suppressViewportPageSync = true;
    try {
      _viewController.value = Matrix4.identity()
        ..translateByDouble(tx.toDouble(), ty.toDouble(), 0, 1)
        ..scaleByDouble(scale, scale, 1, 1);
    } finally {
      _suppressViewportPageSync = false;
    }
  }

  void _updateActivePageFromViewport() {
    if (_suppressViewportPageSync ||
        _lastViewportWidth <= 0 ||
        _lastViewportHeight <= 0 ||
        _pages.isEmpty) {
      return;
    }
    final pageWidth = math.max(120.0, _lastViewportWidth - 32);
    final scale = _viewController.value.getMaxScaleOnAxis();
    if (scale <= 0 || !scale.isFinite) return;
    final ty = _viewController.value.getTranslation().y;
    final centerY = (_lastViewportHeight / 2 - ty) / scale;
    var cursor = 20.0;
    var pageIndex = _pages.length - 1;
    for (var i = 0; i < _pages.length; i++) {
      final height = _pageHeightForViewport(_pages[i], pageWidth);
      if (centerY <= cursor + height + 10.0) {
        pageIndex = i;
        break;
      }
      cursor += height + 20.0;
    }
    if (pageIndex != _activePage && mounted) {
      setState(() {
        _activePage = pageIndex;
        _selectedObjectId = null;
      });
    }
  }

  DocumentEditorObject _resolveTextLayout(
    DocumentEditorObject object, {
    int? pageIndex,
  }) {
    final page = _pages[pageIndex ?? _activePage];
    return CreatePdfTextLayout.resolveTextBox(
      object,
      pageWidthPoints: page.widthPoints,
      pageHeightPoints: page.heightPoints,
    );
  }

  Future<void> _addPage() async {
    if (_saving) return;
    setState(() {
      _tool = _EditorTool.addPage;
      _selectedObjectId = null;
    });
    final sourcePage = _currentPage;
    final currentSize = CreatePdfPageDefaults.paperSizeByNameOrDimensions(
      _config.paperSize,
      sourcePage.pageWidthMm,
      sourcePage.pageHeightMm,
    );
    final initialSpec = CreatePdfPageSpec(
      template: sourcePage.template,
      paperSize: currentSize.name,
      pageWidthMm: sourcePage.pageWidthMm,
      pageHeightMm: sourcePage.pageHeightMm,
      pageColor: sourcePage.pageColor,
      orientation: sourcePage.pageWidthMm > sourcePage.pageHeightMm
          ? CreatePdfOrientation.landscape
          : CreatePdfOrientation.portrait,
    );
    final result = await showCreatePdfAddPageSheet(
      context,
      initialSpec: initialSpec,
    );
    if (!mounted) return;
    if (result == null) {
      setState(() => _tool = _EditorTool.text);
      return;
    }
    _recordChange();
    late final int newPageIndex;
    setState(() {
      _pages.add(
        DocumentEditorPage(
          pageWidthMm: result.pageWidthMm,
          pageHeightMm: result.pageHeightMm,
          pageColor: result.pageColor,
          template: result.template,
        ),
      );
      _pageRevisions.add(ValueNotifier<int>(0));
      newPageIndex = _pages.length - 1;
      _activePage = newPageIndex;
      _selectedObjectId = null;
      _tool = _EditorTool.text;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _scrollToPage(newPageIndex);
    });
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
      final object = _resolveTextLayout(
        DocumentEditorObject(
          id: _nextObjectId++,
          type: DocumentObjectType.text,
          text: 'Tap to edit',
          x: .12,
          y: .14,
          width: .40,
          height: .08,
          fontSize: 24,
          color: _currentPage.pageColor.computeLuminance() > .45
              ? Colors.black
              : Colors.white,
          autoWidth: true,
          autoHeight: true,
        ),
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
    _replaceObject(
      _resolveTextLayout(
        current.copyWith(text: updatedText.trim()),
        pageIndex: pageIndex,
      ),
    );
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
    _recordChange();
    _transformStartGlobalPosition = globalPosition;
    _transformStartObject = object;
    setState(() {
      _activePage = pageIndex;
      _selectedObjectId = object.id;
    });
  }

  void _endObjectTransform() {
    final hadTransform =
        _transformStartGlobalPosition != null || _transformStartObject != null;
    _transformStartGlobalPosition = null;
    _transformStartObject = null;
    if (hadTransform && mounted) setState(() {});
  }

  void _lockObjectPointer(PointerDownEvent event) {
    _objectOriginatedPointers.add(event.pointer);
    if (_objectPointerIds.add(event.pointer)) {
      _interaction.setObjectInteractionLocked(_objectPointerIds.isNotEmpty);
    }
  }

  void _unlockObjectPointer(PointerEvent event) {
    if (_objectPointerIds.remove(event.pointer)) {
      _interaction.setObjectInteractionLocked(_objectPointerIds.isNotEmpty);
    }
  }

  void _handleCanvasPointerDown(
    PointerDownEvent event,
    int pageIndex,
    Size pageSize,
  ) {
    _canvasPointers.add(event.pointer);
    _tapDownPositions[event.pointer] = event.position;
    if (_canvasPointers.length > 1) {
      _multiTouchTapCancelled = true;
      _liveAnnotations.cancelActive();
      _eraseUndoRecorded = false;
      _lastErasePoint = null;
      return;
    }
    _multiTouchTapCancelled = false;

    if (_tool == _EditorTool.annotate && _interaction.canDraw) {
      _activePage = pageIndex;
      final point = PdfAnnotationDrawing.normalizedPoint(
        event.localPosition,
        pageSize,
      );
      if (_eraseMode) {
        _eraseUndoRecorded = false;
        _lastErasePoint = point;
        _eraseAt(pageIndex, point, pageSize);
      } else {
        _liveAnnotations.beginStroke(
          pageIndex,
          point,
          color: _brushColor,
          width: _brushSize / 100,
        );
      }
    }
  }

  void _handleCanvasPointerMove(
    PointerMoveEvent event,
    int pageIndex,
    Size pageSize,
  ) {
    if (!_canvasPointers.contains(event.pointer) ||
        _canvasPointers.length > 1) {
      return;
    }
    if (_tool != _EditorTool.annotate || !_interaction.canDraw) return;
    final activePage = _liveAnnotations.activePageIndex ?? pageIndex;
    if (activePage != pageIndex) return;
    final point = PdfAnnotationDrawing.normalizedPoint(
      event.localPosition,
      pageSize,
    );
    if (_eraseMode) {
      final previous = _lastErasePoint ?? point;
      for (final sample in PdfAnnotationDrawing.interpolateEraserPath(
        from: previous,
        to: point,
        pageSize: pageSize,
        eraserSize: _eraserSize,
      )) {
        _eraseAt(pageIndex, sample, pageSize);
      }
      _lastErasePoint = point;
    } else {
      _liveAnnotations.appendStrokePoint(point);
    }
  }

  void _handleCanvasPointerUp(PointerEvent event, int pageIndex) {
    final downPosition = _tapDownPositions.remove(event.pointer);
    _canvasPointers.remove(event.pointer);
    if (_tool == _EditorTool.annotate && _interaction.canDraw) {
      if (_canvasPointers.isEmpty) {
        if (_eraseMode) {
          _eraseUndoRecorded = false;
          _lastErasePoint = null;
        } else {
          final completed = _liveAnnotations.takeActiveStroke();
          if (completed != null) {
            _recordChange();
            _pages[completed.pageIndex].strokes.add(
              DocumentEditorStroke(
                points: completed.stroke.points,
                color: completed.stroke.color,
                width: completed.stroke.width,
              ),
            );
            _liveAnnotations.bumpRevision();
            if (mounted) setState(() {});
          }
        }
      }
      return;
    }

    final originatedOnObject = _objectOriginatedPointers.remove(event.pointer);
    if (!originatedOnObject &&
        !_multiTouchTapCancelled &&
        _canvasPointers.isEmpty &&
        downPosition != null &&
        (event.position - downPosition).distance < 18.0 &&
        (_activePage != pageIndex || _selectedObjectId != null)) {
      if (mounted) {
        setState(() {
          _activePage = pageIndex;
          _selectedObjectId = null;
        });
      }
    }
    if (_canvasPointers.isEmpty) _multiTouchTapCancelled = false;
  }

  void _handleCanvasPointerCancel(PointerCancelEvent event) {
    _objectOriginatedPointers.remove(event.pointer);
    _tapDownPositions.remove(event.pointer);
    _canvasPointers.remove(event.pointer);
    _liveAnnotations.cancelActive();
    _eraseUndoRecorded = false;
    _lastErasePoint = null;
    if (_canvasPointers.isEmpty) _multiTouchTapCancelled = false;
  }

  void _toggleDoubleTapZoom(Size viewportSize, double contentHeight) {
    if (!_interaction.canNavigateDocument) return;
    final currentScale = _viewController.value.getMaxScaleOnAxis();
    if (currentScale > 1.05) {
      _viewController.value = Matrix4.identity();
      return;
    }
    const targetScale = 2.5;
    final focal = _doubleTapLocalPosition ?? viewportSize.center(Offset.zero);
    final sceneFocal = _viewController.toScene(focal);
    final minX = viewportSize.width * (1 - targetScale);
    final minY = math.min(0.0, viewportSize.height - contentHeight * targetScale);
    final tx = (focal.dx - sceneFocal.dx * targetScale).clamp(minX, 0.0);
    final ty = (focal.dy - sceneFocal.dy * targetScale).clamp(minY, 0.0);
    _viewController.value = Matrix4.identity()
      ..translateByDouble(tx.toDouble(), ty.toDouble(), 0, 1)
      ..scaleByDouble(targetScale, targetScale, 1, 1);
  }

  double get _currentViewScale {
    final scale = _viewController.value.getMaxScaleOnAxis();
    return scale > 0 && scale.isFinite ? scale : 1.0;
  }

  void _moveObject(
    DocumentEditorObject object,
    DragUpdateDetails details,
    Size pageSize,
    int pageIndex,
  ) {
    final start = _transformStartObject ?? object;
    final pointerStart =
        _transformStartGlobalPosition ?? details.globalPosition;
    final delta = (details.globalPosition - pointerStart) / _currentViewScale;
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
    final start = _transformStartObject ?? object;
    final pointerStart =
        _transformStartGlobalPosition ?? details.globalPosition;
    final delta = (details.globalPosition - pointerStart) / _currentViewScale;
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
      _replaceObject(
        CreatePdfImageLayout.resizeFromCorner(
          start: start,
          delta: delta,
          pageSize: pageSize,
          fromLeft: fromLeft,
          fromTop: fromTop,
        ),
        pageOnly: true,
      );
      return;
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
      final nextAutoWidth = axes == _TextResizeAxes.vertical
          ? start.autoWidth
          : false;
      final nextAutoHeight = axes == _TextResizeAxes.horizontal
          ? start.autoHeight
          : false;
      var updated = start.copyWith(
        x: left,
        y: top,
        width: width,
        height: height,
        autoWidth: nextAutoWidth,
        autoHeight: nextAutoHeight,
      );
      if (nextAutoWidth || nextAutoHeight) {
        updated = _resolveTextLayout(updated);
      }
      _replaceObject(updated, pageOnly: true);
    }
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
        autoWidth: copy.autoWidth,
        autoHeight: copy.autoHeight,
      );
      _currentPage.objects.add(duplicate);
      _selectedObjectId = duplicate.id;
    });
  }

  void _rotateSelectedImage() {
    final selected = _selectedObject;
    if (selected == null || selected.type != DocumentObjectType.image) return;

    _recordChange();
    final pageAspect = _currentPage.aspectRatio;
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
    _liveAnnotations.bumpRevision();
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
        final pageRatio = _currentPage.aspectRatio;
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

  void _eraseAt(int pageIndex, Offset point, Size pageSize) {
    final page = _pages[pageIndex];
    final eraserCenter = Offset(
      point.dx * pageSize.width,
      point.dy * pageSize.height,
    );
    final radius = _eraserSize / 200 * pageSize.width;
    final hitStrokes = page.strokes
        .where(
          (stroke) => PdfAnnotationDrawing.strokeIntersectsEraser(
            stroke: stroke,
            center: eraserCenter,
            eraserRadius: radius,
            pageSize: pageSize,
          ),
        )
        .toList();
    if (hitStrokes.isEmpty) return;

    if (!_eraseUndoRecorded) {
      _recordChange();
      _eraseUndoRecorded = true;
      setState(() {});
    }
    page.strokes.removeWhere(hitStrokes.contains);
    _liveAnnotations.bumpRevision();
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
        pageCount: _pages.length,
        pageWidthMm: _pages.first.pageWidthMm,
        pageHeightMm: _pages.first.pageHeightMm,
        backgroundRed: (_pages.first.pageColor.r * 255).round(),
        backgroundGreen: (_pages.first.pageColor.g * 255).round(),
        backgroundBlue: (_pages.first.pageColor.b * 255).round(),
        template: _pages.first.template,
        pageDimensionsMm: _pages
            .map((p) => (widthMm: p.pageWidthMm, heightMm: p.pageHeightMm))
            .toList(),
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
    final page = _pages[pageIndex];
    final width = (page.pageWidthMm * 180 / 25.4).round();
    final height = (page.pageHeightMm * 180 / 25.4).round();
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final pageRect = Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble());
    canvas.drawRect(pageRect, Paint()..color = page.pageColor);
    _drawTemplate(canvas, width.toDouble(), height.toDouble(), page.template);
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
        final renderedFontSize = object.fontSize * width / page.widthPoints;
        final textPainter = CreatePdfTextLayout.buildTextPainter(
          object,
          containerWidthPx: rect.width,
          renderedFontSize: renderedFontSize,
        );
        canvas.save();
        canvas.clipRect(rect);
        textPainter.paint(canvas, rect.topLeft);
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

  void _drawTemplate(
    Canvas canvas,
    double width,
    double height,
    String template,
  ) {
    for (final segment in PageTemplateGeometry.segmentsFor(template)) {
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
    return Scaffold(
      backgroundColor: AppColors.mainBackground,
      appBar: AppBar(
        backgroundColor: AppColors.cardBackground,
        leading: IconButton(
          tooltip: 'Close editor',
          onPressed: _saving ? null : _closeEditor,
          icon: const Icon(Icons.close),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _config.fileName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 15, color: Colors.white),
            ),
            Text(
              'Page ${_activePage + 1} of ${_pages.length}',
              style: const TextStyle(fontSize: 11, color: AppColors.mainGrey),
            ),
          ],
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
      body: LayoutBuilder(
        builder: (context, constraints) {
          final viewportWidth = constraints.maxWidth;
          final viewportHeight = constraints.maxHeight;
          _lastViewportWidth = viewportWidth;
          _lastViewportHeight = viewportHeight;
          final pageWidth = math.max(120.0, viewportWidth - 32);
          final contentHeight = _totalContentHeight(pageWidth);
          final documentContent = ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: viewportWidth,
              minHeight: viewportHeight,
            ),
            child: SizedBox(
              width: viewportWidth,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 20),
                  for (var pageIndex = 0; pageIndex < _pages.length; pageIndex++)
                    ...[
                      if (pageIndex > 0) const SizedBox(height: 20),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: _buildPage(
                          pageIndex,
                          pageWidth,
                          _pageHeightForViewport(_pages[pageIndex], pageWidth),
                          _pages[pageIndex].aspectRatio,
                        ),
                      ),
                    ],
                  const SizedBox(height: 30),
                ],
              ),
            ),
          );
          return ListenableBuilder(
            listenable: _interaction,
            builder: (context, child) {
              final canNavigate = _interaction.canNavigateDocument;
              return GestureDetector(
                onDoubleTapDown: canNavigate
                    ? (details) =>
                          _doubleTapLocalPosition = details.localPosition
                    : null,
                onDoubleTap: canNavigate
                    ? () => _toggleDoubleTapZoom(
                        Size(viewportWidth, viewportHeight),
                        contentHeight,
                      )
                    : null,
                child: InteractiveViewer(
                  transformationController: _viewController,
                  constrained: false,
                  boundaryMargin: EdgeInsets.zero,
                  minScale: 1.0,
                  maxScale: 4.0,
                  panAxis: PanAxis.free,
                  panEnabled: canNavigate,
                  scaleEnabled: canNavigate,
                  child: child!,
                ),
              );
            },
            child: documentContent,
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_selectedObject?.type == DocumentObjectType.text)
              _buildTextFormatPanel(_selectedObject!),
            if (_selectedObject?.type == DocumentObjectType.image)
              _buildImageFormatPanel(),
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
      onPointerDown: (event) =>
          _handleCanvasPointerDown(event, pageIndex, size),
      onPointerMove: (event) =>
          _handleCanvasPointerMove(event, pageIndex, size),
      onPointerUp: (event) => _handleCanvasPointerUp(event, pageIndex),
      onPointerCancel: _handleCanvasPointerCancel,
      child: AspectRatio(
        aspectRatio: ratio,
        child: ValueListenableBuilder<int>(
          valueListenable: _pageRevisions[pageIndex],
          builder: (context, _, _) => SizedBox(
            width: width,
            height: height,
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                Positioned.fill(
                  child: DocumentTemplatePage(
                    template: page.template,
                    pageColor: page.pageColor,
                  ),
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: PdfPageInkPainter(
                        controller: _liveAnnotations,
                        pageIndex: pageIndex,
                        externalStrokesForPage: (index) =>
                            _pages[index].strokes,
                        strokeWidthForSize: (stroke, pageSize) =>
                            stroke.width * pageSize.width,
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
      final renderedFontSize =
          object.fontSize * pageSize.width / _pages[pageIndex].widthPoints;
      child = ClipRect(
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: width,
            child: Text(
              object.text,
              textAlign: object.alignment,
              textScaler: TextScaler.noScaling,
              style: CreatePdfTextLayout.buildTextStyle(
                object,
                renderedFontSize: renderedFontSize,
              ),
            ),
          ),
        ),
      );
    }
    final imageSelected = selected && object.type == DocumentObjectType.image;
    final pad = imageSelected ? _imageHandlePad : 0.0;
    return Positioned(
      left: pageSize.width * object.x - pad,
      top: pageSize.height * object.y - pad,
      width: width + pad * 2,
      height: height + pad * 2,
      child: IgnorePointer(
        ignoring: _tool == _EditorTool.annotate,
        child: RepaintBoundary(
          child: Listener(
            key: ValueKey('object-${object.id}'),
            onPointerDown: _lockObjectPointer,
            onPointerUp: _unlockObjectPointer,
            onPointerCancel: _unlockObjectPointer,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: pad,
                  top: pad,
                  width: width,
                  height: height,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () async {
                      _selectObject(object, pageIndex);
                      if (object.type == DocumentObjectType.text) {
                        await _editTextObject(object, pageIndex);
                      }
                    },
                    onPanStart: (details) => _beginObjectTransform(
                      object,
                      pageIndex,
                      details.globalPosition,
                    ),
                    onPanUpdate: (details) =>
                        _moveObject(object, details, pageSize, pageIndex),
                    onPanEnd: (_) => _endObjectTransform(),
                    onPanCancel: _endObjectTransform,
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
                          if (selected &&
                              object.type == DocumentObjectType.text) ...[
                            // Keep center text region always clear for tap-to-edit while
                            // keeping border resize handles inside Stack hitTest bounds.
                            ...() {
                              final vertEdgeW = (width * 0.30).clamp(10.0, 28.0);
                              final vertEdgeH = (height * 0.24).clamp(4.0, 11.0);
                              final horizEdgeW = (width * 0.20).clamp(6.0, 16.0);
                              final horizEdgeH = (height * 0.44).clamp(8.0, 20.0);
                              final cornerW = (width * 0.22).clamp(6.0, 16.0);
                              final cornerH = (height * 0.28).clamp(5.0, 14.0);
                              return <Widget>[
                                _textResizeHandle(
                                  object,
                                  pageIndex,
                                  pageSize,
                                  left: 0,
                                  top: ((height - horizEdgeH) / 2)
                                      .clamp(0.0, height),
                                  hitWidth: horizEdgeW,
                                  hitHeight: horizEdgeH,
                                  visualOffset: const Offset(-6, 0),
                                  axes: _TextResizeAxes.horizontal,
                                  fromLeft: true,
                                ),
                                _textResizeHandle(
                                  object,
                                  pageIndex,
                                  pageSize,
                                  right: 0,
                                  top: ((height - horizEdgeH) / 2)
                                      .clamp(0.0, height),
                                  hitWidth: horizEdgeW,
                                  hitHeight: horizEdgeH,
                                  visualOffset: const Offset(6, 0),
                                  axes: _TextResizeAxes.horizontal,
                                ),
                                _textResizeHandle(
                                  object,
                                  pageIndex,
                                  pageSize,
                                  left: ((width - vertEdgeW) / 2)
                                      .clamp(0.0, width),
                                  top: 0,
                                  hitWidth: vertEdgeW,
                                  hitHeight: vertEdgeH,
                                  visualOffset: const Offset(0, -5),
                                  axes: _TextResizeAxes.vertical,
                                  fromTop: true,
                                ),
                                _textResizeHandle(
                                  object,
                                  pageIndex,
                                  pageSize,
                                  left: ((width - vertEdgeW) / 2)
                                      .clamp(0.0, width),
                                  bottom: 0,
                                  hitWidth: vertEdgeW,
                                  hitHeight: vertEdgeH,
                                  visualOffset: const Offset(0, 5),
                                  axes: _TextResizeAxes.vertical,
                                ),
                                _textResizeHandle(
                                  object,
                                  pageIndex,
                                  pageSize,
                                  left: 0,
                                  top: 0,
                                  hitWidth: cornerW,
                                  hitHeight: cornerH,
                                  visualOffset: const Offset(-5, -5),
                                  axes: _TextResizeAxes.both,
                                  fromLeft: true,
                                  fromTop: true,
                                ),
                                _textResizeHandle(
                                  object,
                                  pageIndex,
                                  pageSize,
                                  right: 0,
                                  top: 0,
                                  hitWidth: cornerW,
                                  hitHeight: cornerH,
                                  visualOffset: const Offset(5, -5),
                                  axes: _TextResizeAxes.both,
                                  fromTop: true,
                                ),
                                _textResizeHandle(
                                  object,
                                  pageIndex,
                                  pageSize,
                                  left: 0,
                                  bottom: 0,
                                  hitWidth: cornerW,
                                  hitHeight: cornerH,
                                  visualOffset: const Offset(-5, 5),
                                  axes: _TextResizeAxes.both,
                                  fromLeft: true,
                                ),
                                _textResizeHandle(
                                  object,
                                  pageIndex,
                                  pageSize,
                                  right: 0,
                                  bottom: 0,
                                  hitWidth: cornerW,
                                  hitHeight: cornerH,
                                  visualOffset: const Offset(5, 5),
                                  axes: _TextResizeAxes.both,
                                ),
                              ];
                            }(),
                          ] else if (selected &&
                              object.type == DocumentObjectType.signature)
                            Positioned(
                              right: -11,
                              bottom: -11,
                              child: Listener(
                                onPointerDown: _lockObjectPointer,
                                onPointerUp: _unlockObjectPointer,
                                onPointerCancel: _unlockObjectPointer,
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onPanStart: (details) =>
                                      _beginObjectTransform(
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
                                    child: Center(
                                      child: _resizeHandleVisual(16),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (imageSelected) ...[
                  _imageResizeHandle(
                    object,
                    pageIndex,
                    pageSize,
                    fromLeft: true,
                    fromTop: true,
                  ),
                  _imageResizeHandle(
                    object,
                    pageIndex,
                    pageSize,
                    fromLeft: false,
                    fromTop: true,
                  ),
                  _imageResizeHandle(
                    object,
                    pageIndex,
                    pageSize,
                    fromLeft: true,
                    fromTop: false,
                  ),
                  _imageResizeHandle(
                    object,
                    pageIndex,
                    pageSize,
                    fromLeft: false,
                    fromTop: false,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _imageResizeHandle(
    DocumentEditorObject object,
    int pageIndex,
    Size pageSize, {
    required bool fromLeft,
    required bool fromTop,
  }) => Positioned(
    key: ValueKey(
      'image-handle-${object.id}-${fromTop ? 't' : 'b'}${fromLeft ? 'l' : 'r'}',
    ),
    left: fromLeft ? 0 : null,
    right: fromLeft ? null : 0,
    top: fromTop ? 0 : null,
    bottom: fromTop ? null : 0,
    child: Listener(
      onPointerDown: _lockObjectPointer,
      onPointerUp: _unlockObjectPointer,
      onPointerCancel: _unlockObjectPointer,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onPanStart: (details) =>
            _beginObjectTransform(object, pageIndex, details.globalPosition),
        onPanUpdate: (details) => _resizeObject(
          object,
          details,
          pageSize,
          pageIndex: pageIndex,
          fromLeft: fromLeft,
          fromTop: fromTop,
        ),
        onPanEnd: (_) => _endObjectTransform(),
        onPanCancel: _endObjectTransform,
        child: SizedBox(
          width: _imageHandleHitSize,
          height: _imageHandleHitSize,
          child: Center(
            child: _resizeHandleVisual(_imageHandleVisualSize, shadow: true),
          ),
        ),
      ),
    ),
  );

  Widget _textResizeHandle(
    DocumentEditorObject object,
    int pageIndex,
    Size pageSize, {
    double? left,
    double? right,
    double? top,
    double? bottom,
    required double hitWidth,
    required double hitHeight,
    required Offset visualOffset,
    required _TextResizeAxes axes,
    bool fromLeft = false,
    bool fromTop = false,
  }) => Positioned(
    left: left,
    right: right,
    top: top,
    bottom: bottom,
    child: Listener(
      onPointerDown: _lockObjectPointer,
      onPointerUp: _unlockObjectPointer,
      onPointerCancel: _unlockObjectPointer,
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
          width: hitWidth,
          height: hitHeight,
          child: Center(
            child: Transform.translate(
              offset: visualOffset,
              child: _resizeHandleVisual(12),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _resizeHandleVisual(double size, {bool shadow = false}) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: AppColors.selectedBlue,
      shape: BoxShape.circle,
      border: Border.all(color: Colors.white, width: shadow ? 2 : 1.5),
      boxShadow: shadow
          ? const [
              BoxShadow(
                color: Colors.black45,
                blurRadius: 3,
                offset: Offset(0, 1),
              ),
            ]
          : null,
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

  Widget _buildImageFormatPanel() => Container(
    padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
    color: AppColors.cardBackground,
    child: ValueListenableBuilder<int>(
      valueListenable: _pageRevisions[_activePage],
      builder: (context, _, _) {
        final selected = _selectedObject;
        if (selected == null || selected.type != DocumentObjectType.image) {
          return const SizedBox.shrink();
        }
        final pageAspect = _currentPage.aspectRatio;
        final sliderValue = CreatePdfImageLayout.sliderValueForImage(
          selected,
          pageAspectRatio: pageAspect,
        );
        return _buildSizeSliderRow(
          value: sliderValue,
          onChangeStart: () => _recordChange(),
          onChanged: (value) => _replaceObject(
            CreatePdfImageLayout.applySliderValue(
              selected,
              value,
              pageAspectRatio: pageAspect,
            ),
            pageOnly: true,
          ),
          onChangeEnd: () {
            if (mounted) setState(() {});
          },
        );
      },
    ),
  );

  Widget _buildSizeSliderRow({
    required double value,
    required ValueChanged<double> onChanged,
    VoidCallback? onChangeStart,
    VoidCallback? onChangeEnd,
    Widget? trailing,
  }) => Row(
    children: [
      const Text('Size', style: TextStyle(color: Colors.white70, fontSize: 12)),
      Expanded(
        child: Slider(
          min: CreatePdfImageLayout.sliderMin,
          max: CreatePdfImageLayout.sliderMax,
          value: value.clamp(
            CreatePdfImageLayout.sliderMin,
            CreatePdfImageLayout.sliderMax,
          ),
          activeColor: AppColors.selectedBlue,
          onChangeStart: onChangeStart == null ? null : (_) => onChangeStart(),
          onChanged: onChanged,
          onChangeEnd: onChangeEnd == null ? null : (_) => onChangeEnd(),
        ),
      ),
      Text(
        value.toStringAsFixed(0),
        style: const TextStyle(color: Colors.white70, fontSize: 12),
      ),
      ?trailing,
    ],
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
        _buildSizeSliderRow(
          value: selected.fontSize,
          onChangeStart: () => _recordChange(),
          onChanged: (value) => _replaceObject(
            _resolveTextLayout(selected.copyWith(fontSize: value)),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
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
                  _replaceObject(
                    _resolveTextLayout(selected.copyWith(fontFamily: family)),
                  );
                },
              ),
            ],
          ),
        ),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 4,
          children: [
            _formatToggle(
              Icons.format_bold,
              selected.bold,
              () => _resolveTextLayout(selected.copyWith(bold: !selected.bold)),
              selected,
            ),
            _formatToggle(
              Icons.format_italic,
              selected.italic,
              () => _resolveTextLayout(
                selected.copyWith(italic: !selected.italic),
              ),
              selected,
            ),
            _formatToggle(
              Icons.format_underline,
              selected.underline,
              () => _resolveTextLayout(
                selected.copyWith(underline: !selected.underline),
              ),
              selected,
            ),
            _formatToggle(
              Icons.format_strikethrough,
              selected.strikethrough,
              () => _resolveTextLayout(
                selected.copyWith(strikethrough: !selected.strikethrough),
              ),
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
                  _replaceObject(
                    _resolveTextLayout(selected.copyWith(alignment: entry.$1)),
                  );
                },
                icon: Icon(entry.$2, size: 18),
              ),
            if (!selected.autoWidth || !selected.autoHeight)
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.selectedBlue,
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                onPressed: () {
                  _recordChange();
                  _replaceObject(
                    _resolveTextLayout(
                      selected.copyWith(autoWidth: true, autoHeight: true),
                    ),
                  );
                },
                child: const Text('Auto fit', style: TextStyle(fontSize: 12)),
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

  Widget _buildAnnotationControls() => PdfAnnotationControls(
    color: _brushColor,
    brushSize: _brushSize,
    eraserSize: _eraserSize,
    eraseMode: _eraseMode,
    interactionController: _interaction,
    onColorChanged: (color) => setState(() {
      _brushColor = color;
      _eraseMode = false;
    }),
    onBrushSizeChanged: (size) => setState(() => _brushSize = size),
    onEraserSizeChanged: (size) => setState(() => _eraserSize = size),
    onEraseModeChanged: (erase) => setState(() => _eraseMode = erase),
    onClear: _clearAnnotations,
  );

  Widget _buildBottomToolbar() => Container(
    color: AppColors.cardBackground,
    padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
    child: Row(
      children: [
        _toolButton(
          _EditorTool.addPage,
          Icons.note_add_outlined,
          'Add Page',
          _addPage,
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
        onTap: _saving
            ? null
            : () async {
                _interaction.resetToNavigation();
                await onTap();
              },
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
                  maxLines: 1,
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
