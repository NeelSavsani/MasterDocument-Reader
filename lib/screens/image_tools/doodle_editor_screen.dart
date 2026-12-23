import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_symbols_icons/symbols.dart';
import 'package:flutter/material.dart';
import 'package:masterdocumentreader/l10n/l10n_extension.dart';

import 'package:masterdocumentreader/services/image_filter_service.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/theme/app_theme.dart';
import 'package:masterdocumentreader/widgets/common/app_color_picker.dart';
import 'package:masterdocumentreader/widgets/discard_changes_guard.dart';
import 'package:masterdocumentreader/widgets/anchored_banner_ad.dart';

enum _DoodleTool {
  eraser(Symbols.ink_eraser),
  brush(Icons.brush_outlined),
  line(Icons.show_chart),
  arrow(Icons.arrow_outward),
  rectangle(Icons.crop_square),
  roundedRectangle(Icons.rounded_corner),
  circle(Icons.circle_outlined),
  star(Icons.star_border),
  triangle(Icons.change_history);

  const _DoodleTool(this.icon);
  final IconData icon;

  String label(BuildContext context) => switch (this) {
    _DoodleTool.eraser => context.l10n.eraser,
    _DoodleTool.brush => context.l10n.brushTool,
    _DoodleTool.line => context.l10n.lineTool,
    _DoodleTool.arrow => context.l10n.arrowTool,
    _DoodleTool.rectangle => context.l10n.rectangleTool,
    _DoodleTool.roundedRectangle => context.l10n.roundedRectangleTool,
    _DoodleTool.circle => context.l10n.circleTool,
    _DoodleTool.star => context.l10n.starTool,
    _DoodleTool.triangle => context.l10n.triangleTool,
  };
}

class _DoodleAction {
  const _DoodleAction({
    required this.tool,
    required this.points,
    required this.color,
    required this.width,
  });

  final _DoodleTool tool;
  final List<Offset> points;
  final Color color;
  // Brush width as a fraction of image width, shared by preview and export.
  final double width;

  _DoodleAction withPoints(List<Offset> value) =>
      _DoodleAction(tool: tool, points: value, color: color, width: width);
}

class DoodleEditorScreen extends StatefulWidget {
  const DoodleEditorScreen({
    super.key,
    required this.imageBytes,
    required this.imageSize,
  });

  final Uint8List imageBytes;
  final Size imageSize;

  @override
  State<DoodleEditorScreen> createState() => _DoodleEditorScreenState();
}

class _DoodleEditorScreenState extends State<DoodleEditorScreen> {
  static const _palette = <Color>[
    Colors.white,
    Colors.black,
    Color(0xFFE53935),
    Color(0xFFFF9800),
    Color(0xFF4CAF50),
    Color(0xFF2196F3),
    Color(0xFFFFB49A),
    Color(0xFF9E9E9E),
  ];

  final List<_DoodleAction> _actions = <_DoodleAction>[];
  final List<_DoodleAction> _redo = <_DoodleAction>[];
  _DoodleTool _tool = _DoodleTool.brush;
  bool _hasSelectedBottomTool = false;
  Color _color = Colors.white;
  bool _hasSelectedColor = false;
  double _brushSize = 5;
  bool _comparing = false;
  bool _saving = false;
  Rect _imageRect = Rect.zero;

  Offset _normalizedPoint(Offset local) {
    if (_imageRect.isEmpty) return Offset.zero;
    return Offset(
      (local.dx / _imageRect.width).clamp(0.0, 1.0),
      (local.dy / _imageRect.height).clamp(0.0, 1.0),
    );
  }

  void _startAction(DragDownDetails details) {
    if (_imageRect.isEmpty) return;
    final point = _normalizedPoint(details.localPosition);
    final action = _DoodleAction(
      tool: _tool,
      points: <Offset>[point, point],
      color: _color,
      width: _brushSize / _imageRect.width,
    );
    setState(() {
      _redo.clear();
      _actions.add(action);
    });
  }

  void _updateAction(DragUpdateDetails details) {
    if (_actions.isEmpty) return;
    final point = _normalizedPoint(details.localPosition);
    final current = _actions.last;
    setState(() {
      if (current.tool == _DoodleTool.brush ||
          current.tool == _DoodleTool.eraser) {
        _actions[_actions.length - 1] = current.withPoints(<Offset>[
          ...current.points,
          point,
        ]);
      } else {
        _actions[_actions.length - 1] = current.withPoints(<Offset>[
          current.points.first,
          point,
        ]);
      }
    });
  }

  void _undo() {
    if (_actions.isEmpty) return;
    setState(() => _redo.add(_actions.removeLast()));
  }

  void _redoAction() {
    if (_redo.isEmpty) return;
    setState(() => _actions.add(_redo.removeLast()));
  }

  Future<void> _chooseCustomColor() async {
    final picked = await showAppColorPicker(context, initialColor: _color);
    if (picked != null && mounted) {
      setState(() {
        _color = picked;
        _hasSelectedColor = true;
      });
    }
  }

  Future<void> _finish() async {
    if (_saving) return;
    setState(() => _saving = true);
    ui.Picture? picture;
    ui.Image? overlay;
    try {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      final bounds = Rect.fromLTWH(
        0,
        0,
        widget.imageSize.width,
        widget.imageSize.height,
      );
      canvas.saveLayer(bounds, Paint());
      _DoodlePainter.drawActions(canvas, widget.imageSize, _actions);
      canvas.restore();
      picture = recorder.endRecording();
      overlay = await picture.toImage(
        widget.imageSize.width.ceil(),
        widget.imageSize.height.ceil(),
      );
      final overlayData = await overlay.toByteData(
        format: ui.ImageByteFormat.png,
      );
      if (overlayData == null) {
        throw const FormatException('Could not encode doodles.');
      }
      final output = await ImageFilterService.compositeOverlay(
        widget.imageBytes,
        Uint8List.fromList(
          overlayData.buffer.asUint8List(
            overlayData.offsetInBytes,
            overlayData.lengthInBytes,
          ),
        ),
      );
      if (mounted) Navigator.of(context).pop(output);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.couldNotExportDoodle)),
      );
    } finally {
      overlay?.dispose();
      picture?.dispose();
    }
  }

  @override
  Widget build(BuildContext context) => DiscardChangesGuard(
    hasChanges: _actions.isNotEmpty,
    isBusy: _saving,
    child: Scaffold(
      backgroundColor: AppTheme.backgroundOf(context),
      bottomNavigationBar: const BottomAdBar(),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            _buildHeader(),
            Expanded(child: _buildCanvas()),
            _buildHistoryAndSize(),
            if (_tool != _DoodleTool.eraser) _buildPalette(),
            _buildTools(),
          ],
        ),
      ),
    ),
  );

  Widget _buildHeader() => Container(
    color: AppTheme.cardOf(context),
    child: SafeArea(
      bottom: false,
      child: SizedBox(
        height: 56,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            children: [
              IconButton(
                tooltip: context.l10n.back,
                onPressed: _saving
                    ? null
                    : () => Navigator.of(context).maybePop(),
                icon: Icon(
                  Icons.arrow_back_ios_new,
                  color: AppTheme.textPrimaryOf(context),
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: SizedBox(
                  width: 60,
                  height: 34,
                  child: Tooltip(
                    message: context.l10n.done,
                    child: FilledButton(
                      onPressed: _saving ? null : _finish,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.selectedBlue,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: _saving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.check, size: 24),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _buildCanvas() => LayoutBuilder(
    builder: (context, constraints) {
      final scale = math.min(
        constraints.maxWidth / widget.imageSize.width,
        constraints.maxHeight / widget.imageSize.height,
      );
      final width = widget.imageSize.width * scale;
      final height = widget.imageSize.height * scale;
      _imageRect = Rect.fromLTWH(
        (constraints.maxWidth - width) / 2,
        (constraints.maxHeight - height) / 2,
        width,
        height,
      );
      return Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fromRect(
            rect: _imageRect,
            child: Image.memory(widget.imageBytes, fit: BoxFit.fill),
          ),
          if (!_comparing)
            Positioned.fromRect(
              rect: _imageRect,
              child: ClipRect(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onPanDown: _startAction,
                  onPanUpdate: _updateAction,
                  child: SizedBox.expand(
                    child: CustomPaint(
                      painter: _DoodlePainter(List.of(_actions)),
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );

  Widget _buildHistoryAndSize() => Padding(
    padding: const EdgeInsets.fromLTRB(18, 8, 18, 4),
    child: Row(
      children: [
        IconButton(
          tooltip: context.l10n.undo,
          onPressed: _actions.isEmpty ? null : _undo,
          icon: Icon(
            Icons.undo,
            color: _actions.isEmpty
                ? AppColors.mainGrey
                : AppTheme.textPrimaryOf(context),
          ),
        ),
        IconButton(
          tooltip: context.l10n.redo,
          onPressed: _redo.isEmpty ? null : _redoAction,
          icon: Icon(
            Icons.redo,
            color: _redo.isEmpty
                ? AppColors.mainGrey
                : AppTheme.textPrimaryOf(context),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          context.l10n.sizeLabel,
          style: TextStyle(
            color: AppTheme.textPrimaryOf(context),
            fontSize: 13,
          ),
        ),
        Expanded(
          child: Slider(
            value: _brushSize,
            min: 1,
            max: 32,
            activeColor: AppColors.selectedBlue,
            onChanged: (value) => setState(() => _brushSize = value),
          ),
        ),
      ],
    ),
  );

  Widget _buildPalette() => SizedBox(
    height: 54,
    child: ListView(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      scrollDirection: Axis.horizontal,
      children: [
        for (final color in _palette)
          GestureDetector(
            onTap: () => setState(() {
              _color = color;
              _hasSelectedColor = true;
            }),
            child: Container(
              width: 34,
              height: 34,
              margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: _hasSelectedColor && _color == color
                      ? AppColors.selectedBlue
                      : AppTheme.borderOf(context),
                  width: _hasSelectedColor && _color == color ? 3 : 1,
                ),
              ),
              child: _hasSelectedColor && _color == color
                  ? Icon(
                      Icons.check,
                      size: 20,
                      color: color.computeLuminance() > 0.5
                          ? Colors.black
                          : Colors.white,
                    )
                  : null,
            ),
          ),
        AppColorPickerButton(
          onTap: _chooseCustomColor,
          tooltip: context.l10n.chooseColor,
          isCustomSelected:
              _hasSelectedColor &&
              !_palette.any((c) => c.toARGB32() == _color.toARGB32()),
        ),
      ],
    ),
  );

  Widget _buildTools() => Container(
    height: 76,
    color: AppTheme.cardOf(context),
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      itemCount: _DoodleTool.values.length,
      separatorBuilder: (_, _) => const SizedBox(width: 4),
      itemBuilder: (context, index) {
        final tool = _DoodleTool.values[index];
        final selected = _hasSelectedBottomTool && tool == _tool;
        return InkWell(
          onTap: () => setState(() {
            _tool = tool;
            _hasSelectedBottomTool = true;
          }),
          borderRadius: BorderRadius.circular(8),
          child: Container(
            width: 76,
            padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 2),
            decoration: BoxDecoration(
              color: selected
                  ? AppColors.selectedBlue.withValues(alpha: 0.18)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  tool.icon,
                  size: 23,
                  color: selected
                      ? AppColors.selectedBlue
                      : AppTheme.textPrimaryOf(context),
                ),
                const SizedBox(height: 3),
                Text(
                  tool.label(context),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: selected
                        ? AppColors.selectedBlue
                        : AppTheme.textPrimaryOf(context),
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

class _DoodlePainter extends CustomPainter {
  const _DoodlePainter(this.actions);

  final List<_DoodleAction> actions;

  @override
  void paint(Canvas canvas, Size size) => drawActions(canvas, size, actions);

  static void drawActions(
    Canvas canvas,
    Size size,
    List<_DoodleAction> actions,
  ) {
    final bounds = Offset.zero & size;
    // Isolate transparent strokes so BlendMode.clear erases annotations only.
    canvas.saveLayer(bounds, Paint());
    canvas.clipRect(bounds);
    for (final action in actions) {
      if (action.points.isEmpty) continue;
      final points = action.points
          .map((point) => Offset(point.dx * size.width, point.dy * size.height))
          .toList(growable: false);
      final paint = Paint()
        ..color = action.color
        ..strokeWidth = action.width * size.width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke
        ..blendMode = action.tool == _DoodleTool.eraser
            ? BlendMode.clear
            : BlendMode.srcOver;
      _paintAction(canvas, action.tool, points, paint);
    }
    canvas.restore();
  }

  static void _paintAction(
    Canvas canvas,
    _DoodleTool tool,
    List<Offset> points,
    Paint paint,
  ) {
    final start = points.first;
    final end = points.last;
    switch (tool) {
      case _DoodleTool.brush:
      case _DoodleTool.eraser:
        if (points.every((point) => point == start)) {
          final dotPaint = Paint()
            ..color = paint.color
            ..style = PaintingStyle.fill
            ..blendMode = paint.blendMode;
          canvas.drawCircle(start, paint.strokeWidth / 2, dotPaint);
        } else {
          final path = Path()..moveTo(start.dx, start.dy);
          for (final point in points.skip(1)) {
            path.lineTo(point.dx, point.dy);
          }
          canvas.drawPath(path, paint);
        }
        break;
      case _DoodleTool.line:
        canvas.drawLine(start, end, paint);
        break;
      case _DoodleTool.arrow:
        canvas.drawLine(start, end, paint);
        final angle = math.atan2(end.dy - start.dy, end.dx - start.dx);
        final headLength = math.max(10.0, paint.strokeWidth * 4);
        final left = Offset(
          end.dx - headLength * math.cos(angle - math.pi / 6),
          end.dy - headLength * math.sin(angle - math.pi / 6),
        );
        final right = Offset(
          end.dx - headLength * math.cos(angle + math.pi / 6),
          end.dy - headLength * math.sin(angle + math.pi / 6),
        );
        canvas.drawLine(end, left, paint);
        canvas.drawLine(end, right, paint);
        break;
      case _DoodleTool.rectangle:
        canvas.drawRect(Rect.fromPoints(start, end), paint);
        break;
      case _DoodleTool.roundedRectangle:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromPoints(start, end),
            Radius.circular(paint.strokeWidth * 1.5),
          ),
          paint,
        );
        break;
      case _DoodleTool.circle:
        canvas.drawOval(Rect.fromPoints(start, end), paint);
        break;
      case _DoodleTool.star:
        canvas.drawPath(_regularPolygon(start, end, 10, star: true), paint);
        break;
      case _DoodleTool.triangle:
        canvas.drawPath(_regularPolygon(start, end, 3), paint);
        break;
    }
  }

  static Path _regularPolygon(
    Offset start,
    Offset end,
    int count, {
    bool star = false,
  }) {
    final rect = Rect.fromPoints(start, end);
    final center = rect.center;
    final radiusX = rect.width / 2;
    final radiusY = rect.height / 2;
    final vertices = star ? count * 2 : count;
    final path = Path();
    for (var i = 0; i < vertices; i++) {
      final radius = star && i.isOdd ? 0.42 : 1.0;
      final angle = -math.pi / 2 + (2 * math.pi * i / vertices);
      final point = Offset(
        center.dx + math.cos(angle) * radiusX * radius,
        center.dy + math.sin(angle) * radiusY * radius,
      );
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    return path..close();
  }

  @override
  bool shouldRepaint(covariant _DoodlePainter oldDelegate) =>
      !identical(actions, oldDelegate.actions);
}
