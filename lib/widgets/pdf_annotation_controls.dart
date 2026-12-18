import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:masterdocumentreader/l10n/l10n_extension.dart';
import 'package:masterdocumentreader/services/pdf_interaction_controller.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/theme/app_theme.dart';
import 'package:masterdocumentreader/widgets/common/app_color_picker.dart';
import 'package:masterdocumentreader/widgets/editor_value_slider_row.dart';

/// Shared controls for the Create PDF and existing-PDF annotation tools.
class PdfAnnotationControls extends StatelessWidget {
  const PdfAnnotationControls({
    required this.color,
    required this.hasSelectedColor,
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
    this.hidePaletteWhenErasing = false,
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
  final bool hasSelectedColor;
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
  final bool hidePaletteWhenErasing;

  Future<void> _chooseCustomColor(BuildContext context) async {
    final selected = await showAppColorPicker(context, initialColor: color);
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
                    tooltip: context.l10n.undo,
                    onPressed: canUndo ? onUndo : null,
                    icon: Icon(Icons.undo, color: muted),
                  ),
                if (onRedo != null)
                  IconButton(
                    tooltip: context.l10n.redo,
                    onPressed: canRedo ? onRedo : null,
                    icon: Icon(Icons.redo, color: muted),
                  ),
                if (eraseMode && hidePaletteWhenErasing)
                  const Expanded(child: SizedBox.shrink())
                else
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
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
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                width: 23,
                                height: 23,
                                decoration: BoxDecoration(
                                  color: swatch,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppTheme.outlineOf(context),
                                    width:
                                        !eraseMode &&
                                            hasSelectedColor &&
                                            swatch == color
                                        ? 1.5
                                        : 1,
                                  ),
                                ),
                                child:
                                    !eraseMode &&
                                        hasSelectedColor &&
                                        swatch == color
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
                          AppColorPickerButton(
                            size: 26,
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            tooltip: context.l10n.customColor,
                            onTap: () => _chooseCustomColor(context),
                            isCustomSelected:
                                !eraseMode &&
                                hasSelectedColor &&
                                !palette.any(
                                  (c) => c.toARGB32() == color.toARGB32(),
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                IconButton(
                  tooltip: context.l10n.eraser,
                  onPressed: () {
                    onEraseModeChanged(true);
                    _activateDrawingMode();
                  },
                  style: IconButton.styleFrom(
                    foregroundColor: eraseMode ? AppColors.selectedBlue : muted,
                    backgroundColor: eraseMode
                        ? AppColors.selectedBlue.withValues(alpha: .14)
                        : Colors.transparent,
                    visualDensity: VisualDensity.compact,
                  ),
                  icon: const Icon(Symbols.ink_eraser, size: 20),
                ),
                PdfAnnotationModeButton(
                  interactionController: interactionController,
                  drawingEnabled: drawingEnabled,
                  onChanged: onDrawingEnabledChanged,
                ),
                if (onClear != null)
                  IconButton(
                    tooltip: context.l10n.clearAnnotationsOnPage,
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
