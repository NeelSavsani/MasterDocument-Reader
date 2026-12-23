import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:masterdocumentreader/l10n/l10n_extension.dart';
import 'package:masterdocumentreader/models/document_editor_objects.dart';
import 'package:masterdocumentreader/models/pdf_fill_sign_item.dart';
import 'package:masterdocumentreader/models/pdf_ink_stroke.dart';
import 'package:masterdocumentreader/screens/image_tools/pdf_success_screen.dart';
import 'package:masterdocumentreader/services/create_pdf_text_layout.dart';
import 'package:masterdocumentreader/services/pdf_annotation_service.dart';
import 'package:masterdocumentreader/services/pdf_interaction_controller.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/theme/app_theme.dart';
import 'package:masterdocumentreader/widgets/discard_changes_guard.dart';
import 'package:masterdocumentreader/widgets/editor_confirm_button.dart';
import 'package:masterdocumentreader/widgets/shared_object_selection_controls.dart';
import 'package:masterdocumentreader/widgets/shared_text_editor_controls.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';
import 'package:masterdocumentreader/services/ad_service.dart';
import 'package:masterdocumentreader/widgets/anchored_banner_ad.dart';

class _PlacedDateText {
  const _PlacedDateText({required this.pageIndex, required this.object});
  final int pageIndex;
  final DocumentEditorObject object;

  _PlacedDateText copyWith({int? pageIndex, DocumentEditorObject? object}) =>
      _PlacedDateText(
        pageIndex: pageIndex ?? this.pageIndex,
        object: object ?? this.object,
      );

  _PlacedDateText deepCopy() =>
      _PlacedDateText(pageIndex: pageIndex, object: object.deepCopy());
}

class _FillSignSnapshot {
  const _FillSignSnapshot(
    this.items,
    this.dates,
    this.selectedId,
    this.selectedDateId,
  );
  final List<PdfFillSignItem> items;
  final List<_PlacedDateText> dates;
  final String? selectedId;
  final int? selectedDateId;
}

class PdfFillSignScreen extends StatefulWidget {
  const PdfFillSignScreen({
    super.key,
    required this.filePath,
    required this.fileName,
  });

  final String filePath;
  final String fileName;

  @override
  State<PdfFillSignScreen> createState() => _PdfFillSignScreenState();
}

class _PdfFillSignScreenState extends State<PdfFillSignScreen> {
  static const _tools = <PdfFillSignTool>[
    PdfFillSignTool.signature,
    PdfFillSignTool.date,
    PdfFillSignTool.check,
    PdfFillSignTool.cross,
    PdfFillSignTool.square,
    PdfFillSignTool.line,
  ];
  String _toolLabel(BuildContext context, PdfFillSignTool tool) =>
      switch (tool) {
        PdfFillSignTool.signature => context.l10n.signatureLabel,
        PdfFillSignTool.date => context.l10n.sortDate,
        PdfFillSignTool.check => context.l10n.checkSymbol,
        PdfFillSignTool.cross => context.l10n.crossSymbol,
        PdfFillSignTool.square => context.l10n.squareSymbol,
        PdfFillSignTool.line => context.l10n.lineTool,
        PdfFillSignTool.circle => context.l10n.circleTool,
      };
  static const _toolIcons = <PdfFillSignTool, IconData>{
    PdfFillSignTool.signature: Icons.draw_outlined,
    PdfFillSignTool.date: Icons.calendar_month_outlined,
    PdfFillSignTool.check: Icons.check,
    PdfFillSignTool.cross: Icons.close,
    PdfFillSignTool.square: Icons.check_box_outline_blank,
    PdfFillSignTool.line: Icons.horizontal_rule,
  };

  final PdfViewerController _viewer = PdfViewerController();
  final PdfInteractionController _interaction = PdfInteractionController();
  final ValueNotifier<int> _revision = ValueNotifier<int>(0);
  final List<PdfFillSignItem> _items = [];
  final List<_PlacedDateText> _dates = [];
  final List<_FillSignSnapshot> _undoHistory = [];
  final List<_FillSignSnapshot> _redoHistory = [];
  final Set<int> _objectPointerIds = {};
  PdfFillSignTool? _pendingTool;
  String? _selectedId;
  int? _selectedDateId;
  List<List<Offset>>? _signaturePaths;
  double _signatureAspectRatio = 2.5;
  bool _saving = false;
  int _id = 0;

  PdfFillSignItem? get _selectedItem {
    final id = _selectedId;
    if (id == null) return null;
    for (final item in _items) {
      if (item.id == id) return item;
    }
    return null;
  }

  _PlacedDateText? get _selectedDate {
    final id = _selectedDateId;
    if (id == null) return null;
    for (final entry in _dates) {
      if (entry.object.id == id) return entry;
    }
    return null;
  }

  Size _pagePointsFor(int pageIndex) {
    if (_viewer.isReady &&
        pageIndex >= 0 &&
        pageIndex < _viewer.document.pages.length) {
      final page = _viewer.document.pages[pageIndex];
      return Size(page.width, page.height);
    }
    return const Size(595.28, 841.89);
  }

  void _recordChange() {
    _undoHistory.add(
      _FillSignSnapshot(
        _items.map((i) => i.copyWith()).toList(growable: false),
        _dates.map((d) => d.deepCopy()).toList(growable: false),
        _selectedId,
        _selectedDateId,
      ),
    );
    _redoHistory.clear();
  }

  void _undo() {
    if (_undoHistory.isEmpty || _saving) return;
    _redoHistory.add(
      _FillSignSnapshot(
        _items.map((i) => i.copyWith()).toList(growable: false),
        _dates.map((d) => d.deepCopy()).toList(growable: false),
        _selectedId,
        _selectedDateId,
      ),
    );
    final prev = _undoHistory.removeLast();
    setState(() {
      _items
        ..clear()
        ..addAll(prev.items.map((i) => i.copyWith()));
      _dates
        ..clear()
        ..addAll(prev.dates.map((d) => d.deepCopy()));
      _selectedId = prev.selectedId;
      _selectedDateId = prev.selectedDateId;
    });
    _revision.value++;
  }

  void _redo() {
    if (_redoHistory.isEmpty || _saving) return;
    _undoHistory.add(
      _FillSignSnapshot(
        _items.map((i) => i.copyWith()).toList(growable: false),
        _dates.map((d) => d.deepCopy()).toList(growable: false),
        _selectedId,
        _selectedDateId,
      ),
    );
    final next = _redoHistory.removeLast();
    setState(() {
      _items
        ..clear()
        ..addAll(next.items.map((i) => i.copyWith()));
      _dates
        ..clear()
        ..addAll(next.dates.map((d) => d.deepCopy()));
      _selectedId = next.selectedId;
      _selectedDateId = next.selectedDateId;
    });
    _revision.value++;
  }

  void _onObjectPointerLockChanged(int pointer, bool locked) {
    if (locked) {
      if (_objectPointerIds.add(pointer)) {
        _interaction.setObjectInteractionLocked(true);
      }
    } else {
      if (_objectPointerIds.remove(pointer)) {
        _interaction.setObjectInteractionLocked(_objectPointerIds.isNotEmpty);
      }
    }
  }

  void _replaceDateObject(DocumentEditorObject updated) {
    final index = _dates.indexWhere((d) => d.object.id == updated.id);
    if (index < 0) return;
    setState(() {
      _dates[index] = _dates[index].copyWith(object: updated);
    });
    _revision.value++;
  }

  @override
  void dispose() {
    _interaction.dispose();
    _revision.dispose();
    super.dispose();
  }

  String _dateNow() => formatPdfDate(DateTime.now());

  Future<void> _chooseTool(PdfFillSignTool tool) async {
    PdfSignatureResult? signature;
    if (tool == PdfFillSignTool.signature) {
      signature = await showDialog<PdfSignatureResult>(
        context: context,
        builder: (_) => const PdfSignatureDialog(),
      );
      if (!mounted || signature == null || signature.paths.isEmpty) return;
    }
    setState(() {
      _pendingTool = tool;
      _signaturePaths = signature?.paths;
      if (signature != null) _signatureAspectRatio = signature.aspectRatio;
      _selectedId = null;
      _selectedDateId = null;
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(context.l10n.tapToAddSymbol),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  _PagePoint? _documentPagePoint(Offset documentPoint) {
    if (!_viewer.isReady) return null;
    final rects = _viewer.layout.pageLayouts;
    for (var index = 0; index < rects.length; index++) {
      final rect = rects[index];
      if (rect.contains(documentPoint)) {
        return _PagePoint(
          index,
          Offset(
            ((documentPoint.dx - rect.left) / rect.width).clamp(0.0, 1.0),
            ((documentPoint.dy - rect.top) / rect.height).clamp(0.0, 1.0),
          ),
        );
      }
    }
    return null;
  }

  bool _handleViewerTap(PdfViewerGeneralTapHandlerDetails details) {
    if (_pendingTool case final tool?) {
      final hit = _documentPagePoint(details.documentPosition);
      if (hit == null) return false;
      if (tool == PdfFillSignTool.date) {
        final pagePts = _pagePointsFor(hit.pageIndex);
        final resolved = CreatePdfTextLayout.resolveTextBox(
          DocumentEditorObject(
            id: _id++,
            type: DocumentObjectType.text,
            x: hit.point.dx,
            y: hit.point.dy,
            width: .25,
            height: .06,
            text: _dateNow(),
            fontSize: 18,
            color: Colors.black,
            autoWidth: true,
            autoHeight: true,
            isDate: true,
          ),
          pageWidthPoints: pagePts.width,
          pageHeightPoints: pagePts.height,
        );
        final centered = resolved.copyWith(
          x: (hit.point.dx - resolved.width / 2)
              .clamp(0.0, math.max(0.0, 1.0 - resolved.width))
              .toDouble(),
          y: (hit.point.dy - resolved.height / 2)
              .clamp(0.0, math.max(0.0, 1.0 - resolved.height))
              .toDouble(),
        );
        _recordChange();
        setState(() {
          _dates.add(
            _PlacedDateText(pageIndex: hit.pageIndex, object: centered),
          );
          _selectedDateId = centered.id;
          _selectedId = null;
          _pendingTool = null;
          _signaturePaths = null;
        });
        _revision.value++;
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        return true;
      }
      final item = _newItem(tool, hit);
      _recordChange();
      setState(() {
        _items.add(item);
        _selectedId = item.id;
        _selectedDateId = null;
        _pendingTool = null;
        _signaturePaths = null;
      });
      _revision.value++;
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      return true;
    }
    if (_selectedId != null || _selectedDateId != null) {
      setState(() {
        _selectedId = null;
        _selectedDateId = null;
      });
      _revision.value++;
      return true;
    }
    return false;
  }

  void _selectItem(String itemId) {
    if (_selectedId == itemId && _selectedDateId == null) return;
    setState(() {
      _selectedId = itemId;
      _selectedDateId = null;
    });
    _revision.value++;
  }

  Future<void> _editSelectedDate() async {
    final selected = _selectedDate;
    if (selected == null || _saving) return;
    final edited = await pickFormattedDate(
      context,
      initialDateText: selected.object.text,
    );
    if (!mounted || edited == null) return;
    final current = _selectedDate;
    if (current == null) return;
    final pagePts = _pagePointsFor(current.pageIndex);
    _recordChange();
    _replaceDateObject(
      CreatePdfTextLayout.resolveTextBox(
        current.object.copyWith(text: edited),
        pageWidthPoints: pagePts.width,
        pageHeightPoints: pagePts.height,
      ),
    );
  }

  void _duplicateSelectedDate() {
    final selected = _selectedDate;
    if (selected == null) return;
    _recordChange();
    final obj = selected.object;
    final clone = DocumentEditorObject(
      id: _id++,
      type: DocumentObjectType.text,
      x: (obj.x + .04).clamp(0.0, math.max(0.0, 1.0 - obj.width)),
      y: (obj.y + .04).clamp(0.0, math.max(0.0, 1.0 - obj.height)),
      width: obj.width,
      height: obj.height,
      text: obj.text,
      fontSize: obj.fontSize,
      color: obj.color,
      fontFamily: obj.fontFamily,
      bold: obj.bold,
      italic: obj.italic,
      underline: obj.underline,
      strikethrough: obj.strikethrough,
      alignment: obj.alignment,
      autoWidth: obj.autoWidth,
      autoHeight: obj.autoHeight,
      isDate: obj.isDate,
    );
    setState(() {
      _dates.add(_PlacedDateText(pageIndex: selected.pageIndex, object: clone));
      _selectedDateId = clone.id;
      _selectedId = null;
    });
    _revision.value++;
  }

  void _deleteSelectedDate() {
    if (_selectedDateId == null) return;
    _recordChange();
    setState(() {
      _dates.removeWhere((d) => d.object.id == _selectedDateId);
      _selectedDateId = null;
    });
    _revision.value++;
  }

  void _replaceItem(PdfFillSignItem updated) {
    final index = _items.indexWhere((item) => item.id == updated.id);
    if (index < 0) return;
    setState(() => _items[index] = updated);
    _revision.value++;
  }

  void _rotateSelectedItem() {
    final item = _selectedItem;
    if (item == null || !item.supportsRotate) return;
    final pagePts = _pagePointsFor(item.pageIndex);
    _recordChange();
    _replaceItem(
      item.rotateLine45(pageAspectRatio: pagePts.width / pagePts.height),
    );
  }

  void _duplicateSelectedItem() {
    final item = _selectedItem;
    if (item == null) return;
    _recordChange();
    final clone = item.duplicateWithId(
      '${DateTime.now().microsecondsSinceEpoch}_${_id++}',
    );
    setState(() {
      _items.add(clone);
      _selectedId = clone.id;
      _selectedDateId = null;
    });
    _revision.value++;
  }

  PdfFillSignItem _newItem(PdfFillSignTool tool, _PagePoint hit) {
    final paths = switch (tool) {
      PdfFillSignTool.signature => _signaturePaths ?? const <List<Offset>>[],
      PdfFillSignTool.check => [
        [
          const Offset(.08, .52),
          const Offset(.38, .84),
          const Offset(.92, .12),
        ],
      ],
      PdfFillSignTool.cross => [
        [const Offset(.15, .15), const Offset(.85, .85)],
        [const Offset(.85, .15), const Offset(.15, .85)],
      ],
      PdfFillSignTool.square => [
        [
          const Offset(.12, .12),
          const Offset(.88, .12),
          const Offset(.88, .88),
          const Offset(.12, .88),
          const Offset(.12, .12),
        ],
      ],
      PdfFillSignTool.circle => const <List<Offset>>[],
      PdfFillSignTool.line => [
        [const Offset(.04, .5), const Offset(.96, .5)],
      ],
      PdfFillSignTool.date => const <List<Offset>>[],
    };
    final page = _viewer.document.pages[hit.pageIndex];
    final pageAspect = page.width / page.height;
    var width = tool == PdfFillSignTool.line
        ? .24
        : tool == PdfFillSignTool.signature
        ? .28
        : .10;
    final sourceAspect = tool == PdfFillSignTool.line
        ? 4.0
        : tool == PdfFillSignTool.signature
        ? _signatureAspectRatio
        : 1.0;
    var height = tool == PdfFillSignTool.line
        ? .05
        : width * pageAspect / sourceAspect;
    if (tool != PdfFillSignTool.line && height > .6) {
      height = .6;
      width = height / pageAspect * sourceAspect;
    }
    Offset? lineStart;
    Offset? lineEnd;
    Offset center;
    if (tool == PdfFillSignTool.line) {
      const halfSpan = .12;
      final cx = hit.point.dx.clamp(halfSpan, 1.0 - halfSpan);
      final cy = hit.point.dy.clamp(.04, .96);
      lineStart = Offset(cx - halfSpan, cy);
      lineEnd = Offset(cx + halfSpan, cy);
      center = Offset(cx, cy);
    } else {
      center = Offset(
        hit.point.dx.clamp(width / 2, 1 - width / 2),
        hit.point.dy.clamp(height / 2, 1 - height / 2),
      );
    }
    return PdfFillSignItem(
      id: '${DateTime.now().microsecondsSinceEpoch}_${_id++}',
      pageIndex: hit.pageIndex,
      tool: tool,
      center: center,
      width: width,
      height: height,
      paths: paths,
      color: const Color(0xFF111111),
      strokeWidth: .045,
      sourceAspectRatio: sourceAspect,
      lineStart: lineStart,
      lineEnd: lineEnd,
    );
  }

  void _deleteSelected() {
    if (_selectedId == null) return;
    _recordChange();
    setState(() {
      _items.removeWhere((item) => item.id == _selectedId);
      _selectedId = null;
    });
    _revision.value++;
  }

  List<List<PdfInkStroke>> _strokesForExport() {
    final pages = _viewer.document.pages;
    final result = List.generate(pages.length, (_) => <PdfInkStroke>[]);
    for (final item in _items) {
      final page = pages[item.pageIndex];
      final widthPx = item.tool == PdfFillSignTool.line
          ? page.width * .12
          : page.width * item.width;
      for (final points in item.toExportNormalizedPaths()) {
        result[item.pageIndex].add(
          PdfInkStroke(
            points: points,
            color: item.color,
            width: math.max(1.0, widthPx * item.strokeWidth),
          ),
        );
      }
    }
    return result;
  }

  Future<void> _save() async {
    if (_saving || (_items.isEmpty && _dates.isEmpty)) return;
    setState(() => _saving = true);
    try {
      final pageTexts = List.generate(
        _viewer.document.pages.length,
        (_) => <Map<String, Object>>[],
      );
      for (final entry in _dates) {
        final obj = entry.object;
        pageTexts[entry.pageIndex].add({
          'text': obj.text,
          'x': obj.x,
          'y': obj.y,
          'width': obj.width,
          'height': obj.height,
          'fontSize': obj.fontSize,
          'color': obj.color.toARGB32(),
          'bold': obj.bold,
          'italic': obj.italic,
          'underline': obj.underline,
          'strikethrough': obj.strikethrough,
          'fontFamily': obj.fontFamily,
          'alignment': obj.alignment.name,
        });
      }
      final path = await PdfAnnotationService.saveAnnotatedCopy(
        sourcePath: widget.filePath,
        pageStrokes: _strokesForExport(),
        pageTexts: pageTexts,
        outputSuffix: '_Filled',
      );
      if (!mounted) return;
      final successTitle = context.l10n.pdfFilledSignedSuccessfully;
      await AdService.showInterstitial();
      if (!mounted) return;
      await Navigator.of(context).pushReplacement<void, void>(
        MaterialPageRoute<void>(
          builder: (_) => PdfSuccessScreen(
            filePath: path,
            fileName: p.basename(path),
            successTitle: successTitle,
          ),
        ),
      );
    } on FormatException catch (error) {
      _message(_localizedSaveError(error.message));
    } on FileSystemException catch (error) {
      _message(_localizedSaveError(error.message));
    } on PlatformException catch (error) {
      if (!mounted) return;
      _message(
        error.message == null
            ? context.l10n.couldNotSaveFilledPdf
            : _localizedSaveError(error.message!),
      );
    } catch (error) {
      debugPrint('Fill & Sign export failed: $error');
      if (mounted) _message(context.l10n.couldNotSavePdfOriginalUnchanged);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String _localizedSaveError(String message) {
    if (!mounted) return message;
    final l10n = context.l10n;
    return switch (message) {
      'Add an annotation before saving.' => l10n.addAnnotationBeforeSaving,
      'The selected PDF is unavailable.' => l10n.selectedPdfUnavailable,
      'PDFium did not create a valid PDF.' => l10n.invalidAnnotatedPdf,
      'The annotated PDF failed page-count validation.' =>
        l10n.annotatedPdfPageCountInvalid,
      'This PDF could not be opened for annotation. It may be protected or damaged.' =>
        l10n.pdfCouldNotOpenForAnnotation,
      'The PDF pages changed while the annotation editor was open.' =>
        l10n.pdfPagesChangedDuringAnnotation,
      'PDFium could not save the annotated copy.' =>
        l10n.couldNotSaveAnnotatedCopy,
      _ => _localizedPageError(message) ?? message,
    };
  }

  String? _localizedPageError(String message) {
    final load = RegExp(r'^Could not load PDF page (\d+)\.$')
        .firstMatch(message);
    if (load != null) {
      return context.l10n.couldNotLoadPdfPage(int.parse(load[1]!));
    }
    final finalize = RegExp(r'^Could not finalize page (\d+)\.$')
        .firstMatch(message);
    if (finalize != null) {
      return context.l10n.couldNotFinalizePdfPage(int.parse(finalize[1]!));
    }
    return null;
  }

  void _message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  List<Widget> _pageOverlay(BuildContext context, Rect pageRect, PdfPage page) {
    final pageIndex = _viewer.document.pages.indexOf(page);
    final pageAspect = page.width / page.height;
    return [
      ValueListenableBuilder<int>(
        valueListenable: _revision,
        builder: (context, _, _) {
          final pageItems = _items
              .where((item) => item.pageIndex == pageIndex)
              .toList(growable: false);
          final pageDates = _dates
              .where((entry) => entry.pageIndex == pageIndex)
              .toList(growable: false);
          return Stack(
            fit: StackFit.expand,
            clipBehavior: Clip.none,
            children: [
              for (final item in pageItems)
                if (item.tool == PdfFillSignTool.line)
                  SharedLineObjectOverlay(
                    listenerKey: ValueKey('fill-item-${item.id}'),
                    handleKeyPrefix: 'fill-item-${item.id}',
                    lineStart: item.effectiveLineStart,
                    lineEnd: item.effectiveLineEnd,
                    color: item.color,
                    strokeWidthPx: math.max(
                      1.5,
                      pageRect.width * .12 * item.strokeWidth,
                    ),
                    pageSize: pageRect.size,
                    selected: item.id == _selectedId,
                    ignorePointer: _pendingTool != null,
                    onPointerLockChanged: _onObjectPointerLockChanged,
                    onTap: () => _selectItem(item.id),
                    onTransformStart: () {
                      _recordChange();
                      _selectItem(item.id);
                    },
                    onUpdateEndpoints: (start, end) =>
                        _replaceItem(item.copyWithLineEndpoints(start, end)),
                  )
                else
                  SharedBoxObjectOverlay(
                    listenerKey: ValueKey('fill-item-${item.id}'),
                    handleKeyPrefix: 'fill-item-${item.id}',
                    rect: item.normalizedRect,
                    aspectRatio: item.effectiveAspectRatio(pageAspect),
                    lockAspectRatio: item.lockAspectRatio,
                    pageSize: pageRect.size,
                    selected: item.id == _selectedId,
                    ignorePointer: _pendingTool != null,
                    onPointerLockChanged: _onObjectPointerLockChanged,
                    onTap: () => _selectItem(item.id),
                    onTransformStart: () {
                      _recordChange();
                      _selectItem(item.id);
                    },
                    onUpdateRect: (updatedRect) =>
                        _replaceItem(item.copyWithNormalizedRect(updatedRect)),
                    child: CustomPaint(painter: PdfFillSignShapePainter(item)),
                  ),
              for (final entry in pageDates)
                PdfEditableTextOverlayBox(
                  listenerKey: ValueKey('fill-date-${entry.object.id}'),
                  object: entry.object,
                  pageSize: pageRect.size,
                  pageWidthPoints: page.width,
                  pageHeightPoints: page.height,
                  selected: entry.object.id == _selectedDateId,
                  ignorePointer: _pendingTool != null,
                  onPointerLockChanged: _onObjectPointerLockChanged,
                  onTap: () {
                    if (_selectedDateId == entry.object.id) {
                      _editSelectedDate();
                    } else {
                      setState(() {
                        _selectedDateId = entry.object.id;
                        _selectedId = null;
                      });
                      _revision.value++;
                    }
                  },
                  onTransformStart: () {
                    _recordChange();
                    setState(() {
                      _selectedDateId = entry.object.id;
                      _selectedId = null;
                    });
                  },
                  onUpdateObject: _replaceDateObject,
                ),
            ],
          );
        },
      ),
    ];
  }

  Widget _toolbarButton(PdfFillSignTool tool) {
    final active = _pendingTool == tool;
    return Expanded(
      child: InkWell(
        onTap: _saving ? null : () => _chooseTool(tool),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 9),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 42,
                height: 38,
                decoration: BoxDecoration(
                  color: active ? AppColors.selectedBlue : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  _toolIcons[tool],
                  color: active
                      ? AppColors.textWhite
                      : AppTheme.textPrimaryOf(context),
                  size: 23,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _toolLabel(context, tool),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: active
                      ? AppColors.selectedBlue
                      : AppTheme.textPrimaryOf(context),
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => DiscardChangesGuard(
    hasChanges:
        _undoHistory.isNotEmpty || _items.isNotEmpty || _dates.isNotEmpty,
    isBusy: _saving,
    child: AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.overlayStyleOf(context),
      child: Scaffold(
        backgroundColor: AppTheme.backgroundOf(context),
        body: SafeArea(
          child: Column(
            children: [
              SizedBox(
                height: 56,
                child: Row(
                  children: [
                    IconButton(
                      tooltip: context.l10n.back,
                      onPressed: _saving
                          ? null
                          : () => Navigator.of(context).maybePop(),
                      icon: Icon(
                        Icons.arrow_back_ios_new,
                        size: 18,
                        color: AppTheme.textPrimaryOf(context),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        widget.fileName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppTheme.textPrimaryOf(context),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (_undoHistory.isNotEmpty || _redoHistory.isNotEmpty) ...[
                      IconButton(
                        tooltip: context.l10n.undo,
                        onPressed: _undoHistory.isEmpty || _saving
                            ? null
                            : _undo,
                        icon: Icon(
                          Icons.undo,
                          color: _undoHistory.isEmpty
                              ? AppColors.mainGrey
                              : AppTheme.textPrimaryOf(context),
                          size: 20,
                        ),
                      ),
                      IconButton(
                        tooltip: context.l10n.redo,
                        onPressed: _redoHistory.isEmpty || _saving
                            ? null
                            : _redo,
                        icon: Icon(
                          Icons.redo,
                          color: _redoHistory.isEmpty
                              ? AppColors.mainGrey
                              : AppTheme.textPrimaryOf(context),
                          size: 20,
                        ),
                      ),
                    ],
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: EditorConfirmButton(
                        tooltip: context.l10n.done,
                        onPressed: (_items.isEmpty && _dates.isEmpty) || _saving
                            ? null
                            : _save,
                        isLoading: _saving,
                      ),
                    ),
                  ],
                ),
              ),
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
                      onTap: _handleViewerTap,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: BottomAdBar(
          child: Container(
            color: AppTheme.cardOf(context),
            padding: const EdgeInsets.fromLTRB(4, 6, 4, 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_selectedDate case final selectedDate?) ...[
                  PdfTextFormatPanel(
                    object: selectedDate.object,
                    pageWidthPoints: _pagePointsFor(selectedDate.pageIndex)
                        .width,
                    pageHeightPoints: _pagePointsFor(selectedDate.pageIndex)
                        .height,
                    onCommitChangeStart: _recordChange,
                    onChanged: _replaceDateObject,
                  ),
                  PdfTextObjectActionsBar(
                    onEdit: _editSelectedDate,
                    onDuplicate: _duplicateSelectedDate,
                    onDelete: _deleteSelectedDate,
                  ),
                ] else if (_selectedItem != null)
                  ValueListenableBuilder<int>(
                    valueListenable: _revision,
                    builder: (context, _, _) {
                      final current = _selectedItem;
                      if (current == null) return const SizedBox.shrink();
                      final pagePts = _pagePointsFor(current.pageIndex);
                      final pageAspect = pagePts.width / pagePts.height;
                      return SharedObjectBottomControls(
                        sliderValue: current.sliderValue(
                          pageAspectRatio: pageAspect,
                        ),
                        onSliderChangeStart: _recordChange,
                        onSliderChanged: (value) => _replaceItem(
                          current.applySliderValue(
                            value,
                            pageAspectRatio: pageAspect,
                          ),
                        ),
                        onRotate: current.supportsRotate
                            ? _rotateSelectedItem
                            : null,
                        onDuplicate: _duplicateSelectedItem,
                        onDelete: _deleteSelected,
                      );
                    },
                  ),
                Row(
                  children: [for (final tool in _tools) _toolbarButton(tool)],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _PagePoint {
  const _PagePoint(this.pageIndex, this.point);
  final int pageIndex;
  final Offset point;
}

class PdfSignatureDialog extends StatefulWidget {
  const PdfSignatureDialog({super.key});
  @override
  State<PdfSignatureDialog> createState() => _PdfSignatureDialogState();
}

class _PdfSignatureDialogState extends State<PdfSignatureDialog> {
  final List<List<Offset>> _paths = [];
  List<Offset>? _current;

  Offset _normalize(Offset point, Size size) => Offset(
    (point.dx / size.width).clamp(0.0, 1.0),
    (point.dy / size.height).clamp(0.0, 1.0),
  );

  @override
  Widget build(BuildContext context) {
    final strokeColor = AppTheme.textPrimaryOf(context);
    return AlertDialog(
      backgroundColor: AppTheme.cardOf(context),
      title: Text(
        context.l10n.createSignature,
        style: TextStyle(color: strokeColor),
      ),
      content: SizedBox(
        width: 320,
        height: 170,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final size = constraints.biggest;
            return GestureDetector(
              onPanStart: (details) => setState(() {
                _current = [_normalize(details.localPosition, size)];
                _paths.add(_current!);
              }),
              onPanUpdate: (details) => setState(
                () => _current?.add(_normalize(details.localPosition, size)),
              ),
              onPanEnd: (_) => _current = null,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppTheme.backgroundOf(context),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.mainGrey),
                ),
                child: CustomPaint(
                  painter: _SignaturePainter(_paths, strokeColor),
                  size: size,
                ),
              ),
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => setState(_paths.clear),
          child: Text(context.l10n.clear),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(
          onPressed: _paths.isEmpty
              ? null
              : () => Navigator.pop(context, _normalizedSignature()),
          child: Text(context.l10n.useSignature),
        ),
      ],
    );
  }

  PdfSignatureResult _normalizedSignature() {
    final all = _paths.expand((path) => path).toList();
    if (all.isEmpty) {
      return const PdfSignatureResult(paths: [], aspectRatio: 2.5);
    }
    final left = all.map((p) => p.dx).reduce(math.min);
    final right = all.map((p) => p.dx).reduce(math.max);
    final top = all.map((p) => p.dy).reduce(math.min);
    final bottom = all.map((p) => p.dy).reduce(math.max);
    final width = math.max(.001, right - left);
    final height = math.max(.001, bottom - top);
    return PdfSignatureResult(
      paths: [
        for (final path in _paths)
          [
            for (final point in path)
              Offset((point.dx - left) / width, (point.dy - top) / height),
          ],
      ],
      aspectRatio: width / height,
    );
  }
}

class PdfSignatureResult {
  const PdfSignatureResult({required this.paths, required this.aspectRatio});
  final List<List<Offset>> paths;
  final double aspectRatio;
}

class _SignaturePainter extends CustomPainter {
  const _SignaturePainter(this.paths, this.strokeColor);
  final List<List<Offset>> paths;
  final Color strokeColor;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final points in paths) {
      if (points.isEmpty) continue;
      final path = Path()
        ..moveTo(points.first.dx * size.width, points.first.dy * size.height);
      for (final point in points.skip(1)) {
        path.lineTo(point.dx * size.width, point.dy * size.height);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SignaturePainter oldDelegate) => true;
}
