import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:masterdocumentreader/models/document_editor_objects.dart';
import 'package:masterdocumentreader/models/pdf_fill_sign_item.dart';
import 'package:masterdocumentreader/models/pdf_ink_stroke.dart';
import 'package:masterdocumentreader/screens/image_tools/pdf_fill_sign_screen.dart'
    show PdfSignatureDialog, PdfSignatureResult;
import 'package:masterdocumentreader/screens/image_tools/pdf_success_screen.dart';
import 'package:masterdocumentreader/screens/image_tools/text_editor_screen.dart'
    show ImageEditorTextInputDialog;
import 'package:masterdocumentreader/services/create_pdf_text_layout.dart';
import 'package:masterdocumentreader/services/image_gallery_service.dart';
import 'package:masterdocumentreader/services/pdf_annotation_drawing.dart';
import 'package:masterdocumentreader/services/pdf_annotation_service.dart';
import 'package:masterdocumentreader/services/pdf_interaction_controller.dart';
import 'package:masterdocumentreader/services/pdf_live_annotation_controller.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/widgets/pdf_annotation_controls.dart';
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
  static const _toolNames = <_PdfEditTool, String>{
    _PdfEditTool.text: 'Add Text',
    _PdfEditTool.image: 'Add Image',
    _PdfEditTool.annotate: 'Annotate',
    _PdfEditTool.fillSign: 'Fill & Sign',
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
  final Set<int> _floatingControlPointers = {};
  final Set<int> _textPointerIds = {};
  final Set<int> _textOriginatedPointers = {};
  final Map<int, Offset> _tapDownPositions = {};
  bool _multiTouchTapCancelled = false;
  _PdfEditTool _tool = _PdfEditTool.text;
  PdfFillSignTool? _pendingSign;
  String? _pendingImagePath;
  List<List<Offset>>? _pendingSignature;
  int? _selectedObjectId;
  String? _selectedSignId;
  int? _draggingObjectId;
  String? _draggingSignId;
  Offset _dragOffset = Offset.zero;
  bool _eraseMode = false;
  bool _saving = false;
  Color _color = const Color(0xFFE53935);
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

  void _replacePlacedObject(DocumentEditorObject updated) {
    final index = _objects.indexWhere((o) => o.object.id == updated.id);
    if (index < 0) return;
    setState(() {
      _objects[index] = _objects[index].copyWith(object: updated);
    });
    _revision.value++;
  }

  Future<void> _addText() async {
    final text = await showDialog<String>(
      context: context,
      builder: (_) => const ImageEditorTextInputDialog(initial: ''),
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
    final edited = await showDialog<String>(
      context: context,
      builder: (_) => ImageEditorTextInputDialog(initial: selected.object.text),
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

  Future<void> _addImage() async {
    try {
      final albums = await ImageGalleryService.getAlbums();
      if (!mounted) return;
      if (albums.isEmpty) {
        return _message('No images were found in the gallery.');
      }
      final album = await showModalBottomSheet<GalleryAlbum>(
        context: context,
        backgroundColor: AppColors.cardBackground,
        builder: (sheetContext) => SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              const ListTile(
                title: Text(
                  'Choose an album',
                  style: TextStyle(color: Colors.white),
                ),
              ),
              for (final item in albums)
                ListTile(
                  leading: const Icon(
                    Icons.photo_album_outlined,
                    color: AppColors.selectedBlue,
                  ),
                  title: Text(
                    item.name,
                    style: const TextStyle(color: Colors.white),
                  ),
                  subtitle: Text(
                    '${item.count} images',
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
      if (!mounted || images.isEmpty) {
        return _message('No images in this album.');
      }
      final selected = await showDialog<GalleryImage>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: AppColors.cardBackground,
          title: const Text(
            'Choose an image',
            style: TextStyle(color: Colors.white),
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
        _pendingImagePath = selected.path;
        _selectedObjectId = null;
        _selectedSignId = null;
      });
      _hint('Tap anywhere to place image');
    } catch (error) {
      _message('Could not open the image gallery: $error');
    }
  }

  Future<void> _chooseFillSign() async {
    final tool = await showModalBottomSheet<PdfFillSignTool>(
      context: context,
      backgroundColor: AppColors.cardBackground,
      builder: (sheetContext) => SafeArea(
        child: Wrap(
          children: [
            for (final entry in const <(PdfFillSignTool, String, IconData)>[
              (PdfFillSignTool.signature, 'Signature', Icons.draw_outlined),
              (PdfFillSignTool.date, 'Date', Icons.calendar_month_outlined),
              (PdfFillSignTool.check, 'Check', Icons.check),
              (PdfFillSignTool.cross, 'Cross', Icons.close),
              (PdfFillSignTool.square, 'Square', Icons.check_box_outline_blank),
              (PdfFillSignTool.line, 'Horizontal line', Icons.horizontal_rule),
            ])
              ListTile(
                leading: Icon(entry.$3, color: AppColors.selectedBlue),
                title: Text(
                  entry.$2,
                  style: const TextStyle(color: Colors.white),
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
      _pendingSign = tool;
      _pendingSignature = signature;
      _selectedObjectId = null;
      _selectedSignId = null;
    });
    _hint();
  }

  void _hint([String message = 'Tap anywhere to add a symbol']) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
      );
  }

  void _pointerDown(PointerDownEvent event) {
    _activePointers.add(event.pointer);
    _tapDownPositions[event.pointer] = event.position;
    if (_floatingControlPointers.contains(event.pointer) ||
        _textPointerIds.contains(event.pointer)) {
      return;
    }

    if (_activePointers.length > 1) {
      // A second finger belongs to the PDF viewer's pinch gesture. Cancel an
      // in-progress one-finger mark so the pinch cannot leave a stray stroke.
      _multiTouchTapCancelled = true;
      _liveAnnotations.cancelActive();
      if (_draggingObjectId != null || _draggingSignId != null) {
        _draggingObjectId = null;
        _draggingSignId = null;
        _interaction.setObjectInteractionLocked(false);
      }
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

    if (_pendingImagePath != null || _pendingSign != null) {
      return;
    }

    for (final sign in _signs.reversed) {
      if (sign.pageIndex == tap.page &&
          (tap.point.dx - sign.center.dx).abs() <= sign.width / 2 &&
          (tap.point.dy - sign.center.dy).abs() <= sign.height / 2) {
        _recordObjectChange();
        _interaction.setObjectInteractionLocked(true);
        setState(() {
          _selectedSignId = sign.id;
          _selectedObjectId = null;
          _draggingSignId = sign.id;
          _dragOffset = tap.point - sign.center;
        });
        return;
      }
    }
    for (final entry in _objects.reversed) {
      final obj = entry.object;
      if (obj.type != DocumentObjectType.image) continue;
      if (entry.pageIndex == tap.page &&
          tap.point.dx >= obj.x &&
          tap.point.dx <= obj.x + obj.width &&
          tap.point.dy >= obj.y &&
          tap.point.dy <= obj.y + obj.height) {
        _recordObjectChange();
        _interaction.setObjectInteractionLocked(true);
        setState(() {
          _selectedObjectId = obj.id;
          _selectedSignId = null;
          _draggingObjectId = obj.id;
          _dragOffset =
              tap.point - Offset(obj.x + obj.width / 2, obj.y + obj.height / 2);
        });
        return;
      }
    }
  }

  void _eraseAt(int pageIndex, Offset point) {
    final pageRect = _pageRects[pageIndex];
    if (pageRect == null) return;
    final hit = Offset(point.dx * pageRect.width, point.dy * pageRect.height);
    _liveAnnotations.eraseWhere(
      pageIndex,
      (stroke) => PdfAnnotationDrawing.strokeIntersectsEraser(
        stroke: stroke,
        center: hit,
        eraserRadius: _eraserSize / 200 * pageRect.width,
        pageSize: pageRect.size,
      ),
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
        _message('Could not add this image.');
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
      final date = DateTime.now();
      final text =
          '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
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
      PdfFillSignTool.line => [
        [const Offset(.04, .5), const Offset(.96, .5)],
      ],
      PdfFillSignTool.date => const <List<Offset>>[],
    };
    final width = tool == PdfFillSignTool.signature ? .27 : .13;
    final page = _viewer.document.pages[tap.page];
    final height = tool == PdfFillSignTool.signature
        ? width * page.width / page.height / _pendingSignatureAspect
        : .075;
    final id = 'sign_${_id++}';
    _recordObjectChange();
    setState(() {
      _signs.add(
        PdfFillSignItem(
          id: id,
          pageIndex: tap.page,
          tool: tool,
          center: tap.point,
          width: width,
          height: height,
          paths: paths,
          color: const Color(0xFF111111),
          strokeWidth: .045,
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
    if (_tool == _PdfEditTool.annotate) {
      if (!_interaction.canDraw) return;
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
      return;
    }
    final objId = _draggingObjectId;
    if (objId != null) {
      final tap = _pageAt(event.position);
      if (tap == null) return;
      final oi = _objects.indexWhere((entry) => entry.object.id == objId);
      if (oi >= 0 && _objects[oi].pageIndex == tap.page) {
        final old = _objects[oi].object;
        setState(
          () => _objects[oi] = _objects[oi].copyWith(
            object: old.copyWith(
              x: (tap.point.dx - _dragOffset.dx - old.width / 2).clamp(
                0.0,
                1 - old.width,
              ),
              y: (tap.point.dy - _dragOffset.dy - old.height / 2).clamp(
                0.0,
                1 - old.height,
              ),
            ),
          ),
        );
        _revision.value++;
      }
      return;
    }
    final signId = _draggingSignId;
    if (signId == null) return;
    final tap = _pageAt(event.position);
    if (tap == null) return;
    final si = _signs.indexWhere((item) => item.id == signId);
    if (si >= 0 && _signs[si].pageIndex == tap.page) {
      final old = _signs[si];
      setState(
        () => _signs[si] = old.copyWith(
          center: Offset(
            (tap.point.dx - _dragOffset.dx).clamp(
              old.width / 2,
              1 - old.width / 2,
            ),
            (tap.point.dy - _dragOffset.dy).clamp(
              old.height / 2,
              1 - old.height / 2,
            ),
          ),
        ),
      );
      _revision.value++;
    }
  }

  void _pointerUp(PointerUpEvent event) {
    final downPosition = _tapDownPositions.remove(event.pointer);
    final isFloatingControl = _floatingControlPointers.remove(event.pointer);
    final isTextObjectPointer = _textOriginatedPointers.remove(event.pointer);
    _textPointerIds.remove(event.pointer);
    _activePointers.remove(event.pointer);
    final wasDragging = _draggingObjectId != null || _draggingSignId != null;
    if (_activePointers.isEmpty) {
      _draggingObjectId = null;
      _draggingSignId = null;
      _interaction.setObjectInteractionLocked(_textPointerIds.isNotEmpty);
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
        !isFloatingControl &&
        !isTextObjectPointer &&
        !_multiTouchTapCancelled &&
        _activePointers.isEmpty &&
        !wasDragging &&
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

    if (wasDragging && mounted) setState(() {});
  }

  void _pointerCancel(PointerCancelEvent event) {
    _tapDownPositions.remove(event.pointer);
    _floatingControlPointers.remove(event.pointer);
    _textOriginatedPointers.remove(event.pointer);
    _textPointerIds.remove(event.pointer);
    _activePointers.remove(event.pointer);
    _liveAnnotations.cancelActive();
    if (_activePointers.isEmpty) {
      _multiTouchTapCancelled = false;
      if (_draggingObjectId != null || _draggingSignId != null) {
        _draggingObjectId = null;
        _draggingSignId = null;
        _interaction.setObjectInteractionLocked(_textPointerIds.isNotEmpty);
        if (mounted) setState(() {});
      }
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

  void _resizeSelected(double factor) {
    final oi = _objects.indexWhere((entry) => entry.object.id == _selectedObjectId);
    if (oi >= 0) {
      _recordObjectChange();
      final obj = _objects[oi].object;
      setState(
        () => _objects[oi] = _objects[oi].copyWith(
          object: obj.copyWith(
            width: (obj.width * factor).clamp(.04, .8),
            height: (obj.height * factor).clamp(.025, .7),
          ),
        ),
      );
      _revision.value++;
      return;
    }
    final si = _signs.indexWhere((item) => item.id == _selectedSignId);
    if (si >= 0) {
      _recordObjectChange();
      setState(
        () => _signs[si] = _signs[si].copyWith(
          width: (_signs[si].width * factor).clamp(.035, .8),
          height: (_signs[si].height * factor).clamp(.02, .6),
        ),
      );
    }
    _revision.value++;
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
      for (final path in item.paths) {
        result[item.pageIndex].add(
          PdfInkStroke(
            points: List.unmodifiable(
              path.map(
                (point) => Offset(
                  (item.center.dx + (point.dx - .5) * item.width).clamp(
                    0.0,
                    1.0,
                  ),
                  (item.center.dy + (point.dy - .5) * item.height).clamp(
                    0.0,
                    1.0,
                  ),
                ),
              ),
            ),
            color: item.color,
            width: math.max(1, page.width * item.width * item.strokeWidth),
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
      await Navigator.of(context).pushReplacement<void, void>(
        MaterialPageRoute<void>(
          builder: (_) => PdfSuccessScreen(
            filePath: path,
            fileName: p.basename(path),
            successTitle: 'PDF edited successfully',
          ),
        ),
      );
    } catch (error) {
      _message('Could not save this PDF. The original was not changed.');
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
    final objects = _objects.where((o) => o.pageIndex == pageIndex).toList();
    final signs = _signs.where((s) => s.pageIndex == pageIndex).toList();
    _PlacedDocObject? selectedImage;
    for (final entry in objects) {
      if (entry.object.id == _selectedObjectId &&
          entry.object.type == DocumentObjectType.image) {
        selectedImage = entry;
      }
    }
    PdfFillSignItem? selectedSign;
    for (final sign in signs) {
      if (sign.id == _selectedSignId) selectedSign = sign;
    }
    final controlCenterX = selectedImage != null
        ? selectedImage.object.x + selectedImage.object.width / 2
        : selectedSign?.center.dx ?? 0;
    final controlTop = selectedImage != null
        ? selectedImage.object.y * pageRect.height - 47
        : selectedSign == null
        ? 0.0
        : (selectedSign.center.dy - selectedSign.height / 2) * pageRect.height -
              47;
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
                signs: signs,
                selectedSignId: _selectedSignId,
                liveAnnotations: _liveAnnotations,
                repaintListenable: _overlayRepaint,
              ),
            ),
          ),
          for (final entry in objects)
            if (entry.object.type == DocumentObjectType.image)
              Positioned(
                left: entry.object.x * pageRect.width,
                top: entry.object.y * pageRect.height,
                width: entry.object.width * pageRect.width,
                height: entry.object.height * pageRect.height,
                child: IgnorePointer(
                  child: Container(
                    decoration: entry.object.id == _selectedObjectId
                        ? BoxDecoration(
                            border: Border.all(
                              color: AppColors.selectedBlue,
                              width: 1.5,
                            ),
                          )
                        : null,
                    child: Image.file(
                      File(entry.object.imagePath!),
                      fit: BoxFit.contain,
                    ),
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
                onPointerLockChanged: (pointer, locked) {
                  if (locked) {
                    _textOriginatedPointers.add(pointer);
                    if (_textPointerIds.add(pointer)) {
                      _interaction.setObjectInteractionLocked(true);
                    }
                  } else {
                    if (_textPointerIds.remove(pointer)) {
                      _interaction.setObjectInteractionLocked(
                        _textPointerIds.isNotEmpty || _draggingSignId != null || _draggingObjectId != null,
                      );
                    }
                  }
                },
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
          if (selectedImage != null || selectedSign != null)
            Positioned(
              left: (controlCenterX * pageRect.width - 72).clamp(
                0.0,
                math.max(0, pageRect.width - 144),
              ),
              top: controlTop.clamp(0.0, math.max(0, pageRect.height - 48)),
              child: Listener(
                onPointerDown: (e) => _floatingControlPointers.add(e.pointer),
                child: Material(
                  color: AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(24),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: () => _resizeSelected(1.15),
                        icon: const Icon(Icons.add, color: Colors.white),
                      ),
                      IconButton(
                        onPressed: () => _resizeSelected(.87),
                        icon: const Icon(Icons.remove, color: Colors.white),
                      ),
                      IconButton(
                        onPressed: _deleteSelected,
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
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
                _tool = tool;
                _selectedObjectId = null;
                _selectedSignId = null;
                _draggingObjectId = null;
                _draggingSignId = null;
                _interaction.resetToNavigation();
                if (tool == _PdfEditTool.annotate) {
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
              color: _tool == tool ? AppColors.selectedBlue : Colors.white70,
              size: 23,
            ),
            const SizedBox(height: 4),
            Text(
              _toolNames[tool]!,
              maxLines: 1,
              style: TextStyle(
                color: _tool == tool ? AppColors.selectedBlue : Colors.white70,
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
        brushSize: _brushSize,
        eraserSize: _eraserSize,
        eraseMode: _eraseMode,
        canUndo: _liveAnnotations.canUndoPage(_activeAnnotationPage),
        onUndo: _undoStroke,
        canRedo: _liveAnnotations.canRedoPage(_activeAnnotationPage),
        onRedo: _redoStroke,
        onClear: _clearCurrentPageAnnotations,
        onColorChanged: (color) => setState(() {
          _color = color;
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
    final selected = _selectedTextObject;
    if (selected == null) return const SizedBox.shrink();
    final pagePts = _pagePointsFor(selected.pageIndex);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        PdfTextFormatPanel(
          object: selected.object,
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

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.mainBackground,
    body: SafeArea(
      child: Column(
        children: [
          SizedBox(
            height: 56,
            child: Row(
              children: [
                IconButton(
                  onPressed: _saving ? null : () => Navigator.pop(context),
                  icon: const Icon(
                    Icons.arrow_back_ios_new,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
                Expanded(
                  child: Text(
                    widget.fileName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (_undoHistory.isNotEmpty || _redoHistory.isNotEmpty) ...[
                  IconButton(
                    tooltip: 'Undo',
                    onPressed: _undoHistory.isEmpty || _saving
                        ? null
                        : _undoObject,
                    icon: Icon(
                      Icons.undo,
                      color: _undoHistory.isEmpty
                          ? AppColors.mainGrey
                          : Colors.white,
                      size: 20,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Redo',
                    onPressed: _redoHistory.isEmpty || _saving
                        ? null
                        : _redoObject,
                    icon: Icon(
                      Icons.redo,
                      color: _redoHistory.isEmpty
                          ? AppColors.mainGrey
                          : Colors.white,
                      size: 20,
                    ),
                  ),
                ],
                TextButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Done'),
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
                    backgroundColor: AppColors.mainBackground,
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
        color: AppColors.cardBackground,
        padding: const EdgeInsets.fromLTRB(4, 5, 4, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_tool == _PdfEditTool.annotate || _selectedTextObject != null)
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
    required this.signs,
    required this.selectedSignId,
    required this.liveAnnotations,
    required Listenable repaintListenable,
  }) : super(repaint: repaintListenable);

  final Rect rect;
  final int pageIndex;
  final List<PdfFillSignItem> signs;
  final String? selectedSignId;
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
    for (final item in signs) {
      final box = Rect.fromCenter(
        center: Offset(
          rect.left + item.center.dx * rect.width,
          rect.top + item.center.dy * rect.height,
        ),
        width: item.width * rect.width,
        height: item.height * rect.height,
      );
      final p = Paint()
        ..color = item.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(
          1.5,
          math.min(box.width, box.height) * item.strokeWidth,
        )
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      for (final points in item.paths) {
        if (points.isEmpty) continue;
        final path = Path()
          ..moveTo(
            box.left + points.first.dx * box.width,
            box.top + points.first.dy * box.height,
          );
        for (final point in points.skip(1)) {
          path.lineTo(
            box.left + point.dx * box.width,
            box.top + point.dy * box.height,
          );
        }
        canvas.drawPath(path, p);
      }
      if (item.id == selectedSignId) {
        canvas.drawRect(
          box.inflate(4),
          Paint()
            ..color = AppColors.selectedBlue
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
      }
    }
  }

  @override
  bool? hitTest(Offset position) => false;

  @override
  bool shouldRepaint(covariant _PdfEditPainter oldDelegate) =>
      oldDelegate.rect != rect ||
      oldDelegate.pageIndex != pageIndex ||
      oldDelegate.signs != signs ||
      oldDelegate.liveAnnotations != liveAnnotations ||
      oldDelegate.selectedSignId != selectedSignId;
}
