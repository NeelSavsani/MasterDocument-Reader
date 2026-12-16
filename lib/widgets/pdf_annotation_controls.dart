import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/widgets/editor_value_slider_row.dart';

/// Shared controls for the Create PDF and existing-PDF annotation tools.
class PdfAnnotationControls extends StatelessWidget {
  const PdfAnnotationControls({
    required this.color,
    required this.brushSize,
    required this.eraserSize,
    required this.eraseMode,
    required this.onColorChanged,
    required this.onBrushSizeChanged,
    required this.onEraserSizeChanged,
    required this.onEraseModeChanged,
    this.onUndo,
    this.canUndo = false,
    this.onRedo,
    this.canRedo = false,
    this.onClear,
    super.key,
  });

  static const palette = <Color>[
    Colors.black,
    Colors.white,
    Colors.red,
    Colors.green,
    Colors.blue,
    Colors.cyan,
    Color(0xFFE91E63),
    Colors.orange,
    Color(0xFF795548),
  ];

  final Color color;
  final double brushSize;
  final double eraserSize;
  final bool eraseMode;
  final ValueChanged<Color> onColorChanged;
  final ValueChanged<double> onBrushSizeChanged;
  final ValueChanged<double> onEraserSizeChanged;
  final ValueChanged<bool> onEraseModeChanged;
  final VoidCallback? onUndo;
  final bool canUndo;
  final VoidCallback? onRedo;
  final bool canRedo;
  final VoidCallback? onClear;

  Future<void> _chooseCustomColor(BuildContext context) async {
    var hsv = HSVColor.fromColor(color);
    final selected = await showDialog<Color>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppColors.cardBackground,
          title: const Text(
            'Custom brush color',
            style: TextStyle(color: Colors.white),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Slider(
                value: hsv.hue,
                max: 360,
                activeColor: hsv.toColor(),
                onChanged: (value) =>
                    setDialogState(() => hsv = hsv.withHue(value)),
              ),
              Slider(
                value: hsv.saturation,
                onChanged: (value) =>
                    setDialogState(() => hsv = hsv.withSaturation(value)),
              ),
              Slider(
                value: hsv.value,
                onChanged: (value) =>
                    setDialogState(() => hsv = hsv.withValue(value)),
              ),
              Container(
                height: 28,
                decoration: BoxDecoration(
                  color: hsv.toColor(),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, hsv.toColor()),
              child: const Text('Apply'),
            ),
          ],
        ),
      ),
    );
    if (selected != null) onColorChanged(selected);
  }

  @override
  Widget build(BuildContext context) => Container(
    color: AppColors.cardBackground,
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 44,
          child: Row(
            children: [
              if (onUndo != null)
                IconButton(
                  tooltip: 'Undo',
                  onPressed: canUndo ? onUndo : null,
                  icon: const Icon(Icons.undo, color: Colors.white70),
                ),
              if (onRedo != null)
                IconButton(
                  tooltip: 'Redo',
                  onPressed: canRedo ? onRedo : null,
                  icon: const Icon(Icons.redo, color: Colors.white70),
                ),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final swatch in palette)
                        GestureDetector(
                          onTap: () {
                            onColorChanged(swatch);
                            onEraseModeChanged(false);
                          },
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: 23,
                            height: 23,
                            decoration: BoxDecoration(
                              color: swatch,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white54,
                                width: !eraseMode && swatch == color ? 1.5 : 1,
                              ),
                            ),
                            child: !eraseMode && swatch == color
                                ? Icon(
                                    Icons.check,
                                    size: 14,
                                    color: swatch.computeLuminance() > .5
                                        ? Colors.black
                                        : Colors.white,
                                  )
                                : null,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Custom color',
                onPressed: () => _chooseCustomColor(context),
                icon: Icon(Icons.colorize, color: color),
              ),
              TextButton.icon(
                onPressed: () => onEraseModeChanged(true),
                style: TextButton.styleFrom(
                  foregroundColor: eraseMode
                      ? AppColors.selectedBlue
                      : Colors.white70,
                  backgroundColor: eraseMode
                      ? AppColors.selectedBlue.withValues(alpha: .14)
                      : Colors.transparent,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  visualDensity: VisualDensity.compact,
                ),
                icon: const Icon(Symbols.ink_eraser, size: 18),
                label: const Text('Eraser', style: TextStyle(fontSize: 12)),
              ),
              if (onClear != null)
                IconButton(
                  tooltip: 'Clear annotations on this page',
                  onPressed: onClear,
                  icon: const Icon(Icons.delete_outline, color: Colors.white70),
                ),
            ],
          ),
        ),
        EditorValueSliderRow(
          label: eraseMode ? 'Eraser size' : 'Brush size',
          value: eraseMode ? eraserSize : brushSize,
          min: 2,
          max: 20,
          onChanged: eraseMode ? onEraserSizeChanged : onBrushSizeChanged,
        ),
      ],
    ),
  );
}
