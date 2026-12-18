import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:masterdocumentreader/l10n/l10n_extension.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/theme/app_theme.dart';

/// Opens MDR's universal full-spectrum color-wheel dialog.
///
/// Returns the confirmed [Color] or `null` if cancelled.
Future<Color?> showAppColorPicker(
  BuildContext context, {
  required Color initialColor,
}) => showDialog<Color>(
  context: context,
  builder: (_) => _AppColorPickerDialog(initialColor: initialColor),
);

/// Standard multicolor circular icon button that opens [showAppColorPicker].
class AppColorPickerButton extends StatelessWidget {
  const AppColorPickerButton({
    super.key,
    required this.onTap,
    this.size = 34,
    this.margin = const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
    this.enabled = true,
    this.isCustomSelected = false,
    this.tooltip = 'Choose color',
  });

  final VoidCallback? onTap;
  final double size;
  final EdgeInsetsGeometry margin;
  final bool enabled;
  final bool isCustomSelected;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    final borderColor = isCustomSelected
        ? AppColors.selectedBlue
        : AppTheme.outlineOf(context);
    final button = Opacity(
      opacity: enabled ? 1.0 : 0.45,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: Container(
          width: size,
          height: size,
          margin: margin,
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
              color: borderColor,
              width: isCustomSelected ? 2.5 : 2,
            ),
          ),
          child: Icon(Icons.add, color: Colors.white, size: size * 0.58),
        ),
      ),
    );
    if (tooltip.isEmpty) return button;
    return Tooltip(message: tooltip, child: button);
  }
}

class _AppColorPickerDialog extends StatefulWidget {
  const _AppColorPickerDialog({required this.initialColor});

  final Color initialColor;

  @override
  State<_AppColorPickerDialog> createState() => _AppColorPickerDialogState();
}

class _AppColorPickerDialogState extends State<_AppColorPickerDialog> {
  static const double _wheelSize = 220;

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

  Color get _selectedColor =>
      HSVColor.fromAHSV(1, _hue, _saturation, _value).toColor();

  void _pickFromWheel(Offset localPosition) {
    final radius = _wheelSize / 2;
    final center = Offset(radius, radius);
    final delta = localPosition - center;
    setState(() {
      _hue = (math.atan2(delta.dy, delta.dx) * 180 / math.pi + 360) % 360;
      _saturation = (delta.distance / radius).clamp(0.0, 1.0);
    });
  }

  @override
  Widget build(BuildContext context) {
    final previewColor = _selectedColor;
    final angleRad = _hue * math.pi / 180;
    final indicatorAlign = Alignment(
      _saturation * math.cos(angleRad),
      _saturation * math.sin(angleRad),
    );
    return AlertDialog(
      backgroundColor: AppTheme.cardOf(context),
      title: Text(
        context.l10n.chooseColor,
        style: TextStyle(color: AppTheme.textPrimaryOf(context)),
      ),
      content: SizedBox(
        width: 280,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              onPanDown: (details) => _pickFromWheel(details.localPosition),
              onPanUpdate: (details) => _pickFromWheel(details.localPosition),
              child: SizedBox(
                width: _wheelSize,
                height: _wheelSize,
                child: CustomPaint(
                  painter: const _AppColorWheelPainter(),
                  child: Align(
                    alignment: indicatorAlign,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: previewColor,
                        border: Border.all(color: Colors.white, width: 2),
                        boxShadow: const [
                          BoxShadow(color: Colors.black54, blurRadius: 2),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: previewColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppTheme.borderOf(context)),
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
          child: Text(context.l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(previewColor),
          child: Text(context.l10n.useColor),
        ),
      ],
    );
  }
}

class _AppColorWheelPainter extends CustomPainter {
  const _AppColorWheelPainter();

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
  bool shouldRepaint(covariant _AppColorWheelPainter oldDelegate) => false;
}
