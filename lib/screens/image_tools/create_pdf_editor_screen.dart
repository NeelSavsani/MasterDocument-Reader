import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:masterdocumentreader/l10n/l10n_extension.dart';
import 'package:masterdocumentreader/models/create_pdf_configuration.dart';
import 'package:masterdocumentreader/models/document_editor_objects.dart';
import 'package:masterdocumentreader/screens/image_tools/pdf_success_screen.dart';
import 'package:masterdocumentreader/services/create_pdf_image_layout.dart';
import 'package:masterdocumentreader/services/create_pdf_text_layout.dart';
import 'package:masterdocumentreader/services/image_gallery_service.dart';
import 'package:masterdocumentreader/services/image_pdf_generation_service.dart';
import 'package:masterdocumentreader/services/pdf_annotation_drawing.dart';
import 'package:masterdocumentreader/services/page_template_geometry.dart';
import 'package:masterdocumentreader/services/pdf_interaction_controller.dart';
import 'package:masterdocumentreader/services/pdf_live_annotation_controller.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/theme/app_theme.dart';
import 'package:masterdocumentreader/widgets/discard_changes_guard.dart';
import 'package:masterdocumentreader/widgets/editor_text_input_dialog.dart';
import 'package:masterdocumentreader/widgets/editor_confirm_button.dart';
import 'package:masterdocumentreader/widgets/create_pdf_page_setup.dart';
import 'package:masterdocumentreader/widgets/document_template_page.dart';
import 'package:masterdocumentreader/widgets/pdf_annotation_controls.dart';
import 'package:masterdocumentreader/widgets/shared_object_selection_controls.dart';
import 'package:masterdocumentreader/widgets/shared_text_editor_controls.dart';

enum _EditorTool { addPage, text, addText, image, annotate, sign }

class CreatePdfEditorScreen extends StatefulWidget {
  const CreatePdfEditorScreen({super.key, required this.configuration});

  final CreatePdfConfiguration configuration;

  @override
  State<CreatePdfEditorScreen> createState() => _CreatePdfEditorScreenState();
}

class _CreatePdfEditorScreenState extends State<CreatePdfEditorScreen> {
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
  int _nextObjectId = 0;
  int? _selectedObjectId;
  int _activePage = 0;
  bool _suppressViewportPageSync = false;
  bool _saving = false;
  bool _dirty = false;
  _EditorTool _tool = _EditorTool.text;
  _EditorTool? _selectedBottomTool;
  Color _brushColor = const Color(0xFFE53935);
  bool _hasSelectedBrushColor = false;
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
      _selectedBottomTool = _EditorTool.addPage;
      _tool = _EditorTool.text;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _scrollToPage(newPageIndex);
    });
  }

  Future<String?> _requestText({required String initialText}) =>
      showDialog<String>(
        context: context,
        builder: (_) => EditorTextInputDialog(initial: initialText),
      );

  Future<void> _addText() async {
    if (_saving) return;
    _recordChange();
    setState(() {
      final object = _resolveTextLayout(
        DocumentEditorObject(
          id: _nextObjectId++,
          type: DocumentObjectType.text,
          text: context.l10n.tapToEnter,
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
      _selectedBottomTool = _EditorTool.addText;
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

  void _setObjectPointerLocked(int pointer, bool locked) {
    if (locked) {
      _objectOriginatedPointers.add(pointer);
      if (_objectPointerIds.add(pointer)) {
        _interaction.setObjectInteractionLocked(true);
      }
    } else {
      if (_objectPointerIds.remove(pointer)) {
        _interaction.setObjectInteractionLocked(_objectPointerIds.isNotEmpty);
      }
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
    final minY = math.min(
      0.0,
      viewportSize.height - contentHeight * targetScale,
    );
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
        _showMessage(context.l10n.noFilesFound);
        return;
      }
      final selectedAlbum = await showModalBottomSheet<GalleryAlbum>(
        context: context,
        backgroundColor: AppTheme.cardOf(context),
        builder: (context) => SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              ListTile(
                title: Text(
                  context.l10n.chooseAlbum,
                  style: TextStyle(color: AppTheme.textPrimaryOf(context)),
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
                    style: TextStyle(color: AppTheme.textPrimaryOf(context)),
                  ),
                  subtitle: Text(
                    context.l10n.galleryImageCount(album.count),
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
          _selectedBottomTool = _EditorTool.image;
          _tool = _EditorTool.text;
        });
      }
    } on PlatformException catch (error) {
      if (!mounted) return;
      _showMessage(error.message ?? context.l10n.unableToOpenFile);
    } catch (error) {
      if (!mounted) return;
      _showMessage(context.l10n.couldNotLoadImage);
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
      backgroundColor: AppTheme.cardOf(context),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(
                context.l10n.fillAndSign,
                style: TextStyle(color: AppTheme.textPrimaryOf(context)),
              ),
            ),
            for (var index = 0; index < _savedSignatures.length; index++)
              ListTile(
                leading: const Icon(Icons.draw, color: AppColors.selectedBlue),
                title: Text(
                  context.l10n.numberedSignature(index + 1),
                  style: TextStyle(color: AppTheme.textPrimaryOf(context)),
                ),
                onTap: () => Navigator.pop(context, index),
              ),
            ListTile(
              leading: const Icon(Icons.add, color: AppColors.selectedBlue),
              title: Text(
                context.l10n.createNewSignature,
                style: TextStyle(color: AppTheme.textPrimaryOf(context)),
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
      const ratio = 1.78;
      final width = .32;
      final height = width * _currentPage.aspectRatio / ratio;
      final signature = DocumentEditorObject(
        id: _nextObjectId++,
        type: DocumentObjectType.signature,
        x: .34,
        y: ((1 - height) * .5).clamp(0.0, 1 - height),
        width: width,
        height: height,
        color: Colors.black,
        paths: paths.map((path) => List<Offset>.unmodifiable(path)).toList(),
        sourceAspectRatio: ratio,
      );
      _currentPage.objects.add(signature);
      _selectedObjectId = signature.id;
      _selectedBottomTool = _EditorTool.sign;
      _tool = _EditorTool.text;
    });
  }

  void _eraseAt(int pageIndex, Offset point, Size pageSize) {
    final page = _pages[pageIndex];
    if (page.strokes.isEmpty) return;
    final radius = _eraserSize / 200 * pageSize.width;
    var changed = false;
    final updated = <DocumentEditorStroke>[];
    for (final stroke in page.strokes) {
      final remaining = PdfAnnotationDrawing.eraseStroke(
        stroke: stroke,
        center: point,
        eraserRadius: radius,
        strokeWidth: stroke.width * pageSize.width,
        pageSize: pageSize,
      );
      if (remaining == null) {
        updated.add(stroke);
      } else {
        changed = true;
        for (final fragment in remaining) {
          updated.add(
            DocumentEditorStroke(
              points: fragment.points,
              color: fragment.color,
              width: fragment.width,
            ),
          );
        }
      }
    }
    if (!changed) return;

    if (!_eraseUndoRecorded) {
      _recordChange();
      _eraseUndoRecorded = true;
      setState(() {});
    }
    page.strokes
      ..clear()
      ..addAll(updated);
    _liveAnnotations.bumpRevision();
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _closeEditor() async {
    if (!_saving) Navigator.of(context).maybePop();
  }

  Future<void> _showHelp() => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: AppTheme.cardOf(context),
      title: Text(
        context.l10n.editorTips,
        style: TextStyle(color: AppTheme.textPrimaryOf(context)),
      ),
      content: Text(
        context.l10n.editorTipsDescription,
        style: TextStyle(color: AppColors.mainGrey),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.l10n.gotIt),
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
              ? context.l10n.pdfNameAlreadyExists
              : context.l10n.couldNotSaveConvertedPdf,
        );
      }
    } catch (error) {
      if (mounted) _showMessage(context.l10n.couldNotSaveConvertedPdf);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<Uint8List> _renderPagePng(int pageIndex) async {
    final renderFailureMessage = context.l10n.pdfPreviewRenderFailed;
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
      throw FormatException(renderFailureMessage);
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
    return DiscardChangesGuard(
      hasChanges: _dirty,
      isBusy: _saving,
      child: Scaffold(
        backgroundColor: AppTheme.backgroundOf(context),
        appBar: AppBar(
          backgroundColor: AppTheme.cardOf(context),
          leading: IconButton(
            tooltip: context.l10n.closeEditor,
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
                style: TextStyle(
                  fontSize: 15,
                  color: AppTheme.textPrimaryOf(context),
                ),
              ),
              Text(
                context.l10n.pageOfTotal(_activePage + 1, _pages.length),
                style: const TextStyle(fontSize: 11, color: AppColors.mainGrey),
              ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: context.l10n.help,
              onPressed: _showHelp,
              icon: const Icon(Icons.help_outline),
            ),
            IconButton(
              tooltip: context.l10n.undo,
              onPressed: _undoHistory.isEmpty || _saving ? null : _undo,
              icon: const Icon(Icons.undo),
            ),
            IconButton(
              tooltip: context.l10n.redo,
              onPressed: _redoHistory.isEmpty || _saving ? null : _redo,
              icon: const Icon(Icons.redo),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: EditorConfirmButton(
                tooltip: context.l10n.createPdf,
                onPressed: _saving ? null : _confirmDocument,
                isLoading: _saving,
              ),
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
                    for (
                      var pageIndex = 0;
                      pageIndex < _pages.length;
                      pageIndex++
                    ) ...[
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
              if (_selectedObject?.type == DocumentObjectType.text) ...[
                _buildTextFormatPanel(_selectedObject!),
                _buildObjectActions(),
              ] else if (_selectedObject != null)
                _buildBoxObjectFormatPanel(),
              if (_tool == _EditorTool.annotate) _buildAnnotationControls(),
              _buildBottomToolbar(),
            ],
          ),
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
    if (object.type == DocumentObjectType.text) {
      final page = _pages[pageIndex];
      return PdfEditableTextOverlayBox(
        listenerKey: ValueKey('object-${object.id}'),
        object: object,
        pageSize: pageSize,
        pageWidthPoints: page.widthPoints,
        pageHeightPoints: page.heightPoints,
        selected: selected,
        ignorePointer: _tool == _EditorTool.annotate,
        viewScale: _currentViewScale,
        onPointerLockChanged: _setObjectPointerLocked,
        onTap: () async {
          _selectObject(object, pageIndex);
          await _editTextObject(object, pageIndex);
        },
        onTransformStart: () {
          _recordChange();
          setState(() {
            _activePage = pageIndex;
            _selectedObjectId = object.id;
          });
        },
        onUpdateObject: (updated) => _replaceObject(updated, pageOnly: true),
        onTransformEnd: () {
          if (mounted) setState(() {});
        },
      );
    }

    final Widget child;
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
    } else {
      child = CustomPaint(
        painter: _SignatureObjectPainter(object.paths, object.color),
        child: const SizedBox.expand(),
      );
    }
    final aspectRatio = CreatePdfImageLayout.effectiveAspectRatio(object);
    return SharedBoxObjectOverlay(
      listenerKey: ValueKey('object-${object.id}'),
      handleKeyPrefix: object.type == DocumentObjectType.image
          ? 'image-${object.id}'
          : 'signature-${object.id}',
      handleKeyBuilder: object.type == DocumentObjectType.image
          ? (corner) => 'image-handle-${object.id}-$corner'
          : null,
      rect: Rect.fromLTWH(object.x, object.y, object.width, object.height),
      aspectRatio: aspectRatio,
      pageSize: pageSize,
      selected: selected,
      viewScale: _currentViewScale,
      ignorePointer: _tool == _EditorTool.annotate,
      onPointerLockChanged: _setObjectPointerLocked,
      onTap: () => _selectObject(object, pageIndex),
      onTransformStart: () {
        _recordChange();
        setState(() {
          _activePage = pageIndex;
          _selectedObjectId = object.id;
        });
      },
      onUpdateRect: (updatedRect) => _replaceObject(
        object.copyWith(
          x: updatedRect.left,
          y: updatedRect.top,
          width: updatedRect.width,
          height: updatedRect.height,
        ),
        pageOnly: true,
      ),
      onTransformEnd: () {
        if (mounted) setState(() {});
      },
      child: child,
    );
  }

  Widget _buildObjectActions() => PdfTextObjectActionsBar(
    compact: true,
    onEdit: _selectedObject?.type == DocumentObjectType.text
        ? _editSelectedText
        : null,
    onRotate: _selectedObject?.type == DocumentObjectType.image
        ? _rotateSelectedImage
        : null,
    onDuplicate: _duplicateSelected,
    onDelete: _deleteSelected,
  );

  Widget _buildBoxObjectFormatPanel() => ValueListenableBuilder<int>(
    valueListenable: _pageRevisions[_activePage],
    builder: (context, _, _) {
      final selected = _selectedObject;
      if (selected == null || selected.type == DocumentObjectType.text) {
        return const SizedBox.shrink();
      }
      final pageAspect = _currentPage.aspectRatio;
      final sliderValue = CreatePdfImageLayout.sliderValueForImage(
        selected,
        pageAspectRatio: pageAspect,
      );
      return SharedObjectBottomControls(
        sliderValue: sliderValue,
        onSliderChangeStart: () => _recordChange(),
        onSliderChanged: (value) => _replaceObject(
          CreatePdfImageLayout.applySliderValue(
            selected,
            value,
            pageAspectRatio: pageAspect,
          ),
          pageOnly: true,
        ),
        onSliderChangeEnd: () {
          if (mounted) setState(() {});
        },
        onRotate: selected.type == DocumentObjectType.image
            ? _rotateSelectedImage
            : null,
        onDuplicate: _duplicateSelected,
        onDelete: _deleteSelected,
      );
    },
  );

  Widget _buildTextFormatPanel(DocumentEditorObject selected) =>
      PdfTextFormatPanel(
        object: selected,
        compact: true,
        pageWidthPoints: _currentPage.widthPoints,
        pageHeightPoints: _currentPage.heightPoints,
        onCommitChangeStart: _recordChange,
        onChanged: _replaceObject,
      );

  Widget _buildAnnotationControls() => PdfAnnotationControls(
    color: _brushColor,
    hasSelectedColor: _hasSelectedBrushColor,
    brushSize: _brushSize,
    eraserSize: _eraserSize,
    eraseMode: _eraseMode,
    hidePaletteWhenErasing: true,
    interactionController: _interaction,
    onColorChanged: (color) => setState(() {
      _brushColor = color;
      _hasSelectedBrushColor = true;
      _eraseMode = false;
    }),
    onBrushSizeChanged: (size) => setState(() => _brushSize = size),
    onEraserSizeChanged: (size) => setState(() => _eraserSize = size),
    onEraseModeChanged: (erase) => setState(() => _eraseMode = erase),
    onClear: _clearAnnotations,
  );

  Widget _buildBottomToolbar() => Container(
    color: AppTheme.cardOf(context),
    padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
    child: Row(
      children: [
        _toolButton(
          _EditorTool.addPage,
          Icons.note_add_outlined,
          context.l10n.addPage,
          _addPage,
        ),
        _toolButton(
          _EditorTool.addText,
          Icons.text_fields,
          context.l10n.addText,
          _addText,
        ),
        _toolButton(
          _EditorTool.image,
          Icons.image_outlined,
          context.l10n.addImage,
          _pickImages,
        ),
        _toolButton(
          _EditorTool.annotate,
          Icons.draw_outlined,
          context.l10n.annotate,
          () async {
            setState(() {
              _tool = _EditorTool.annotate;
              _selectedBottomTool = _EditorTool.annotate;
              _selectedObjectId = null;
            });
          },
        ),
        _toolButton(
          _EditorTool.sign,
          Icons.gesture,
          context.l10n.fillAndSign,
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
    final active = tool == _EditorTool.annotate
        ? _tool == _EditorTool.annotate
        : _tool != _EditorTool.annotate && _selectedBottomTool == tool;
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
                color: active
                    ? AppTheme.primaryBlue
                    : AppTheme.textMutedOf(context),
                size: 22,
              ),
              const SizedBox(height: 3),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(
                    color: active
                        ? AppTheme.primaryBlue
                        : AppTheme.textMutedOf(context),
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
    backgroundColor: AppTheme.backgroundOf(context),
    insetPadding: const EdgeInsets.all(16),
    child: SizedBox(
      height: MediaQuery.sizeOf(context).height * .72,
      child: Column(
        children: [
          ListTile(
            title: Text(
              context.l10n.addSelectedImages,
              style: TextStyle(color: AppTheme.textPrimaryOf(context)),
            ),
            subtitle: Text(
              context.l10n.selectedItemCount(_selected.length),
              style: const TextStyle(color: AppColors.mainGrey),
            ),
            trailing: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: Icon(Icons.close, color: AppTheme.textMutedOf(context)),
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
                            ColoredBox(color: AppTheme.cardOf(context)),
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
                child: Text(context.l10n.addSelectedImages),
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
    backgroundColor: AppTheme.cardOf(context),
    title: Text(
      context.l10n.createSignature,
      style: TextStyle(color: AppTheme.textPrimaryOf(context)),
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
              color: AppTheme.backgroundOf(context),
              child: CustomPaint(
                painter: _SignatureDialogPainter(
                  _paths,
                  AppTheme.isDark(context) ? Colors.white : Colors.black,
                ),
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
        child: Text(context.l10n.clear),
      ),
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(context.l10n.cancel),
      ),
      FilledButton(
        onPressed: _paths.isEmpty
            ? null
            : () =>
                  Navigator.pop(context, _paths.map(List<Offset>.of).toList()),
        child: Text(context.l10n.useSignature),
      ),
    ],
  );
}

class _SignatureDialogPainter extends CustomPainter {
  const _SignatureDialogPainter(this.paths, this.inkColor);
  final List<List<Offset>> paths;
  final Color inkColor;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = inkColor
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
