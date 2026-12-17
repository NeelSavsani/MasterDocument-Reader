import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:masterdocumentreader/models/document_editor_objects.dart';
import 'package:masterdocumentreader/models/pdf_fill_sign_item.dart';
import 'package:masterdocumentreader/models/pdf_ink_stroke.dart';
import 'package:masterdocumentreader/screens/image_tools/pdf_success_screen.dart';
import 'package:masterdocumentreader/screens/image_tools/text_editor_screen.dart'
    show ImageEditorTextInputDialog;
import 'package:masterdocumentreader/services/create_pdf_text_layout.dart';
import 'package:masterdocumentreader/services/pdf_annotation_service.dart';
import 'package:masterdocumentreader/services/pdf_interaction_controller.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/widgets/shared_text_editor_controls.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';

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
  static const _toolLabels = <PdfFillSignTool, String>{
    PdfFillSignTool.signature: 'Signature',
    PdfFillSignTool.date: 'Date',
    PdfFillSignTool.check: 'Check',
    PdfFillSignTool.cross: 'Cross',
    PdfFillSignTool.square: 'Square',
    PdfFillSignTool.line: 'Line',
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
  final Set<int> _textPointerIds = {};
  PdfFillSignTool? _pendingTool;
  String? _selectedId;
  int? _selectedDateId;
  List<List<Offset>>? _signaturePaths;
  double _signatureAspectRatio = 2.5;
  bool _saving = false;
  int _id = 0;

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

  String _dateNow() {
    final now = DateTime.now();
    String two(int value) => value.toString().padLeft(2, '0');
    return '${now.year}-${two(now.month)}-${two(now.day)}';
  }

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
        const SnackBar(
          content: Text('Tap anywhere to add a symbol'),
          duration: Duration(seconds: 2),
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
            color: const Color(0xFF111111),
            autoWidth: true,
            autoHeight: true,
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
          _dates.add(_PlacedDateText(pageIndex: hit.pageIndex, object: centered));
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
    final edited = await showDialog<String>(
      context: context,
      builder: (_) => ImageEditorTextInputDialog(initial: selected.object.text),
    );
    if (!mounted || edited == null || edited.trim().isEmpty) return;
    final current = _selectedDate;
    if (current == null) return;
    final pagePts = _pagePointsFor(current.pageIndex);
    _recordChange();
    _replaceDateObject(
      CreatePdfTextLayout.resolveTextBox(
        current.object.copyWith(text: edited.trim()),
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

  void _dragItem(String itemId, Offset delta, Size pageSize) {
    if (pageSize.width <= 0 || pageSize.height <= 0) return;
    final index = _items.indexWhere((item) => item.id == itemId);
    if (index < 0) return;
    final old = _items[index];
    _items[index] = old.copyWith(
      center: Offset(
        (old.center.dx + delta.dx / pageSize.width).clamp(
          old.width / 2,
          1 - old.width / 2,
        ),
        (old.center.dy + delta.dy / pageSize.height).clamp(
          old.height / 2,
          1 - old.height / 2,
        ),
      ),
    );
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
      PdfFillSignTool.line => [
        [const Offset(.04, .5), const Offset(.96, .5)],
      ],
      PdfFillSignTool.date => const <List<Offset>>[],
    };
    var width = tool == PdfFillSignTool.signature ? .28 : .13;
    final page = _viewer.document.pages[hit.pageIndex];
    var height = tool == PdfFillSignTool.signature
        ? width * page.width / page.height / _signatureAspectRatio
        : .075;
    if (height > .6) {
      height = .6;
      width = height * page.height / page.width * _signatureAspectRatio;
    }
    return PdfFillSignItem(
      id: '${DateTime.now().microsecondsSinceEpoch}_${_id++}',
      pageIndex: hit.pageIndex,
      tool: tool,
      center: hit.point,
      width: width,
      height: height,
      paths: paths,
      color: const Color(0xFF111111),
      strokeWidth: .045,
    );
  }

  void _resizeSelected(double factor) {
    final index = _items.indexWhere((item) => item.id == _selectedId);
    if (index < 0) return;
    _recordChange();
    setState(() {
      final item = _items[index];
      final width = (item.width * factor).clamp(.035, .85).toDouble();
      final height = (item.height * factor).clamp(.02, .6).toDouble();
      _items[index] = item.copyWith(
        width: width,
        height: height,
        center: Offset(
          item.center.dx.clamp(width / 2, 1 - width / 2),
          item.center.dy.clamp(height / 2, 1 - height / 2),
        ),
      );
    });
    _revision.value++;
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
      for (final path in item.paths) {
        if (path.isEmpty) continue;
        final points = path
            .map(
              (point) => Offset(
                (item.center.dx + (point.dx - .5) * item.width).clamp(0.0, 1.0),
                (item.center.dy + (point.dy - .5) * item.height).clamp(
                  0.0,
                  1.0,
                ),
              ),
            )
            .toList(growable: false);
        result[item.pageIndex].add(
          PdfInkStroke(
            points: List.unmodifiable(points),
            color: item.color,
            width: math.max(1.0, page.width * item.width * item.strokeWidth),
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
      await Navigator.of(context).pushReplacement<void, void>(
        MaterialPageRoute<void>(
          builder: (_) => PdfSuccessScreen(
            filePath: path,
            fileName: p.basename(path),
            successTitle: 'PDF Filled & Signed Successfully',
          ),
        ),
      );
    } on FormatException catch (error) {
      _message(error.message);
    } on FileSystemException catch (error) {
      _message(error.message);
    } on PlatformException catch (error) {
      _message(error.message ?? 'Could not save the filled PDF.');
    } catch (error) {
      debugPrint('Fill & Sign export failed: $error');
      _message('Could not save this PDF. The original file was not changed.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  List<Widget> _pageOverlay(BuildContext context, Rect pageRect, PdfPage page) {
    final pageIndex = _viewer.document.pages.indexOf(page);
    final localPageRect = Offset.zero & pageRect.size;
    return [
      Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.none,
        children: [
          IgnorePointer(
            child: CustomPaint(
              painter: _FillSignPainter(
                itemsForPage: () =>
                    _items.where((item) => item.pageIndex == pageIndex).toList(),
                selectedIdProvider: () => _selectedId,
                rect: localPageRect,
                revision: _revision,
              ),
            ),
          ),
          ValueListenableBuilder<int>(
            valueListenable: _revision,
            builder: (context, _, _) {
              final pageItems = _items
                  .where((item) => item.pageIndex == pageIndex)
                  .toList(growable: false);
              final pageDates = _dates
                  .where((entry) => entry.pageIndex == pageIndex)
                  .toList(growable: false);
              PdfFillSignItem? selected;
              for (final item in pageItems) {
                if (item.id == _selectedId) {
                  selected = item;
                  break;
                }
              }
              return Stack(
                fit: StackFit.expand,
                clipBehavior: Clip.none,
                children: [
                  if (_pendingTool == null)
                    for (final item in pageItems)
                      Positioned.fromRect(
                        rect: Rect.fromCenter(
                          center: Offset(
                            item.center.dx * pageRect.width,
                            item.center.dy * pageRect.height,
                          ),
                          width: math.max(36.0, item.width * pageRect.width),
                          height: math.max(36.0, item.height * pageRect.height),
                        ),
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => _selectItem(item.id),
                          onPanStart: (_) {
                            _recordChange();
                            _selectItem(item.id);
                            _interaction.setObjectInteractionLocked(true);
                          },
                          onPanUpdate: (details) =>
                              _dragItem(item.id, details.delta, pageRect.size),
                          onPanEnd: (_) =>
                              _interaction.setObjectInteractionLocked(false),
                          onPanCancel: () =>
                              _interaction.setObjectInteractionLocked(false),
                          child: const SizedBox.expand(),
                        ),
                      ),
                  if (_pendingTool == null)
                    for (final entry in pageDates)
                      PdfEditableTextOverlayBox(
                        listenerKey: ValueKey('fill-date-${entry.object.id}'),
                        object: entry.object,
                        pageSize: pageRect.size,
                        pageWidthPoints: page.width,
                        pageHeightPoints: page.height,
                        selected: entry.object.id == _selectedDateId,
                        ignorePointer: false,
                        onPointerLockChanged: (pointer, locked) {
                          if (locked) {
                            if (_textPointerIds.add(pointer)) {
                              _interaction.setObjectInteractionLocked(true);
                            }
                          } else {
                            if (_textPointerIds.remove(pointer)) {
                              _interaction.setObjectInteractionLocked(
                                _textPointerIds.isNotEmpty,
                              );
                            }
                          }
                        },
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
                  if (selected != null)
                    Positioned(
                      left: (selected.center.dx * pageRect.width - 72).clamp(
                        0.0,
                        math.max(0, pageRect.width - 144),
                      ),
                      top:
                          (selected.center.dy * pageRect.height -
                                  selected.height * pageRect.height / 2 -
                                  47)
                              .clamp(0.0, math.max(0, pageRect.height - 40)),
                      child: Material(
                        color: AppColors.cardBackground,
                        borderRadius: BorderRadius.circular(22),
                        elevation: 5,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _floatingButton(
                              Icons.add,
                              'Increase size',
                              () => _resizeSelected(1.15),
                            ),
                            _floatingButton(
                              Icons.remove,
                              'Decrease size',
                              () => _resizeSelected(.87),
                            ),
                            _floatingButton(
                              Icons.delete_outline,
                              'Delete',
                              _deleteSelected,
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    ];
  }

  Widget _floatingButton(IconData icon, String label, VoidCallback action) =>
      IconButton(
        tooltip: label,
        visualDensity: VisualDensity.compact,
        onPressed: action,
        icon: Icon(icon, color: Colors.white, size: 19),
      );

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
                child: Icon(_toolIcons[tool], color: Colors.white, size: 23),
              ),
              const SizedBox(height: 4),
              Text(
                _toolLabels[tool]!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: active ? AppColors.selectedBlue : AppColors.textWhite,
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
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: const SystemUiOverlayStyle(
      statusBarColor: AppColors.cardBackground,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.mainBackground,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
    child: Scaffold(
      backgroundColor: AppColors.mainBackground,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 56,
              child: Row(
                children: [
                  IconButton(
                    onPressed: _saving
                        ? null
                        : () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.arrow_back_ios_new,
                      size: 18,
                      color: Colors.white,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      widget.fileName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (_undoHistory.isNotEmpty || _redoHistory.isNotEmpty) ...[
                    IconButton(
                      tooltip: 'Undo',
                      onPressed: _undoHistory.isEmpty || _saving ? null : _undo,
                      icon: Icon(
                        Icons.undo,
                        color: _undoHistory.isEmpty
                            ? AppColors.mainGrey
                            : Colors.white,
                        size: 20,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Redo',
                      onPressed: _redoHistory.isEmpty || _saving ? null : _redo,
                      icon: Icon(
                        Icons.redo,
                        color: _redoHistory.isEmpty
                            ? AppColors.mainGrey
                            : Colors.white,
                        size: 20,
                      ),
                    ),
                  ],
                  TextButton(
                    onPressed:
                        (_items.isEmpty && _dates.isEmpty) || _saving
                        ? null
                        : _save,
                    child: _saving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Done'),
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
                    backgroundColor: AppColors.mainBackground,
                    pageOverlaysBuilder: _pageOverlay,
                    onTap: _handleViewerTap,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          color: AppColors.cardBackground,
          padding: const EdgeInsets.fromLTRB(4, 6, 4, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_selectedDate case final selectedDate?) ...[
                PdfTextFormatPanel(
                  object: selectedDate.object,
                  pageWidthPoints: _pagePointsFor(selectedDate.pageIndex).width,
                  pageHeightPoints:
                      _pagePointsFor(selectedDate.pageIndex).height,
                  onCommitChangeStart: _recordChange,
                  onChanged: _replaceDateObject,
                ),
                PdfTextObjectActionsBar(
                  onEdit: _editSelectedDate,
                  onDuplicate: _duplicateSelectedDate,
                  onDelete: _deleteSelectedDate,
                ),
              ],
              Row(
                children: [for (final tool in _tools) _toolbarButton(tool)],
              ),
            ],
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

class _FillSignPainter extends CustomPainter {
  const _FillSignPainter({
    required this.itemsForPage,
    required this.selectedIdProvider,
    required this.rect,
    required this.revision,
  }) : super(repaint: revision);

  final List<PdfFillSignItem> Function() itemsForPage;
  final String? Function() selectedIdProvider;
  final Rect rect;
  final Listenable revision;

  @override
  void paint(Canvas canvas, Size size) {
    final items = itemsForPage();
    final selectedId = selectedIdProvider();
    for (final item in items) {
      final box = Rect.fromCenter(
        center: Offset(
          rect.left + rect.width * item.center.dx,
          rect.top + rect.height * item.center.dy,
        ),
        width: item.width * rect.width,
        height: item.height * rect.height,
      );
      final paint = Paint()
        ..color = item.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(
          1.5,
          math.min(box.width, box.height) * item.strokeWidth,
        )
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      for (final points in item.paths) {
        if (points.isEmpty) continue;
        final path = Path()
          ..moveTo(
            box.left + points.first.dx * box.width,
            box.top + points.first.dy * box.height,
          );
        for (final point in points.skip(1)) {
          path.lineTo(
            box.left + point.dx * box.width,
            box.top + point.dy * box.height,
          );
        }
        canvas.drawPath(path, paint);
      }
      if (item.id == selectedId) {
        canvas.drawRect(
          box.inflate(4),
          Paint()
            ..color = AppColors.selectedBlue
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
      }
    }
  }

  @override
  bool? hitTest(Offset position) => false;

  @override
  bool shouldRepaint(covariant _FillSignPainter oldDelegate) =>
      oldDelegate.rect != rect || oldDelegate.revision != revision;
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
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: AppColors.cardBackground,
    title: const Text(
      'Create signature',
      style: TextStyle(color: Colors.white),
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
                color: AppColors.mainBackground,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.mainGrey),
              ),
              child: CustomPaint(
                painter: _SignaturePainter(_paths),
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
        child: const Text('Clear'),
      ),
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: _paths.isEmpty
            ? null
            : () => Navigator.pop(context, _normalizedSignature()),
        child: const Text('Use signature'),
      ),
    ],
  );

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
  const _SignaturePainter(this.paths);
  final List<List<Offset>> paths;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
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
