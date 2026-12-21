import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:masterdocumentreader/l10n/l10n_extension.dart';
import 'package:masterdocumentreader/models/document_editor_objects.dart';
import 'package:masterdocumentreader/models/pdf_fill_sign_item.dart';
import 'package:masterdocumentreader/models/pdf_ink_stroke.dart';
import 'package:masterdocumentreader/screens/image_tools/pdf_fill_sign_screen.dart'
    show PdfSignatureDialog, PdfSignatureResult;
import 'package:masterdocumentreader/screens/image_tools/pdf_success_screen.dart';
import 'package:masterdocumentreader/services/create_pdf_image_layout.dart';
import 'package:masterdocumentreader/services/create_pdf_text_layout.dart';
import 'package:masterdocumentreader/services/image_gallery_service.dart';
import 'package:masterdocumentreader/services/pdf_annotation_drawing.dart';
import 'package:masterdocumentreader/services/pdf_annotation_service.dart';
import 'package:masterdocumentreader/services/pdf_interaction_controller.dart';
import 'package:masterdocumentreader/services/pdf_live_annotation_controller.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/theme/app_theme.dart';
import 'package:masterdocumentreader/widgets/discard_changes_guard.dart';
import 'package:masterdocumentreader/widgets/editor_text_input_dialog.dart';
import 'package:masterdocumentreader/widgets/editor_confirm_button.dart';
import 'package:masterdocumentreader/widgets/pdf_annotation_controls.dart';
import 'package:masterdocumentreader/widgets/shared_object_selection_controls.dart';
import 'package:masterdocumentreader/widgets/shared_text_editor_controls.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';

enum _PdfEditTool { text, image, annotate, fillSign }

class _PlacedDocObject {
  const _PlacedDocObject({required this.pageIndex, required this.object});
  final int pageIndex;
  final DocumentEditorObject object;

  _PlacedDocObject copyWith({int? pageIndex, DocumentEditorObject? object}) =>
      _PlacedDocObject(
        pageIndex: pageIndex ?? this.pageIndex,
        object: object ?? this.object,
      );

  _PlacedDocObject deepCopy() =>
      _PlacedDocObject(pageIndex: pageIndex, object: object.deepCopy());
}

class _DocEditSnapshot {
  const _DocEditSnapshot(
    this.objects,
    this.signs,
    this.selectedObjectId,
    this.selectedSignId,
  );
  final List<_PlacedDocObject> objects;
  final List<PdfFillSignItem> signs;
  final int? selectedObjectId;
  final String? selectedSignId;
}

/// Existing-PDF editor using the same gallery, text dialog, annotation model,
/// Fill & Sign model and PDFium export service as the app's other editors.
class PdfDocumentEditScreen extends StatefulWidget {
  const PdfDocumentEditScreen({
    super.key,
    required this.filePath,
    required this.fileName,
  });
  final String filePath;
  final String fileName;

  @override
  State<PdfDocumentEditScreen> createState() => _PdfDocumentEditScreenState();
}

class _PdfDocumentEditScreenState extends State<PdfDocumentEditScreen> {
  static const _toolIcons = <_PdfEditTool, IconData>{
    _PdfEditTool.text: Icons.text_fields,
    _PdfEditTool.image: Icons.image_outlined,
    _PdfEditTool.annotate: Icons.draw_outlined,
    _PdfEditTool.fillSign: Icons.border_color_outlined,
  };
  String _toolName(BuildContext context, _PdfEditTool tool) => switch (tool) {
    _PdfEditTool.text => context.l10n.addText,
    _PdfEditTool.image => context.l10n.addImage,
    _PdfEditTool.annotate => context.l10n.annotate,
    _PdfEditTool.fillSign => context.l10n.fillAndSign,
  };

  final PdfViewerController _viewer = PdfViewerController();
  final PdfInteractionController _interaction = PdfInteractionController();
  final PdfLiveAnnotationController _liveAnnotations =
      PdfLiveAnnotationController();
  final ValueNotifier<int> _revision = ValueNotifier<int>(0);
  late final Listenable _overlayRepaint = Listenable.merge([
    _liveAnnotations,
    _revision,
  ]);
  final List<_PlacedDocObject> _objects = [];
  final List<PdfFillSignItem> _signs = [];
  final List<_DocEditSnapshot> _undoHistory = [];
  final List<_DocEditSnapshot> _redoHistory = [];
  final Map<int, Rect> _pageRects = {};
  final Set<int> _activePointers = {};
  final Set<int> _objectPointerIds = {};
  final Set<int> _objectOriginatedPointers = {};
  final Map<int, Offset> _tapDownPositions = {};
  bool _multiTouchTapCancelled = false;
  _PdfEditTool _tool = _PdfEditTool.text;
  bool _hasSelectedBottomTool = false;
  PdfFillSignTool? _pendingSign;
  String? _pendingImagePath;
  List<List<Offset>>? _pendingSignature;
  int? _selectedObjectId;
  String? _selectedSignId;
  bool _eraseMode = false;
  bool _saving = false;
  Color _color = const Color(0xFFE53935);
  bool _hasSelectedBrushColor = false;
  double _brushSize = 4;
  double _eraserSize = 4;
  double _pendingSignatureAspect = 2.5;
  int _id = 0;
  int _currentPageIndex = 0;
  int _activeAnnotationPage = 0;

  @override
  void initState() {
    super.initState();
    _viewer.addListener(_onViewerChanged);
    _interaction.addListener(_onInteractionChanged);
  }

  void _onViewerChanged() {
    final pageNumber = _viewer.pageNumber;
    if (pageNumber == null || pageNumber - 1 == _currentPageIndex) return;
    _currentPageIndex = pageNumber - 1;
    _activeAnnotationPage = _currentPageIndex;
    if (mounted) setState(() {});
  }

  void _onInteractionChanged() {
    if (!_interaction.canDraw) {
      _liveAnnotations.cancelActive();
    }
  }

  void _onViewerReady(PdfDocument document, PdfViewerController controller) {
    _liveAnnotations.initializePages(document.pages.length);
    _currentPageIndex = (controller.pageNumber ?? 1) - 1;
    _activeAnnotationPage = _currentPageIndex;
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _viewer.removeListener(_onViewerChanged);
    _interaction
      ..removeListener(_onInteractionChanged)
      ..dispose();
    _liveAnnotations.dispose();
    _revision.dispose();
    super.dispose();
  }

  _PageTap? _pageAt(Offset global) {
    if (!_viewer.isReady) return null;
    final point = _viewer.globalToDocument(global);
    if (point == null) return null;
    final pages = _viewer.layout.pageLayouts;
    for (var i = 0; i < pages.length; i++) {
      final r = pages[i];
      if (r.contains(point)) {
        return _PageTap(
          i,
          PdfAnnotationDrawing.normalizedPoint(point - r.topLeft, r.size),
        );
      }
    }
    return null;
  }

  Offset? _clampedPointOnPage(Offset global, int pageIndex) {
    if (!_viewer.isReady) return null;
    final point = _viewer.globalToDocument(global);
    if (point == null) return null;
    final pages = _viewer.layout.pageLayouts;
    if (pageIndex < 0 || pageIndex >= pages.length) return null;
    final r = pages[pageIndex];
    return PdfAnnotationDrawing.normalizedPoint(point - r.topLeft, r.size);
  }

  _PlacedDocObject? get _selectedObject {
    final id = _selectedObjectId;
    if (id == null) return null;
    for (final entry in _objects) {
      if (entry.object.id == id) return entry;
    }
    return null;
  }

  _PlacedDocObject? get _selectedTextObject {
    final selected = _selectedObject;
    return selected != null && selected.object.type == DocumentObjectType.text
        ? selected
        : null;
  }

  PdfFillSignItem? get _selectedSign {
    final id = _selectedSignId;
    if (id == null) return null;
    for (final item in _signs) {
      if (item.id == id) return item;
    }
    return null;
  }

  void _onObjectPointerLockChanged(int pointer, bool locked) {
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

  Size _pagePointsFor(int pageIndex) {
    if (_viewer.isReady &&
        pageIndex >= 0 &&
        pageIndex < _viewer.document.pages.length) {
      final page = _viewer.document.pages[pageIndex];
      return Size(page.width, page.height);
    }
    return const Size(595.28, 841.89);
  }

  void _recordObjectChange() {
    _undoHistory.add(
      _DocEditSnapshot(
        _objects.map((o) => o.deepCopy()).toList(growable: false),
        _signs.map((s) => s.copyWith()).toList(growable: false),
        _selectedObjectId,
        _selectedSignId,
      ),
    );
    _redoHistory.clear();
  }

  void _undoObject() {
    if (_undoHistory.isEmpty || _saving) return;
    _redoHistory.add(
      _DocEditSnapshot(
        _objects.map((o) => o.deepCopy()).toList(growable: false),
        _signs.map((s) => s.copyWith()).toList(growable: false),
        _selectedObjectId,
        _selectedSignId,
      ),
    );
    final prev = _undoHistory.removeLast();
    setState(() {
      _objects
        ..clear()
        ..addAll(prev.objects.map((o) => o.deepCopy()));
      _signs
        ..clear()
        ..addAll(prev.signs.map((s) => s.copyWith()));
      _selectedObjectId = prev.selectedObjectId;
      _selectedSignId = prev.selectedSignId;
    });
    _revision.value++;
  }

  void _redoObject() {
    if (_redoHistory.isEmpty || _saving) return;
    _undoHistory.add(
      _DocEditSnapshot(
        _objects.map((o) => o.deepCopy()).toList(growable: false),
        _signs.map((s) => s.copyWith()).toList(growable: false),
        _selectedObjectId,
        _selectedSignId,
      ),
    );
    final next = _redoHistory.removeLast();
    setState(() {
      _objects
        ..clear()
        ..addAll(next.objects.map((o) => o.deepCopy()));
      _signs
        ..clear()
        ..addAll(next.signs.map((s) => s.copyWith()));
      _selectedObjectId = next.selectedObjectId;
      _selectedSignId = next.selectedSignId;
    });
    _revision.value++;
  }

  void _replacePlacedObject(
    DocumentEditorObject updated, {
    bool pageOnly = false,
  }) {
    final index = _objects.indexWhere((o) => o.object.id == updated.id);
    if (index < 0) return;
    _objects[index] = _objects[index].copyWith(object: updated);
    if (!pageOnly) {
      setState(() {});
    }
    _revision.value++;
  }

  void _replaceSign(PdfFillSignItem updated) {
    final index = _signs.indexWhere((item) => item.id == updated.id);
    if (index < 0) return;
    setState(() => _signs[index] = updated);
    _revision.value++;
  }

  Future<void> _addText() async {
    final text = await showDialog<String>(
      context: context,
      builder: (_) => const EditorTextInputDialog(initial: ''),
    );
    if (!mounted || text == null || text.trim().isEmpty) return;
    final pageIndex = _currentPageIndex.clamp(
      0,
      _viewer.isReady && _viewer.document.pages.isNotEmpty
          ? _viewer.document.pages.length - 1
          : 0,
    );
    final pagePts = _pagePointsFor(pageIndex);
    _recordObjectChange();
    final object = CreatePdfTextLayout.resolveTextBox(
      DocumentEditorObject(
        id: _id++,
        type: DocumentObjectType.text,
        x: .12,
        y: .14,
        width: .40,
        height: .08,
        text: text.trim(),
        fontSize: 24,
        color: Colors.black,
        autoWidth: true,
        autoHeight: true,
      ),
      pageWidthPoints: pagePts.width,
      pageHeightPoints: pagePts.height,
    );
    setState(() {
      _tool = _PdfEditTool.text;
      _hasSelectedBottomTool = true;
      _pendingImagePath = null;
      _pendingSign = null;
      _objects.add(_PlacedDocObject(pageIndex: pageIndex, object: object));
      _selectedObjectId = object.id;
      _selectedSignId = null;
    });
    _revision.value++;
  }

  Future<void> _editSelectedText() async {
    final selected = _selectedTextObject;
    if (selected == null || _saving) return;
    final edited = selected.object.isDate
        ? await pickFormattedDate(
            context,
            initialDateText: selected.object.text,
          )
        : await showDialog<String>(
            context: context,
            builder: (_) =>
                EditorTextInputDialog(initial: selected.object.text),
          );
    if (!mounted || edited == null || edited.trim().isEmpty) return;
    final current = _selectedTextObject;
    if (current == null) return;
    final pagePts = _pagePointsFor(current.pageIndex);
    _recordObjectChange();
    _replacePlacedObject(
      CreatePdfTextLayout.resolveTextBox(
        current.object.copyWith(text: edited.trim()),
        pageWidthPoints: pagePts.width,
        pageHeightPoints: pagePts.height,
      ),
    );
  }

  void _duplicateSelected() {
    final selectedSign = _selectedSign;
    if (selectedSign != null) {
      _recordObjectChange();
      final clone = selectedSign.duplicateWithId('sign_${_id++}');
      setState(() {
        _signs.add(clone);
        _selectedSignId = clone.id;
        _selectedObjectId = null;
      });
      _revision.value++;
      return;
    }
    final selected = _selectedObject;
    if (selected == null) return;
    _recordObjectChange();
    final obj = selected.object;
    final clone = DocumentEditorObject(
      id: _id++,
      type: obj.type,
      x: (obj.x + .04).clamp(0.0, math.max(0.0, 1.0 - obj.width)),
      y: (obj.y + .04).clamp(0.0, math.max(0.0, 1.0 - obj.height)),
      width: obj.width,
      height: obj.height,
      text: obj.text,
      imagePath: obj.imagePath,
      sourceAspectRatio: obj.sourceAspectRatio,
      rotationQuarterTurns: obj.rotationQuarterTurns,
      paths: obj.paths.map((p) => List<Offset>.unmodifiable(p)).toList(),
      fontSize: obj.fontSize,
      color: obj.color,
      fontFamily: obj.fontFamily,
      bold: obj.bold,
      italic: obj.italic,
      underline: obj.underline,
      strikethrough: obj.strikethrough,
      alignment: obj.alignment,
      autoWidth: obj.autoWidth,
      autoHeight: obj.autoHeight,
      isDate: obj.isDate,
    );
    setState(() {
      _objects.add(
        _PlacedDocObject(pageIndex: selected.pageIndex, object: clone),
      );
      _selectedObjectId = clone.id;
      _selectedSignId = null;
    });
    _revision.value++;
  }

  void _rotateSelected() {
    final selected = _selectedObject;
    if (selected != null && selected.object.type == DocumentObjectType.image) {
      final obj = selected.object;
      final pagePts = _pagePointsFor(selected.pageIndex);
      final pageAspect = pagePts.width / pagePts.height;
      var width = obj.height / pageAspect;
      var height = obj.width * pageAspect;
      final scale = math.min(1.0, math.min(1 / width, 1 / height));
      width *= scale;
      height *= scale;
      final centerX = obj.x + obj.width / 2;
      final centerY = obj.y + obj.height / 2;
      final x = (centerX - width / 2).clamp(0.0, 1 - width).toDouble();
      final y = (centerY - height / 2).clamp(0.0, 1 - height).toDouble();
      _recordObjectChange();
      _replacePlacedObject(
        obj.copyWith(
          x: x,
          y: y,
          width: width,
          height: height,
          rotationQuarterTurns: (obj.rotationQuarterTurns + 1) % 4,
        ),
      );
      return;
    }
    final sign = _selectedSign;
    if (sign != null && sign.supportsRotate) {
      final pagePts = _pagePointsFor(sign.pageIndex);
      _recordObjectChange();
      _replaceSign(
        sign.rotateLine45(pageAspectRatio: pagePts.width / pagePts.height),
      );
    }
  }

  Future<void> _addImage() async {
    try {
      final albums = await ImageGalleryService.getAlbums();
      if (!mounted) return;
      if (albums.isEmpty) {
        return _message(context.l10n.noGalleryImages);
      }
      final album = await showModalBottomSheet<GalleryAlbum>(
        context: context,
        backgroundColor: AppTheme.cardOf(context),
        builder: (sheetContext) => SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              ListTile(
                title: Text(
                  sheetContext.l10n.chooseAlbum,
                  style: TextStyle(color: AppTheme.textPrimaryOf(sheetContext)),
                ),
              ),
              for (final item in albums)
                ListTile(
                  leading: const Icon(
                    Icons.photo_album_outlined,
                    color: AppColors.selectedBlue,
                  ),
                  title: Text(
                    item.id == 'all' ? sheetContext.l10n.allImages : item.name,
                    style: TextStyle(
                      color: AppTheme.textPrimaryOf(sheetContext),
                    ),
                  ),
                  subtitle: Text(
                    sheetContext.l10n.galleryImageCount(item.count),
                    style: const TextStyle(color: AppColors.mainGrey),
                  ),
                  onTap: () => Navigator.pop(sheetContext, item),
                ),
            ],
          ),
        ),
      );
      if (album == null || !mounted) return;
      final images = await ImageGalleryService.getImages(album.id);
      if (!mounted) return;
      if (images.isEmpty) return _message(context.l10n.noImagesInAlbum);
      final selected = await showDialog<GalleryImage>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: AppTheme.cardOf(dialogContext),
          title: Text(
            dialogContext.l10n.chooseImage,
            style: TextStyle(color: AppTheme.textPrimaryOf(dialogContext)),
          ),
          content: SizedBox(
            width: 330,
            height: 390,
            child: GridView.builder(
              itemCount: images.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 6,
                mainAxisSpacing: 6,
              ),
              itemBuilder: (_, index) => InkWell(
                onTap: () => Navigator.pop(dialogContext, images[index]),
                child: Image.file(
                  File(images[index].path),
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const Icon(Icons.broken_image),
                ),
              ),
            ),
          ),
        ),
      );
      if (selected == null || !mounted) return;
      setState(() {
        _tool = _PdfEditTool.image;
        _hasSelectedBottomTool = true;
        _pendingImagePath = selected.path;
        _selectedObjectId = null;
        _selectedSignId = null;
      });
      _hint(context.l10n.tapToPlaceImage);
    } catch (error) {
      if (mounted)
        _message(context.l10n.couldNotOpenImageGallery(error.toString()));
    }
  }

  Future<void> _chooseFillSign() async {
    final tool = await showModalBottomSheet<PdfFillSignTool>(
      context: context,
      backgroundColor: AppTheme.cardOf(context),
      builder: (sheetContext) => SafeArea(
        child: Wrap(
          children: [
            for (final entry in <(PdfFillSignTool, String, IconData)>[
              (
                PdfFillSignTool.signature,
                sheetContext.l10n.signatureLabel,
                Icons.draw_outlined,
              ),
              (
                PdfFillSignTool.date,
                sheetContext.l10n.sortDate,
                Icons.calendar_month_outlined,
              ),
              (
                PdfFillSignTool.check,
                sheetContext.l10n.checkSymbol,
                Icons.check,
              ),
              (
                PdfFillSignTool.cross,
                sheetContext.l10n.crossSymbol,
                Icons.close,
              ),
              (
                PdfFillSignTool.square,
                sheetContext.l10n.squareSymbol,
                Icons.check_box_outline_blank,
              ),
              (
                PdfFillSignTool.line,
                sheetContext.l10n.horizontalLine,
                Icons.horizontal_rule,
              ),
            ])
              ListTile(
                leading: Icon(entry.$3, color: AppColors.selectedBlue),
                title: Text(
                  entry.$2,
                  style: TextStyle(color: AppTheme.textPrimaryOf(sheetContext)),
                ),
                onTap: () => Navigator.pop(sheetContext, entry.$1),
              ),
          ],
        ),
      ),
    );
    if (!mounted || tool == null) return;
    List<List<Offset>>? signature;
    if (tool == PdfFillSignTool.signature) {
      final result = await showDialog<PdfSignatureResult>(
        context: context,
        builder: (_) => const PdfSignatureDialog(),
      );
      if (!mounted || result == null) return;
      signature = result.paths;
      _pendingSignatureAspect = result.aspectRatio;
    }
    setState(() {
      _tool = _PdfEditTool.fillSign;
      _hasSelectedBottomTool = true;
      _pendingSign = tool;
      _pendingSignature = signature;
      _selectedObjectId = null;
      _selectedSignId = null;
    });
    _hint();
  }

  void _hint([String? message]) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message ?? context.l10n.tapToAddSymbol),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _pointerDown(PointerDownEvent event) {
    _activePointers.add(event.pointer);
    _tapDownPositions[event.pointer] = event.position;
    if (_objectPointerIds.contains(event.pointer)) {
      return;
    }

    if (_activePointers.length > 1) {
      // A second finger belongs to the PDF viewer's pinch gesture. Cancel an
      // in-progress one-finger mark so the pinch cannot leave a stray stroke.
      _multiTouchTapCancelled = true;
      _liveAnnotations.cancelActive();
      return;
    }
    _multiTouchTapCancelled = false;

    final tap = _pageAt(event.position);
    if (tap == null) return;

    if (_tool == _PdfEditTool.annotate) {
      if (!_interaction.canDraw) return;
      if (_eraseMode) {
        if (_liveAnnotations.strokesForPage(tap.page).isEmpty) return;
        _liveAnnotations.beginErase(tap.page, tap.point);
        _eraseAt(tap.page, tap.point);
        return;
      }
      _liveAnnotations.beginStroke(
        tap.page,
        tap.point,
        color: _color,
        width: _brushSize / 100,
      );
      return;
    }
  }

  void _eraseAt(int pageIndex, Offset point) {
    final pageRect = _pageRects[pageIndex];
    if (pageRect == null) return;
    _liveAnnotations.eraseAt(
      pageIndex,
      point,
      pageSize: pageRect.size,
      eraserRadius: _eraserSize / 200 * pageRect.width,
      strokeWidthForSize: (stroke, size) => stroke.width * size.width,
    );
  }

  Future<void> _placeImage(_PageTap tap) async {
    try {
      final file = File(_pendingImagePath!);
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      final page = _viewer.document.pages[tap.page];
      final ratio = await _imageAspectRatio(bytes);
      if (!mounted) return;
      final width = .3;
      final height = width * page.width / page.height / ratio;
      final id = _id++;
      _recordObjectChange();
      setState(() {
        _objects.add(
          _PlacedDocObject(
            pageIndex: tap.page,
            object: DocumentEditorObject(
              id: id,
              type: DocumentObjectType.image,
              x: (tap.point.dx - width / 2).clamp(0.0, 1 - width),
              y: (tap.point.dy - height / 2).clamp(0.0, 1 - height),
              width: width,
              height: height,
              imagePath: file.path,
              sourceAspectRatio: ratio,
            ),
          ),
        );
        _pendingImagePath = null;
        _selectedObjectId = id;
        _selectedSignId = null;
      });
      _revision.value++;
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
    } catch (error) {
      debugPrint('Could not prepare a PDF image overlay: $error');
      if (mounted) {
        setState(() => _pendingImagePath = null);
        _message(context.l10n.couldNotAddImage);
      }
    }
  }

  Future<double> _imageAspectRatio(List<int> bytes) async {
    final codec = await ui.instantiateImageCodec(Uint8List.fromList(bytes));
    final frame = await codec.getNextFrame();
    final ratio = frame.image.width / frame.image.height;
    frame.image.dispose();
    codec.dispose();
    return ratio;
  }

  void _placeSign(_PageTap tap) {
    final tool = _pendingSign!;
    if (tool == PdfFillSignTool.date) {
      final text = formatPdfDate(DateTime.now());
      final pagePts = _pagePointsFor(tap.page);
      final resolved = CreatePdfTextLayout.resolveTextBox(
        DocumentEditorObject(
          id: _id++,
          type: DocumentObjectType.text,
          x: tap.point.dx,
          y: tap.point.dy,
          width: .25,
          height: .06,
          text: text,
          fontSize: 18,
          color: const Color(0xFF111111),
          autoWidth: true,
          autoHeight: true,
          isDate: true,
        ),
        pageWidthPoints: pagePts.width,
        pageHeightPoints: pagePts.height,
      );
      final centered = resolved.copyWith(
        x: (tap.point.dx - resolved.width / 2)
            .clamp(0.0, math.max(0.0, 1.0 - resolved.width))
            .toDouble(),
        y: (tap.point.dy - resolved.height / 2)
            .clamp(0.0, math.max(0.0, 1.0 - resolved.height))
            .toDouble(),
      );
      _recordObjectChange();
      setState(() {
        _objects.add(_PlacedDocObject(pageIndex: tap.page, object: centered));
        _pendingSign = null;
        _pendingSignature = null;
        _selectedObjectId = centered.id;
        _selectedSignId = null;
      });
      _revision.value++;
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      return;
    }

    final paths = switch (tool) {
      PdfFillSignTool.signature => _pendingSignature ?? const <List<Offset>>[],
      PdfFillSignTool.check => [
        [
          const Offset(.08, .52),
          const Offset(.38, .84),
          const Offset(.92, .12),
        ],
      ],
      PdfFillSignTool.cross => [
        [const Offset(.15, .15), const Offset(.85, .85)],
        [const Offset(.85, .15), const Offset(.15, .85)],
      ],
      PdfFillSignTool.square => [
        [
          const Offset(.12, .12),
          const Offset(.88, .12),
          const Offset(.88, .88),
          const Offset(.12, .88),
          const Offset(.12, .12),
        ],
      ],
      PdfFillSignTool.circle => const <List<Offset>>[],
      PdfFillSignTool.line => [
        [const Offset(.04, .5), const Offset(.96, .5)],
      ],
      PdfFillSignTool.date => const <List<Offset>>[],
    };
    final page = _viewer.document.pages[tap.page];
    final pageAspect = page.width / page.height;
    final double width;
    final double height;
    final double sourceAspect;
    final Offset? lineStart;
    final Offset? lineEnd;
    if (tool == PdfFillSignTool.line) {
      width = .24;
      height = .05;
      sourceAspect = 4.0;
      const halfSpan = .12;
      final cx = tap.point.dx.clamp(halfSpan, 1.0 - halfSpan);
      final cy = tap.point.dy.clamp(.04, .96);
      lineStart = Offset(cx - halfSpan, cy);
      lineEnd = Offset(cx + halfSpan, cy);
    } else if (tool == PdfFillSignTool.signature) {
      width = .27;
      sourceAspect = _pendingSignatureAspect;
      height = width * pageAspect / sourceAspect;
      lineStart = null;
      lineEnd = null;
    } else {
      width = .10;
      sourceAspect = 1.0;
      height = width * pageAspect;
      lineStart = null;
      lineEnd = null;
    }
    final clampedCenter = tool == PdfFillSignTool.line
        ? Offset(
            (lineStart!.dx + lineEnd!.dx) / 2,
            (lineStart.dy + lineEnd.dy) / 2,
          )
        : Offset(
            tap.point.dx.clamp(width / 2, 1 - width / 2),
            tap.point.dy.clamp(height / 2, 1 - height / 2),
          );
    final id = 'sign_${_id++}';
    _recordObjectChange();
    setState(() {
      _signs.add(
        PdfFillSignItem(
          id: id,
          pageIndex: tap.page,
          tool: tool,
          center: clampedCenter,
          width: width,
          height: height,
          paths: paths,
          color: const Color(0xFF111111),
          strokeWidth: .045,
          sourceAspectRatio: sourceAspect,
          lineStart: lineStart,
          lineEnd: lineEnd,
        ),
      );
      _pendingSign = null;
      _pendingSignature = null;
      _selectedSignId = id;
      _selectedObjectId = null;
    });
    _revision.value++;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
  }

  void _pointerMove(PointerMoveEvent event) {
    if (!_activePointers.contains(event.pointer)) return;
    if (_activePointers.length > 1) return;
    if (_tool != _PdfEditTool.annotate || !_interaction.canDraw) return;
    final activePage = _liveAnnotations.activePageIndex;
    if (activePage == null) return;
    final point = _clampedPointOnPage(event.position, activePage);
    if (point == null) return;
    if (_eraseMode) {
      final pageRect = _pageRects[activePage];
      final previous = _liveAnnotations.lastErasePoint ?? point;
      if (pageRect != null) {
        for (final sample in PdfAnnotationDrawing.interpolateEraserPath(
          from: previous,
          to: point,
          pageSize: pageRect.size,
          eraserSize: _eraserSize,
        )) {
          _eraseAt(activePage, sample);
        }
      }
      _liveAnnotations.updateLastErasePoint(point);
    } else {
      _liveAnnotations.appendStrokePoint(point);
    }
  }

  void _pointerUp(PointerUpEvent event) {
    final downPosition = _tapDownPositions.remove(event.pointer);
    final isObjectPointer = _objectOriginatedPointers.remove(event.pointer);
    _objectPointerIds.remove(event.pointer);
    _activePointers.remove(event.pointer);
    if (_activePointers.isEmpty) {
      _interaction.setObjectInteractionLocked(_objectPointerIds.isNotEmpty);
    }

    if (_tool == _PdfEditTool.annotate && _interaction.canDraw) {
      if (_activePointers.isEmpty && _liveAnnotations.hasActiveInteraction) {
        final committedPage = _liveAnnotations.activePageIndex;
        final changed = _liveAnnotations.commitActive();
        if (committedPage != null) _activeAnnotationPage = committedPage;
        if (changed && mounted) setState(() {});
      }
      if (_activePointers.isEmpty) _multiTouchTapCancelled = false;
      return;
    }

    final isCleanTap =
        !isObjectPointer &&
        !_multiTouchTapCancelled &&
        _activePointers.isEmpty &&
        downPosition != null &&
        (event.position - downPosition).distance < 18.0;
    if (_activePointers.isEmpty) _multiTouchTapCancelled = false;

    if (isCleanTap) {
      final tap = _pageAt(event.position);
      if (tap != null && _pendingImagePath != null) {
        _placeImage(tap);
        return;
      }
      if (tap != null && _pendingSign != null) {
        _placeSign(tap);
        return;
      }
      if (_selectedObjectId != null || _selectedSignId != null) {
        setState(() {
          _selectedObjectId = null;
          _selectedSignId = null;
        });
      }
    }
  }

  void _pointerCancel(PointerCancelEvent event) {
    _tapDownPositions.remove(event.pointer);
    _objectOriginatedPointers.remove(event.pointer);
    _objectPointerIds.remove(event.pointer);
    _activePointers.remove(event.pointer);
    _liveAnnotations.cancelActive();
    if (_activePointers.isEmpty) {
      _multiTouchTapCancelled = false;
      _interaction.setObjectInteractionLocked(_objectPointerIds.isNotEmpty);
    }
  }

  void _undoStroke() {
    final page = _activeAnnotationPage;
    if (_liveAnnotations.undoPage(page) && mounted) setState(() {});
  }

  void _redoStroke() {
    final page = _activeAnnotationPage;
    if (_liveAnnotations.redoPage(page) && mounted) setState(() {});
  }

  void _clearCurrentPageAnnotations() {
    final page = _activeAnnotationPage;
    if (_liveAnnotations.clearPage(page) && mounted) setState(() {});
  }

  void _deleteSelected() {
    if (_selectedObjectId == null && _selectedSignId == null) return;
    _recordObjectChange();
    setState(() {
      _objects.removeWhere((entry) => entry.object.id == _selectedObjectId);
      _signs.removeWhere((item) => item.id == _selectedSignId);
      _selectedObjectId = null;
      _selectedSignId = null;
    });
    _revision.value++;
  }

  List<List<PdfInkStroke>> _strokesForExport() {
    final pageCount = _viewer.document.pages.length;
    final result = List.generate(pageCount, (_) => <PdfInkStroke>[]);
    for (var pageIndex = 0; pageIndex < pageCount; pageIndex++) {
      final pageWidth = _viewer.document.pages[pageIndex].width;
      result[pageIndex].addAll(
        _liveAnnotations
            .strokesForPage(pageIndex)
            .map(
              (stroke) => PdfInkStroke(
                points: stroke.points,
                color: stroke.color,
                width: stroke.width * pageWidth,
              ),
            ),
      );
    }
    for (final item in _signs) {
      final page = _viewer.document.pages[item.pageIndex];
      final widthPx = item.tool == PdfFillSignTool.line
          ? page.width * .12
          : page.width * item.width;
      for (final points in item.toExportNormalizedPaths()) {
        result[item.pageIndex].add(
          PdfInkStroke(
            points: points,
            color: item.color,
            width: math.max(1.0, widthPx * item.strokeWidth),
          ),
        );
      }
    }
    return result;
  }

  Future<void> _save() async {
    if (_saving ||
        (_objects.isEmpty &&
            _signs.isEmpty &&
            !_liveAnnotations.hasAnyStrokes)) {
      return;
    }
    setState(() => _saving = true);
    try {
      final texts = List.generate(
        _viewer.document.pages.length,
        (_) => <Map<String, Object>>[],
      );
      final images = List.generate(
        _viewer.document.pages.length,
        (_) => <Map<String, Object>>[],
      );
      for (final entry in _objects) {
        final obj = entry.object;
        if (obj.type == DocumentObjectType.image) {
          images[entry.pageIndex].add({
            'path': obj.imagePath!,
            'x': obj.x,
            'y': obj.y,
            'width': obj.width,
            'height': obj.height,
            'rotationQuarterTurns': obj.rotationQuarterTurns % 4,
          });
        } else if (obj.type == DocumentObjectType.text) {
          texts[entry.pageIndex].add({
            'text': obj.text,
            'x': obj.x,
            'y': obj.y,
            'width': obj.width,
            'height': obj.height,
            'fontSize': obj.fontSize,
            'color': obj.color.toARGB32(),
            'bold': obj.bold,
            'italic': obj.italic,
            'underline': obj.underline,
            'strikethrough': obj.strikethrough,
            'fontFamily': obj.fontFamily,
            'alignment': obj.alignment.name,
          });
        }
      }
      final path = await PdfAnnotationService.saveAnnotatedCopy(
        sourcePath: widget.filePath,
        pageStrokes: _strokesForExport(),
        pageTexts: texts,
        pageImages: images,
      );
      if (!mounted) return;
      final successTitle = context.l10n.pdfEditedSuccessfully;
      await Navigator.of(context).pushReplacement<void, void>(
        MaterialPageRoute<void>(
          builder: (_) => PdfSuccessScreen(
            filePath: path,
            fileName: p.basename(path),
            successTitle: successTitle,
          ),
        ),
      );
    } catch (error) {
      if (mounted) _message(context.l10n.couldNotSavePdfOriginalUnchanged);
      debugPrint('Existing PDF edit export failed: $error');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _message(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  List<Widget> _overlay(BuildContext context, Rect pageRect, PdfPage page) {
    final pageIndex = _viewer.document.pages.indexOf(page);
    _pageRects[pageIndex] = pageRect;
    final localRect = Offset.zero & pageRect.size;
    final pageAspect = page.width / page.height;
    final objects = _objects.where((o) => o.pageIndex == pageIndex).toList();
    final signs = _signs.where((s) => s.pageIndex == pageIndex).toList();
    return [
      Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.none,
        children: [
          IgnorePointer(
            child: CustomPaint(
              painter: _PdfEditPainter(
                rect: localRect,
                pageIndex: pageIndex,
                liveAnnotations: _liveAnnotations,
                repaintListenable: _overlayRepaint,
              ),
            ),
          ),
          for (final entry in objects)
            if (entry.object.type == DocumentObjectType.image)
              SharedBoxObjectOverlay(
                listenerKey: ValueKey('add-image-${entry.object.id}'),
                handleKeyPrefix: 'add-image-${entry.object.id}',
                rect: Rect.fromLTWH(
                  entry.object.x,
                  entry.object.y,
                  entry.object.width,
                  entry.object.height,
                ),
                aspectRatio: CreatePdfImageLayout.effectiveAspectRatio(
                  entry.object,
                ),
                pageSize: pageRect.size,
                selected: entry.object.id == _selectedObjectId,
                ignorePointer: _tool == _PdfEditTool.annotate,
                onPointerLockChanged: _onObjectPointerLockChanged,
                onTap: () => setState(() {
                  _selectedObjectId = entry.object.id;
                  _selectedSignId = null;
                }),
                onTransformStart: () {
                  _recordObjectChange();
                  setState(() {
                    _selectedObjectId = entry.object.id;
                    _selectedSignId = null;
                  });
                },
                onUpdateRect: (updatedRect) => _replacePlacedObject(
                  entry.object.copyWith(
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
                child: RotatedBox(
                  quarterTurns: entry.object.rotationQuarterTurns % 4,
                  child: Image.file(
                    File(entry.object.imagePath!),
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) =>
                        const Center(child: Icon(Icons.broken_image)),
                  ),
                ),
              )
            else if (entry.object.type == DocumentObjectType.text)
              PdfEditableTextOverlayBox(
                listenerKey: ValueKey('add-text-${entry.object.id}'),
                object: entry.object,
                pageSize: pageRect.size,
                pageWidthPoints: page.width,
                pageHeightPoints: page.height,
                selected: entry.object.id == _selectedObjectId,
                ignorePointer: _tool == _PdfEditTool.annotate,
                onPointerLockChanged: _onObjectPointerLockChanged,
                onTap: () {
                  if (_selectedObjectId == entry.object.id) {
                    _editSelectedText();
                  } else {
                    setState(() {
                      _selectedObjectId = entry.object.id;
                      _selectedSignId = null;
                    });
                  }
                },
                onTransformStart: () {
                  _recordObjectChange();
                  setState(() {
                    _selectedObjectId = entry.object.id;
                    _selectedSignId = null;
                  });
                },
                onUpdateObject: _replacePlacedObject,
              ),
          for (final item in signs)
            if (item.tool == PdfFillSignTool.line)
              SharedLineObjectOverlay(
                listenerKey: ValueKey('add-sign-${item.id}'),
                handleKeyPrefix: 'add-sign-${item.id}',
                lineStart: item.effectiveLineStart,
                lineEnd: item.effectiveLineEnd,
                color: item.color,
                strokeWidthPx: math.max(
                  1.5,
                  pageRect.width * .12 * item.strokeWidth,
                ),
                pageSize: pageRect.size,
                selected: item.id == _selectedSignId,
                ignorePointer: _tool == _PdfEditTool.annotate,
                onPointerLockChanged: _onObjectPointerLockChanged,
                onTap: () => setState(() {
                  _selectedSignId = item.id;
                  _selectedObjectId = null;
                }),
                onTransformStart: () {
                  _recordObjectChange();
                  setState(() {
                    _selectedSignId = item.id;
                    _selectedObjectId = null;
                  });
                },
                onUpdateEndpoints: (start, end) =>
                    _replaceSign(item.copyWithLineEndpoints(start, end)),
              )
            else
              SharedBoxObjectOverlay(
                listenerKey: ValueKey('add-sign-${item.id}'),
                handleKeyPrefix: 'add-sign-${item.id}',
                rect: item.normalizedRect,
                aspectRatio: item.effectiveAspectRatio(pageAspect),
                lockAspectRatio: item.lockAspectRatio,
                pageSize: pageRect.size,
                selected: item.id == _selectedSignId,
                ignorePointer: _tool == _PdfEditTool.annotate,
                onPointerLockChanged: _onObjectPointerLockChanged,
                onTap: () => setState(() {
                  _selectedSignId = item.id;
                  _selectedObjectId = null;
                }),
                onTransformStart: () {
                  _recordObjectChange();
                  setState(() {
                    _selectedSignId = item.id;
                    _selectedObjectId = null;
                  });
                },
                onUpdateRect: (updatedRect) =>
                    _replaceSign(item.copyWithNormalizedRect(updatedRect)),
                child: CustomPaint(painter: PdfFillSignShapePainter(item)),
              ),
        ],
      ),
    ];
  }

  Widget _toolButton(_PdfEditTool tool) => Expanded(
    child: InkWell(
      onTap: _saving
          ? null
          : () {
              setState(() {
                _selectedObjectId = null;
                _selectedSignId = null;
                _interaction.resetToNavigation();
                if (tool == _PdfEditTool.annotate) {
                  _tool = tool;
                  _hasSelectedBottomTool = true;
                  _pendingImagePath = null;
                  _pendingSign = null;
                }
              });
              switch (tool) {
                case _PdfEditTool.text:
                  _addText();
                  break;
                case _PdfEditTool.image:
                  _addImage();
                  break;
                case _PdfEditTool.annotate:
                  break;
                case _PdfEditTool.fillSign:
                  _chooseFillSign();
                  break;
              }
            },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _toolIcons[tool],
              color: _hasSelectedBottomTool && _tool == tool
                  ? AppTheme.primaryBlue
                  : AppTheme.textMutedOf(context),
              size: 23,
            ),
            const SizedBox(height: 4),
            Text(
              _toolName(context, tool),
              maxLines: 1,
              style: TextStyle(
                color: _hasSelectedBottomTool && _tool == tool
                    ? AppTheme.primaryBlue
                    : AppTheme.textMutedOf(context),
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _extraControls() {
    if (_tool == _PdfEditTool.annotate) {
      return PdfAnnotationControls(
        color: _color,
        hasSelectedColor: _hasSelectedBrushColor,
        brushSize: _brushSize,
        eraserSize: _eraserSize,
        eraseMode: _eraseMode,
        hidePaletteWhenErasing: true,
        canUndo: _liveAnnotations.canUndoPage(_activeAnnotationPage),
        onUndo: _undoStroke,
        canRedo: _liveAnnotations.canRedoPage(_activeAnnotationPage),
        onRedo: _redoStroke,
        onClear: _clearCurrentPageAnnotations,
        onColorChanged: (color) => setState(() {
          _color = color;
          _hasSelectedBrushColor = true;
          _eraseMode = false;
        }),
        onBrushSizeChanged: (size) => setState(() => _brushSize = size),
        onEraserSizeChanged: (size) => setState(() => _eraserSize = size),
        onEraseModeChanged: (erase) => setState(() {
          _eraseMode = erase;
        }),
        interactionController: _interaction,
      );
    }
    final selectedText = _selectedTextObject;
    if (selectedText != null) {
      final pagePts = _pagePointsFor(selectedText.pageIndex);
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PdfTextFormatPanel(
            object: selectedText.object,
            pageWidthPoints: pagePts.width,
            pageHeightPoints: pagePts.height,
            onCommitChangeStart: _recordObjectChange,
            onChanged: _replacePlacedObject,
          ),
          PdfTextObjectActionsBar(
            onEdit: _editSelectedText,
            onDuplicate: _duplicateSelected,
            onDelete: _deleteSelected,
          ),
        ],
      );
    }
    final selectedObj = _selectedObject;
    if (selectedObj != null &&
        selectedObj.object.type == DocumentObjectType.image) {
      return ValueListenableBuilder<int>(
        valueListenable: _revision,
        builder: (context, _, _) {
          final current = _selectedObject;
          if (current == null ||
              current.object.type != DocumentObjectType.image) {
            return const SizedBox.shrink();
          }
          final pagePts = _pagePointsFor(current.pageIndex);
          final pageAspect = pagePts.width / pagePts.height;
          return SharedObjectBottomControls(
            sliderValue: CreatePdfImageLayout.sliderValueForImage(
              current.object,
              pageAspectRatio: pageAspect,
            ),
            onSliderChangeStart: _recordObjectChange,
            onSliderChanged: (value) => _replacePlacedObject(
              CreatePdfImageLayout.applySliderValue(
                current.object,
                value,
                pageAspectRatio: pageAspect,
              ),
              pageOnly: true,
            ),
            onSliderChangeEnd: () {
              if (mounted) setState(() {});
            },
            onRotate: _rotateSelected,
            onDuplicate: _duplicateSelected,
            onDelete: _deleteSelected,
          );
        },
      );
    }
    final selectedSign = _selectedSign;
    if (selectedSign != null) {
      return ValueListenableBuilder<int>(
        valueListenable: _revision,
        builder: (context, _, _) {
          final current = _selectedSign;
          if (current == null) return const SizedBox.shrink();
          final pagePts = _pagePointsFor(current.pageIndex);
          final pageAspect = pagePts.width / pagePts.height;
          return SharedObjectBottomControls(
            sliderValue: current.sliderValue(pageAspectRatio: pageAspect),
            onSliderChangeStart: _recordObjectChange,
            onSliderChanged: (value) => _replaceSign(
              current.applySliderValue(value, pageAspectRatio: pageAspect),
            ),
            onRotate: current.supportsRotate ? _rotateSelected : null,
            onDuplicate: _duplicateSelected,
            onDelete: _deleteSelected,
          );
        },
      );
    }
    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) => DiscardChangesGuard(
    hasChanges: _undoHistory.isNotEmpty || _liveAnnotations.hasUndoHistory,
    isBusy: _saving,
    child: Scaffold(
      backgroundColor: AppTheme.backgroundOf(context),
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 56,
              child: Row(
                children: [
                  IconButton(
                    tooltip: context.l10n.back,
                    onPressed: _saving
                        ? null
                        : () => Navigator.maybePop(context),
                    icon: Icon(
                      Icons.arrow_back_ios_new,
                      color: AppTheme.textPrimaryOf(context),
                      size: 18,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      widget.fileName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppTheme.textPrimaryOf(context),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (_undoHistory.isNotEmpty || _redoHistory.isNotEmpty) ...[
                    IconButton(
                      tooltip: context.l10n.undo,
                      onPressed: _undoHistory.isEmpty || _saving
                          ? null
                          : _undoObject,
                      icon: Icon(
                        Icons.undo,
                        color: _undoHistory.isEmpty
                            ? AppColors.mainGrey
                            : AppTheme.textPrimaryOf(context),
                        size: 20,
                      ),
                    ),
                    IconButton(
                      tooltip: context.l10n.redo,
                      onPressed: _redoHistory.isEmpty || _saving
                          ? null
                          : _redoObject,
                      icon: Icon(
                        Icons.redo,
                        color: _redoHistory.isEmpty
                            ? AppColors.mainGrey
                            : AppTheme.textPrimaryOf(context),
                        size: 20,
                      ),
                    ),
                  ],
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: EditorConfirmButton(
                      tooltip: context.l10n.done,
                      onPressed: _saving ? null : _save,
                      isLoading: _saving,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Listener(
                onPointerDown: _pointerDown,
                onPointerMove: _pointerMove,
                onPointerUp: _pointerUp,
                onPointerCancel: _pointerCancel,
                child: ListenableBuilder(
                  listenable: _interaction,
                  builder: (context, _) => PdfViewer.file(
                    widget.filePath,
                    controller: _viewer,
                    params: PdfViewerInteractionAdapter.buildParams(
                      context,
                      interaction: _interaction,
                      controller: _viewer,
                      backgroundColor: AppTheme.backgroundOf(context),
                      onViewerReady: _onViewerReady,
                      pageOverlaysBuilder: _overlay,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          color: AppTheme.cardOf(context),
          padding: const EdgeInsets.fromLTRB(4, 5, 4, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_tool == _PdfEditTool.annotate ||
                  _selectedObject != null ||
                  _selectedSign != null)
                _extraControls(),
              Row(
                children: [
                  _toolButton(_PdfEditTool.text),
                  _toolButton(_PdfEditTool.image),
                  _toolButton(_PdfEditTool.annotate),
                  _toolButton(_PdfEditTool.fillSign),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _PageTap {
  const _PageTap(this.page, this.point);
  final int page;
  final Offset point;
}

class _PdfEditPainter extends CustomPainter {
  const _PdfEditPainter({
    required this.rect,
    required this.pageIndex,
    required this.liveAnnotations,
    required Listenable repaintListenable,
  }) : super(repaint: repaintListenable);

  final Rect rect;
  final int pageIndex;
  final PdfLiveAnnotationController liveAnnotations;

  @override
  void paint(Canvas canvas, Size size) {
    final strokes = liveAnnotations.buildPaintStrokes(pageIndex);
    PdfPageInkPainter.drawStrokes(
      canvas,
      rect.size,
      strokes,
      strokeWidthForSize: (stroke, pageSize) => stroke.width * pageSize.width,
    );
  }

  @override
  bool? hitTest(Offset position) => false;

  @override
  bool shouldRepaint(covariant _PdfEditPainter oldDelegate) =>
      oldDelegate.rect != rect ||
      oldDelegate.pageIndex != pageIndex ||
      oldDelegate.liveAnnotations != liveAnnotations;
}
