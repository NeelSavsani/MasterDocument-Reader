import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:masterdocumentreader/models/pdf_editable_text_block.dart';
import 'package:masterdocumentreader/screens/image_tools/pdf_success_screen.dart';
import 'package:masterdocumentreader/screens/image_tools/text_editor_screen.dart'
    show ImageEditorTextInputDialog;
import 'package:masterdocumentreader/services/pdf_interaction_controller.dart';
import 'package:masterdocumentreader/services/pdf_text_edit_export_service.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/widgets/pdf_text_format_sheet.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';

class _TextEditHistorySnapshot {
  const _TextEditHistorySnapshot(this.blocks, this.selectedBlockId);

  final List<PdfEditableTextBlock> blocks;
  final String? selectedBlockId;
}

/// Interactive editor for selecting, editing, styling, copying, deleting, and
/// exporting existing text detected in digital and scanned PDFs.
class PdfTextEditorScreen extends StatefulWidget {
  const PdfTextEditorScreen({
    super.key,
    required this.filePath,
    required this.fileName,
    required this.initialBlocks,
    required this.pageCount,
  });

  final String filePath;
  final String fileName;
  final List<PdfEditableTextBlock> initialBlocks;
  final int pageCount;

  @override
  State<PdfTextEditorScreen> createState() => _PdfTextEditorScreenState();
}

class _PdfTextEditorScreenState extends State<PdfTextEditorScreen> {
  final PdfViewerController _viewer = PdfViewerController();
  final PdfInteractionController _interaction = PdfInteractionController(
    initialMode: PdfInteractionMode.navigation,
  );
  final ValueNotifier<PdfEditableTextBlock?> _selectedBlockNotifier =
      ValueNotifier<PdfEditableTextBlock?>(null);

  late List<PdfEditableTextBlock> _blocks;
  final List<_TextEditHistorySnapshot> _undoStack = <_TextEditHistorySnapshot>[];
  final List<_TextEditHistorySnapshot> _redoStack = <_TextEditHistorySnapshot>[];

  String? _selectedBlockId;
  bool _colorPaletteOpen = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _blocks = widget.initialBlocks
        .map((block) => block.deepCopy())
        .toList(growable: true);
  }

  @override
  void dispose() {
    _selectedBlockNotifier.dispose();
    _interaction.dispose();
    super.dispose();
  }

  PdfEditableTextBlock? get _selectedBlock {
    final id = _selectedBlockId;
    if (id == null) return null;
    for (final block in _blocks) {
      if (block.id == id && !block.deleted) return block;
    }
    return null;
  }

  bool get _hasUnsavedChanges => _blocks.any((block) => block.hasModifications);

  void _syncSelectionNotifier() {
    _selectedBlockNotifier.value = _selectedBlock;
  }

  void _pushUndoSnapshot() {
    _undoStack.add(
      _TextEditHistorySnapshot(
        _blocks.map((b) => b.deepCopy()).toList(growable: false),
        _selectedBlockId,
      ),
    );
    _redoStack.clear();
  }

  void _undo() {
    if (_undoStack.isEmpty) return;
    _redoStack.add(
      _TextEditHistorySnapshot(
        _blocks.map((b) => b.deepCopy()).toList(growable: false),
        _selectedBlockId,
      ),
    );
    final prev = _undoStack.removeLast();
    setState(() {
      _blocks = prev.blocks.map((b) => b.deepCopy()).toList(growable: true);
      _selectedBlockId = prev.selectedBlockId;
      if (_selectedBlock == null) _colorPaletteOpen = false;
    });
    _syncSelectionNotifier();
  }

  void _redo() {
    if (_redoStack.isEmpty) return;
    _undoStack.add(
      _TextEditHistorySnapshot(
        _blocks.map((b) => b.deepCopy()).toList(growable: false),
        _selectedBlockId,
      ),
    );
    final next = _redoStack.removeLast();
    setState(() {
      _blocks = next.blocks.map((b) => b.deepCopy()).toList(growable: true);
      _selectedBlockId = next.selectedBlockId;
      if (_selectedBlock == null) _colorPaletteOpen = false;
    });
    _syncSelectionNotifier();
  }

  void _selectBlock(String blockId) {
    if (_selectedBlockId == blockId) return;
    setState(() {
      _selectedBlockId = blockId;
    });
    _syncSelectionNotifier();
  }

  void _clearSelection() {
    if (_selectedBlockId == null && !_colorPaletteOpen) return;
    setState(() {
      _selectedBlockId = null;
      _colorPaletteOpen = false;
    });
    _syncSelectionNotifier();
  }

  void _updateSelectedBlock(
    PdfEditableTextBlock Function(PdfEditableTextBlock current) updater, {
    bool recordUndo = true,
  }) {
    final id = _selectedBlockId;
    if (id == null) return;
    final index = _blocks.indexWhere((b) => b.id == id && !b.deleted);
    if (index < 0) return;

    if (recordUndo) _pushUndoSnapshot();
    setState(() {
      _blocks[index] = updater(_blocks[index]);
    });
    _syncSelectionNotifier();
  }

  Future<void> _editSelectedText() async {
    final selected = _selectedBlock;
    if (selected == null) return;
    final edited = await showDialog<String>(
      context: context,
      builder: (_) => ImageEditorTextInputDialog(initial: selected.text),
    );
    if (!mounted || edited == null) return;
    final trimmed = edited.trim();
    if (trimmed.isEmpty || trimmed == selected.text) return;
    _updateSelectedBlock((block) => block.copyWith(text: trimmed));
  }

  Future<void> _copySelectedText() async {
    final selected = _selectedBlock;
    if (selected == null) return;
    await Clipboard.setData(ClipboardData(text: selected.text));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Text copied to clipboard'),
          duration: Duration(seconds: 2),
        ),
      );
  }

  void _deleteSelectedText() {
    final id = _selectedBlockId;
    if (id == null) return;
    final index = _blocks.indexWhere((b) => b.id == id && !b.deleted);
    if (index < 0) return;

    _pushUndoSnapshot();
    setState(() {
      _blocks[index] = _blocks[index].copyWith(deleted: true);
      _selectedBlockId = null;
      _colorPaletteOpen = false;
    });
    _syncSelectionNotifier();
  }

  Future<Color?> _pickCustomColor(Color initialColor) async {
    var r = (initialColor.r * 255).round();
    var g = (initialColor.g * 255).round();
    var b = (initialColor.b * 255).round();
    return showDialog<Color>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          final current = Color.fromARGB(255, r, g, b);
          return AlertDialog(
            backgroundColor: AppColors.cardBackground,
            title: const Text(
              'Custom color',
              style: TextStyle(color: Colors.white),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(radius: 22, backgroundColor: current),
                for (final channel in [
                  ('Red', r, (int v) => r = v, Colors.red),
                  ('Green', g, (int v) => g = v, Colors.green),
                  ('Blue', b, (int v) => b = v, AppColors.selectedBlue),
                ])
                  Row(
                    children: [
                      SizedBox(
                        width: 48,
                        child: Text(
                          channel.$1,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Slider(
                          value: channel.$2.toDouble(),
                          min: 0,
                          max: 255,
                          activeColor: channel.$4,
                          onChanged: (value) => setDialogState(
                            () => channel.$3(value.round()),
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext, current),
                child: const Text('Apply'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _openFormatSheet() async {
    if (_selectedBlock == null) return;
    if (_colorPaletteOpen) {
      setState(() => _colorPaletteOpen = false);
    }
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black26,
      isScrollControlled: true,
      builder: (_) => PdfTextFormatSheet(
        selectedBlockListenable: _selectedBlockNotifier,
        onUpdateBlock: _updateSelectedBlock,
        onBeginContinuousEdit: _pushUndoSnapshot,
        onPickCustomColor: _pickCustomColor,
        onKeyboardTap: _editSelectedText,
      ),
    );
  }

  Future<void> _saveEditedPdf() async {
    if (_saving || !_hasUnsavedChanges) return;
    setState(() => _saving = true);
    try {
      final pageCount = _viewer.isReady && _viewer.document.pages.isNotEmpty
          ? _viewer.document.pages.length
          : widget.pageCount;
      final savedPath = await PdfTextEditExportService.saveEditedCopy(
        sourcePath: widget.filePath,
        pageCount: pageCount,
        blocks: _blocks,
      );
      if (!mounted) return;
      await Navigator.of(context).pushReplacement<void, void>(
        MaterialPageRoute<void>(
          builder: (_) => PdfSuccessScreen(
            filePath: savedPath,
            fileName: p.basename(savedPath),
            successTitle: 'PDF edited successfully',
          ),
        ),
      );
    } on FormatException catch (error) {
      _showMessage(error.message);
    } on PlatformException catch (error) {
      _showMessage(error.message ?? 'Could not save the edited PDF.');
    } catch (error) {
      debugPrint('Edit Text PDF export failed: $error');
      _showMessage('Could not save this PDF. The original was not changed.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  List<Widget> _pageOverlay(
    BuildContext context,
    Rect pageRect,
    PdfPage page,
  ) {
    final pageIndex = page.pageNumber - 1;
    final pageBlocks = _blocks
        .where((block) => block.pageIndex == pageIndex)
        .toList(growable: false);
    final pageScale = page.height > 0 ? pageRect.height / page.height : 1.0;

    PdfEditableTextBlock? selectedOnThisPage;
    for (final block in pageBlocks) {
      if (block.id == _selectedBlockId && !block.deleted) {
        selectedOnThisPage = block;
        break;
      }
    }

    Rect? selectedRect;
    if (selectedOnThisPage != null) {
      selectedRect = Rect.fromLTWH(
        selectedOnThisPage.x * pageRect.width,
        selectedOnThisPage.y * pageRect.height,
        math.max(12.0, selectedOnThisPage.width * pageRect.width),
        math.max(12.0, selectedOnThisPage.height * pageRect.height),
      );
    }

    const toolbarWidth = 148.0;
    const toolbarHeight = 40.0;
    double? toolbarLeft;
    double? toolbarTop;
    if (selectedRect != null) {
      toolbarLeft = (selectedRect.center.dx - toolbarWidth / 2).clamp(
        4.0,
        math.max(4.0, pageRect.width - toolbarWidth - 4.0),
      );
      toolbarTop = selectedRect.top >= toolbarHeight + 10
          ? selectedRect.top - toolbarHeight - 8
          : math.min(
              selectedRect.bottom + 8,
              math.max(8.0, pageRect.height - toolbarHeight - 4),
            );
    }

    return [
      Positioned.fill(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            if (_selectedBlockId != null)
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: _clearSelection,
                ),
              ),
            for (final block in pageBlocks)
              ..._buildBlockLayerWidgets(block, pageRect, pageScale),
            if (selectedOnThisPage != null &&
                toolbarLeft != null &&
                toolbarTop != null)
              Positioned(
                left: toolbarLeft,
                top: toolbarTop,
                width: toolbarWidth,
                height: toolbarHeight,
                child: _FloatingTextContextToolbar(
                  onEdit: _editSelectedText,
                  onCopy: _copySelectedText,
                  onDelete: _deleteSelectedText,
                ),
              ),
          ],
        ),
      ),
    ];
  }

  List<Widget> _buildBlockLayerWidgets(
    PdfEditableTextBlock block,
    Rect pageRect,
    double pageScale,
  ) {
    final rect = Rect.fromLTWH(
      block.x * pageRect.width,
      block.y * pageRect.height,
      math.max(12.0, block.width * pageRect.width),
      math.max(12.0, block.height * pageRect.height),
    );
    final pad = 1.5 * pageScale;
    final patchRect = Rect.fromLTRB(
      math.max(0.0, rect.left - pad),
      math.max(0.0, rect.top - pad),
      math.min(pageRect.width, rect.right + pad),
      math.min(pageRect.height, rect.bottom + pad),
    );

    if (block.deleted) {
      return [
        Positioned.fromRect(
          rect: patchRect,
          child: IgnorePointer(
            child: block.backgroundPatchPng != null
                ? Image.memory(
                    block.backgroundPatchPng!,
                    fit: BoxFit.fill,
                    gaplessPlayback: true,
                  )
                : ColoredBox(color: block.reconstructedBgColor),
          ),
        ),
      ];
    }

    final selected = block.id == _selectedBlockId;
    final decorations = <TextDecoration>[
      if (block.underline) TextDecoration.underline,
      if (block.strikethrough) TextDecoration.lineThrough,
    ];

    return [
      if (block.hasModifications)
        Positioned.fromRect(
          rect: patchRect,
          child: IgnorePointer(
            child: block.backgroundPatchPng != null
                ? Image.memory(
                    block.backgroundPatchPng!,
                    fit: BoxFit.fill,
                    gaplessPlayback: true,
                  )
                : ColoredBox(color: block.reconstructedBgColor),
          ),
        ),
      Positioned(
        left: rect.left,
        top: rect.top,
        width: rect.width,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _selectBlock(block.id),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: rect.width,
                  minHeight: rect.height,
                ),
                child: block.hasModifications
                    ? Text(
                        block.text,
                        textAlign: block.alignment,
                        style: TextStyle(
                          fontFamily: block.fontFamily,
                          fontSize: block.fontSize * pageScale,
                          color: block.color,
                          fontWeight: block.bold
                              ? FontWeight.bold
                              : FontWeight.normal,
                          fontStyle: block.italic
                              ? FontStyle.italic
                              : FontStyle.normal,
                          decoration: decorations.isEmpty
                              ? null
                              : TextDecoration.combine(decorations),
                          decorationColor: block.color,
                          height: 1.24,
                        ),
                      )
                    : SizedBox(width: rect.width, height: rect.height),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: selected
                      ? Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: AppColors.selectedBlue,
                              width: 1.8,
                            ),
                            color: AppColors.selectedBlue.withValues(
                              alpha: 0.06,
                            ),
                          ),
                        )
                      : CustomPaint(
                          painter: _DashedBorderPainter(
                            color: AppColors.selectedBlue.withValues(
                              alpha: 0.48,
                            ),
                          ),
                        ),
                ),
              ),
              if (selected) ...[
                _selectionHandle(left: -4, top: -4),
                _selectionHandle(right: -4, top: -4),
                _selectionHandle(left: -4, bottom: -4),
                _selectionHandle(right: -4, bottom: -4),
              ],
            ],
          ),
        ),
      ),
    ];
  }

  Widget _selectionHandle({
    double? left,
    double? right,
    double? top,
    double? bottom,
  }) => Positioned(
    left: left,
    right: right,
    top: top,
    bottom: bottom,
    child: IgnorePointer(
      child: Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.selectedBlue, width: 1.6),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final selected = _selectedBlock;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.mainBackground,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: AppColors.mainBackground,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.mainBackground,
        body: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: ListenableBuilder(
                  listenable: _interaction,
                  builder: (context, _) => PdfViewer.file(
                    widget.filePath,
                    controller: _viewer,
                    params: PdfViewerInteractionAdapter.buildParams(
                      context,
                      interaction: _interaction,
                      controller: _viewer,
                      backgroundColor: AppColors.mainBackground,
                      pageOverlaysBuilder: _pageOverlay,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: selected == null
            ? null
            : _buildBottomEditingToolbar(selected),
      ),
    );
  }

  Widget _buildHeader() => SizedBox(
    height: 56,
    child: Row(
      children: [
        IconButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.white,
            size: 18,
          ),
        ),
        Expanded(
          child: Text(
            widget.fileName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        if (_undoStack.isNotEmpty || _redoStack.isNotEmpty) ...[
          IconButton(
            tooltip: 'Undo',
            onPressed: _undoStack.isEmpty || _saving ? null : _undo,
            icon: Icon(
              Icons.undo,
              color: _undoStack.isEmpty ? AppColors.mainGrey : Colors.white,
              size: 20,
            ),
          ),
          IconButton(
            tooltip: 'Redo',
            onPressed: _redoStack.isEmpty || _saving ? null : _redo,
            icon: Icon(
              Icons.redo,
              color: _redoStack.isEmpty ? AppColors.mainGrey : Colors.white,
              size: 20,
            ),
          ),
        ],
        if (_hasUnsavedChanges)
          TextButton(
            onPressed: _saving ? null : _saveEditedPdf,
            child: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Done'),
          ),
      ],
    ),
  );

  Widget _buildBottomEditingToolbar(PdfEditableTextBlock selected) => SafeArea(
    top: false,
    child: Container(
      color: AppColors.cardBackground,
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_colorPaletteOpen)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SizedBox(
                height: 38,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (final swatch in PdfTextEditPalette.swatches)
                      GestureDetector(
                        onTap: () => _updateSelectedBlock(
                          (b) => b.copyWith(color: swatch),
                        ),
                        child: Container(
                          width: 28,
                          height: 28,
                          margin: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: swatch,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color:
                                  selected.color.toARGB32() ==
                                      swatch.toARGB32()
                                  ? AppColors.selectedBlue
                                  : Colors.white54,
                              width:
                                  selected.color.toARGB32() ==
                                      swatch.toARGB32()
                                  ? 2.6
                                  : 1.4,
                            ),
                          ),
                        ),
                      ),
                    IconButton(
                      tooltip: 'Custom color',
                      onPressed: () async {
                        final picked = await _pickCustomColor(selected.color);
                        if (picked != null) {
                          _updateSelectedBlock(
                            (b) => b.copyWith(color: picked),
                          );
                        }
                      },
                      icon: Icon(
                        Icons.colorize,
                        color: selected.color,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Row(
            children: [
              // 1. Keyboard icon
              Expanded(
                child: IconButton(
                  tooltip: 'Keyboard',
                  onPressed: _editSelectedText,
                  icon: const Icon(
                    Icons.keyboard_outlined,
                    color: Colors.white,
                  ),
                ),
              ),
              // 2. Text Plus (T+)
              Expanded(
                child: IconButton(
                  tooltip: 'Increase font size',
                  onPressed: () => _updateSelectedBlock(
                    (b) => b.copyWith(
                      fontSize: (b.fontSize + 2).clamp(6.0, 96.0),
                    ),
                  ),
                  icon: const Text(
                    'T+',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
              // 3. Text Minus (T-)
              Expanded(
                child: IconButton(
                  tooltip: 'Decrease font size',
                  onPressed: () => _updateSelectedBlock(
                    (b) => b.copyWith(
                      fontSize: (b.fontSize - 2).clamp(6.0, 96.0),
                    ),
                  ),
                  icon: const Text(
                    'T-',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
              // 4. Text Color button
              Expanded(
                child: IconButton(
                  tooltip: 'Text color',
                  onPressed: () => setState(
                    () => _colorPaletteOpen = !_colorPaletteOpen,
                  ),
                  icon: Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: selected.color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _colorPaletteOpen
                            ? AppColors.selectedBlue
                            : Colors.white,
                        width: 2,
                      ),
                    ),
                  ),
                ),
              ),
              // 5. Combined Font and Alignment (Aa)
              Expanded(
                child: IconButton(
                  tooltip: 'Format',
                  onPressed: _openFormatSheet,
                  icon: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Aa',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(
                        _alignmentIcon(selected.alignment),
                        color: Colors.white,
                        size: 16,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );

  static IconData _alignmentIcon(TextAlign alignment) => switch (alignment) {
    TextAlign.center => Icons.format_align_center,
    TextAlign.right => Icons.format_align_right,
    TextAlign.justify => Icons.format_align_justify,
    _ => Icons.format_align_left,
  };
}

class _FloatingTextContextToolbar extends StatelessWidget {
  const _FloatingTextContextToolbar({
    required this.onEdit,
    required this.onCopy,
    required this.onDelete,
  });

  final VoidCallback onEdit;
  final VoidCallback onCopy;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.cardBackground,
    elevation: 6,
    borderRadius: BorderRadius.circular(10),
    child: Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          IconButton(
            tooltip: 'Edit Text',
            constraints: const BoxConstraints(minWidth: 42, minHeight: 36),
            padding: EdgeInsets.zero,
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined, color: Colors.white, size: 19),
          ),
          IconButton(
            tooltip: 'Copy',
            constraints: const BoxConstraints(minWidth: 42, minHeight: 36),
            padding: EdgeInsets.zero,
            onPressed: onCopy,
            icon: const Icon(
              Icons.content_copy_outlined,
              color: Colors.white,
              size: 18,
            ),
          ),
          IconButton(
            tooltip: 'Delete',
            constraints: const BoxConstraints(minWidth: 42, minHeight: 36),
            padding: EdgeInsets.zero,
            onPressed: onDelete,
            icon: const Icon(
              Icons.delete_outline,
              color: Colors.redAccent,
              size: 19,
            ),
          ),
        ],
      ),
    ),
  );
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    const dash = 4.0;
    const gap = 3.0;

    void drawDashedLine(Offset start, Offset end) {
      final delta = end - start;
      final length = delta.distance;
      if (length <= 0) return;
      final dir = delta / length;
      var distance = 0.0;
      while (distance < length) {
        final segEnd = math.min(length, distance + dash);
        canvas.drawLine(start + dir * distance, start + dir * segEnd, paint);
        distance += dash + gap;
      }
    }

    drawDashedLine(Offset.zero, Offset(size.width, 0));
    drawDashedLine(Offset(size.width, 0), Offset(size.width, size.height));
    drawDashedLine(Offset(size.width, size.height), Offset(0, size.height));
    drawDashedLine(Offset(0, size.height), Offset.zero);
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color;
}
