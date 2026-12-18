import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:masterdocumentreader/l10n/l10n_extension.dart';
import 'package:masterdocumentreader/models/document_editor_objects.dart';
import 'package:masterdocumentreader/services/create_pdf_text_layout.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/theme/app_theme.dart';
import 'package:masterdocumentreader/widgets/common/app_color_picker.dart';
import 'package:masterdocumentreader/widgets/pdf_annotation_controls.dart';
import 'package:masterdocumentreader/widgets/shared_object_selection_controls.dart';

/// Unified bottom formatting panel matching Create PDF's text editing controls:
/// 1) Color palette
/// 2) Font-size slider (8..48) + Font family dropdown
/// 3) Bold / Italic / Underline / Strikethrough + L / C / R / Justify + Auto fit
class PdfTextFormatPanel extends StatelessWidget {
  const PdfTextFormatPanel({
    super.key,
    required this.object,
    required this.pageWidthPoints,
    required this.pageHeightPoints,
    required this.onChanged,
    this.onCommitChangeStart,
    this.onChangeEnd,
    this.compact = false,
  });

  final DocumentEditorObject object;
  final double pageWidthPoints;
  final double pageHeightPoints;
  final ValueChanged<DocumentEditorObject> onChanged;
  final VoidCallback? onCommitChangeStart;
  final VoidCallback? onChangeEnd;
  final bool compact;

  DocumentEditorObject _resolve(DocumentEditorObject next) =>
      CreatePdfTextLayout.resolveTextBox(
        next,
        pageWidthPoints: pageWidthPoints,
        pageHeightPoints: pageHeightPoints,
      );

  @override
  Widget build(BuildContext context) {
    final safeFontFamily =
        CreatePdfTextLayout.fontFamilies.contains(object.fontFamily)
        ? object.fontFamily
        : 'Roboto';
    return Container(
      padding: EdgeInsets.fromLTRB(12, compact ? 2 : 8, 12, compact ? 2 : 10),
      color: AppTheme.cardOf(context),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: compact ? 32 : 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: PdfAnnotationControls.palette.length + 1,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                if (index == PdfAnnotationControls.palette.length) {
                  final isCustom = !PdfAnnotationControls.palette.any(
                    (c) => c.toARGB32() == object.color.toARGB32(),
                  );
                  return Center(
                    child: AppColorPickerButton(
                      size: 26,
                      margin: EdgeInsets.zero,
                      tooltip: context.l10n.chooseColor,
                      isCustomSelected: isCustom,
                      onTap: () async {
                        final picked = await showAppColorPicker(
                          context,
                          initialColor: object.color,
                        );
                        if (picked == null) return;
                        onCommitChangeStart?.call();
                        onChanged(object.copyWith(color: picked));
                      },
                    ),
                  );
                }
                final color = PdfAnnotationControls.palette[index];
                final isSelected = object.color.toARGB32() == color.toARGB32();
                return InkWell(
                  onTap: () {
                    onCommitChangeStart?.call();
                    onChanged(object.copyWith(color: color));
                  },
                  child: Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected
                            ? AppColors.selectedBlue
                            : AppTheme.outlineOf(context),
                        width: isSelected ? 2.5 : 1,
                      ),
                    ),
                    child: isSelected
                        ? Icon(
                            Icons.check,
                            size: 16,
                            color: color.computeLuminance() > 0.5
                                ? Colors.black
                                : Colors.white,
                          )
                        : null,
                  ),
                );
              },
            ),
          ),
          PdfSizeSliderRow(
            min: CreatePdfTextLayout.minFontSize,
            max: CreatePdfTextLayout.maxFontSize,
            value: object.fontSize,
            onChangeStart: onCommitChangeStart,
            onChanged: (value) =>
                onChanged(_resolve(object.copyWith(fontSize: value))),
            onChangeEnd: onChangeEnd,
            trailing: Padding(
              padding: const EdgeInsets.only(left: 6),
              child: DropdownButton<String>(
                value: safeFontFamily,
                dropdownColor: AppTheme.cardOf(context),
                underline: const SizedBox.shrink(),
                style: TextStyle(
                  color: AppTheme.textPrimaryOf(context),
                  fontSize: 12,
                ),
                items: [
                  for (final family in CreatePdfTextLayout.fontFamilies)
                    DropdownMenuItem(
                      value: family,
                      child: Text(CreatePdfTextLayout.fontFamilyLabel(family)),
                    ),
                ],
                onChanged: (family) {
                  if (family == null) return;
                  onCommitChangeStart?.call();
                  onChanged(_resolve(object.copyWith(fontFamily: family)));
                },
              ),
            ),
          ),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: compact ? 0 : 4,
            children: [
              _formatToggle(
                context,
                tooltip: context.l10n.bold,
                icon: Icons.format_bold,
                active: object.bold,
                onTap: () => _resolve(object.copyWith(bold: !object.bold)),
              ),
              _formatToggle(
                context,
                tooltip: context.l10n.italic,
                icon: Icons.format_italic,
                active: object.italic,
                onTap: () => _resolve(object.copyWith(italic: !object.italic)),
              ),
              _formatToggle(
                context,
                tooltip: context.l10n.underline,
                icon: Icons.format_underline,
                active: object.underline,
                onTap: () =>
                    _resolve(object.copyWith(underline: !object.underline)),
              ),
              _formatToggle(
                context,
                tooltip: context.l10n.strikethrough,
                icon: Icons.format_strikethrough,
                active: object.strikethrough,
                onTap: () => _resolve(
                  object.copyWith(strikethrough: !object.strikethrough),
                ),
              ),
              for (final entry in <(TextAlign, IconData, String)>[
                (TextAlign.left, Icons.format_align_left, 'Align left'),
                (TextAlign.center, Icons.format_align_center, 'Align center'),
                (TextAlign.right, Icons.format_align_right, 'Align right'),
                (TextAlign.justify, Icons.format_align_justify, 'Justify'),
              ])
                IconButton(
                  tooltip: entry.$3,
                  visualDensity: VisualDensity.compact,
                  color: object.alignment == entry.$1
                      ? AppColors.selectedBlue
                      : AppTheme.textMutedOf(context),
                  onPressed: () {
                    onCommitChangeStart?.call();
                    onChanged(_resolve(object.copyWith(alignment: entry.$1)));
                  },
                  icon: Icon(entry.$2, size: 18),
                ),
              if (!object.autoWidth || !object.autoHeight)
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.selectedBlue,
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  onPressed: () {
                    onCommitChangeStart?.call();
                    onChanged(
                      _resolve(object.copyWith(autoWidth: true, autoHeight: true)),
                    );
                  },
                  child: Text(
                    context.l10n.autoFit,
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _formatToggle(
    BuildContext context, {
    required String tooltip,
    required IconData icon,
    required bool active,
    required DocumentEditorObject Function() onTap,
  }) => IconButton(
    tooltip: tooltip,
    visualDensity: VisualDensity.compact,
    color: active ? AppColors.selectedBlue : AppTheme.textMutedOf(context),
    onPressed: () {
      onCommitChangeStart?.call();
      onChanged(onTap());
    },
    icon: Icon(icon, size: 18),
  );
}

/// Shared contextual object action bar matching Create PDF's Edit/Duplicate/Delete strip.
class PdfTextObjectActionsBar extends StatelessWidget {
  const PdfTextObjectActionsBar({
    super.key,
    this.compact = false,
    this.onEdit,
    this.onCopy,
    this.onRotate,
    this.onDuplicate,
    this.onDelete,
  });

  final VoidCallback? onEdit;
  final bool compact;
  final VoidCallback? onCopy;
  final VoidCallback? onRotate;
  final VoidCallback? onDuplicate;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    height: compact ? 38 : 46,
    color: AppTheme.cardOf(context),
    child: Center(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (onEdit != null)
              _action(context, Icons.edit_outlined, context.l10n.edit, onEdit!),
            if (onCopy != null)
              _action(context, Icons.copy, context.l10n.copy, onCopy!),
            if (onRotate != null)
              _action(context, Icons.rotate_right, context.l10n.rotate, onRotate!),
            if (onDuplicate != null)
              _action(
                context,
                Icons.copy_outlined,
                context.l10n.duplicate,
                onDuplicate!,
              ),
            if (onDelete != null)
              _action(
                context,
                Icons.delete_outline,
                context.l10n.delete,
                onDelete!,
              ),
          ],
        ),
      ),
    ),
  );

  Widget _action(
    BuildContext context,
    IconData icon,
    String label,
    VoidCallback onPressed,
  ) => TextButton.icon(
    onPressed: onPressed,
    style: TextButton.styleFrom(
      foregroundColor: AppTheme.textPrimaryOf(context),
    ),
    icon: Icon(icon, size: 17),
    label: Text(label, style: const TextStyle(fontSize: 12)),
  );
}

/// Shared interactive text box overlay used across Create PDF, Edit Text,
/// Add Text, and Fill & Sign Date with identical selection border, 8 resize
/// handles, move gesture, and text styling.
class PdfEditableTextOverlayBox extends StatefulWidget {
  const PdfEditableTextOverlayBox({
    super.key,
    this.listenerKey,
    required this.object,
    required this.pageSize,
    required this.pageWidthPoints,
    required this.pageHeightPoints,
    required this.selected,
    required this.ignorePointer,
    required this.onTap,
    required this.onUpdateObject,
    required this.onPointerLockChanged,
    this.onTransformStart,
    this.onTransformEnd,
    this.viewScale = 1.0,
    this.renderText = true,
    this.unselectedBorderPainter,
  });

  final Key? listenerKey;
  final DocumentEditorObject object;
  final Size pageSize;
  final double pageWidthPoints;
  final double pageHeightPoints;
  final bool selected;
  final bool ignorePointer;
  final VoidCallback onTap;
  final ValueChanged<DocumentEditorObject> onUpdateObject;
  final void Function(int pointer, bool locked) onPointerLockChanged;
  final VoidCallback? onTransformStart;
  final VoidCallback? onTransformEnd;
  final double viewScale;
  final bool renderText;
  final CustomPainter? unselectedBorderPainter;

  @override
  State<PdfEditableTextOverlayBox> createState() =>
      _PdfEditableTextOverlayBoxState();
}

class _PdfEditableTextOverlayBoxState extends State<PdfEditableTextOverlayBox> {
  Offset? _dragStartGlobal;
  DocumentEditorObject? _dragStartObject;

  void _beginTransform(Offset globalPosition) {
    widget.onTransformStart?.call();
    _dragStartGlobal = globalPosition;
    _dragStartObject = widget.object;
  }

  void _endTransform() {
    final had = _dragStartGlobal != null || _dragStartObject != null;
    _dragStartGlobal = null;
    _dragStartObject = null;
    if (had) widget.onTransformEnd?.call();
  }

  @override
  Widget build(BuildContext context) {
    final object = widget.object;
    final pageSize = widget.pageSize;
    final width = math.max(12.0, pageSize.width * object.width);
    final height = math.max(12.0, pageSize.height * object.height);
    final safeViewScale = widget.viewScale > 0 && widget.viewScale.isFinite
        ? widget.viewScale
        : 1.0;
    final renderedFontSize =
        object.fontSize * pageSize.width / widget.pageWidthPoints;

    final vertEdgeW = (width * 0.30).clamp(10.0, 28.0);
    final vertEdgeH = (height * 0.24).clamp(4.0, 11.0);
    final horizEdgeW = (width * 0.20).clamp(6.0, 16.0);
    final horizEdgeH = (height * 0.44).clamp(8.0, 20.0);
    final cornerW = (width * 0.22).clamp(6.0, 16.0);
    final cornerH = (height * 0.28).clamp(5.0, 14.0);

    return Positioned(
      left: pageSize.width * object.x,
      top: pageSize.height * object.y,
      width: width,
      height: height,
      child: IgnorePointer(
        ignoring: widget.ignorePointer,
        child: RepaintBoundary(
          child: Listener(
            key: widget.listenerKey,
            onPointerDown: (e) => widget.onPointerLockChanged(e.pointer, true),
            onPointerUp: (e) => widget.onPointerLockChanged(e.pointer, false),
            onPointerCancel: (e) =>
                widget.onPointerLockChanged(e.pointer, false),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: widget.onTap,
              onPanStart: (details) => _beginTransform(details.globalPosition),
              onPanUpdate: (details) {
                final start = _dragStartObject ?? object;
                final origin = _dragStartGlobal ?? details.globalPosition;
                final delta = (details.globalPosition - origin) / safeViewScale;
                widget.onUpdateObject(
                  CreatePdfTextLayout.moveTextBox(
                    start: start,
                    delta: delta,
                    pageSize: pageSize,
                  ),
                );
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
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: widget.renderText
                          ? ClipRect(
                              child: Align(
                                alignment: Alignment.topLeft,
                                child: SizedBox(
                                  width: width,
                                  child: Text(
                                    object.text,
                                    textAlign: object.alignment,
                                    textScaler: TextScaler.noScaling,
                                    style: CreatePdfTextLayout.buildTextStyle(
                                      object,
                                      renderedFontSize: renderedFontSize,
                                    ),
                                  ),
                                ),
                              ),
                            )
                          : widget.unselectedBorderPainter != null &&
                                !widget.selected
                          ? CustomPaint(
                              painter: widget.unselectedBorderPainter,
                            )
                          : const SizedBox.expand(),
                    ),
                    if (widget.selected) ...[
                      _resizeHandle(
                        left: 0,
                        top: ((height - horizEdgeH) / 2).clamp(0.0, height),
                        hitWidth: horizEdgeW,
                        hitHeight: horizEdgeH,
                        visualOffset: const Offset(-6, 0),
                        axes: TextResizeAxes.horizontal,
                        fromLeft: true,
                        safeViewScale: safeViewScale,
                      ),
                      _resizeHandle(
                        right: 0,
                        top: ((height - horizEdgeH) / 2).clamp(0.0, height),
                        hitWidth: horizEdgeW,
                        hitHeight: horizEdgeH,
                        visualOffset: const Offset(6, 0),
                        axes: TextResizeAxes.horizontal,
                        safeViewScale: safeViewScale,
                      ),
                      _resizeHandle(
                        left: ((width - vertEdgeW) / 2).clamp(0.0, width),
                        top: 0,
                        hitWidth: vertEdgeW,
                        hitHeight: vertEdgeH,
                        visualOffset: const Offset(0, -5),
                        axes: TextResizeAxes.vertical,
                        fromTop: true,
                        safeViewScale: safeViewScale,
                      ),
                      _resizeHandle(
                        left: ((width - vertEdgeW) / 2).clamp(0.0, width),
                        bottom: 0,
                        hitWidth: vertEdgeW,
                        hitHeight: vertEdgeH,
                        visualOffset: const Offset(0, 5),
                        axes: TextResizeAxes.vertical,
                        safeViewScale: safeViewScale,
                      ),
                      _resizeHandle(
                        left: 0,
                        top: 0,
                        hitWidth: cornerW,
                        hitHeight: cornerH,
                        visualOffset: const Offset(-5, -5),
                        axes: TextResizeAxes.both,
                        fromLeft: true,
                        fromTop: true,
                        safeViewScale: safeViewScale,
                      ),
                      _resizeHandle(
                        right: 0,
                        top: 0,
                        hitWidth: cornerW,
                        hitHeight: cornerH,
                        visualOffset: const Offset(5, -5),
                        axes: TextResizeAxes.both,
                        fromTop: true,
                        safeViewScale: safeViewScale,
                      ),
                      _resizeHandle(
                        left: 0,
                        bottom: 0,
                        hitWidth: cornerW,
                        hitHeight: cornerH,
                        visualOffset: const Offset(-5, 5),
                        axes: TextResizeAxes.both,
                        fromLeft: true,
                        safeViewScale: safeViewScale,
                      ),
                      _resizeHandle(
                        right: 0,
                        bottom: 0,
                        hitWidth: cornerW,
                        hitHeight: cornerH,
                        visualOffset: const Offset(5, 5),
                        axes: TextResizeAxes.both,
                        safeViewScale: safeViewScale,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _resizeHandle({
    double? left,
    double? right,
    double? top,
    double? bottom,
    required double hitWidth,
    required double hitHeight,
    required Offset visualOffset,
    required TextResizeAxes axes,
    required double safeViewScale,
    bool fromLeft = false,
    bool fromTop = false,
  }) => Positioned(
    left: left,
    right: right,
    top: top,
    bottom: bottom,
    child: Listener(
      onPointerDown: (e) => widget.onPointerLockChanged(e.pointer, true),
      onPointerUp: (e) => widget.onPointerLockChanged(e.pointer, false),
      onPointerCancel: (e) => widget.onPointerLockChanged(e.pointer, false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onPanStart: (details) => _beginTransform(details.globalPosition),
        onPanUpdate: (details) {
          final start = _dragStartObject ?? widget.object;
          final origin = _dragStartGlobal ?? details.globalPosition;
          final delta = (details.globalPosition - origin) / safeViewScale;
          widget.onUpdateObject(
            CreatePdfTextLayout.resizeTextBox(
              start: start,
              delta: delta,
              pageSize: widget.pageSize,
              pageWidthPoints: widget.pageWidthPoints,
              pageHeightPoints: widget.pageHeightPoints,
              axes: axes,
              fromLeft: fromLeft,
              fromTop: fromTop,
            ),
          );
        },
        onPanEnd: (_) => _endTransform(),
        onPanCancel: _endTransform,
        child: SizedBox(
          width: hitWidth,
          height: hitHeight,
          child: Center(
            child: Transform.translate(
              offset: visualOffset,
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: AppColors.selectedBlue,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 1.5),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Formats a calendar date in `YYYY-MM-DD` form for Fill & Sign date stamps.
String formatPdfDate(DateTime date) {
  String two(int value) => value.toString().padLeft(2, '0');
  return '${date.year}-${two(date.month)}-${two(date.day)}';
}

/// Opens a calendar-only date picker so date objects cannot receive arbitrary text.
Future<String?> pickFormattedDate(
  BuildContext context, {
  String? initialDateText,
}) async {
  final firstDate = DateTime(1900);
  final lastDate = DateTime(2100);
  final parsed = initialDateText != null
      ? DateTime.tryParse(initialDateText.trim())
      : null;
  var initialDate = parsed ?? DateTime.now();
  if (initialDate.isBefore(firstDate)) {
    initialDate = firstDate;
  } else if (initialDate.isAfter(lastDate)) {
    initialDate = lastDate;
  }
  final picked = await showDatePicker(
    context: context,
    initialDate: initialDate,
    firstDate: firstDate,
    lastDate: lastDate,
    initialEntryMode: DatePickerEntryMode.calendarOnly,
  );
  if (picked == null) return null;
  return formatPdfDate(picked);
}
