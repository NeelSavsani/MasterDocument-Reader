import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'package:masterdocumentreader/services/image_filter_service.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/theme/app_theme.dart';

enum _DoodleTool {
  eraser('Eraser', Icons.auto_fix_normal_outlined),
  brush('Brush', Icons.brush_outlined),
  line('Line', Icons.show_chart),
  arrow('Arrow', Icons.arrow_outward),
  rectangle('Rectangle', Icons.crop_square),
  roundedRectangle('Rounded Rectangle', Icons.rounded_corner),
  circle('Circle', Icons.circle_outlined),
  star('Star', Icons.star_border),
  triangle('Triangle', Icons.change_history);

  const _DoodleTool(this.label, this.icon);
  final String label;
  final IconData icon;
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
  Color _color = Colors.white;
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

  void _startAction(DragStartDetails details) {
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
    final picked = await showDialog<Color>(
      context: context,
      builder: (_) => _CustomColorDialog(initialColor: _color),
    );
    if (picked != null) setState(() => _color = picked);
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
        const SnackBar(content: Text('Could not export the doodle.')),
      );
    } finally {
      overlay?.dispose();
      picture?.dispose();
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppTheme.backgroundOf(context),
    body: SafeArea(
      child: Column(
        children: [
          _buildHeader(),
          Expanded(child: _buildCanvas()),
          _buildHistoryAndSize(),
          _buildPalette(),
          _buildTools(),
        ],
      ),
    ),
  );

  Widget _buildHeader() => Container(
    height: 56,
    color: AppTheme.cardOf(context),
    padding: const EdgeInsets.symmetric(horizontal: 4),
    child: Row(
      children: [
        IconButton(
          tooltip: 'Back',
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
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
      ],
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
                  onPanStart: _startAction,
                  onPanUpdate: _updateAction,
                  child: SizedBox.expand(
                    child: CustomPaint(painter: _DoodlePainter(_actions)),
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
          tooltip: 'Undo',
          onPressed: _actions.isEmpty ? null : _undo,
          icon: Icon(
            Icons.undo,
            color: _actions.isEmpty
                ? AppColors.mainGrey
                : AppTheme.textPrimaryOf(context),
          ),
        ),
        IconButton(
          tooltip: 'Redo',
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
          'Size',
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
            onTap: () => setState(() => _color = color),
            child: Container(
              width: 34,
              height: 34,
              margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: _color == color
                      ? AppColors.selectedBlue
                      : AppTheme.borderOf(context),
                  width: _color == color ? 3 : 1,
                ),
              ),
            ),
          ),
        GestureDetector(
          onTap: _chooseCustomColor,
          child: Container(
            width: 34,
            height: 34,
            margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const SweepGradient(
                colors: <Color>[
                  Colors.red,
                  Colors.yellow,
                  Colors.green,
                  Colors.cyan,
                  Colors.blue,
                  Colors.purple,
                  Colors.red,
                ],
              ),
              border: Border.all(
                color: AppTheme.outlineOf(context),
                width: 2,
              ),
            ),
            child: const Icon(Icons.add, color: Colors.white, size: 20),
          ),
        ),
        Container(
          width: 30,
          height: 30,
          margin: const EdgeInsets.symmetric(horizontal: 7, vertical: 10),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _color,
            border: Border.all(color: AppTheme.borderOf(context)),
          ),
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
        final selected = tool == _tool;
        return InkWell(
          onTap: () => setState(() => _tool = tool),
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
                  tool.label,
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
        if (points.length == 1) {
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

class _CustomColorDialog extends StatefulWidget {
  const _CustomColorDialog({required this.initialColor});
  final Color initialColor;

  @override
  State<_CustomColorDialog> createState() => _CustomColorDialogState();
}

class _CustomColorDialogState extends State<_CustomColorDialog> {
  late double _hue;
  late double _saturation;
  late double _value;

  @override
  void initState() {
    super.initState();
    final hsv = HSVColor.fromColor(widget.initialColor);
    _hue = hsv.hue;
    _saturation = hsv.saturation;
    _value = hsv.value;
  }

  Color get _color => HSVColor.fromAHSV(1, _hue, _saturation, _value).toColor();

  void _pickWheel(Offset local, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final delta = local - center;
    final radius = math.min(size.width, size.height) / 2;
    setState(() {
      _hue = (math.atan2(delta.dy, delta.dx) * 180 / math.pi + 360) % 360;
      _saturation = (delta.distance / radius).clamp(0.0, 1.0);
    });
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: AppTheme.cardOf(context),
    title: Text(
      'Choose color',
      style: TextStyle(color: AppTheme.textPrimaryOf(context)),
    ),
    content: SizedBox(
      width: 280,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onPanDown: (details) =>
                _pickWheel(details.localPosition, const Size(220, 220)),
            onPanUpdate: (details) =>
                _pickWheel(details.localPosition, const Size(220, 220)),
            child: SizedBox(
              width: 220,
              height: 220,
              child: CustomPaint(painter: _ColorWheelPainter()),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: _color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Brightness',
                style: TextStyle(color: AppTheme.textPrimaryOf(context)),
              ),
              Expanded(
                child: Slider(
                  value: _value,
                  onChanged: (value) => setState(() => _value = value),
                  activeColor: AppColors.selectedBlue,
                ),
              ),
            ],
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () => Navigator.of(context).pop(_color),
        child: const Text('Use color'),
      ),
    ],
  );
}

class _ColorWheelPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = const SweepGradient(
          colors: <Color>[
            Color(0xFFFF0000),
            Color(0xFFFFFF00),
            Color(0xFF00FF00),
            Color(0xFF00FFFF),
            Color(0xFF0000FF),
            Color(0xFFFF00FF),
            Color(0xFFFF0000),
          ],
        ).createShader(rect),
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = ui.Gradient.radial(
          center,
          radius,
          const <Color>[Colors.white, Colors.white10],
          const <double>[0, 1],
        ),
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant _ColorWheelPainter oldDelegate) => false;
}
