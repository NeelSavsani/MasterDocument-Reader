import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:masterdocumentreader/services/pdf_interaction_controller.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/theme/app_theme.dart';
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
    this.interactionController,
    this.drawingEnabled = false,
    this.onDrawingEnabledChanged,
    this.onUndo,
    this.canUndo = false,
    this.onRedo,
    this.canRedo = false,
    this.onClear,
    super.key,
  }) : assert(
         interactionController != null || onDrawingEnabledChanged != null,
         'Provide either interactionController or onDrawingEnabledChanged.',
       );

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
  final PdfInteractionController? interactionController;
  final bool drawingEnabled;
  final ValueChanged<bool>? onDrawingEnabledChanged;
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
          backgroundColor: AppTheme.cardOf(context),
          title: Text(
            'Custom brush color',
            style: TextStyle(color: AppTheme.textPrimaryOf(context)),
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
    if (selected != null) {
      onColorChanged(selected);
      onEraseModeChanged(false);
      _activateDrawingMode();
    }
  }

  void _activateDrawingMode() {
    final controller = interactionController;
    if (controller != null) {
      controller.setMode(PdfInteractionMode.drawing);
    } else {
      onDrawingEnabledChanged?.call(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final muted = AppTheme.textMutedOf(context);
    return Container(
      color: AppTheme.cardOf(context),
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
                    icon: Icon(Icons.undo, color: muted),
                  ),
                if (onRedo != null)
                  IconButton(
                    tooltip: 'Redo',
                    onPressed: canRedo ? onRedo : null,
                    icon: Icon(Icons.redo, color: muted),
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
                              _activateDrawingMode();
                            },
                            child: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              width: 23,
                              height: 23,
                              decoration: BoxDecoration(
                                color: swatch,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppTheme.outlineOf(context),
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
                  onPressed: () {
                    onEraseModeChanged(true);
                    _activateDrawingMode();
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: eraseMode
                        ? AppColors.selectedBlue
                        : muted,
                    backgroundColor: eraseMode
                        ? AppColors.selectedBlue.withValues(alpha: .14)
                        : Colors.transparent,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    visualDensity: VisualDensity.compact,
                  ),
                  icon: const Icon(Symbols.ink_eraser, size: 18),
                  label: const Text('Eraser', style: TextStyle(fontSize: 12)),
                ),
                PdfAnnotationModeButton(
                  interactionController: interactionController,
                  drawingEnabled: drawingEnabled,
                  onChanged: onDrawingEnabledChanged,
                ),
                if (onClear != null)
                  IconButton(
                    tooltip: 'Clear annotations on this page',
                    onPressed: onClear,
                    icon: Icon(Icons.delete_outline, color: muted),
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
}

/// Shared Navigation/Drawing mode switch used by PDF annotation toolbars.
class PdfAnnotationModeButton extends StatelessWidget {
  const PdfAnnotationModeButton({
    this.interactionController,
    this.drawingEnabled = false,
    this.onChanged,
    super.key,
  }) : assert(
         interactionController != null || onChanged != null,
         'Provide either interactionController or onChanged.',
       );

  final PdfInteractionController? interactionController;
  final bool drawingEnabled;
  final ValueChanged<bool>? onChanged;

  Widget _buildButton(BuildContext context, bool activeDrawing) =>
      IconButton.filledTonal(
        tooltip: activeDrawing
            ? 'Switch to navigation mode'
            : 'Switch to drawing mode',
        onPressed: () {
          final controller = interactionController;
          if (controller != null) {
            final next = !controller.isDrawingMode;
            controller.setDrawingEnabled(next);
            onChanged?.call(next);
          } else {
            onChanged?.call(!activeDrawing);
          }
        },
        style: IconButton.styleFrom(
          backgroundColor: activeDrawing
              ? AppColors.selectedBlue
              : AppTheme.backgroundOf(context),
          foregroundColor: activeDrawing
              ? AppColors.textWhite
              : AppTheme.textPrimaryOf(context),
        ),
        icon: Icon(activeDrawing ? Icons.draw_outlined : Icons.pan_tool_alt),
      );

  @override
  Widget build(BuildContext context) {
    final controller = interactionController;
    if (controller == null) return _buildButton(context, drawingEnabled);
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => _buildButton(context, controller.isDrawingMode),
    );
  }
}
