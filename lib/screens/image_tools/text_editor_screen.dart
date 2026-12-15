import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'package:masterdocumentreader/services/image_filter_service.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';

class _ImageText {
  const _ImageText({
    required this.id,
    required this.text,
    required this.x,
    required this.y,
    required this.size,
    required this.opacity,
    required this.color,
  });

  final int id;
  final String text;
  // Center position and font size are relative to the source image.
  final double x;
  final double y;
  final double size;
  final double opacity;
  final Color color;

  _ImageText copyWith({
    String? text,
    double? x,
    double? y,
    double? size,
    double? opacity,
    Color? color,
  }) => _ImageText(
    id: id,
    text: text ?? this.text,
    x: x ?? this.x,
    y: y ?? this.y,
    size: size ?? this.size,
    opacity: opacity ?? this.opacity,
    color: color ?? this.color,
  );
}

class _TextEditSnapshot {
  const _TextEditSnapshot(this.items, this.selectedId);
  final List<_ImageText> items;
  final int? selectedId;
}

class TextEditorScreen extends StatefulWidget {
  const TextEditorScreen({
    super.key,
    required this.imageBytes,
    required this.imageSize,
  });

  final Uint8List imageBytes;
  final Size imageSize;

  @override
  State<TextEditorScreen> createState() => _TextEditorScreenState();
}

class _TextEditorScreenState extends State<TextEditorScreen> {
  static const _colors = <Color>[
    Colors.white,
    Colors.black,
    Color(0xFFE53935),
    Color(0xFFFF9800),
    Color(0xFF4CAF50),
    Color(0xFF2196F3),
    Color(0xFFFFB49A),
    Color(0xFF9E9E9E),
  ];

  final List<_ImageText> _items = <_ImageText>[];
  final List<_TextEditSnapshot> _undo = <_TextEditSnapshot>[];
  final List<_TextEditSnapshot> _redo = <_TextEditSnapshot>[];
  int _nextId = 0;
  int? _selectedId;
  bool _comparing = false;
  bool _saving = false;
  Size _canvasSize = Size.zero;

  _ImageText? get _selected {
    for (final item in _items) {
      if (item.id == _selectedId) return item;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _items.add(
      _ImageText(
        id: _nextId++,
        text: 'Tap to enter',
        x: 0.5,
        y: 0.5,
        size: 0.075,
        opacity: 1,
        color: Colors.white,
      ),
    );
    _selectedId = _items.first.id;
  }

  _TextEditSnapshot _snapshot() =>
      _TextEditSnapshot(List<_ImageText>.unmodifiable(_items), _selectedId);

  void _recordChange() {
    _undo.add(_snapshot());
    _redo.clear();
  }

  void _restore(_TextEditSnapshot snapshot) {
    setState(() {
      _items
        ..clear()
        ..addAll(snapshot.items);
      _selectedId = snapshot.selectedId;
      for (final item in _items) {
        _nextId = math.max(_nextId, item.id + 1);
      }
    });
  }

  void _undoChange() {
    if (_undo.isEmpty) return;
    _redo.add(_snapshot());
    _restore(_undo.removeLast());
  }

  void _redoChange() {
    if (_redo.isEmpty) return;
    _undo.add(_snapshot());
    _restore(_redo.removeLast());
  }

  Future<String?> _requestText({String initial = ''}) async {
    return showDialog<String>(
      context: context,
      builder: (_) => ImageEditorTextInputDialog(initial: initial),
    );
  }

  Future<void> _editItem(_ImageText item) async {
    setState(() => _selectedId = item.id);
    final text = await _requestText(initial: item.text);
    if (!mounted || text == null) return;
    _recordChange();
    setState(() {
      final index = _items.indexWhere((value) => value.id == item.id);
      if (index >= 0) _items[index] = _items[index].copyWith(text: text);
    });
  }

  Future<void> _addText() async {
    final text = await _requestText();
    if (!mounted || text == null) return;
    _recordChange();
    setState(() {
      final item = _ImageText(
        id: _nextId++,
        text: text,
        x: 0.5,
        y: 0.5,
        size: 0.075,
        opacity: 1,
        color: Colors.white,
      );
      _items.add(item);
      _selectedId = item.id;
    });
  }

  void _deleteSelected() {
    final selected = _selected;
    if (selected == null) return;
    _recordChange();
    setState(() {
      _items.removeWhere((item) => item.id == selected.id);
      _selectedId = _items.isEmpty ? null : _items.last.id;
    });
  }

  void _moveItem(_ImageText item, DragUpdateDetails details) {
    if (_canvasSize.isEmpty) return;
    final index = _items.indexWhere((value) => value.id == item.id);
    if (index < 0) return;
    final current = _items[index];
    final textPainter = TextPainter(
      text: TextSpan(
        text: current.text,
        style: TextStyle(fontSize: current.size * _canvasSize.width),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: _canvasSize.width);
    final halfWidth = math.min(
      textPainter.width / (2 * _canvasSize.width),
      0.5,
    );
    final halfHeight = math.min(
      textPainter.height / (2 * _canvasSize.height),
      0.5,
    );
    setState(() {
      _items[index] = current.copyWith(
        x: (current.x + details.delta.dx / _canvasSize.width).clamp(
          halfWidth,
          1 - halfWidth,
        ),
        y: (current.y + details.delta.dy / _canvasSize.height).clamp(
          halfHeight,
          1 - halfHeight,
        ),
      );
      _selectedId = item.id;
    });
  }

  void _updateSelected(
    _ImageText item,
    _ImageText Function(_ImageText) update,
  ) {
    final index = _items.indexWhere((value) => value.id == item.id);
    if (index < 0) return;
    setState(() => _items[index] = update(_items[index]));
  }

  Future<void> _chooseColor() async {
    final selected = _selected;
    if (selected == null) return;
    final color = await showDialog<Color>(
      context: context,
      builder: (_) => _TextColorDialog(initialColor: selected.color),
    );
    if (!mounted || color == null) return;
    _recordChange();
    _updateSelected(selected, (item) => item.copyWith(color: color));
  }

  Future<void> _finish() async {
    if (_saving) return;
    setState(() => _saving = true);
    ui.Picture? picture;
    ui.Image? overlay;
    try {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      for (final item in _items) {
        _paintText(canvas, item, widget.imageSize, preview: false);
      }
      picture = recorder.endRecording();
      overlay = await picture.toImage(
        widget.imageSize.width.ceil(),
        widget.imageSize.height.ceil(),
      );
      final data = await overlay.toByteData(format: ui.ImageByteFormat.png);
      if (data == null) throw const FormatException('Could not render text.');
      final composed = await ImageFilterService.compositeOverlay(
        widget.imageBytes,
        Uint8List.fromList(
          data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        ),
      );
      if (mounted) Navigator.of(context).pop(composed);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not export the text overlay.')),
      );
    } finally {
      overlay?.dispose();
      picture?.dispose();
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.mainBackground,
    body: SafeArea(
      child: Column(
        children: [
          _buildHeader(),
          Expanded(child: _buildImage()),
          _buildActionRow(),
          _buildOpacityControl(),
          _buildSizeControl(),
          _buildPalette(),
        ],
      ),
    ),
  );

  Widget _buildHeader() => Container(
    height: 56,
    color: AppColors.cardBackground,
    padding: const EdgeInsets.symmetric(horizontal: 4),
    child: Row(
      children: [
        IconButton(
          tooltip: 'Back',
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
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

  Widget _buildImage() => LayoutBuilder(
    builder: (context, constraints) {
      final scale = math.min(
        constraints.maxWidth / widget.imageSize.width,
        constraints.maxHeight / widget.imageSize.height,
      );
      final width = widget.imageSize.width * scale;
      final height = widget.imageSize.height * scale;
      _canvasSize = Size(width, height);
      return Center(
        child: SizedBox(
          width: width,
          height: height,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.memory(widget.imageBytes, fit: BoxFit.fill),
              if (!_comparing)
                for (final item in _items)
                  Positioned(
                    left: item.x * width,
                    top: item.y * height,
                    child: FractionalTranslation(
                      translation: const Offset(-0.5, -0.5),
                      child: GestureDetector(
                        behavior: HitTestBehavior.translucent,
                        onTap: () {
                          if (item.text == 'Tap to enter') {
                            _editItem(item);
                          } else {
                            setState(() => _selectedId = item.id);
                          }
                        },
                        onPanStart: (_) {
                          _recordChange();
                          setState(() => _selectedId = item.id);
                        },
                        onPanUpdate: (details) => _moveItem(item, details),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            border: item.id == _selectedId
                                ? Border.all(
                                    color: AppColors.selectedBlue,
                                    width: 1,
                                  )
                                : null,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(3),
                            child: Text(
                              item.text,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: item.size * width,
                                color: item.color.withValues(
                                  alpha: item.opacity,
                                ),
                                fontWeight: FontWeight.w600,
                                height: 1.1,
                                shadows: const <Shadow>[
                                  Shadow(color: Colors.black54, blurRadius: 2),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
            ],
          ),
        ),
      );
    },
  );

  Widget _buildActionRow() => Padding(
    padding: const EdgeInsets.fromLTRB(14, 4, 14, 2),
    child: Row(
      children: [
        IconButton(
          tooltip: 'Undo',
          onPressed: _undo.isEmpty ? null : _undoChange,
          icon: Icon(
            Icons.undo,
            color: _undo.isEmpty ? AppColors.mainGrey : Colors.white,
          ),
        ),
        IconButton(
          tooltip: 'Redo',
          onPressed: _redo.isEmpty ? null : _redoChange,
          icon: Icon(
            Icons.redo,
            color: _redo.isEmpty ? AppColors.mainGrey : Colors.white,
          ),
        ),
        const Spacer(),
        TextButton.icon(
          onPressed: _addText,
          icon: const Icon(Icons.add, size: 20),
          label: const Text('Add text'),
        ),
        if (_selected != null)
          IconButton(
            tooltip: 'Edit selected text',
            onPressed: () => _editItem(_selected!),
            icon: const Icon(Icons.edit_outlined, color: Colors.white),
          ),
        if (_selected != null)
          IconButton(
            tooltip: 'Delete selected text',
            onPressed: _deleteSelected,
            icon: const Icon(Icons.delete_outline, color: Colors.white),
          ),
      ],
    ),
  );

  Widget _buildOpacityControl() => Padding(
    padding: const EdgeInsets.fromLTRB(18, 0, 12, 0),
    child: Row(
      children: [
        const SizedBox(
          width: 58,
          child: Text('Opacity', style: TextStyle(color: Colors.white)),
        ),
        Expanded(
          child: Slider(
            value: _selected?.opacity ?? 1,
            min: 0,
            max: 1,
            activeColor: AppColors.selectedBlue,
            onChangeStart: (_) {
              final item = _selected;
              if (item != null) _recordChange();
            },
            onChanged: _selected == null
                ? null
                : (value) => _updateSelected(
                    _selected!,
                    (item) => item.copyWith(opacity: value),
                  ),
          ),
        ),
        SizedBox(
          width: 42,
          child: Text(
            '${((_selected?.opacity ?? 1) * 100).round()}%',
            textAlign: TextAlign.end,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ),
        GestureDetector(
          onLongPressStart: (_) => setState(() => _comparing = true),
          onLongPressEnd: (_) => setState(() => _comparing = false),
          onLongPressCancel: () => setState(() => _comparing = false),
          child: const Padding(
            padding: EdgeInsets.only(left: 8, top: 8, bottom: 8),
            child: Icon(Icons.compare, color: Colors.white, size: 23),
          ),
        ),
      ],
    ),
  );

  Widget _buildSizeControl() => Padding(
    padding: const EdgeInsets.fromLTRB(18, 0, 18, 0),
    child: Row(
      children: [
        const SizedBox(
          width: 58,
          child: Text('Font size', style: TextStyle(color: Colors.white)),
        ),
        Expanded(
          child: Slider(
            value: ((_selected?.size ?? 0.075) * 100).clamp(2, 20),
            min: 2,
            max: 20,
            activeColor: AppColors.selectedBlue,
            onChangeStart: (_) {
              if (_selected != null) _recordChange();
            },
            onChanged: _selected == null
                ? null
                : (value) => _updateSelected(
                    _selected!,
                    (item) => item.copyWith(size: value / 100),
                  ),
          ),
        ),
        SizedBox(
          width: 28,
          child: Text(
            '${((_selected?.size ?? 0.075) * 100).round()}',
            textAlign: TextAlign.end,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ),
      ],
    ),
  );

  Widget _buildPalette() => SizedBox(
    height: 58,
    child: ListView(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      scrollDirection: Axis.horizontal,
      children: [
        for (final color in _colors)
          GestureDetector(
            onTap: _selected == null
                ? null
                : () {
                    _recordChange();
                    _updateSelected(
                      _selected!,
                      (item) => item.copyWith(color: color),
                    );
                  },
            child: Container(
              width: 34,
              height: 34,
              margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 10),
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: _selected?.color == color
                      ? AppColors.selectedBlue
                      : Colors.white54,
                  width: _selected?.color == color ? 3 : 1,
                ),
              ),
            ),
          ),
        GestureDetector(
          onTap: _selected == null ? null : _chooseColor,
          child: Container(
            width: 34,
            height: 34,
            margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 10),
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
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: const Icon(Icons.add, color: Colors.white, size: 20),
          ),
        ),
      ],
    ),
  );

  void _paintText(
    Canvas canvas,
    _ImageText item,
    Size size, {
    required bool preview,
  }) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: item.text,
        style: TextStyle(
          color: item.color.withValues(alpha: item.opacity),
          fontSize: item.size * size.width,
          fontWeight: FontWeight.w600,
          height: 1.1,
          shadows: preview
              ? const <Shadow>[Shadow(color: Colors.black54, blurRadius: 2)]
              : null,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.width);
    textPainter.paint(
      canvas,
      Offset(
        item.x * size.width - textPainter.width / 2,
        item.y * size.height - textPainter.height / 2,
      ),
    );
  }
}

/// The text entry dialog shared by image text overlays and document text.
///
/// Keeping this as the shared editor surface ensures both workflows use the
/// same keyboard behavior, input styling, and confirmation lifecycle.
class ImageEditorTextInputDialog extends StatefulWidget {
  const ImageEditorTextInputDialog({super.key, required this.initial});

  final String initial;

  @override
  State<ImageEditorTextInputDialog> createState() =>
      _ImageEditorTextInputDialogState();
}

class _ImageEditorTextInputDialogState
    extends State<ImageEditorTextInputDialog> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initial);
    _focusNode = FocusNode();
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: AppColors.cardBackground,
    title: Text(
      widget.initial.isEmpty ||
              widget.initial == 'Tap to enter' ||
              widget.initial == 'Tap to edit'
          ? 'Add text'
          : 'Edit text',
      style: const TextStyle(color: Colors.white),
    ),
    content: TextField(
      controller: _controller,
      autofocus: true,
      focusNode: _focusNode,
      maxLines: 4,
      minLines: 1,
      keyboardType: TextInputType.multiline,
      textInputAction: TextInputAction.newline,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: 'Enter text',
        hintStyle: TextStyle(color: AppColors.mainGrey),
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: AppColors.mainGrey),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: AppColors.selectedBlue),
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () {
          final text = _controller.text.trim();
          if (text.isNotEmpty) Navigator.of(context).pop(text);
        },
        child: const Text('Apply'),
      ),
    ],
  );
}

class _TextColorDialog extends StatefulWidget {
  const _TextColorDialog({required this.initialColor});
  final Color initialColor;

  @override
  State<_TextColorDialog> createState() => _TextColorDialogState();
}

class _TextColorDialogState extends State<_TextColorDialog> {
  late HSVColor _hsv;

  @override
  void initState() {
    super.initState();
    _hsv = HSVColor.fromColor(widget.initialColor);
  }

  void _pick(Offset position, Size size) {
    final delta = position - Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2;
    setState(() {
      _hsv = _hsv
          .withHue((math.atan2(delta.dy, delta.dx) * 180 / math.pi + 360) % 360)
          .withSaturation((delta.distance / radius).clamp(0.0, 1.0));
    });
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: AppColors.cardBackground,
    title: const Text(
      'Choose text color',
      style: TextStyle(color: Colors.white),
    ),
    content: SizedBox(
      width: 260,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onPanDown: (details) =>
                _pick(details.localPosition, const Size(220, 220)),
            onPanUpdate: (details) =>
                _pick(details.localPosition, const Size(220, 220)),
            child: SizedBox(
              width: 220,
              height: 220,
              child: CustomPaint(painter: _HueWheelPainter()),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: _hsv.toColor(),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              const Text('Brightness', style: TextStyle(color: Colors.white)),
              Expanded(
                child: Slider(
                  value: _hsv.value,
                  onChanged: (value) =>
                      setState(() => _hsv = _hsv.withValue(value)),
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
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, _hsv.toColor()),
        child: const Text('Apply'),
      ),
    ],
  );
}

class _HueWheelPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2;
    final bounds = Rect.fromCircle(center: center, radius: radius);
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
        ).createShader(bounds),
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
  bool shouldRepaint(covariant _HueWheelPainter oldDelegate) => false;
}
