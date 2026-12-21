import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/pdf_fill_sign_item.dart';
import '../services/create_pdf_image_layout.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'shared_text_editor_controls.dart';

/// Shared visual styling and hit-target constants for object selection handles.
class SharedObjectHandleStyle {
  SharedObjectHandleStyle._();

  static const double hitSize = 36.0;
  static const double visualSize = 22.0;
  static const double handlePad = hitSize / 2;

  static Widget circleVisual({double size = visualSize, bool shadow = true}) =>
      Container(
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
}

/// Shared Size slider row used by images, annotation shapes/symbols, and text.
class PdfSizeSliderRow extends StatelessWidget {
  const PdfSizeSliderRow({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = CreatePdfImageLayout.sliderMin,
    this.max = CreatePdfImageLayout.sliderMax,
    this.onChangeStart,
    this.onChangeEnd,
    this.trailing,
  });

  final double value;
  final ValueChanged<double> onChanged;
  final double min;
  final double max;
  final VoidCallback? onChangeStart;
  final VoidCallback? onChangeEnd;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final safeValue = value.clamp(min, max).toDouble();
    final muted = AppTheme.textMutedOf(context);
    return Row(
      children: [
        Text('Size', style: TextStyle(color: muted, fontSize: 12)),
        Expanded(
          child: Slider(
            min: min,
            max: max,
            value: safeValue,
            activeColor: AppColors.selectedBlue,
            onChangeStart: onChangeStart == null
                ? null
                : (_) => onChangeStart!(),
            onChanged: onChanged,
            onChangeEnd: onChangeEnd == null ? null : (_) => onChangeEnd!(),
          ),
        ),
        Text(
          safeValue.toStringAsFixed(0),
          style: TextStyle(color: muted, fontSize: 12),
        ),
        ?trailing,
      ],
    );
  }
}

/// Shared bottom panel combining object action buttons and the Size slider.
class SharedObjectBottomControls extends StatelessWidget {
  const SharedObjectBottomControls({
    super.key,
    required this.sliderValue,
    required this.onSliderChanged,
    this.onSliderChangeStart,
    this.onSliderChangeEnd,
    this.onRotate,
    this.onDuplicate,
    required this.onDelete,
  });

  final double sliderValue;
  final ValueChanged<double> onSliderChanged;
  final VoidCallback? onSliderChangeStart;
  final VoidCallback? onSliderChangeEnd;
  final VoidCallback? onRotate;
  final VoidCallback? onDuplicate;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      PdfTextObjectActionsBar(
        onRotate: onRotate,
        onDuplicate: onDuplicate,
        onDelete: onDelete,
      ),
      Container(
        padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
        color: AppTheme.cardOf(context),
        child: PdfSizeSliderRow(
          value: sliderValue,
          onChangeStart: onSliderChangeStart,
          onChanged: onSliderChanged,
          onChangeEnd: onSliderChangeEnd,
        ),
      ),
    ],
  );
}

/// Renders Fill & Sign vector shapes/symbols inside their normalized box.
class PdfFillSignShapePainter extends CustomPainter {
  const PdfFillSignShapePainter(this.item);

  final PdfFillSignItem item;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = item.color
      ..strokeWidth = math.max(1.5, size.width * item.strokeWidth)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    if (item.tool == PdfFillSignTool.circle) {
      final inset = paint.strokeWidth / 2;
      final rect = Rect.fromLTWH(
        inset,
        inset,
        math.max(2.0, size.width - inset * 2),
        math.max(2.0, size.height - inset * 2),
      );
      canvas.drawOval(rect, paint);
      return;
    }

    for (final path in item.paths) {
      if (path.isEmpty) continue;
      final drawPath = Path()
        ..moveTo(path.first.dx * size.width, path.first.dy * size.height);
      for (final point in path.skip(1)) {
        drawPath.lineTo(point.dx * size.width, point.dy * size.height);
      }
      canvas.drawPath(drawPath, paint);
    }
  }

  @override
  bool shouldRepaint(covariant PdfFillSignShapePainter oldDelegate) =>
      oldDelegate.item != item;
}

/// Shared selection, move, and 4-corner proportional resize overlay for box objects
/// (images, signatures, circles, squares, rectangles, checkmarks, crosses).
class SharedBoxObjectOverlay extends StatefulWidget {
  const SharedBoxObjectOverlay({
    super.key,
    required this.rect,
    required this.aspectRatio,
    required this.pageSize,
    required this.selected,
    required this.child,
    required this.onTap,
    required this.onUpdateRect,
    this.handleKeyPrefix = 'obj',
    this.handleKeyBuilder,
    this.listenerKey,
    this.lockAspectRatio = true,
    this.viewScale = 1.0,
    this.ignorePointer = false,
    this.onPointerLockChanged,
    this.onTransformStart,
    this.onTransformEnd,
  });

  /// Normalized bounding rect `(x, y, width, height)` in `0..1` page space.
  final Rect rect;
  final double aspectRatio;
  final Size pageSize;
  final bool selected;
  final Widget child;
  final VoidCallback onTap;
  final ValueChanged<Rect> onUpdateRect;
  final String handleKeyPrefix;
  final String Function(String corner)? handleKeyBuilder;
  final Key? listenerKey;
  final bool lockAspectRatio;
  final double viewScale;
  final bool ignorePointer;
  final void Function(int pointer, bool locked)? onPointerLockChanged;
  final VoidCallback? onTransformStart;
  final VoidCallback? onTransformEnd;

  @override
  State<SharedBoxObjectOverlay> createState() => _SharedBoxObjectOverlayState();
}

class _SharedBoxObjectOverlayState extends State<SharedBoxObjectOverlay> {
  Offset? _dragStartGlobal;
  Rect? _dragStartRect;
  Rect? _interactionRect;

  void _beginTransform(Offset globalPosition) {
    widget.onTransformStart?.call();
    _dragStartGlobal = globalPosition;
    _dragStartRect = widget.rect;
    _interactionRect = widget.rect;
  }

  void _endTransform() {
    final had = _dragStartGlobal != null || _dragStartRect != null;
    _dragStartGlobal = null;
    _dragStartRect = null;
    if (mounted) setState(() => _interactionRect = null);
    if (had) widget.onTransformEnd?.call();
  }

  @override
  Widget build(BuildContext context) {
    final pageSize = widget.pageSize;
    final rect = _interactionRect ?? widget.rect;
    final width = pageSize.width * rect.width;
    final height = pageSize.height * rect.height;
    final safeViewScale = widget.viewScale > 0 && widget.viewScale.isFinite
        ? widget.viewScale
        : 1.0;
    final pad = widget.selected ? SharedObjectHandleStyle.handlePad : 0.0;

    return Positioned(
      left: pageSize.width * rect.left - pad,
      top: pageSize.height * rect.top - pad,
      width: width + pad * 2,
      height: height + pad * 2,
      child: IgnorePointer(
        ignoring: widget.ignorePointer,
        child: RepaintBoundary(
          child: Listener(
            key: widget.listenerKey,
            onPointerDown: (e) =>
                widget.onPointerLockChanged?.call(e.pointer, true),
            onPointerUp: (e) =>
                widget.onPointerLockChanged?.call(e.pointer, false),
            onPointerCancel: (e) =>
                widget.onPointerLockChanged?.call(e.pointer, false),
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
                    onTap: widget.onTap,
                    onPanStart: (details) =>
                        _beginTransform(details.globalPosition),
                    onPanUpdate: (details) {
                      final start = _dragStartRect ?? widget.rect;
                      final origin = _dragStartGlobal ?? details.globalPosition;
                      final delta =
                          (details.globalPosition - origin) / safeViewScale;
                      final updatedRect = CreatePdfImageLayout.moveRect(
                        start: start,
                        delta: delta,
                        pageSize: pageSize,
                      );
                      setState(() => _interactionRect = updatedRect);
                      widget.onUpdateRect(updatedRect);
                    },
                    onPanEnd: (_) => _endTransform(),
                    onPanCancel: _endTransform,
                    child: DecoratedBox(
                      decoration: widget.selected
                          ? BoxDecoration(
                              border: Border.all(
                                color: AppColors.selectedBlue,
                                width: 1.5,
                              ),
                            )
                          : const BoxDecoration(),
                      child: SizedBox.expand(child: widget.child),
                    ),
                  ),
                ),
                if (widget.selected) ...[
                  _cornerHandle(
                    fromLeft: true,
                    fromTop: true,
                    safeViewScale: safeViewScale,
                  ),
                  _cornerHandle(
                    fromLeft: false,
                    fromTop: true,
                    safeViewScale: safeViewScale,
                  ),
                  _cornerHandle(
                    fromLeft: true,
                    fromTop: false,
                    safeViewScale: safeViewScale,
                  ),
                  _cornerHandle(
                    fromLeft: false,
                    fromTop: false,
                    safeViewScale: safeViewScale,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _cornerHandle({
    required bool fromLeft,
    required bool fromTop,
    required double safeViewScale,
  }) {
    final suffix = '${fromTop ? 't' : 'b'}${fromLeft ? 'l' : 'r'}';
    final keyString = widget.handleKeyBuilder != null
        ? widget.handleKeyBuilder!(suffix)
        : '${widget.handleKeyPrefix}-handle-$suffix';
    return Positioned(
      key: ValueKey(keyString),
      left: fromLeft ? 0 : null,
      right: fromLeft ? null : 0,
      top: fromTop ? 0 : null,
      bottom: fromTop ? null : 0,
      child: Listener(
        onPointerDown: (e) =>
            widget.onPointerLockChanged?.call(e.pointer, true),
        onPointerUp: (e) => widget.onPointerLockChanged?.call(e.pointer, false),
        onPointerCancel: (e) =>
            widget.onPointerLockChanged?.call(e.pointer, false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onPanStart: (details) => _beginTransform(details.globalPosition),
          onPanUpdate: (details) {
            final start = _dragStartRect ?? widget.rect;
            final origin = _dragStartGlobal ?? details.globalPosition;
            final delta = (details.globalPosition - origin) / safeViewScale;
            final updatedRect = CreatePdfImageLayout.resizeRectFromCorner(
              start: start,
              aspectRatio: widget.aspectRatio,
              delta: delta,
              pageSize: widget.pageSize,
              fromLeft: fromLeft,
              fromTop: fromTop,
              lockAspectRatio: widget.lockAspectRatio,
            );
            setState(() => _interactionRect = updatedRect);
            widget.onUpdateRect(updatedRect);
          },
          onPanEnd: (_) => _endTransform(),
          onPanCancel: _endTransform,
          child: SizedBox(
            width: SharedObjectHandleStyle.hitSize,
            height: SharedObjectHandleStyle.hitSize,
            child: Center(child: SharedObjectHandleStyle.circleVisual()),
          ),
        ),
      ),
    );
  }
}

/// Shared selection, move, and 2-endpoint resize overlay for line objects.
class SharedLineObjectOverlay extends StatefulWidget {
  const SharedLineObjectOverlay({
    super.key,
    required this.lineStart,
    required this.lineEnd,
    required this.color,
    required this.strokeWidthPx,
    required this.pageSize,
    required this.selected,
    required this.onTap,
    required this.onUpdateEndpoints,
    this.handleKeyPrefix = 'line',
    this.listenerKey,
    this.viewScale = 1.0,
    this.ignorePointer = false,
    this.onPointerLockChanged,
    this.onTransformStart,
    this.onTransformEnd,
  });

  /// Normalized line endpoints in `0..1` page space.
  final Offset lineStart;
  final Offset lineEnd;
  final Color color;
  final double strokeWidthPx;
  final Size pageSize;
  final bool selected;
  final VoidCallback onTap;
  final void Function(Offset start, Offset end) onUpdateEndpoints;
  final String handleKeyPrefix;
  final Key? listenerKey;
  final double viewScale;
  final bool ignorePointer;
  final void Function(int pointer, bool locked)? onPointerLockChanged;
  final VoidCallback? onTransformStart;
  final VoidCallback? onTransformEnd;

  @override
  State<SharedLineObjectOverlay> createState() =>
      _SharedLineObjectOverlayState();
}

class _SharedLineObjectOverlayState extends State<SharedLineObjectOverlay> {
  Offset? _dragStartGlobal;
  Offset? _startAnchor;
  Offset? _endAnchor;

  void _beginTransform(Offset globalPosition) {
    widget.onTransformStart?.call();
    _dragStartGlobal = globalPosition;
    _startAnchor = widget.lineStart;
    _endAnchor = widget.lineEnd;
  }

  void _endTransform() {
    final had = _dragStartGlobal != null;
    _dragStartGlobal = null;
    _startAnchor = null;
    _endAnchor = null;
    if (had) widget.onTransformEnd?.call();
  }

  @override
  Widget build(BuildContext context) {
    final pageSize = widget.pageSize;
    final p1 = Offset(
      widget.lineStart.dx * pageSize.width,
      widget.lineStart.dy * pageSize.height,
    );
    final p2 = Offset(
      widget.lineEnd.dx * pageSize.width,
      widget.lineEnd.dy * pageSize.height,
    );
    final safeViewScale = widget.viewScale > 0 && widget.viewScale.isFinite
        ? widget.viewScale
        : 1.0;

    final pad = SharedObjectHandleStyle.handlePad;
    final minX = math.min(p1.dx, p2.dx) - pad;
    final minY = math.min(p1.dy, p2.dy) - pad;
    final maxX = math.max(p1.dx, p2.dx) + pad;
    final maxY = math.max(p1.dy, p2.dy) + pad;
    final boxW = math.max(SharedObjectHandleStyle.hitSize, maxX - minX);
    final boxH = math.max(SharedObjectHandleStyle.hitSize, maxY - minY);
    final localP1 = Offset(p1.dx - minX, p1.dy - minY);
    final localP2 = Offset(p2.dx - minX, p2.dy - minY);

    return Positioned(
      left: minX,
      top: minY,
      width: boxW,
      height: boxH,
      child: IgnorePointer(
        ignoring: widget.ignorePointer,
        child: RepaintBoundary(
          child: Listener(
            key: widget.listenerKey,
            onPointerDown: (e) =>
                widget.onPointerLockChanged?.call(e.pointer, true),
            onPointerUp: (e) =>
                widget.onPointerLockChanged?.call(e.pointer, false),
            onPointerCancel: (e) =>
                widget.onPointerLockChanged?.call(e.pointer, false),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onTap: widget.onTap,
                    onPanStart: (details) =>
                        _beginTransform(details.globalPosition),
                    onPanUpdate: (details) {
                      final a = _startAnchor ?? widget.lineStart;
                      final b = _endAnchor ?? widget.lineEnd;
                      final origin = _dragStartGlobal ?? details.globalPosition;
                      final delta =
                          (details.globalPosition - origin) / safeViewScale;
                      final moved = CreatePdfImageLayout.moveLine(
                        start: a,
                        end: b,
                        delta: delta,
                        pageSize: pageSize,
                      );
                      widget.onUpdateEndpoints(moved.start, moved.end);
                    },
                    onPanEnd: (_) => _endTransform(),
                    onPanCancel: _endTransform,
                    child: CustomPaint(
                      painter: _LineSegmentPainter(
                        p1: localP1,
                        p2: localP2,
                        color: widget.color,
                        strokeWidth: widget.strokeWidthPx,
                        selected: widget.selected,
                      ),
                    ),
                  ),
                ),
                if (widget.selected) ...[
                  _endpointHandle(
                    keySuffix: 'start',
                    localPoint: localP1,
                    isEnd: false,
                    safeViewScale: safeViewScale,
                  ),
                  _endpointHandle(
                    keySuffix: 'end',
                    localPoint: localP2,
                    isEnd: true,
                    safeViewScale: safeViewScale,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _endpointHandle({
    required String keySuffix,
    required Offset localPoint,
    required bool isEnd,
    required double safeViewScale,
  }) {
    final halfHit = SharedObjectHandleStyle.hitSize / 2;
    return Positioned(
      key: ValueKey('${widget.handleKeyPrefix}-handle-$keySuffix'),
      left: localPoint.dx - halfHit,
      top: localPoint.dy - halfHit,
      child: Listener(
        onPointerDown: (e) =>
            widget.onPointerLockChanged?.call(e.pointer, true),
        onPointerUp: (e) => widget.onPointerLockChanged?.call(e.pointer, false),
        onPointerCancel: (e) =>
            widget.onPointerLockChanged?.call(e.pointer, false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onPanStart: (details) => _beginTransform(details.globalPosition),
          onPanUpdate: (details) {
            final a = _startAnchor ?? widget.lineStart;
            final b = _endAnchor ?? widget.lineEnd;
            final origin = _dragStartGlobal ?? details.globalPosition;
            final delta = (details.globalPosition - origin) / safeViewScale;
            final updated = CreatePdfImageLayout.moveLineEndpoint(
              start: a,
              end: b,
              isEnd: isEnd,
              delta: delta,
              pageSize: widget.pageSize,
            );
            widget.onUpdateEndpoints(updated.start, updated.end);
          },
          onPanEnd: (_) => _endTransform(),
          onPanCancel: _endTransform,
          child: SizedBox(
            width: SharedObjectHandleStyle.hitSize,
            height: SharedObjectHandleStyle.hitSize,
            child: Center(child: SharedObjectHandleStyle.circleVisual()),
          ),
        ),
      ),
    );
  }
}

class _LineSegmentPainter extends CustomPainter {
  const _LineSegmentPainter({
    required this.p1,
    required this.p2,
    required this.color,
    required this.strokeWidth,
    required this.selected,
  });

  final Offset p1;
  final Offset p2;
  final Color color;
  final double strokeWidth;
  final bool selected;

  @override
  void paint(Canvas canvas, Size size) {
    if (selected) {
      final halo = Paint()
        ..color = AppColors.selectedBlue.withValues(alpha: 0.28)
        ..strokeWidth = strokeWidth + 6
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      canvas.drawLine(p1, p2, halo);
    }
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(p1, p2, paint);
  }

  @override
  bool shouldRepaint(covariant _LineSegmentPainter oldDelegate) =>
      oldDelegate.p1 != p1 ||
      oldDelegate.p2 != p2 ||
      oldDelegate.color != color ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.selected != selected;
}
