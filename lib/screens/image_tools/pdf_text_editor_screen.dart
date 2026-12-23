import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:masterdocumentreader/l10n/l10n_extension.dart';
import 'package:masterdocumentreader/models/pdf_editable_text_block.dart';
import 'package:masterdocumentreader/screens/image_tools/pdf_success_screen.dart';
import 'package:masterdocumentreader/services/create_pdf_text_layout.dart';
import 'package:masterdocumentreader/services/pdf_interaction_controller.dart';
import 'package:masterdocumentreader/services/pdf_text_edit_export_service.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/theme/app_theme.dart';
import 'package:masterdocumentreader/widgets/discard_changes_guard.dart';
import 'package:masterdocumentreader/widgets/editor_text_input_dialog.dart';
import 'package:masterdocumentreader/widgets/editor_confirm_button.dart';
import 'package:masterdocumentreader/widgets/shared_text_editor_controls.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';
import 'package:masterdocumentreader/services/ad_service.dart';
import 'package:masterdocumentreader/widgets/anchored_banner_ad.dart';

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
  late List<PdfEditableTextBlock> _blocks;
  final List<_TextEditHistorySnapshot> _undoStack =
      <_TextEditHistorySnapshot>[];
  final List<_TextEditHistorySnapshot> _redoStack =
      <_TextEditHistorySnapshot>[];
  final Set<int> _objectPointerIds = <int>{};
  final Map<int, Size> _pagePoints = <int, Size>{};

  String? _selectedBlockId;
  int _duplicateCounter = 0;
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

  Size _pagePointsFor(int pageIndex) =>
      _pagePoints[pageIndex] ?? const Size(595.28, 841.89);

  bool get _hasUnsavedChanges => _blocks.any((block) => block.hasModifications);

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
    });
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
    });
  }

  void _selectBlock(String blockId) {
    if (_selectedBlockId == blockId) return;
    setState(() {
      _selectedBlockId = blockId;
    });
  }

  void _clearSelection() {
    if (_selectedBlockId == null) return;
    setState(() {
      _selectedBlockId = null;
    });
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
  }

  Future<void> _editSelectedText() async {
    final selected = _selectedBlock;
    if (selected == null) return;
    final edited = await showDialog<String>(
      context: context,
      builder: (_) => EditorTextInputDialog(initial: selected.text),
    );
    if (!mounted || edited == null) return;
    final trimmed = edited.trim();
    if (trimmed.isEmpty || trimmed == selected.text) return;
    final pagePts = _pagePointsFor(selected.pageIndex);
    _updateSelectedBlock((block) {
      final resolved = CreatePdfTextLayout.resolveTextBox(
        block.toDocumentEditorObject().copyWith(text: trimmed),
        pageWidthPoints: pagePts.width,
        pageHeightPoints: pagePts.height,
      );
      return block.applyDocumentEditorObject(resolved);
    });
  }

  Future<void> _copySelectedText() async {
    final selected = _selectedBlock;
    if (selected == null) return;
    await Clipboard.setData(ClipboardData(text: selected.text));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(context.l10n.textCopied),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _duplicateSelectedText() {
    final selected = _selectedBlock;
    if (selected == null) return;
    _pushUndoSnapshot();
    final copy = selected.duplicateWithId(
      'dup_${_duplicateCounter++}_${selected.id}',
    );
    setState(() {
      _blocks.add(copy);
      _selectedBlockId = copy.id;
    });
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
    });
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
      final successTitle = context.l10n.pdfEditedSuccessfully;
      await AdService.showInterstitial();
      if (!mounted) return;
      await Navigator.of(context).pushReplacement<void, void>(
        MaterialPageRoute<void>(
          builder: (_) => PdfSuccessScreen(
            filePath: savedPath,
            fileName: p.basename(savedPath),
            successTitle: successTitle,
          ),
        ),
      );
    } on FormatException catch (error) {
      if (!mounted) return;
      _showMessage(_localizedExportError(error.message));
    } on PlatformException catch (error) {
      if (!mounted) return;
      _showMessage(
        error.code == 'FILE_EXISTS'
            ? context.l10n.pdfNameAlreadyExists
            : error.message == null
            ? context.l10n.couldNotSaveEditedPdf
            : _localizedExportError(error.message!),
      );
    } catch (error) {
      debugPrint('Edit Text PDF export failed: $error');
      if (!mounted) return;
      _showMessage(context.l10n.couldNotSavePdfOriginalUnchanged);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String _localizedExportError(String message) {
    final l10n = context.l10n;
    switch (message) {
      case 'Edit or delete text before saving.':
        return l10n.editOrDeleteTextBeforeSaving;
      case 'PDFium did not create a valid PDF.':
        return l10n.invalidAnnotatedPdf;
      case 'The edited PDF failed page-count validation.':
      case 'PDF page count changed before exporting edits.':
        return l10n.editedPdfPageCountInvalid;
      case 'This PDF could not be opened for text editing.':
        return l10n.pdfCouldNotOpenForTextEditing;
      case 'PDFium could not save the edited PDF.':
        return l10n.couldNotSaveEditedPdf;
    }
    final loadPage = RegExp(r'^Could not load PDF page (\d+)\.$')
        .firstMatch(message);
    if (loadPage != null) {
      return l10n.couldNotLoadPdfPage(int.parse(loadPage.group(1)!));
    }
    final finalizePage = RegExp(r'^Could not finalize PDF page (\d+)\.$')
        .firstMatch(message);
    if (finalizePage != null) {
      return l10n.couldNotFinalizePdfPage(int.parse(finalizePage.group(1)!));
    }
    return l10n.couldNotSaveEditedPdf;
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  List<Widget> _pageOverlay(BuildContext context, Rect pageRect, PdfPage page) {
    final pageIndex = page.pageNumber - 1;
    final pagePts = Size(page.width, page.height);
    _pagePoints[pageIndex] = pagePts;
    final pageBlocks = _blocks
        .where((block) => block.pageIndex == pageIndex)
        .toList(growable: false);
    final pageScale = page.height > 0 ? pageRect.height / page.height : 1.0;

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
              ..._buildBlockLayerWidgets(block, pageRect, pageScale, pagePts),
          ],
        ),
      ),
    ];
  }

  List<Widget> _buildBlockLayerWidgets(
    PdfEditableTextBlock block,
    Rect pageRect,
    double pageScale,
    Size pagePoints,
  ) {
    final origRect = Rect.fromLTWH(
      block.originalX * pageRect.width,
      block.originalY * pageRect.height,
      math.max(12.0, block.originalWidth * pageRect.width),
      math.max(12.0, block.originalHeight * pageRect.height),
    );
    final pad = 1.5 * pageScale;
    final patchRect = Rect.fromLTRB(
      math.max(0.0, origRect.left - pad),
      math.max(0.0, origRect.top - pad),
      math.min(pageRect.width, origRect.right + pad),
      math.min(pageRect.height, origRect.bottom + pad),
    );

    if (block.deleted) {
      if (block.isDuplicate) return const [];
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

    return [
      if (!block.isDuplicate && block.hasModifications)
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
      PdfEditableTextOverlayBox(
        listenerKey: ValueKey('edit-block-${block.id}'),
        object: block.toDocumentEditorObject(),
        pageSize: pageRect.size,
        pageWidthPoints: pagePoints.width,
        pageHeightPoints: pagePoints.height,
        selected: selected,
        ignorePointer: false,
        renderText: block.hasModifications,
        unselectedBorderPainter: _DashedBorderPainter(
          color: AppColors.selectedBlue.withValues(alpha: 0.48),
        ),
        onPointerLockChanged: (pointer, locked) {
          if (locked) {
            if (_objectPointerIds.add(pointer)) {
              _interaction.setObjectInteractionLocked(true);
            }
          } else {
            if (_objectPointerIds.remove(pointer)) {
              _interaction.setObjectInteractionLocked(
                _objectPointerIds.isNotEmpty,
              );
            }
          }
        },
        onTap: () {
          if (selected) {
            _editSelectedText();
          } else {
            _selectBlock(block.id);
          }
        },
        onTransformStart: () {
          _pushUndoSnapshot();
          _selectBlock(block.id);
        },
        onUpdateObject: (updatedObj) {
          final index = _blocks.indexWhere(
            (b) => b.id == block.id && !b.deleted,
          );
          if (index < 0) return;
          setState(() {
            _blocks[index] = _blocks[index].applyDocumentEditorObject(
              updatedObj,
            );
          });
        },
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selectedBlock;
    return DiscardChangesGuard(
      hasChanges: _hasUnsavedChanges,
      isBusy: _saving,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: AppTheme.overlayStyleOf(context),
        child: Scaffold(
          backgroundColor: AppTheme.backgroundOf(context),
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
                        backgroundColor: AppTheme.backgroundOf(context),
                        pageOverlaysBuilder: _pageOverlay,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: BottomAdBar(
            child: selected == null
                ? null
                : _buildBottomEditingToolbar(selected),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() => SizedBox(
    height: 56,
    child: Row(
      children: [
        IconButton(
          tooltip: context.l10n.back,
          onPressed: _saving ? null : () => Navigator.of(context).maybePop(),
          icon: Icon(
            Icons.arrow_back_ios_new,
            color: AppTheme.textPrimaryOf(context),
            size: 18,
          ),
        ),
        Expanded(
          child: Text(
            widget.fileName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppTheme.textPrimaryOf(context),
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        if (_undoStack.isNotEmpty || _redoStack.isNotEmpty) ...[
          IconButton(
            tooltip: context.l10n.undo,
            onPressed: _undoStack.isEmpty || _saving ? null : _undo,
            icon: Icon(
              Icons.undo,
              color: _undoStack.isEmpty
                  ? AppColors.mainGrey
                  : AppTheme.textPrimaryOf(context),
              size: 20,
            ),
          ),
          IconButton(
            tooltip: context.l10n.redo,
            onPressed: _redoStack.isEmpty || _saving ? null : _redo,
            icon: Icon(
              Icons.redo,
              color: _redoStack.isEmpty
                  ? AppColors.mainGrey
                  : AppTheme.textPrimaryOf(context),
              size: 20,
            ),
          ),
        ],
        if (_hasUnsavedChanges)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: EditorConfirmButton(
              tooltip: context.l10n.done,
              onPressed: _saving ? null : _saveEditedPdf,
              isLoading: _saving,
            ),
          ),
      ],
    ),
  );

  Widget _buildBottomEditingToolbar(PdfEditableTextBlock selected) {
    final pagePts = _pagePointsFor(selected.pageIndex);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        PdfTextFormatPanel(
          object: selected.toDocumentEditorObject(),
          pageWidthPoints: pagePts.width,
          pageHeightPoints: pagePts.height,
          onCommitChangeStart: _pushUndoSnapshot,
          onChanged: (updatedObj) => _updateSelectedBlock(
            (current) => current.applyDocumentEditorObject(updatedObj),
            recordUndo: false,
          ),
        ),
        PdfTextObjectActionsBar(
          onEdit: _editSelectedText,
          onCopy: _copySelectedText,
          onDuplicate: _duplicateSelectedText,
          onDelete: _deleteSelectedText,
        ),
      ],
    );
  }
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
