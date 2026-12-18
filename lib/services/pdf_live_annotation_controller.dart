import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:masterdocumentreader/models/pdf_ink_stroke.dart';
import 'package:masterdocumentreader/services/pdf_annotation_drawing.dart';

/// Shared live freehand stroke, eraser, and per-page undo/redo controller.
///
/// Updates to the active stroke notify [CustomPainter] listeners immediately
/// during pointer movement without waiting for pointer-up or full widget rebuilds.
class PdfLiveAnnotationController extends ChangeNotifier {
  final Map<int, List<PdfInkStroke>> _strokes = <int, List<PdfInkStroke>>{};
  final Map<int, List<List<PdfInkStroke>>> _undo =
      <int, List<List<PdfInkStroke>>>{};
  final Map<int, List<List<PdfInkStroke>>> _redo =
      <int, List<List<PdfInkStroke>>>{};

  int? _activePageIndex;
  final List<Offset> _activePoints = <Offset>[];
  Color _activeColor = Colors.black;
  double _activeWidth = 0.03;
  bool _activeIsErase = false;
  List<PdfInkStroke>? _eraserBefore;
  Offset? _lastErasePoint;
  int? _lastEditedPageIndex;

  int? get activePageIndex => _activePageIndex;
  bool get hasActiveInteraction => _activePageIndex != null;
  bool get isErasing => _activeIsErase;
  Offset? get lastErasePoint => _lastErasePoint;
  int? get lastEditedPageIndex => _lastEditedPageIndex;

  bool get hasAnyStrokes =>
      _strokes.values.any((pageStrokes) => pageStrokes.isNotEmpty);
  bool get hasUndoHistory => _undo.values.any((pageHistory) => pageHistory.isNotEmpty);

  void initializePages(int pageCount) {
    _strokes.clear();
    _undo.clear();
    _redo.clear();
    for (var i = 0; i < pageCount; i++) {
      _strokes[i] = <PdfInkStroke>[];
      _undo[i] = <List<PdfInkStroke>>[];
      _redo[i] = <List<PdfInkStroke>>[];
    }
    _clearActiveState();
    _lastEditedPageIndex = null;
    notifyListeners();
  }

  List<PdfInkStroke> strokesForPage(int pageIndex) =>
      List<PdfInkStroke>.unmodifiable(
        _strokes[pageIndex] ?? const <PdfInkStroke>[],
      );

  bool canUndoPage(int pageIndex) => _undo[pageIndex]?.isNotEmpty ?? false;
  bool canRedoPage(int pageIndex) => _redo[pageIndex]?.isNotEmpty ?? false;

  void beginStroke(
    int pageIndex,
    Offset normalizedPoint, {
    required Color color,
    required double width,
  }) {
    _activePageIndex = pageIndex;
    _activeIsErase = false;
    _activeColor = color;
    _activeWidth = width;
    _eraserBefore = null;
    _lastErasePoint = null;
    _activePoints
      ..clear()
      ..add(normalizedPoint);
    notifyListeners();
  }

  void appendStrokePoint(
    Offset normalizedPoint, {
    double minDistance = 0.00025,
  }) {
    if (_activePageIndex == null || _activeIsErase || _activePoints.isEmpty) {
      return;
    }
    if ((normalizedPoint - _activePoints.last).distance > minDistance) {
      _activePoints.add(normalizedPoint);
      notifyListeners();
    }
  }

  void beginErase(int pageIndex, Offset normalizedPoint) {
    _activePageIndex = pageIndex;
    _activeIsErase = true;
    _activePoints.clear();
    _eraserBefore = List<PdfInkStroke>.from(
      _strokes[pageIndex] ?? const <PdfInkStroke>[],
    );
    _lastErasePoint = normalizedPoint;
  }

  void updateLastErasePoint(Offset normalizedPoint) {
    _lastErasePoint = normalizedPoint;
  }

  bool eraseWhere(int pageIndex, bool Function(PdfInkStroke stroke) predicate) {
    final pageStrokes = _strokes[pageIndex];
    if (pageStrokes == null || pageStrokes.isEmpty) return false;
    final beforeCount = pageStrokes.length;
    pageStrokes.removeWhere(predicate);
    if (pageStrokes.length == beforeCount) return false;
    notifyListeners();
    return true;
  }

  /// Erases only the parts of strokes covered by a circular eraser, splitting
  /// strokes where the eraser passes through them so the remaining ink stays.
  bool eraseAt(
    int pageIndex,
    Offset normalizedPoint, {
    required Size pageSize,
    required double eraserRadius,
    required double Function(PdfInkStroke stroke, Size pageSize)
    strokeWidthForSize,
  }) {
    final pageStrokes = _strokes[pageIndex];
    if (pageStrokes == null || pageStrokes.isEmpty) return false;

    var changed = false;
    final updated = <PdfInkStroke>[];
    for (final stroke in pageStrokes) {
      final remaining = PdfAnnotationDrawing.eraseStroke(
        stroke: stroke,
        center: normalizedPoint,
        eraserRadius: eraserRadius,
        strokeWidth: strokeWidthForSize(stroke, pageSize),
        pageSize: pageSize,
      );
      if (remaining == null) {
        updated.add(stroke);
      } else {
        updated.addAll(remaining);
        changed = true;
      }
    }
    if (!changed) return false;

    _strokes[pageIndex] = updated;
    notifyListeners();
    return true;
  }

  /// Finalizes an in-progress draw or erase gesture and commits it to per-page
  /// history. Returns true if the document strokes changed.
  bool commitActive() {
    final pageIndex = _activePageIndex;
    if (pageIndex == null) return false;

    var changed = false;
    if (_activeIsErase) {
      final before = _eraserBefore;
      final current = _strokes[pageIndex] ?? const <PdfInkStroke>[];
      if (before != null && !_sameStrokeList(before, current)) {
        _pushUndo(pageIndex, before);
        _lastEditedPageIndex = pageIndex;
        changed = true;
      }
    } else if (_activePoints.isNotEmpty) {
      final list = _strokes.putIfAbsent(pageIndex, () => <PdfInkStroke>[]);
      _pushUndo(pageIndex, List<PdfInkStroke>.from(list));
      list.add(
        PdfInkStroke(
          points: List<Offset>.unmodifiable(_activePoints),
          color: _activeColor,
          width: _activeWidth,
        ),
      );
      _lastEditedPageIndex = pageIndex;
      changed = true;
    }

    _clearActiveState();
    notifyListeners();
    return changed;
  }

  /// Extracts and clears the in-progress stroke without mutating internal page
  /// history (used when the host screen manages a unified document undo stack).
  ({int pageIndex, PdfInkStroke stroke})? takeActiveStroke() {
    final pageIndex = _activePageIndex;
    if (pageIndex == null || _activeIsErase || _activePoints.isEmpty) {
      _clearActiveState();
      notifyListeners();
      return null;
    }
    final stroke = PdfInkStroke(
      points: List<Offset>.unmodifiable(_activePoints),
      color: _activeColor,
      width: _activeWidth,
    );
    _lastEditedPageIndex = pageIndex;
    _clearActiveState();
    notifyListeners();
    return (pageIndex: pageIndex, stroke: stroke);
  }

  /// Safely cancels an interrupted stroke/erase without corrupting history.
  void cancelActive() {
    final pageIndex = _activePageIndex;
    if (pageIndex == null) return;
    if (_activeIsErase && _eraserBefore != null) {
      _strokes[pageIndex] = List<PdfInkStroke>.from(_eraserBefore!);
    }
    _clearActiveState();
    notifyListeners();
  }

  bool undoPage(int pageIndex) {
    final stack = _undo[pageIndex];
    if (stack == null || stack.isEmpty) return false;
    final current = _strokes.putIfAbsent(pageIndex, () => <PdfInkStroke>[]);
    _redo
        .putIfAbsent(pageIndex, () => <List<PdfInkStroke>>[])
        .add(List<PdfInkStroke>.unmodifiable(current));
    _strokes[pageIndex] = List<PdfInkStroke>.from(stack.removeLast());
    _lastEditedPageIndex = pageIndex;
    notifyListeners();
    return true;
  }

  bool redoPage(int pageIndex) {
    final stack = _redo[pageIndex];
    if (stack == null || stack.isEmpty) return false;
    final current = _strokes.putIfAbsent(pageIndex, () => <PdfInkStroke>[]);
    _undo
        .putIfAbsent(pageIndex, () => <List<PdfInkStroke>>[])
        .add(List<PdfInkStroke>.unmodifiable(current));
    _strokes[pageIndex] = List<PdfInkStroke>.from(stack.removeLast());
    _lastEditedPageIndex = pageIndex;
    notifyListeners();
    return true;
  }

  bool clearPage(int pageIndex) {
    final current = _strokes[pageIndex];
    if (current == null || current.isEmpty) return false;
    _pushUndo(pageIndex, List<PdfInkStroke>.from(current));
    current.clear();
    _lastEditedPageIndex = pageIndex;
    notifyListeners();
    return true;
  }

  /// Returns all strokes to render for [pageIndex], including any live active
  /// stroke currently being drawn.
  List<PdfInkStroke> buildPaintStrokes(
    int pageIndex, {
    List<PdfInkStroke>? externalCommittedStrokes,
  }) {
    final committed =
        externalCommittedStrokes ?? _strokes[pageIndex] ?? const [];
    final hasActive =
        _activePageIndex == pageIndex &&
        !_activeIsErase &&
        _activePoints.isNotEmpty;
    if (!hasActive) return committed;
    return <PdfInkStroke>[
      ...committed,
      PdfInkStroke(
        points: _activePoints,
        color: _activeColor,
        width: _activeWidth,
      ),
    ];
  }

  void bumpRevision() => notifyListeners();

  void _clearActiveState() {
    _activePageIndex = null;
    _activePoints.clear();
    _activeIsErase = false;
    _eraserBefore = null;
    _lastErasePoint = null;
  }

  void _pushUndo(int pageIndex, List<PdfInkStroke> before) {
    final stack = _undo.putIfAbsent(pageIndex, () => <List<PdfInkStroke>>[]);
    stack.add(List<PdfInkStroke>.unmodifiable(before));
    if (stack.length > 100) stack.removeAt(0);
    _redo[pageIndex]?.clear();
  }

  static bool _sameStrokeList(List<PdfInkStroke> a, List<PdfInkStroke> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (!identical(a[i], b[i])) return false;
    }
    return true;
  }
}

/// Shared [CustomPainter] for rendering completed and live active freehand
/// strokes on a single PDF page.
class PdfPageInkPainter extends CustomPainter {
  PdfPageInkPainter({
    required this.controller,
    required this.pageIndex,
    required this.strokeWidthForSize,
    this.externalStrokesForPage,
  }) : super(repaint: controller);

  final PdfLiveAnnotationController controller;
  final int pageIndex;
  final double Function(PdfInkStroke stroke, Size size) strokeWidthForSize;
  final List<PdfInkStroke> Function(int pageIndex)? externalStrokesForPage;

  @override
  void paint(Canvas canvas, Size size) {
    final strokes = controller.buildPaintStrokes(
      pageIndex,
      externalCommittedStrokes: externalStrokesForPage?.call(pageIndex),
    );
    drawStrokes(canvas, size, strokes, strokeWidthForSize: strokeWidthForSize);
  }

  static void drawStrokes(
    Canvas canvas,
    Size size,
    List<PdfInkStroke> strokes, {
    required double Function(PdfInkStroke stroke, Size size) strokeWidthForSize,
  }) {
    // Ink is normalized to the page, but round caps and dots can extend past
    // the page edge when their center is placed at x/y = 0 or 1. Clip the
    // rendered marks to the page in every editor that uses this painter.
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    for (final stroke in strokes) {
      if (stroke.points.isEmpty) continue;
      final strokeWidth = math.max(1.0, strokeWidthForSize(stroke, size));
      final paint = Paint()
        ..color = stroke.color
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke
        ..isAntiAlias = true;
      final first = stroke.points.first;
      if (stroke.points.length == 1) {
        canvas.drawCircle(
          Offset(first.dx * size.width, first.dy * size.height),
          strokeWidth / 2,
          Paint()
            ..color = stroke.color
            ..isAntiAlias = true,
        );
        continue;
      }
      final path = Path()
        ..moveTo(first.dx * size.width, first.dy * size.height);
      for (final point in stroke.points.skip(1)) {
        path.lineTo(point.dx * size.width, point.dy * size.height);
      }
      canvas.drawPath(path, paint);
    }
    canvas.restore();
  }

  @override
  bool? hitTest(Offset position) => false;

  @override
  bool shouldRepaint(covariant PdfPageInkPainter oldDelegate) =>
      oldDelegate.controller != controller ||
      oldDelegate.pageIndex != pageIndex ||
      oldDelegate.externalStrokesForPage != externalStrokesForPage;
}
