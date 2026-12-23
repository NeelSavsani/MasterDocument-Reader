import 'dart:io';

import 'package:material_symbols_icons/symbols.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:masterdocumentreader/l10n/l10n_extension.dart';
import 'package:masterdocumentreader/models/pdf_ink_stroke.dart';
import 'package:masterdocumentreader/screens/image_tools/pdf_success_screen.dart';
import 'package:masterdocumentreader/services/pdf_annotation_drawing.dart';
import 'package:masterdocumentreader/services/pdf_annotation_service.dart';
import 'package:masterdocumentreader/services/pdf_interaction_controller.dart';
import 'package:masterdocumentreader/services/pdf_live_annotation_controller.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/theme/app_theme.dart';
import 'package:masterdocumentreader/widgets/discard_changes_guard.dart';
import 'package:masterdocumentreader/widgets/editor_confirm_button.dart';
import 'package:masterdocumentreader/widgets/common/app_color_picker.dart';
import 'package:masterdocumentreader/widgets/pdf_annotation_controls.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';
import 'package:masterdocumentreader/services/ad_service.dart';
import 'package:masterdocumentreader/widgets/anchored_banner_ad.dart';

class PdfAnnotateScreen extends StatefulWidget {
  const PdfAnnotateScreen({
    super.key,
    required this.filePath,
    required this.fileName,
  });

  final String filePath;
  final String fileName;

  @override
  State<PdfAnnotateScreen> createState() => _PdfAnnotateScreenState();
}

class _PdfAnnotateScreenState extends State<PdfAnnotateScreen> {
  static const _palette = <Color>[
    Color(0xFFE53935),
    Color(0xFF2196F3),
    Color(0xFF4CAF50),
    Color(0xFFFFD600),
    Color(0xFF111111),
  ];

  final PdfViewerController _viewerController = PdfViewerController();
  final PdfInteractionController _interaction = PdfInteractionController();
  final PdfLiveAnnotationController _liveAnnotations =
      PdfLiveAnnotationController();
  final Set<int> _activePointers = {};
  Color _brushColor = const Color(0xFFE53935);
  bool _hasSelectedColor = false;
  double _brushSize = 3.0;
  double _eraserSize = 20.0;
  bool _eraseMode = false;
  bool _saving = false;
  int _pageCount = 0;
  int? _lastPageNumber;
  int _currentPageIndex = 0;
  int _activeAnnotationPage = 0;

  bool get _hasAnnotations =>
      _liveAnnotations.hasAnyStrokes || _liveAnnotations.hasUndoHistory;

  @override
  void initState() {
    super.initState();
    _viewerController.addListener(_onViewerChanged);
    _interaction.addListener(_onInteractionChanged);
  }

  void _onViewerChanged() {
    final pageNumber = _viewerController.pageNumber;
    if (pageNumber != null && pageNumber != _lastPageNumber && mounted) {
      _lastPageNumber = pageNumber;
      _currentPageIndex = pageNumber - 1;
      _activeAnnotationPage = _currentPageIndex;
      setState(() {});
    }
  }

  void _onInteractionChanged() {
    if (!_interaction.canDraw) {
      _liveAnnotations.cancelActive();
    }
  }

  @override
  void dispose() {
    _viewerController.removeListener(_onViewerChanged);
    _interaction
      ..removeListener(_onInteractionChanged)
      ..dispose();
    _liveAnnotations.dispose();
    super.dispose();
  }

  void _onViewerReady(PdfDocument document, PdfViewerController controller) {
    _pageCount = document.pages.length;
    _liveAnnotations.initializePages(_pageCount);
    _currentPageIndex = (controller.pageNumber ?? 1) - 1;
    _activeAnnotationPage = _currentPageIndex;
    _lastPageNumber = _currentPageIndex + 1;
    if (mounted) setState(() {});
  }

  ({int pageIndex, Offset point})? _pageAt(Offset globalPosition) {
    if (!_viewerController.isReady) return null;
    final documentPosition = _viewerController.globalToDocument(globalPosition);
    if (documentPosition == null) return null;
    final pageRects = _viewerController.layout.pageLayouts;
    for (var i = 0; i < pageRects.length; i++) {
      final rect = pageRects[i];
      if (!rect.contains(documentPosition)) continue;
      return (
        pageIndex: i,
        point: Offset(
          ((documentPosition.dx - rect.left) / rect.width).clamp(0.0, 1.0),
          ((documentPosition.dy - rect.top) / rect.height).clamp(0.0, 1.0),
        ),
      );
    }
    return null;
  }

  Offset? _clampedPointOnPage(Offset globalPosition, int pageIndex) {
    if (!_viewerController.isReady) return null;
    final documentPosition = _viewerController.globalToDocument(globalPosition);
    if (documentPosition == null) return null;
    final pageRects = _viewerController.layout.pageLayouts;
    if (pageIndex < 0 || pageIndex >= pageRects.length) return null;
    final rect = pageRects[pageIndex];
    return Offset(
      ((documentPosition.dx - rect.left) / rect.width).clamp(0.0, 1.0),
      ((documentPosition.dy - rect.top) / rect.height).clamp(0.0, 1.0),
    );
  }

  void _handlePointerDown(PointerDownEvent event) {
    _activePointers.add(event.pointer);
    if (!_interaction.canDraw || !_viewerController.isReady) return;
    if (_activePointers.length > 1) {
      _liveAnnotations.cancelActive();
      return;
    }
    final hit = _pageAt(event.position);
    if (hit == null) return;
    if (_eraseMode) {
      if (_liveAnnotations.strokesForPage(hit.pageIndex).isEmpty) return;
      _liveAnnotations.beginErase(hit.pageIndex, hit.point);
      _eraseAt(hit.pageIndex, hit.point);
    } else {
      _liveAnnotations.beginStroke(
        hit.pageIndex,
        hit.point,
        color: _brushColor,
        width: _brushSize,
      );
    }
  }

  void _handlePointerMove(PointerMoveEvent event) {
    if (!_activePointers.contains(event.pointer) || !_interaction.canDraw) {
      return;
    }
    if (_activePointers.length > 1) return;
    final activePage = _liveAnnotations.activePageIndex;
    if (activePage == null) return;
    final point = _clampedPointOnPage(event.position, activePage);
    if (point == null) return;
    if (_eraseMode) {
      final page = _viewerController.document.pages[activePage];
      final previous = _liveAnnotations.lastErasePoint ?? point;
      for (final sample in PdfAnnotationDrawing.interpolateEraserPath(
        from: previous,
        to: point,
        pageSize: Size(page.width, page.height),
        eraserSize: _eraserSize,
      )) {
        _eraseAt(activePage, sample);
      }
      _liveAnnotations.updateLastErasePoint(point);
    } else {
      _liveAnnotations.appendStrokePoint(point);
    }
  }

  void _handlePointerUp(PointerUpEvent event) {
    if (!_activePointers.remove(event.pointer)) return;
    if (_activePointers.isEmpty && _liveAnnotations.hasActiveInteraction) {
      final committedPage = _liveAnnotations.activePageIndex;
      final changed = _liveAnnotations.commitActive();
      if (committedPage != null) _activeAnnotationPage = committedPage;
      if (changed && mounted) setState(() {});
    }
  }

  void _handlePointerCancel(PointerCancelEvent event) {
    if (!_activePointers.remove(event.pointer)) return;
    _liveAnnotations.cancelActive();
  }

  void _eraseAt(int pageIndex, Offset point) {
    final page = _viewerController.document.pages[pageIndex];
    _liveAnnotations.eraseAt(
      pageIndex,
      point,
      pageSize: Size(page.width, page.height),
      eraserRadius: _eraserSize,
      strokeWidthForSize: (stroke, _) => stroke.width,
    );
  }

  void _undo() {
    if (_liveAnnotations.undoPage(_activeAnnotationPage) && mounted) {
      setState(() {});
    }
  }

  void _redo() {
    if (_liveAnnotations.redoPage(_activeAnnotationPage) && mounted) {
      setState(() {});
    }
  }

  List<List<PdfInkStroke>> _strokesForExport() => [
    for (var i = 0; i < _pageCount; i++) _liveAnnotations.strokesForPage(i),
  ];

  Future<void> _save() async {
    if (_saving || !_hasAnnotations) return;
    setState(() => _saving = true);
    try {
      final output = await PdfAnnotationService.saveAnnotatedCopy(
        sourcePath: widget.filePath,
        pageStrokes: _strokesForExport(),
      );
      if (!mounted) return;
      final notice = context.l10n.pdfAnnotatedSuccessfully;
      await AdService.showInterstitial();
      if (!mounted) return;
      await Navigator.of(context).pushReplacement<void, void>(
        MaterialPageRoute<void>(
          builder: (_) => PdfSuccessScreen(
            filePath: output,
            fileName: p.basename(output),
            conversionNotice: notice,
          ),
        ),
      );
    } on FormatException catch (error) {
      if (mounted) _showError(_annotationError(error.message));
    } on FileSystemException catch (error) {
      if (mounted) {
        _showError(
          error.message == 'The selected PDF is unavailable.'
              ? context.l10n.pdfUnavailable
              : context.l10n.couldNotSafelySaveAnnotatedPdf,
        );
      }
    } on PlatformException catch (error) {
      if (mounted) {
        _showError(
          error.code == 'FILE_EXISTS'
              ? context.l10n.fileTypeAlreadyExists('PDF')
              : context.l10n.couldNotSafelySaveAnnotatedPdf,
        );
      }
    } catch (error) {
      debugPrint('PDF annotation save failed: $error');
      if (mounted) _showError(context.l10n.couldNotSafelySaveAnnotatedPdf);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String _annotationError(String message) {
    final loadPage = RegExp(r'^Could not load PDF page (\d+)\.$')
        .firstMatch(message);
    if (loadPage != null) {
      return context.l10n.couldNotLoadPdfPage(int.parse(loadPage.group(1)!));
    }
    final finalizePage = RegExp(r'^Could not finalize page (\d+)\.$')
        .firstMatch(message);
    if (finalizePage != null) {
      return context.l10n.couldNotFinalizePdfPage(
        int.parse(finalizePage.group(1)!),
      );
    }
    return switch (message) {
      'Add an annotation before saving.' => context.l10n.addAnnotationBeforeSaving,
      'This PDF could not be opened for annotation. It may be protected or damaged.' =>
        context.l10n.couldNotReadPdfForWord,
      'The PDF pages changed while the annotation editor was open.' =>
        context.l10n.pdfPagesChangedDuringAnnotation,
      'An inserted image could not be decoded.' => context.l10n.couldNotLoadImage,
      _ => context.l10n.couldNotSafelySaveAnnotatedPdf,
    };
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _pickCustomColor() async {
    final result = await showAppColorPicker(context, initialColor: _brushColor);
    if (result == null || !mounted) return;
    setState(() {
      _brushColor = result;
      _hasSelectedColor = true;
      _eraseMode = false;
    });
    _interaction.setMode(PdfInteractionMode.drawing);
  }

  Widget _buildColorButton(Color color) {
    final selected = _hasSelectedColor && _brushColor == color;
    return GestureDetector(
      onTap: () {
        setState(() {
          _brushColor = color;
          _hasSelectedColor = true;
          _eraseMode = false;
        });
        _interaction.setMode(PdfInteractionMode.drawing);
      },
      child: Container(
        width: 34,
        height: 34,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? AppColors.selectedBlue : Colors.transparent,
            width: 2,
          ),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: AppTheme.borderOf(context)),
          ),
          child: selected
              ? Icon(
                  Icons.check,
                  color: color.computeLuminance() > 0.65
                      ? AppColors.textBlack
                      : AppColors.textWhite,
                  size: 17,
                )
              : null,
        ),
      ),
    );
  }

  Widget _buildToolbar() {
    final canUndo = _liveAnnotations.canUndoPage(_activeAnnotationPage);
    final canRedo = _liveAnnotations.canRedoPage(_activeAnnotationPage);
    final activeSize = _eraseMode ? _eraserSize : _brushSize;
    return Container(
      color: AppTheme.cardOf(context),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: context.l10n.undo,
                  onPressed: canUndo ? _undo : null,
                  icon: const Icon(Icons.undo),
                ),
                IconButton(
                  tooltip: context.l10n.redo,
                  onPressed: canRedo ? _redo : null,
                  icon: const Icon(Icons.redo),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final color in _palette)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            child: _buildColorButton(color),
                          ),
                        AppColorPickerButton(
                          size: 28,
                          margin: const EdgeInsets.symmetric(horizontal: 5),
                          tooltip: context.l10n.customColor,
                          onTap: _pickCustomColor,
                          isCustomSelected:
                              _hasSelectedColor &&
                              !_palette.any(
                                (c) => c.toARGB32() == _brushColor.toARGB32(),
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: _eraseMode ? context.l10n.eraserActive : context.l10n.eraser,
                  onPressed: () {
                    setState(() {
                      _eraseMode = _interaction.isDrawingMode
                          ? !_eraseMode
                          : true;
                    });
                    _interaction.setMode(PdfInteractionMode.drawing);
                  },
                  style: IconButton.styleFrom(
                    backgroundColor: _eraseMode
                        ? AppColors.selectedBlue
                        : AppTheme.backgroundOf(context),
                    foregroundColor: _eraseMode
                        ? AppColors.textWhite
                        : AppTheme.textPrimaryOf(context),
                  ),
                  icon: const Icon(Symbols.ink_eraser),
                ),
                ListenableBuilder(
                  listenable: _interaction,
                  builder: (context, _) => Tooltip(
                    message: _interaction.isDrawingMode
                        ? context.l10n.switchToNavigationMode
                        : context.l10n.switchToDrawingMode,
                    child: TooltipVisibility(
                      visible: false,
                      child: PdfAnnotationModeButton(
                        interactionController: _interaction,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Icon(
                  _eraseMode ? Icons.auto_fix_normal : Icons.brush,
                  color: AppColors.mainGrey,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  _eraseMode
                      ? context.l10n.eraserSizeValue(_eraserSize.toStringAsFixed(0))
                      : context.l10n.brushSizeValue(_brushSize.toStringAsFixed(1)),
                  style: TextStyle(
                    color: AppTheme.textPrimaryOf(context),
                    fontSize: 13,
                  ),
                ),
                Expanded(
                  child: Slider(
                    value: activeSize,
                    min: _eraseMode ? 6 : 1,
                    max: _eraseMode ? 64 : 16,
                    activeColor: AppColors.selectedBlue,
                    onChanged: (value) => setState(() {
                      if (_eraseMode) {
                        _eraserSize = value;
                      } else {
                        _brushSize = value;
                      }
                    }),
                  ),
                ),
                Text(
                  _eraseMode ? '64' : '16',
                  style: const TextStyle(
                    color: AppColors.mainGrey,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => DiscardChangesGuard(
    hasChanges: _hasAnnotations,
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
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: EditorConfirmButton(
                        tooltip: context.l10n.done,
                        onPressed: !_hasAnnotations || _saving ? null : _save,
                        isLoading: _saving,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Listener(
                  onPointerDown: _handlePointerDown,
                  onPointerMove: _handlePointerMove,
                  onPointerUp: _handlePointerUp,
                  onPointerCancel: _handlePointerCancel,
                  child: ListenableBuilder(
                    listenable: _interaction,
                    builder: (context, _) => PdfViewer.file(
                      widget.filePath,
                      controller: _viewerController,
                      params: PdfViewerInteractionAdapter.buildParams(
                        context,
                        interaction: _interaction,
                        controller: _viewerController,
                        backgroundColor: AppTheme.backgroundOf(context),
                        onViewerReady: _onViewerReady,
                        pageOverlaysBuilder: (context, pageRect, page) => [
                          IgnorePointer(
                            child: CustomPaint(
                              painter: PdfPageInkPainter(
                                controller: _liveAnnotations,
                                pageIndex: page.pageNumber - 1,
                                strokeWidthForSize: (stroke, size) =>
                                    stroke.width * (size.width / page.width),
                              ),
                              child: const SizedBox.expand(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: BottomAdBar(child: _buildToolbar()),
      ),
    ),
  );
}
