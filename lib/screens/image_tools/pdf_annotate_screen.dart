import 'dart:io';
import 'package:material_symbols_icons/symbols.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:masterdocumentreader/models/pdf_ink_stroke.dart';
import 'package:masterdocumentreader/screens/image_tools/pdf_success_screen.dart';
import 'package:masterdocumentreader/services/pdf_annotation_service.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';

class PdfAnnotateScreen extends StatefulWidget {
  const PdfAnnotateScreen({
    super.key,
    required this.filePath,
    required this.fileName,
  });

  final String filePath;
  final String fileName;

  @override
  State<PdfAnnotateScreen> createState() => _PdfAnnotateScreenState();
}

class _PdfAnnotateScreenState extends State<PdfAnnotateScreen> {
  static const _palette = <Color>[
    Color(0xFFE53935),
    Color(0xFF2196F3),
    Color(0xFF4CAF50),
    Color(0xFFFFD600),
    Color(0xFF111111),
  ];

  final PdfViewerController _viewerController = PdfViewerController();
  final ValueNotifier<int> _annotationRevision = ValueNotifier<int>(0);
  final Map<int, _PageAnnotationHistory> _history = {};
  final Set<int> _activePointers = {};
  final List<Offset> _activePoints = [];
  Color _brushColor = const Color(0xFFE53935);
  double _brushSize = 3.0;
  double _eraserSize = 20.0;
  bool _eraseMode = false;
  bool _drawingEnabled = false;
  bool _saving = false;
  int? _activePageIndex;
  List<PdfInkStroke>? _eraserBefore;
  int? _lastPageNumber;
  int _currentPageIndex = 0;

  bool get _hasAnnotations =>
      _history.values.any((history) => history.strokes.isNotEmpty);

  @override
  void initState() {
    super.initState();
    _viewerController.addListener(_onViewerChanged);
  }

  void _onViewerChanged() {
    final pageNumber = _viewerController.pageNumber;
    if (pageNumber != null && pageNumber != _lastPageNumber && mounted) {
      _lastPageNumber = pageNumber;
      _currentPageIndex = pageNumber - 1;
      setState(() {});
    }
  }

  @override
  void dispose() {
    _viewerController.removeListener(_onViewerChanged);
    for (final history in _history.values) {
      history.dispose();
    }
    _annotationRevision.dispose();
    super.dispose();
  }

  void _onViewerReady(PdfDocument document, PdfViewerController controller) {
    for (final history in _history.values) {
      history.dispose();
    }
    _history
      ..clear()
      ..addEntries(
        List.generate(
          document.pages.length,
          (index) => MapEntry(index, _PageAnnotationHistory()),
        ),
      );
    _currentPageIndex = (controller.pageNumber ?? 1) - 1;
    _lastPageNumber = _currentPageIndex + 1;
    if (mounted) setState(() {});
  }

  Offset? _pagePoint(Offset globalPosition) {
    if (!_viewerController.isReady) return null;
    final documentPosition = _viewerController.globalToDocument(globalPosition);
    if (documentPosition == null) return null;
    final pageRects = _viewerController.layout.pageLayouts;
    for (var i = 0; i < pageRects.length; i++) {
      final rect = pageRects[i];
      if (!rect.contains(documentPosition)) continue;
      final point = Offset(
        ((documentPosition.dx - rect.left) / rect.width).clamp(0.0, 1.0),
        ((documentPosition.dy - rect.top) / rect.height).clamp(0.0, 1.0),
      );
      _activePageIndex = i;
      return point;
    }
    return null;
  }

  void _handlePointerDown(PointerDownEvent event) {
    _activePointers.add(event.pointer);
    if (!_drawingEnabled || !_viewerController.isReady) return;
    if (_activePointers.length > 1) {
      _activePoints.clear();
      _eraserBefore = null;
      _activePageIndex = null;
      _annotationRevision.value++;
      return;
    }
    final point = _pagePoint(event.position);
    if (point == null || _activePageIndex == null) return;
    if (_eraseMode) {
      _eraserBefore = List<PdfInkStroke>.from(
        _history[_activePageIndex]!.strokes,
      );
      _eraseAt(_activePageIndex!, point);
    } else {
      _activePoints
        ..clear()
        ..add(point);
      _annotationRevision.value++;
    }
  }

  void _handlePointerMove(PointerMoveEvent event) {
    if (!_activePointers.contains(event.pointer) || !_drawingEnabled) return;
    if (_activePointers.length > 1) return;
    final strokePageIndex = _activePageIndex;
    final point = _pagePoint(event.position);
    final pageIndex = _activePageIndex;
    if (point == null || pageIndex == null || pageIndex != strokePageIndex) {
      _activePageIndex = strokePageIndex;
      return;
    }
    if (_eraseMode) {
      _eraseAt(pageIndex, point);
    } else if (_activePoints.isNotEmpty) {
      final previous = _activePoints.last;
      if ((point - previous).distance > .00035) {
        _activePoints.add(point);
        _annotationRevision.value++;
      }
    }
  }

  void _handlePointerUp(PointerEvent event) {
    if (!_activePointers.remove(event.pointer)) return;
    final pageIndex = _activePageIndex;
    if (_activePointers.isEmpty && pageIndex != null) {
      final history = _history[pageIndex];
      if (history != null) {
        if (_eraseMode) {
          final before = _eraserBefore;
          if (before != null && !_sameStrokes(before, history.strokes)) {
            history.record(before);
          }
        } else if (_activePoints.isNotEmpty) {
          final before = List<PdfInkStroke>.from(history.strokes);
          history.strokes.add(
            PdfInkStroke(
              points: List<Offset>.unmodifiable(_activePoints),
              color: _brushColor,
              width: _brushSize,
            ),
          );
          history.record(before);
        }
      }
      _activePoints.clear();
      _eraserBefore = null;
      _activePageIndex = null;
      _annotationRevision.value++;
      if (history != null) setState(() {});
    }
  }

  void _eraseAt(int pageIndex, Offset point) {
    final history = _history[pageIndex];
    if (history == null || history.strokes.isEmpty) return;
    final page = _viewerController.document.pages[pageIndex];
    final beforeCount = history.strokes.length;
    history.strokes.removeWhere((stroke) {
      final tolerance = _eraserSize + stroke.width / 2;
      Offset toPagePoints(Offset normalized) =>
          Offset(normalized.dx * page.width, normalized.dy * page.height);
      final eraserPoint = toPagePoints(point);
      for (var i = 0; i < stroke.points.length; i++) {
        if ((toPagePoints(stroke.points[i]) - eraserPoint).distance <=
            tolerance) {
          return true;
        }
        if (i > 0 &&
            _distanceToSegment(
                  eraserPoint,
                  toPagePoints(stroke.points[i - 1]),
                  toPagePoints(stroke.points[i]),
                ) <=
                tolerance) {
          return true;
        }
      }
      return false;
    });
    if (history.strokes.length != beforeCount) _annotationRevision.value++;
  }

  double _distanceToSegment(Offset point, Offset a, Offset b) {
    final delta = b - a;
    final lengthSquared = delta.dx * delta.dx + delta.dy * delta.dy;
    if (lengthSquared == 0) return (point - a).distance;
    final projection =
        (((point.dx - a.dx) * delta.dx + (point.dy - a.dy) * delta.dy) /
                lengthSquared)
            .clamp(0.0, 1.0);
    return (point - (a + delta * projection)).distance;
  }

  bool _sameStrokes(List<PdfInkStroke> a, List<PdfInkStroke> b) =>
      a.length == b.length &&
      List.generate(
        a.length,
        (index) => identical(a[index], b[index]),
      ).every((same) => same);

  void _undo() {
    final index = _activePageIndex ?? _currentPageIndex;
    final history = _history[index];
    if (history == null || history.undo.isEmpty) return;
    history.undoLast();
    _annotationRevision.value++;
    setState(() {});
  }

  void _redo() {
    final index = _activePageIndex ?? _currentPageIndex;
    final history = _history[index];
    if (history == null || history.redo.isEmpty) return;
    history.redoLast();
    _annotationRevision.value++;
    setState(() {});
  }

  List<List<PdfInkStroke>> _strokesForExport() => [
    for (var i = 0; i < _history.length; i++)
      List<PdfInkStroke>.unmodifiable(_history[i]!.strokes),
  ];

  Future<void> _save() async {
    if (_saving || !_hasAnnotations) return;
    setState(() => _saving = true);
    try {
      final output = await PdfAnnotationService.saveAnnotatedCopy(
        sourcePath: widget.filePath,
        pageStrokes: _strokesForExport(),
      );
      if (!mounted) return;
      await Navigator.of(context).pushReplacement<void, void>(
        MaterialPageRoute<void>(
          builder: (_) => PdfSuccessScreen(
            filePath: output,
            fileName: p.basename(output),
            conversionNotice: 'PDF annotated successfully.',
          ),
        ),
      );
    } on FormatException catch (error) {
      _showError(error.message);
    } on FileSystemException catch (error) {
      _showError(error.message);
    } on PlatformException catch (error) {
      _showError(
        error.code == 'FILE_EXISTS'
            ? 'A file with that name already exists.'
            : error.message ?? 'Could not save the annotated PDF.',
      );
    } catch (error) {
      debugPrint('PDF annotation save failed: $error');
      _showError(
        'Could not save the annotated PDF. The original was not changed.',
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _pickCustomColor() async {
    var selected = HSVColor.fromColor(_brushColor);
    void updateSaturation(
      Offset position,
      Size size,
      StateSetter setDialogState,
    ) {
      final saturation = (position.dx / size.width).clamp(0.0, 1.0);
      final value = (1 - position.dy / size.height).clamp(0.0, 1.0);
      setDialogState(() {
        selected = selected.withSaturation(saturation).withValue(value);
      });
    }

    final result = await showDialog<Color>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppColors.cardBackground,
          title: const Text(
            'Custom color',
            style: TextStyle(color: Colors.white),
          ),
          content: SizedBox(
            width: 300,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 180,
                  width: double.infinity,
                  child: LayoutBuilder(
                    builder: (context, constraints) => GestureDetector(
                      onPanDown: (details) => updateSaturation(
                        details.localPosition,
                        constraints.biggest,
                        setDialogState,
                      ),
                      onPanUpdate: (details) => updateSaturation(
                        details.localPosition,
                        constraints.biggest,
                        setDialogState,
                      ),
                      child: CustomPaint(
                        painter: _SaturationValuePainter(selected.hue),
                        child: Align(
                          alignment: Alignment(
                            selected.saturation * 2 - 1,
                            1 - selected.value * 2,
                          ),
                          child: Container(
                            width: 18,
                            height: 18,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Slider(
                  value: selected.hue,
                  max: 360,
                  activeColor: AppColors.selectedBlue,
                  onChanged: (hue) => setDialogState(() {
                    selected = selected.withHue(hue);
                  }),
                ),
                Container(
                  height: 32,
                  decoration: BoxDecoration(
                    color: selected.toColor(),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, selected.toColor()),
              child: const Text('Select'),
            ),
          ],
        ),
      ),
    );
    if (result == null || !mounted) return;
    setState(() {
      _brushColor = result;
      _eraseMode = false;
      _drawingEnabled = true;
    });
  }

  void _paintPageStrokes(Canvas canvas, Rect rect, PdfPage page) {
    final history = _history[page.pageNumber - 1];
    if (history == null) return;
    final strokes = List<PdfInkStroke>.of(history.strokes);
    if (_activePageIndex == page.pageNumber - 1 &&
        _activePoints.isNotEmpty &&
        !_eraseMode) {
      strokes.add(
        PdfInkStroke(
          points: List<Offset>.of(_activePoints),
          color: _brushColor,
          width: _brushSize,
        ),
      );
    }
    final scaleX = rect.width / page.width;
    final localRect = Rect.fromLTWH(0, 0, rect.width, rect.height);
    for (final stroke in strokes) {
      if (stroke.points.isEmpty) continue;
      final paint = Paint()
        ..color = stroke.color
        ..strokeWidth = stroke.width * scaleX
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke
        ..isAntiAlias = true;
      final path = Path();
      final first = stroke.points.first;
      path.moveTo(
        localRect.left + first.dx * rect.width,
        localRect.top + first.dy * rect.height,
      );
      for (final point in stroke.points.skip(1)) {
        path.lineTo(
          localRect.left + point.dx * rect.width,
          localRect.top + point.dy * rect.height,
        );
      }
      if (stroke.points.length == 1) {
        canvas.drawCircle(
          Offset(
            localRect.left + first.dx * rect.width,
            localRect.top + first.dy * rect.height,
          ),
          paint.strokeWidth / 2,
          Paint()
            ..color = stroke.color
            ..isAntiAlias = true,
        );
      } else {
        canvas.drawPath(path, paint);
      }
    }
  }

  Widget _buildColorButton(Color color) {
    final selected = !_eraseMode && _brushColor == color;
    return GestureDetector(
      onTap: () => setState(() {
        _brushColor = color;
        _eraseMode = false;
        _drawingEnabled = true;
      }),
      child: Container(
        width: 34,
        height: 34,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? AppColors.selectedBlue : Colors.transparent,
            width: 2,
          ),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white24),
          ),
          child: selected
              ? const Icon(Icons.check, color: Colors.white, size: 17)
              : null,
        ),
      ),
    );
  }

  Widget _buildToolbar() {
    final history = _history[_currentPageIndex];
    final activeSize = _eraseMode ? _eraserSize : _brushSize;
    return Container(
      color: AppColors.cardBackground,
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: 'Undo',
                  onPressed: history == null || history.undo.isEmpty
                      ? null
                      : _undo,
                  icon: const Icon(Icons.undo),
                ),
                IconButton(
                  tooltip: 'Redo',
                  onPressed: history == null || history.redo.isEmpty
                      ? null
                      : _redo,
                  icon: const Icon(Icons.redo),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final color in _palette)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            child: _buildColorButton(color),
                          ),
                        IconButton(
                          tooltip: 'Custom color',
                          onPressed: _pickCustomColor,
                          icon: Icon(Icons.colorize, color: _brushColor),
                        ),
                      ],
                    ),
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: _eraseMode ? 'Eraser active' : 'Eraser',
                  onPressed: () => setState(() {
                    _eraseMode = !_eraseMode;
                    _drawingEnabled = true;
                  }),
                  style: IconButton.styleFrom(
                    backgroundColor: _eraseMode
                        ? AppColors.selectedBlue
                        : AppColors.mainBackground,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Symbols.ink_eraser),
                ),
                IconButton.filledTonal(
                  tooltip: _drawingEnabled
                      ? 'Navigate PDF'
                      : 'Draw annotations',
                  onPressed: () => setState(() {
                    _drawingEnabled = !_drawingEnabled;
                    if (_drawingEnabled) _eraseMode = false;
                  }),
                  style: IconButton.styleFrom(
                    backgroundColor: _drawingEnabled
                        ? AppColors.selectedBlue
                        : AppColors.mainBackground,
                    foregroundColor: Colors.white,
                  ),
                  icon: Icon(_drawingEnabled ? Icons.draw : Icons.pan_tool_alt),
                ),
              ],
            ),
            Row(
              children: [
                Icon(
                  _eraseMode ? Icons.auto_fix_normal : Icons.brush,
                  color: AppColors.mainGrey,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  _eraseMode
                      ? 'Eraser ${_eraserSize.toStringAsFixed(0)}'
                      : 'Brush ${_brushSize.toStringAsFixed(1)}',
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                ),
                Expanded(
                  child: Slider(
                    value: activeSize,
                    min: _eraseMode ? 6 : 1,
                    max: _eraseMode ? 64 : 16,
                    activeColor: AppColors.selectedBlue,
                    onChanged: (value) => setState(() {
                      if (_eraseMode) {
                        _eraserSize = value;
                      } else {
                        _brushSize = value;
                      }
                    }),
                  ),
                ),
                Text(
                  _eraseMode ? '64' : '16',
                  style: const TextStyle(
                    color: AppColors.mainGrey,
                    fontSize: 12,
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
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: const SystemUiOverlayStyle(
      statusBarColor: AppColors.cardBackground,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.mainBackground,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
    child: Scaffold(
      backgroundColor: AppColors.mainBackground,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 56,
              child: Row(
                children: [
                  IconButton(
                    onPressed: _saving
                        ? null
                        : () => Navigator.of(context).pop(),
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
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: !_hasAnnotations || _saving ? null : _save,
                    child: _saving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Done'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Listener(
                onPointerDown: _handlePointerDown,
                onPointerMove: _handlePointerMove,
                onPointerUp: _handlePointerUp,
                onPointerCancel: _handlePointerUp,
                child: PdfViewer.file(
                  widget.filePath,
                  controller: _viewerController,
                  params: PdfViewerParams(
                    backgroundColor: AppColors.mainBackground,
                    scrollPhysics: _drawingEnabled
                        ? const NeverScrollableScrollPhysics()
                        : const BouncingScrollPhysics(),
                    scrollPhysicsScale: const BouncingScrollPhysics(),
                    scaleEnabled: true,
                    panAxis: PanAxis.free,
                    onViewerReady: _onViewerReady,
                    pageOverlaysBuilder: (context, pageRect, page) => [
                      CustomPaint(
                        painter: _PageStrokePainter(
                          page: page,
                          pageRect: pageRect,
                          paintStrokes: _paintPageStrokes,
                          revision: _annotationRevision,
                        ),
                        child: const SizedBox.expand(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildToolbar(),
    ),
  );
}

class _PageAnnotationHistory {
  final List<PdfInkStroke> strokes = [];
  final List<List<PdfInkStroke>> undo = [];
  final List<List<PdfInkStroke>> redo = [];

  void record(List<PdfInkStroke> before) {
    undo.add(List<PdfInkStroke>.unmodifiable(before));
    if (undo.length > 100) undo.removeAt(0);
    redo.clear();
  }

  void undoLast() {
    redo.add(List<PdfInkStroke>.unmodifiable(strokes));
    strokes
      ..clear()
      ..addAll(undo.removeLast());
  }

  void redoLast() {
    undo.add(List<PdfInkStroke>.unmodifiable(strokes));
    strokes
      ..clear()
      ..addAll(redo.removeLast());
  }

  void dispose() {
    strokes.clear();
    undo.clear();
    redo.clear();
  }
}

class _PageStrokePainter extends CustomPainter {
  const _PageStrokePainter({
    required this.page,
    required this.pageRect,
    required this.paintStrokes,
    required this.revision,
  }) : super(repaint: revision);

  final PdfPage page;
  final Rect pageRect;
  final void Function(Canvas canvas, Rect rect, PdfPage page) paintStrokes;
  final Listenable revision;

  @override
  void paint(Canvas canvas, Size size) => paintStrokes(canvas, pageRect, page);

  @override
  bool shouldRepaint(covariant _PageStrokePainter oldDelegate) =>
      oldDelegate.page != page || oldDelegate.pageRect != pageRect;
}

class _SaturationValuePainter extends CustomPainter {
  const _SaturationValuePainter(this.hue);
  final double hue;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()..color = HSVColor.fromAHSV(1, hue, 1, 1).toColor(),
    );
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          colors: [Colors.white, Colors.transparent],
        ).createShader(rect),
    );
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.transparent, Colors.black],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant _SaturationValuePainter oldDelegate) =>
      oldDelegate.hue != hue;
}
