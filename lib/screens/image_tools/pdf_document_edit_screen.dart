import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:masterdocumentreader/models/pdf_fill_sign_item.dart';
import 'package:masterdocumentreader/models/pdf_ink_stroke.dart';
import 'package:masterdocumentreader/models/pdf_text_image_item.dart';
import 'package:masterdocumentreader/screens/image_tools/pdf_fill_sign_screen.dart'
    show PdfSignatureDialog, PdfSignatureResult, pdfDateVectorPaths;
import 'package:masterdocumentreader/screens/image_tools/pdf_success_screen.dart';
import 'package:masterdocumentreader/screens/image_tools/text_editor_screen.dart'
    show ImageEditorTextInputDialog;
import 'package:masterdocumentreader/services/image_gallery_service.dart';
import 'package:masterdocumentreader/services/pdf_annotation_drawing.dart';
import 'package:masterdocumentreader/services/pdf_annotation_service.dart';
import 'package:masterdocumentreader/services/pdf_interaction_controller.dart';
import 'package:masterdocumentreader/services/pdf_live_annotation_controller.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/widgets/pdf_annotation_controls.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';

enum _PdfEditTool { text, image, annotate, fillSign }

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
  final List<PdfTextImageItem> _objects = [];
  final List<PdfFillSignItem> _signs = [];
  final Map<int, Rect> _pageRects = {};
  final Set<int> _activePointers = {};
  final Set<int> _floatingControlPointers = {};
  final Map<int, Offset> _tapDownPositions = {};
  bool _multiTouchTapCancelled = false;
  _PdfEditTool _tool = _PdfEditTool.text;
  PdfFillSignTool? _pendingSign;
  String? _pendingText;
  String? _pendingImagePath;
  List<List<Offset>>? _pendingSignature;
  String? _selectedObjectId;
  String? _selectedSignId;
  String? _draggingId;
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

  Future<void> _addText() async {
    final text = await showDialog<String>(
      context: context,
      builder: (_) => const ImageEditorTextInputDialog(initial: ''),
    );
    if (!mounted || text == null || text.trim().isEmpty) return;
    setState(() {
      _tool = _PdfEditTool.text;
      _pendingText = text.trim();
      _selectedObjectId = null;
      _selectedSignId = null;
    });
    _hint('Tap anywhere to add text');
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
    if (_floatingControlPointers.contains(event.pointer)) return;

    if (_activePointers.length > 1) {
      // A second finger belongs to the PDF viewer's pinch gesture. Cancel an
      // in-progress one-finger mark so the pinch cannot leave a stray stroke.
      _multiTouchTapCancelled = true;
      _liveAnnotations.cancelActive();
      if (_draggingId != null) {
        _draggingId = null;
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

    if (_pendingText != null ||
        _pendingImagePath != null ||
        _pendingSign != null) {
      return;
    }

    for (final sign in _signs.reversed) {
      if (sign.pageIndex == tap.page &&
          (tap.point.dx - sign.center.dx).abs() <= sign.width / 2 &&
          (tap.point.dy - sign.center.dy).abs() <= sign.height / 2) {
        _interaction.setObjectInteractionLocked(true);
        setState(() {
          _selectedSignId = sign.id;
          _selectedObjectId = null;
          _draggingId = sign.id;
          _dragOffset = tap.point - sign.center;
        });
        return;
      }
    }
    for (final object in _objects.reversed) {
      if (object.pageIndex == tap.page &&
          tap.point.dx >= object.x &&
          tap.point.dx <= object.x + object.width &&
          tap.point.dy >= object.y &&
          tap.point.dy <= object.y + object.height) {
        _interaction.setObjectInteractionLocked(true);
        setState(() {
          _selectedObjectId = object.id;
          _selectedSignId = null;
          _draggingId = object.id;
          _dragOffset =
              tap.point -
              Offset(object.x + object.width / 2, object.y + object.height / 2);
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
      final id = 'edit_${_id++}';
      setState(() {
        _objects.add(
          PdfTextImageItem(
            id: id,
            pageIndex: tap.page,
            isImage: true,
            x: (tap.point.dx - width / 2).clamp(0.0, 1 - width),
            y: (tap.point.dy - height / 2).clamp(0.0, 1 - height),
            width: width,
            height: height,
            imagePath: file.path,
            color: Colors.white,
          ),
        );
        _pendingImagePath = null;
        _selectedObjectId = id;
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
    final date = tool == PdfFillSignTool.date ? DateTime.now() : null;
    final text = date == null
        ? null
        : '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    final paths = switch (tool) {
      PdfFillSignTool.signature => _pendingSignature ?? const <List<Offset>>[],
      PdfFillSignTool.date => pdfDateVectorPaths(text!),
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
    };
    final width = tool == PdfFillSignTool.signature
        ? .27
        : tool == PdfFillSignTool.date
        ? .27
        : .13;
    final page = _viewer.document.pages[tap.page];
    final height = tool == PdfFillSignTool.signature
        ? width * page.width / page.height / _pendingSignatureAspect
        : tool == PdfFillSignTool.date
        ? .045
        : .075;
    final id = 'sign_${_id++}';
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
          text: text,
        ),
      );
      _pendingSign = null;
      _pendingSignature = null;
      _selectedSignId = id;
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
    final id = _draggingId;
    if (id == null) return;
    final tap = _pageAt(event.position);
    if (tap == null) return;
    final oi = _objects.indexWhere((item) => item.id == id);
    if (oi >= 0 && _objects[oi].pageIndex == tap.page) {
      final old = _objects[oi];
      setState(
        () => _objects[oi] = old.copyWith(
          x: (tap.point.dx - _dragOffset.dx - old.width / 2).clamp(
            0.0,
            1 - old.width,
          ),
          y: (tap.point.dy - _dragOffset.dy - old.height / 2).clamp(
            0.0,
            1 - old.height,
          ),
        ),
      );
      _revision.value++;
      return;
    }
    final si = _signs.indexWhere((item) => item.id == id);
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
    _activePointers.remove(event.pointer);
    final wasDragging = _draggingId != null;
    if (_activePointers.isEmpty) {
      _draggingId = null;
      _interaction.setObjectInteractionLocked(false);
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
        !_multiTouchTapCancelled &&
        _activePointers.isEmpty &&
        !wasDragging &&
        downPosition != null &&
        (event.position - downPosition).distance < 18.0;
    if (_activePointers.isEmpty) _multiTouchTapCancelled = false;

    if (isCleanTap) {
      final tap = _pageAt(event.position);
      if (tap != null && _pendingText != null) {
        final id = 'edit_${_id++}';
        setState(() {
          _objects.add(
            PdfTextImageItem(
              id: id,
              pageIndex: tap.page,
              isImage: false,
              x: tap.point.dx,
              y: tap.point.dy,
              width: .42,
              height: .09,
              text: _pendingText!,
              color: Colors.black,
            ),
          );
          _pendingText = null;
          _selectedObjectId = id;
        });
        _revision.value++;
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        return;
      }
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
    _activePointers.remove(event.pointer);
    _liveAnnotations.cancelActive();
    if (_activePointers.isEmpty) {
      _multiTouchTapCancelled = false;
      if (_draggingId != null) {
        _draggingId = null;
        _interaction.setObjectInteractionLocked(false);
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
    final oi = _objects.indexWhere((item) => item.id == _selectedObjectId);
    if (oi >= 0) {
      setState(
        () => _objects[oi] = _objects[oi].copyWith(
          width: (_objects[oi].width * factor).clamp(.04, .8),
          height: (_objects[oi].height * factor).clamp(.025, .7),
        ),
      );
      return;
    }
    final si = _signs.indexWhere((item) => item.id == _selectedSignId);
    if (si >= 0) {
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
    setState(() {
      _objects.removeWhere((item) => item.id == _selectedObjectId);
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
    for (final item in _objects.where((item) => !item.isImage)) {
      if (!item.underline && !item.strikethrough) continue;
      final color = item.color.withValues(alpha: item.opacity);
      final yOffsets = <double>[
        if (item.underline) .88,
        if (item.strikethrough) .52,
      ];
      for (final yOffset in yOffsets) {
        result[item.pageIndex].add(
          PdfInkStroke(
            points: [
              Offset(item.x, item.y + item.height * yOffset),
              Offset(item.x + item.width, item.y + item.height * yOffset),
            ],
            color: color,
            width: math.max(
              1,
              _viewer.document.pages[item.pageIndex].width * .0015,
            ),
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
      for (final item in _objects) {
        if (item.isImage) {
          images[item.pageIndex].add({
            'path': item.imagePath!,
            'x': item.x,
            'y': item.y,
            'width': item.width,
            'height': item.height,
          });
        } else {
          texts[item.pageIndex].add({
            'text': item.text,
            'x': item.x,
            'y': item.y,
            'width': item.width,
            'height': item.height,
            'fontSize': item.fontSize,
            'color': item.color.withValues(alpha: item.opacity).toARGB32(),
            'bold': item.bold,
            'italic': item.italic,
            'fontFamily': item.fontFamily,
            'alignment': item.alignment.name,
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
    PdfTextImageItem? selectedObject;
    for (final object in objects) {
      if (object.id == _selectedObjectId) selectedObject = object;
    }
    PdfFillSignItem? selectedSign;
    for (final sign in signs) {
      if (sign.id == _selectedSignId) selectedSign = sign;
    }
    final controlCenterX = selectedObject != null
        ? selectedObject.x + selectedObject.width / 2
        : selectedSign?.center.dx ?? 0;
    final controlTop = selectedObject != null
        ? selectedObject.y * pageRect.height - 47
        : selectedSign == null
        ? 0.0
        : (selectedSign.center.dy - selectedSign.height / 2) * pageRect.height -
              47;
    return [
      Stack(
        fit: StackFit.expand,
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
          for (final object in objects)
            Positioned(
              left: object.x * pageRect.width,
              top: object.y * pageRect.height,
              width: object.width * pageRect.width,
              height: object.height * pageRect.height,
              child: IgnorePointer(
                child: Container(
                decoration: object.id == _selectedObjectId
                    ? BoxDecoration(
                        border: Border.all(
                          color: AppColors.selectedBlue,
                          width: 1.5,
                        ),
                      )
                    : null,
                child: object.isImage
                    ? Image.file(File(object.imagePath!), fit: BoxFit.contain)
                    : Text(
                        object.text,
                        textAlign: object.alignment,
                        style: TextStyle(
                          color: object.color.withValues(alpha: object.opacity),
                          fontSize:
                              object.fontSize * pageRect.width / page.width,
                          fontWeight: object.bold
                              ? FontWeight.bold
                              : FontWeight.normal,
                          fontStyle: object.italic
                              ? FontStyle.italic
                              : FontStyle.normal,
                          fontFamily: object.fontFamily,
                          decoration: TextDecoration.combine([
                            if (object.underline) TextDecoration.underline,
                            if (object.strikethrough)
                              TextDecoration.lineThrough,
                          ]),
                        ),
                      ),
                ),
              ),
            ),
          if (selectedObject != null || selectedSign != null)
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
                _draggingId = null;
                _interaction.resetToNavigation();
                if (tool == _PdfEditTool.annotate) {
                  _pendingText = null;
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
    PdfTextImageItem? selected;
    for (final object in _objects) {
      if (object.id == _selectedObjectId && !object.isImage) selected = object;
    }
    if (selected == null) return const SizedBox.shrink();
    final selectedObject = selected;
    void update(PdfTextImageItem Function(PdfTextImageItem) transform) =>
        setState(() {
          final index = _objects.indexWhere((o) => o.id == selectedObject.id);
          if (index >= 0) _objects[index] = transform(_objects[index]);
        });
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: math.min(150, MediaQuery.sizeOf(context).height * .25),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final color in PdfAnnotationControls.palette)
                    GestureDetector(
                      onTap: () =>
                          update((item) => item.copyWith(color: color)),
                      child: Container(
                        width: 20,
                        height: 20,
                        margin: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: selectedObject.color == color
                                ? AppColors.selectedBlue
                                : Colors.white54,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                  DropdownButton<String>(
                    value: selectedObject.fontFamily,
                    dropdownColor: AppColors.cardBackground,
                    underline: const SizedBox.shrink(),
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                    items: const [
                      DropdownMenuItem(value: 'Roboto', child: Text('Roboto')),
                      DropdownMenuItem(value: 'serif', child: Text('Serif')),
                      DropdownMenuItem(value: 'monospace', child: Text('Mono')),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        update((item) => item.copyWith(fontFamily: value));
                      }
                    },
                  ),
                  IconButton(
                    onPressed: () =>
                        update((item) => item.copyWith(bold: !item.bold)),
                    icon: Icon(
                      Icons.format_bold,
                      color: selectedObject.bold
                          ? AppColors.selectedBlue
                          : Colors.white,
                    ),
                  ),
                  IconButton(
                    onPressed: () =>
                        update((item) => item.copyWith(italic: !item.italic)),
                    icon: Icon(
                      Icons.format_italic,
                      color: selectedObject.italic
                          ? AppColors.selectedBlue
                          : Colors.white,
                    ),
                  ),
                  IconButton(
                    onPressed: () => update(
                      (item) => item.copyWith(underline: !item.underline),
                    ),
                    icon: Icon(
                      Icons.format_underline,
                      color: selectedObject.underline
                          ? AppColors.selectedBlue
                          : Colors.white,
                    ),
                  ),
                  IconButton(
                    onPressed: () => update(
                      (item) =>
                          item.copyWith(strikethrough: !item.strikethrough),
                    ),
                    icon: Icon(
                      Icons.format_strikethrough,
                      color: selectedObject.strikethrough
                          ? AppColors.selectedBlue
                          : Colors.white,
                    ),
                  ),
                  IconButton(
                    onPressed: () => update(
                      (item) => item.copyWith(
                        alignment: switch (item.alignment) {
                          TextAlign.left => TextAlign.center,
                          TextAlign.center => TextAlign.right,
                          _ => TextAlign.left,
                        },
                      ),
                    ),
                    icon: Icon(
                      selectedObject.alignment == TextAlign.left
                          ? Icons.format_align_left
                          : selectedObject.alignment == TextAlign.center
                          ? Icons.format_align_center
                          : Icons.format_align_right,
                      color: Colors.white,
                    ),
                  ),
                ],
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
                    value: selectedObject.fontSize.clamp(8, 72),
                    min: 8,
                    max: 72,
                    onChanged: (value) =>
                        update((item) => item.copyWith(fontSize: value)),
                    activeColor: AppColors.selectedBlue,
                  ),
                ),
                Text(
                  '${(selectedObject.opacity * 100).round()}%',
                  style: const TextStyle(color: Colors.white70, fontSize: 11),
                ),
                SizedBox(
                  width: 72,
                  child: Slider(
                    value: selectedObject.opacity,
                    min: .1,
                    max: 1,
                    onChanged: (value) =>
                        update((item) => item.copyWith(opacity: value)),
                    activeColor: AppColors.selectedBlue,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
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
            if (_tool == _PdfEditTool.annotate ||
                (_selectedObjectId != null &&
                    _objects.any(
                      (o) => o.id == _selectedObjectId && !o.isImage,
                    )))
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
