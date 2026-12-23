import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:masterdocumentreader/l10n/l10n_extension.dart';
import 'package:masterdocumentreader/services/ad_service.dart';
import 'package:masterdocumentreader/services/bookmark_service.dart';
import 'package:masterdocumentreader/services/document_scanner_service.dart';
import 'package:masterdocumentreader/services/recent_files_service.dart';
import 'package:masterdocumentreader/services/pdf_to_word_conversion_service.dart';
import 'package:masterdocumentreader/screens/image_tools/pdf_success_screen.dart';
import 'package:masterdocumentreader/services/pdf_compression_service.dart';
import 'package:masterdocumentreader/theme/document_file_name_dialog.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/theme/app_theme.dart';

Future<void> showDocumentDetailsSheet(
  BuildContext context, {
  required String fileName,
  required String filePath,
  String category = 'pdf',
}) => showModalBottomSheet<void>(
  context: context,
  backgroundColor: Colors.transparent,
  barrierColor: Colors.black54,
  isScrollControlled: true,
  builder: (_) => _PdfFileInfoSheet(
    fileName: fileName,
    filePath: filePath,
    category: category,
  ),
);

class PdfViewerScreen extends StatefulWidget {
  const PdfViewerScreen({
    super.key,
    required this.filePath,
    required this.fileName,
    this.showConvertToWordAction = false,
    this.showCompressAction = false,
  });

  final String filePath;
  final String fileName;
  final bool showConvertToWordAction;
  final bool showCompressAction;

  @override
  State<PdfViewerScreen> createState() => _PdfViewerScreenState();
}

enum _PdfReadingLayout {
  pageByPageHorizontal,
  pageByPageVertical,
  continuousHorizontal,
  continuousVertical;

  bool get isHorizontal =>
      this == pageByPageHorizontal || this == continuousHorizontal;

  bool get isPageByPage =>
      this == pageByPageHorizontal || this == pageByPageVertical;

  String label(BuildContext context) => switch (this) {
    pageByPageHorizontal => context.l10n.pageByPageHorizontal,
    pageByPageVertical => context.l10n.pageByPageVertical,
    continuousHorizontal => context.l10n.continuousHorizontal,
    continuousVertical => context.l10n.continuousVerticalDefault,
  };
}

class _SavedDocxVerificationException implements Exception {
  const _SavedDocxVerificationException();
}

class _PdfViewerScreenState extends State<PdfViewerScreen> {
  final PdfViewerController _controller = PdfViewerController();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  late final PdfTextSearcher _textSearcher;
  bool _isPdfSearchOpen = false;
  bool _viewerChromeVisible = true;
  bool _isZoomed = false;
  bool _isGoToPageDialogOpen = false;
  bool _isBookmarked = false;
  bool _isConvertingToWord = false;
  bool _isCompressingPdf = false;
  int _currentPage = 1;
  int _totalPages = 0;
  _PdfReadingLayout _readingLayout = _PdfReadingLayout.continuousVertical;
  bool _readingLayoutWasManuallySelected = false;
  Offset _pageSwipeDistance = Offset.zero;
  int _pageSwipeStart = 1;
  bool _pageSwipeWasZooming = false;
  static const _readingLayoutPreferenceKey = 'pdf_reading_layout_v1';
  Timer? _fitWidthTimer;
  static const _sharingChannel = MethodChannel(
    'master_document_reader/sharing',
  );

  @override
  void initState() {
    super.initState();
    _loadBookmarkStatus();
    _loadSavedReadingLayout();
    _textSearcher = PdfTextSearcher(
      _controller,
      onNavigateToMatch: (controller, match) async {
        // Center the page first, then reveal the matched text. This avoids
        // landing in the gap between pages when the match is on a later page.
        await controller.goToPage(
          pageNumber: match.pageNumber,
          anchor: PdfPageAnchor.center,
          duration: Duration.zero,
        );
        await controller.ensureVisible(
          controller.calcRectForRectInsidePage(
            pageNumber: match.pageNumber,
            rect: match.bounds,
          ),
          margin: 40,
        );
      },
    );
    _textSearcher.addListener(_onPdfSearchChanged);
  }

  Future<void> _loadSavedReadingLayout() async {
    final index = await SharedPreferencesAsync().getInt(
      _readingLayoutPreferenceKey,
    );
    if (!mounted ||
        _readingLayoutWasManuallySelected ||
        index == null ||
        index < 0 ||
        index >= _PdfReadingLayout.values.length) {
      return;
    }
    setState(() => _readingLayout = _PdfReadingLayout.values[index]);
    if (_controller.isReady) await _applyLayoutToViewer();
  }

  Future<void> _selectReadingLayout(_PdfReadingLayout layout) async {
    _readingLayoutWasManuallySelected = true;
    setState(() => _readingLayout = layout);
    await SharedPreferencesAsync().setInt(
      _readingLayoutPreferenceKey,
      layout.index,
    );
    if (mounted && _controller.isReady) await _applyLayoutToViewer();
  }

  Future<void> _applyLayoutToViewer() async {
    if (!mounted || !_controller.isReady) return;
    final pageNumber = _controller.pageNumber ?? 1;
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted || !_controller.isReady) return;
    _controller.invalidate();
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted || !_controller.isReady) return;
    await _controller.goToPage(
      pageNumber: pageNumber.clamp(1, _controller.pageCount).toInt(),
      anchor: PdfPageAnchor.center,
      duration: Duration.zero,
    );
    if (_readingLayout.isPageByPage) {
      await _fitPageToView(pageNumber.clamp(1, _controller.pageCount).toInt());
    }
    _syncZoomState();
  }

  Future<void> _fitPageToView(int pageNumber) async {
    if (!_controller.isReady) return;
    final matrix = _controller.calcMatrixForFit(pageNumber: pageNumber);
    if (matrix != null) {
      await _controller.goTo(matrix, duration: Duration.zero);
      _syncZoomState();
    }
  }

  void _handleViewerReady(
    PdfDocument document,
    PdfViewerController controller,
  ) {
    if ((widget.showConvertToWordAction || widget.showCompressAction) &&
        mounted) {
      setState(() {
        _currentPage = controller.pageNumber ?? 1;
        _totalPages = document.pages.length;
      });
    }
    if (_readingLayout.isPageByPage) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _fitPageToView(controller.pageNumber ?? 1);
      });
    }
  }

  void _handlePdfInteractionStart(ScaleStartDetails details) {
    _pageSwipeDistance = Offset.zero;
    _pageSwipeStart = _controller.pageNumber ?? 1;
    _pageSwipeWasZooming = false;
  }

  void _handlePdfInteractionEnd(ScaleEndDetails details) {
    if (!_readingLayout.isPageByPage || _pageSwipeWasZooming || _isZoomed) {
      return;
    }
    final horizontal = _readingLayout.isHorizontal;
    final distance = horizontal ? _pageSwipeDistance.dx : _pageSwipeDistance.dy;
    final velocity = horizontal
        ? details.velocity.pixelsPerSecond.dx
        : details.velocity.pixelsPerSecond.dy;
    final movement = distance.abs() >= 40
        ? distance
        : velocity.abs() >= 450
        ? velocity
        : 0.0;
    if (movement == 0) return;

    final targetPage = (_pageSwipeStart + (movement < 0 ? 1 : -1)).clamp(
      1,
      _controller.pageCount,
    );
    if (targetPage == _pageSwipeStart) return;

    _controller.stopInteractiveViewerAnimation();
    _controller
        .goToPage(
          pageNumber: targetPage,
          anchor: PdfPageAnchor.center,
          duration: const Duration(milliseconds: 220),
        )
        .then((_) => _fitPageToView(targetPage));
  }

  Future<void> _loadBookmarkStatus() async {
    final bookmarks = await BookmarkService.getBookmarks();
    if (!mounted) return;
    setState(() {
      _isBookmarked = bookmarks.any(
        (document) => document.path == widget.filePath,
      );
    });
  }

  Future<void> _toggleBookmark() async {
    final nextValue = !_isBookmarked;
    setState(() => _isBookmarked = nextValue);
    try {
      final file = File(widget.filePath);
      final stat = await file.stat();
      final document = SupportedDocument(
        path: widget.filePath,
        name: widget.fileName,
        category: 'pdf',
        sizeBytes: stat.size,
        modified: stat.modified,
      );
      await BookmarkService.setBookmarked(document, bookmarked: nextValue);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              nextValue
                  ? context.l10n.addedToBookmark
                  : context.l10n.removedFromBookmark,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.textPrimaryOf(context)),
            ),
            width: 200,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(milliseconds: 1800),
            backgroundColor: AppTheme.cardOf(context),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
          ),
        );
    } on FileSystemException {
      if (mounted) {
        setState(() => _isBookmarked = !nextValue);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.unableToUpdateBookmark)),
        );
      }
    } catch (error) {
      if (!mounted) return;
      setState(() => _isBookmarked = !nextValue);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.unableToUpdateBookmark)),
      );
    }
  }

  @override
  void dispose() {
    _textSearcher.removeListener(_onPdfSearchChanged);
    _textSearcher.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    _fitWidthTimer?.cancel();
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    super.dispose();
  }

  void _onPdfSearchChanged() {
    if (mounted) setState(() {});
  }

  bool _handlePdfTap(
    BuildContext context,
    PdfViewerController controller,
    PdfViewerGeneralTapHandlerDetails details,
  ) {
    if (details.type == PdfViewerGeneralTapType.doubleTap) {
      _toggleZoomAt(details);
      return true;
    }
    if (details.type == PdfViewerGeneralTapType.tap) {
      setState(() => _viewerChromeVisible = !_viewerChromeVisible);
      return true;
    }
    return false;
  }

  Future<void> _toggleZoomAt(PdfViewerGeneralTapHandlerDetails details) async {
    if (!_controller.isReady) return;
    final baseZoom = _controller.minScale;
    final isZoomed = _controller.currentZoom > baseZoom * 1.05;
    final targetZoom = isZoomed
        ? baseZoom
        : (baseZoom * 2.5).clamp(baseZoom, _controller.maxScale).toDouble();
    await _controller.setZoom(details.documentPosition, targetZoom);
    _syncZoomState();
  }

  void _handlePdfInteraction(ScaleUpdateDetails details) {
    _syncZoomState();
    if (_readingLayout.isPageByPage) {
      _pageSwipeDistance += details.focalPointDelta;
      if ((details.scale - 1).abs() > 0.02) _pageSwipeWasZooming = true;
    }
    if (details.focalPointDelta.dy.abs() < 1) return;
    final shouldShowChrome = details.focalPointDelta.dy > 0;
    if (_viewerChromeVisible != shouldShowChrome) {
      setState(() => _viewerChromeVisible = shouldShowChrome);
    }
  }

  void _syncZoomState() {
    if (!_controller.isReady) return;
    final zoomed = _controller.currentZoom > _controller.minScale * 1.05;
    if (_isZoomed != zoomed && mounted) {
      setState(() => _isZoomed = zoomed);
    }
  }

  void _fitPageWidthAfterRotation(
    Size viewSize,
    Size? oldViewSize,
    PdfViewerController controller,
  ) {
    if (oldViewSize == null ||
        (viewSize.width > viewSize.height) ==
            (oldViewSize.width > oldViewSize.height)) {
      return;
    }
    _fitWidthTimer?.cancel();
    _fitWidthTimer = Timer(const Duration(milliseconds: 250), () {
      if (!mounted || !controller.isReady) return;
      final pageNumber = controller.pageNumber ?? 1;
      final matrix = controller.calcMatrixFitWidthForPage(
        pageNumber: pageNumber,
      );
      if (matrix != null) {
        controller.goTo(matrix).then((_) => _syncZoomState());
      }
    });
  }

  Future<void> _toggleScreenOrientation() async {
    final isPortrait =
        MediaQuery.orientationOf(context) == Orientation.portrait;
    await SystemChrome.setPreferredOrientations(
      isPortrait
          ? const [
              DeviceOrientation.landscapeLeft,
              DeviceOrientation.landscapeRight,
            ]
          : const [DeviceOrientation.portraitUp],
    );
  }

  void _openPdfSearch() {
    setState(() => _isPdfSearchOpen = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _searchFocusNode.requestFocus();
    });
  }

  void _closePdfSearch() {
    _searchController.clear();
    _searchFocusNode.unfocus();
    _textSearcher.resetTextSearch();
    setState(() => _isPdfSearchOpen = false);
  }

  void _searchPdf(String query) {
    final value = query.trim();
    if (value.isEmpty) {
      _textSearcher.resetTextSearch();
    } else {
      _textSearcher.startTextSearch(value, caseInsensitive: true);
    }
  }

  Widget _buildPdfSearchBar() {
    final matches = _textSearcher.matches;
    final currentIndex = _textSearcher.currentIndex;
    final counter = matches.isEmpty
        ? (_textSearcher.isSearching ? '…' : '0/0')
        : '${(currentIndex ?? 0) + 1}/${matches.length}';

    return SizedBox(
      height: 52,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 38,
                child: TextField(
                  controller: _searchController,
                  focusNode: _searchFocusNode,
                  onChanged: _searchPdf,
                  textAlignVertical: TextAlignVertical.center,
                  style: TextStyle(
                    color: AppTheme.textPrimaryOf(context),
                    fontSize: 15,
                  ),
                  cursorColor: AppColors.selectedBlue,
                  decoration: InputDecoration(
                    hintText: context.l10n.searchInDocument,
                    hintStyle: const TextStyle(color: AppColors.mainGrey),
                    filled: true,
                    fillColor: AppTheme.cardOf(context),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 13),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(
              width: 38,
              child: Center(
                child: Text(
                  counter,
                  maxLines: 1,
                  style: TextStyle(
                    color: AppTheme.textPrimaryOf(context),
                    fontSize: 12,
                  ),
                ),
              ),
            ),
            _PdfSearchButton(
              icon: Icons.chevron_left,
              onPressed: matches.isEmpty ? null : _textSearcher.goToPrevMatch,
            ),
            const SizedBox(width: 4),
            _PdfSearchButton(
              icon: Icons.chevron_right,
              onPressed: matches.isEmpty ? null : _textSearcher.goToNextMatch,
            ),
            const SizedBox(width: 4),
            _PdfSearchButton(icon: Icons.close, onPressed: _closePdfSearch),
          ],
        ),
      ),
    );
  }

  Future<void> _sharePdf() async {
    try {
      await _sharingChannel.invokeMethod<void>('sharePdf', {
        'path': widget.filePath,
        'fileName': widget.fileName,
      });
    } on PlatformException {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.unableToSharePdf)));
    } on MissingPluginException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.sharingNotAvailablePdf)),
      );
    }
  }

  Future<void> _printPdf() async {
    try {
      await _sharingChannel.invokeMethod<void>('printPdf', {
        'path': widget.filePath,
        'fileName': widget.fileName,
      });
    } on PlatformException {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.unableToPrintPdf)));
    } on MissingPluginException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.printingNotAvailablePdf)),
      );
    }
  }

  Future<void> _showMoreOptions() async {
    await _loadBookmarkStatus();
    if (!mounted) return;
    var shouldOpenPageDialog = false;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      isScrollControlled: true,
      builder: (sheetContext) {
        var isBookmarked = _isBookmarked;
        return StatefulBuilder(
          builder: (context, setSheetState) => _PdfMoreOptionsSheet(
            fileName: widget.fileName,
            filePath: widget.filePath,
            isBookmarked: isBookmarked,
            onToggleBookmark: () async {
              setSheetState(() => isBookmarked = !isBookmarked);
              await _toggleBookmark();
              if (context.mounted) {
                setSheetState(() => isBookmarked = _isBookmarked);
              }
            },
            onGoToPage: () {
              shouldOpenPageDialog = true;
              Navigator.of(sheetContext).pop();
            },
            onShare: _sharePdf,
            onPrint: () {
              // Dismiss the Flutter route before asking Android to present its
              // system print UI. This avoids the bottom sheet remaining above it.
              Navigator.of(sheetContext).pop();
              Future<void>.delayed(
                const Duration(milliseconds: 250),
                _printPdf,
              );
            },
            onFileInfoTap: () {
              Navigator.of(context).pop();
              Future<void>.delayed(Duration.zero, _showFileInfo);
            },
          ),
        );
      },
    );
    if (shouldOpenPageDialog && mounted) {
      _showGoToPageDialog();
    }
  }

  void _showGoToPageDialog() {
    if (!mounted || !_controller.isReady) return;
    setState(() => _isGoToPageDialogOpen = true);
  }

  Future<void> _goToRequestedPage(int pageNumber) async {
    if (!mounted || !_controller.isReady) return;
    setState(() => _isGoToPageDialogOpen = false);
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted || !_controller.isReady) return;
    await _controller.goToPage(
      pageNumber: pageNumber,
      anchor: PdfPageAnchor.center,
    );
  }

  void _showFileInfo() {
    if (!mounted) return;
    showDocumentDetailsSheet(
      context,
      fileName: widget.fileName,
      filePath: widget.filePath,
    );
  }

  Future<void> _showViewOptions() async {
    var selectedLayout = _readingLayout;
    _PdfReadingLayout? confirmedLayout;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => _PdfViewOptionsSheet(
          selectedLayout: selectedLayout,
          onSelectLayout: (layout) =>
              setSheetState(() => selectedLayout = layout),
          onConfirm: () {
            confirmedLayout = selectedLayout;
            Navigator.of(sheetContext).pop();
          },
        ),
      ),
    );
    if (confirmedLayout != null && mounted) {
      await _selectReadingLayout(confirmedLayout!);
    }
  }

  Future<void> _showCompressionOptions() async {
    if (_isCompressingPdf) return;
    final stat = await File(widget.filePath).stat();
    if (!mounted) return;
    final selectedProfile = await showModalBottomSheet<PdfCompressionProfile>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      isScrollControlled: true,
      builder: (_) => _PdfCompressionOptionsSheet(
        fileName: widget.fileName,
        fileSizeBytes: stat.size,
        coverFuture: _loadCompressionCover(),
      ),
    );
    if (selectedProfile != null && mounted) {
      await _compressPdf(selectedProfile);
    }
  }

  Future<Uint8List?> _loadCompressionCover() async {
    PdfDocument? document;
    try {
      await pdfrxFlutterInitialize();
      document = await PdfDocument.openFile(
        widget.filePath,
        useProgressiveLoading: false,
      );
      if (document.pages.isEmpty) return null;
      final page = document.pages.first;
      final image = await page.renderForDisplay(
        fullWidth: 230,
        fullHeight: 230 * page.height / page.width,
        backgroundColor: 0xFFFFFFFF,
      );
      if (image == null) return null;
      try {
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        if (data == null) return null;
        return Uint8List.fromList(
          data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        );
      } finally {
        image.dispose();
      }
    } catch (error) {
      debugPrint('PDF_COMPRESSION_THUMBNAIL_RENDER_FAILED: $error');
      return null;
    } finally {
      if (document != null) await document.dispose();
    }
  }

  Future<void> _compressPdf(PdfCompressionProfile profile) async {
    if (_isCompressingPdf) return;
    setState(() => _isCompressingPdf = true);
    try {
      final result = await PdfCompressionService.compress(
        sourcePath: widget.filePath,
        sourceName: widget.fileName,
        profile: profile,
      );
      if (!mounted) return;
      final notice = context.l10n.pdfCompressedSavedDownloads;
      await AdService.showInterstitial();
      if (!mounted) return;
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => PdfSuccessScreen(
            filePath: result.path,
            fileName: result.fileName,
            compressionResult: result,
            conversionNotice: notice,
          ),
        ),
      );
    } on PdfCompressionException {
      if (mounted) {
        _showCompressionError(context.l10n.compressionNoReduction);
      }
    } on FileSystemException {
      if (mounted) {
        _showCompressionError(context.l10n.couldNotSaveCompressedPdf);
      }
    } on FormatException {
      if (mounted) {
        _showCompressionError(context.l10n.couldNotSaveCompressedPdf);
      }
    } on PlatformException catch (error) {
      if (mounted) {
        _showCompressionError(
          error.code == 'FILE_EXISTS'
              ? context.l10n.couldNotChooseUnusedFilename
              : context.l10n.couldNotSaveCompressedPdf,
        );
      }
    } catch (error) {
      debugPrint('PDF_COMPRESSION_FAILED: $error');
      if (mounted) {
        _showCompressionError(context.l10n.couldNotSafelyCompressPdf);
      }
    } finally {
      if (mounted) setState(() => _isCompressingPdf = false);
    }
  }

  void _showCompressionError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String _sourceBaseName(String fileName) =>
      fileName.replaceFirst(RegExp(r'\.pdf$', caseSensitive: false), '');

  Future<void> _convertToWord() async {
    if (_isConvertingToWord) return;
    setState(() => _isConvertingToWord = true);
    File? temporaryDocx;
    try {
      final conversion = await PdfToWordConversionService.createTemporaryDocx(
        widget.filePath,
      );
      temporaryDocx = conversion.file;
      if (!mounted) return;
      final savedPath = await showDialog<String>(
        context: context,
        barrierDismissible: false,
        builder: (_) => DocumentFileNameDialog(
          initialName: _sourceBaseName(widget.fileName),
          extension: '.docx',
          onCreate: (baseName) => PdfToWordConversionService.saveToDownloads(
            temporaryDocx!,
            '$baseName.docx',
          ),
          onError: (error) {
            if (error is PlatformException && error.code == 'FILE_EXISTS') {
              return context.l10n.wordFileAlreadyExists;
            }
            return context.l10n.couldNotSaveWordFile;
          },
        ),
      );
      if (savedPath == null || !mounted) return;
      final savedFile = File(savedPath);
      if (!await savedFile.exists() ||
          !await PdfToWordConversionService.isValidDocx(savedPath)) {
        throw const _SavedDocxVerificationException();
      }
      if (!mounted) return;
      await AdService.showInterstitial();
      if (!mounted) return;
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => PdfSuccessScreen(
            filePath: savedPath,
            fileName: savedFile.uri.pathSegments.last,
            documentType: PdfSuccessDocumentType.word,
            sourcePdfPath: widget.filePath,
            conversionNotice: conversion.warningMessage,
          ),
        ),
      );
    } on _SavedDocxVerificationException {
      if (mounted) {
        _showConversionError(context.l10n.savedDocxCouldNotBeVerified);
      }
    } on PdfToWordConversionException {
      if (mounted) _showConversionError(context.l10n.pdfToWordConversionFailed);
    } on PlatformException {
      if (mounted) {
        _showConversionError(context.l10n.couldNotSaveWordFile);
      }
    } on FileSystemException catch (error) {
      if (mounted) {
        final errorCode = error.osError?.errorCode;
        _showConversionError(
          error.message.isEmpty || errorCode == 28 || errorCode == 112
              ? context.l10n.notEnoughStorageForWord
              : context.l10n.couldNotSaveWordFile,
        );
      }
    } catch (error, stackTrace) {
      debugPrint('PDF_TO_WORD_CONVERSION_FAILED: $error\n$stackTrace');
      if (mounted) {
        _showConversionError(context.l10n.couldNotReadPdfForWord);
      }
    } finally {
      if (temporaryDocx != null) {
        try {
          if (await temporaryDocx.exists()) await temporaryDocx.delete();
        } on FileSystemException catch (error) {
          debugPrint('PDF_TO_WORD_TEMP_CLEANUP_FAILED: $error');
        }
      }
      if (mounted && _isConvertingToWord) {
        setState(() => _isConvertingToWord = false);
      }
    }
  }

  void _showConversionError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundOf(context),
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                if (!_viewerChromeVisible)
                  const SizedBox.shrink()
                else if (_isPdfSearchOpen)
                  _buildPdfSearchBar()
                else
                  Padding(
                    padding: const EdgeInsets.fromLTRB(2, 2, 4, 0),
                    child: SizedBox(
                      height: 48,
                      child: Row(
                        children: [
                          IconButton(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(
                              Icons.arrow_back_ios_new,
                              size: 18,
                            ),
                            color: AppTheme.textPrimaryOf(context),
                          ),
                          Expanded(
                            child: Text(
                              widget.fileName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: AppTheme.textPrimaryOf(context),
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: _openPdfSearch,
                            tooltip: 'Search in PDF',
                            icon: Icon(
                              Icons.search,
                              color: AppTheme.textPrimaryOf(context),
                            ),
                          ),
                          IconButton(
                            onPressed: _showMoreOptions,
                            tooltip: 'More options',
                            icon: Icon(
                              Icons.more_vert,
                              color: AppTheme.textPrimaryOf(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                Expanded(
                  child: PdfViewer.file(
                    widget.filePath,
                    controller: _controller,
                    params: PdfViewerParams(
                      backgroundColor: AppTheme.backgroundOf(context),
                      scrollPhysics: const BouncingScrollPhysics(),
                      panAxis: _isZoomed
                          ? PanAxis.free
                          : _readingLayout.isHorizontal
                          ? PanAxis.horizontal
                          : PanAxis.vertical,
                      layoutPages: _readingLayout.isHorizontal
                          ? _layoutPdfPagesHorizontally
                          : null,
                      onViewerReady: _handleViewerReady,
                      onPageChanged: widget.showConvertToWordAction
                          ? (pageNumber) {
                              if (!mounted || pageNumber == null) return;
                              if (_currentPage != pageNumber) {
                                setState(() => _currentPage = pageNumber);
                              }
                            }
                          : null,
                      onInteractionStart: _handlePdfInteractionStart,
                      onInteractionEnd: _handlePdfInteractionEnd,
                      onGeneralTap: _handlePdfTap,
                      onInteractionUpdate: _handlePdfInteraction,
                      onViewSizeChanged: _fitPageWidthAfterRotation,
                      pagePaintCallbacks: [
                        _textSearcher.pageTextMatchPaintCallback,
                      ],
                      viewerOverlayBuilder: (context, size, handleLinkTap) => [
                        PdfViewerScrollThumb(
                          controller: _controller,
                          orientation: _readingLayout.isHorizontal
                              ? ScrollbarOrientation.bottom
                              : ScrollbarOrientation.right,
                          thumbSize: _readingLayout.isHorizontal
                              ? const Size(30, 18)
                              : const Size(18, 30),
                          thumbBuilder:
                              (context, thumbSize, pageNumber, controller) {
                                return Container(
                                  width: thumbSize.width,
                                  height: thumbSize.height,
                                  decoration: BoxDecoration(
                                    color: AppTheme.cardOf(context),
                                    borderRadius: BorderRadius.circular(3),
                                    border: Border.all(
                                      color: AppTheme.dividerOf(context),
                                      width: 1,
                                    ),
                                  ),
                                  child: _readingLayout.isHorizontal
                                      ? const Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            _ScrollThumbLine(),
                                            SizedBox(width: 2),
                                            _ScrollThumbLine(),
                                            SizedBox(width: 2),
                                            _ScrollThumbLine(),
                                          ],
                                        )
                                      : const Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            _ScrollThumbLine(),
                                            SizedBox(height: 2),
                                            _ScrollThumbLine(),
                                            SizedBox(height: 2),
                                            _ScrollThumbLine(),
                                          ],
                                        ),
                                );
                              },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            if (_isGoToPageDialogOpen)
              Positioned.fill(
                child: _GoToPageDialogOverlay(
                  pageCount: _controller.pageCount,
                  initialPage: _controller.pageNumber ?? 1,
                  onCancel: () => setState(() => _isGoToPageDialogOpen = false),
                  onGoToPage: _goToRequestedPage,
                ),
              ),
            if (widget.showConvertToWordAction && _totalPages > 0)
              Positioned(
                top: 56,
                right: 14,
                child: IgnorePointer(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.cardOf(context),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppTheme.borderOf(context)),
                    ),
                    child: Text(
                      '$_currentPage/$_totalPages',
                      style: TextStyle(
                        color: AppTheme.textPrimaryOf(context),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            if (_isConvertingToWord)
              Positioned.fill(
                child: ColoredBox(
                  color: Colors.black54,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: AppColors.cardBackground,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Center(
                            child: SizedBox(
                              width: 40,
                              height: 40,
                              child: CircularProgressIndicator(
                                strokeWidth: 3,
                                color: AppColors.selectedBlue,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          context.l10n.convertingToWord,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: widget.showCompressAction
            ? Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                child: SizedBox(
                  height: 52,
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isCompressingPdf
                        ? null
                        : _showCompressionOptions,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.selectedBlue,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: AppTheme.cardOf(context),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    child: _isCompressingPdf
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(width: 10),
                              Text(context.l10n.compressingPdf),
                            ],
                          )
                        : Text(context.l10n.compress),
                  ),
                ),
              )
            : widget.showConvertToWordAction
            ? Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                child: SizedBox(
                  height: 52,
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isConvertingToWord ? null : _convertToWord,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.selectedBlue,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    child: _isConvertingToWord
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(context.l10n.convertToWord),
                  ),
                ),
              )
            : AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                height: _viewerChromeVisible ? 60 : 0,
                child: IgnorePointer(
                  ignoring: !_viewerChromeVisible,
                  child: Container(
                    color: AppTheme.cardOf(context),
                    child: Row(
                      children: [
                        Expanded(
                          child: _PdfActionButton(
                            icon: Icons.grid_view_rounded,
                            label: context.l10n.viewOptions,
                            onTap: _showViewOptions,
                          ),
                        ),
                        Expanded(
                          child: _PdfActionButton(
                            icon: Icons.crop_rotate,
                            label: context.l10n.rotate,
                            onTap: _toggleScreenOrientation,
                          ),
                        ),
                        Expanded(
                          child: _PdfActionButton(
                            icon: Icons.share,
                            label: context.l10n.share,
                            onTap: _sharePdf,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

PdfPageLayout _layoutPdfPagesHorizontally(
  List<PdfPage> pages,
  PdfViewerParams params,
) {
  final height =
      pages.fold<double>(0, (current, page) => math.max(current, page.height)) +
      params.margin * 2;
  final pageLayouts = <Rect>[];
  var x = params.margin;
  for (final page in pages) {
    final y = (height - page.height) / 2;
    pageLayouts.add(Rect.fromLTWH(x, y, page.width, page.height));
    x += page.width + params.margin;
  }
  return PdfPageLayout(pageLayouts: pageLayouts, documentSize: Size(x, height));
}

class _GoToPageDialogOverlay extends StatefulWidget {
  const _GoToPageDialogOverlay({
    required this.pageCount,
    required this.initialPage,
    required this.onCancel,
    required this.onGoToPage,
  });

  final int pageCount;
  final int initialPage;
  final VoidCallback onCancel;
  final ValueChanged<int> onGoToPage;

  @override
  State<_GoToPageDialogOverlay> createState() => _GoToPageDialogOverlayState();
}

class _GoToPageDialogOverlayState extends State<_GoToPageDialogOverlay> {
  late final TextEditingController _pageController;
  int? _pageNumber;

  @override
  void initState() {
    super.initState();
    _pageController = TextEditingController(text: '${widget.initialPage}');
    _pageNumber = widget.initialPage;
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isValid =
        _pageNumber != null &&
        _pageNumber! >= 1 &&
        _pageNumber! <= widget.pageCount;

    return Material(
      color: Colors.black54,
      child: AnimatedPadding(
        duration: const Duration(milliseconds: 150),
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Center(
          child: AlertDialog(
            backgroundColor: AppTheme.cardOf(context),
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            titlePadding: const EdgeInsets.fromLTRB(18, 18, 18, 0),
            contentPadding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
            title: Text(
              context.l10n.enterPageNumberToJump,
              style: TextStyle(
                color: AppTheme.textPrimaryOf(context),
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.pageNumberRange(widget.pageCount),
                  style: TextStyle(
                    color: AppTheme.textPrimaryOf(context),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 54,
                  child: TextField(
                    controller: _pageController,
                    autofocus: true,
                    keyboardType: TextInputType.number,
                    textAlignVertical: TextAlignVertical.center,
                    style: TextStyle(
                      color: AppTheme.textPrimaryOf(context),
                      fontSize: 14,
                    ),
                    cursorColor: AppColors.selectedBlue,
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: AppColors.mainGrey),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(
                          color: AppColors.selectedBlue,
                        ),
                      ),
                    ),
                    onChanged: (value) => setState(() {
                      _pageNumber = int.tryParse(value);
                    }),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 40,
                        child: TextButton(
                          style: TextButton.styleFrom(
                            backgroundColor: AppTheme.subtleFillOf(context),
                            foregroundColor: AppTheme.textPrimaryOf(context),
                            shape: const StadiumBorder(),
                          ),
                          onPressed: widget.onCancel,
                          child: Text(context.l10n.cancel),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: SizedBox(
                        height: 40,
                        child: TextButton(
                          style: TextButton.styleFrom(
                            backgroundColor: isValid
                                ? AppColors.selectedBlue
                                : AppTheme.subtleFillOf(context),
                            foregroundColor: Colors.white,
                            disabledForegroundColor: AppColors.mainGrey,
                            shape: const StadiumBorder(),
                          ),
                          onPressed: isValid
                              ? () => widget.onGoToPage(_pageNumber!)
                              : null,
                          child: Text(context.l10n.ok),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PdfMoreOptionsSheet extends StatelessWidget {
  const _PdfMoreOptionsSheet({
    required this.fileName,
    required this.filePath,
    required this.isBookmarked,
    required this.onToggleBookmark,
    required this.onGoToPage,
    required this.onShare,
    required this.onPrint,
    required this.onFileInfoTap,
  });

  final String fileName;
  final String filePath;
  final bool isBookmarked;
  final VoidCallback onToggleBookmark;
  final VoidCallback onGoToPage;
  final VoidCallback onShare;
  final VoidCallback onPrint;
  final VoidCallback onFileInfoTap;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(20, 10, 14, 18),
        decoration: BoxDecoration(
          color: AppTheme.backgroundOf(context),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 20,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.mainGrey,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: onFileInfoTap,
              child: Row(
                children: [
                  Image.asset(
                    'assets/images/icons/pdf.png',
                    width: 28,
                    height: 40,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          fileName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppTheme.textPrimaryOf(context),
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          filePath,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.mainGrey,
                            fontSize: 12,
                            height: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.chevron_right,
                    color: AppColors.mainGrey,
                    size: 24,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.cardOf(context),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _PdfMoreOption(
                    icon: Icons.share,
                    label: context.l10n.share,
                    onTap: onShare,
                  ),
                  _PdfMoreOption(
                    icon: Icons.pageview_outlined,
                    label: context.l10n.goToPage,
                    onTap: onGoToPage,
                  ),
                  _PdfMoreOption(
                    icon: isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                    label: isBookmarked
                        ? context.l10n.removeBookmark
                        : context.l10n.categoryBookmark,
                    onTap: onToggleBookmark,
                  ),
                  _PdfMoreOption(
                    icon: Icons.print_outlined,
                    label: context.l10n.printAction,
                    onTap: onPrint,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PdfViewOptionsSheet extends StatelessWidget {
  const _PdfViewOptionsSheet({
    required this.selectedLayout,
    required this.onSelectLayout,
    required this.onConfirm,
  });

  final _PdfReadingLayout selectedLayout;
  final ValueChanged<_PdfReadingLayout> onSelectLayout;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
        decoration: BoxDecoration(
          color: AppTheme.backgroundOf(context),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 20,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.mainGrey,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.viewOptions,
                        style: TextStyle(
                          color: AppTheme.textPrimaryOf(context),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        context.l10n.readingLayoutAndAppearance,
                        style: TextStyle(
                          color: AppColors.mainGrey,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: onConfirm,
                  tooltip: context.l10n.confirm,
                  icon: Icon(
                    Icons.check,
                    color: AppTheme.textPrimaryOf(context),
                    size: 24,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            for (
              var index = 0;
              index < _PdfReadingLayout.values.length;
              index++
            ) ...[
              if (index > 0) const SizedBox(height: 10),
              _PdfViewOptionRow(
                layout: _PdfReadingLayout.values[index],
                selected: selectedLayout == _PdfReadingLayout.values[index],
                onTap: () => onSelectLayout(_PdfReadingLayout.values[index]),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PdfViewOptionRow extends StatelessWidget {
  const _PdfViewOptionRow({
    required this.layout,
    required this.selected,
    required this.onTap,
  });

  final _PdfReadingLayout layout;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 60,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: AppTheme.cardOf(context),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                layout.label(context),
                style: TextStyle(
                  color: AppTheme.textPrimaryOf(context),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Container(
              width: 25,
              height: 25,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? AppColors.selectedBlue : AppColors.mainGrey,
                  width: selected ? 3 : 2.5,
                ),
              ),
              child: selected
                  ? Center(
                      child: Container(
                        width: 13,
                        height: 13,
                        decoration: const BoxDecoration(
                          color: AppColors.selectedBlue,
                          shape: BoxShape.circle,
                        ),
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _PdfFileInfoSheet extends StatefulWidget {
  const _PdfFileInfoSheet({
    required this.fileName,
    required this.filePath,
    required this.category,
  });

  final String fileName;
  final String filePath;
  final String category;

  @override
  State<_PdfFileInfoSheet> createState() => _PdfFileInfoSheetState();
}

class _PdfFileInfoSheetState extends State<_PdfFileInfoSheet> {
  int? _sizeBytes;
  DateTime? _modifiedAt;
  DateTime? _lastViewedAt;

  @override
  void initState() {
    super.initState();
    _loadFileInfo();
  }

  Future<void> _loadFileInfo() async {
    try {
      final stat = await File(widget.filePath).stat();
      final recent = await RecentFilesService.getRecentDocuments();
      if (!mounted) return;
      setState(() {
        _sizeBytes = stat.size;
        _modifiedAt = stat.modified;
        for (final entry in recent) {
          if (entry.document.path == widget.filePath) {
            _lastViewedAt = entry.openedAt;
            break;
          }
        }
      });
    } on FileSystemException {
      // Keep the sheet usable if the file was moved after it was opened.
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppTheme.backgroundOf(context),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.78,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 20,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.mainGrey,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Center(
                  child: Image.asset(
                    'assets/images/icons/${_iconForDocumentCategory(widget.category)}',
                    width: 28,
                    height: 40,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: 18),
                Center(
                  child: Text(
                    widget.fileName,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppTheme.textPrimaryOf(context),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Center(
                  child: Text(
                    _sizeBytes == null ? '—' : _formatFileSize(_sizeBytes!),
                    style: const TextStyle(
                      color: AppColors.mainGrey,
                      fontSize: 12,
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Divider(color: AppColors.mainGrey, height: 1),
                ),
                _FileInfoField(
                  label: context.l10n.storagePath,
                  value: widget.filePath,
                ),
                const SizedBox(height: 10),
                _FileInfoField(
                  label: context.l10n.lastModified,
                  value: _modifiedAt == null
                      ? '—'
                      : _formatFileDate(_modifiedAt!),
                ),
                const SizedBox(height: 10),
                _FileInfoField(
                  label: context.l10n.lastViewed,
                  value: _lastViewedAt == null
                      ? '—'
                      : _formatFileDate(_lastViewedAt!),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String _iconForDocumentCategory(String category) => switch (category) {
  'pdf' => 'pdf.png',
  'word' => 'word.png',
  'excel' => 'excel.png',
  'ppt' => 'ppt.png',
  'txt' => 'txt.png',
  _ => 'all.png',
};

class _FileInfoField extends StatelessWidget {
  const _FileInfoField({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(color: AppColors.mainGrey, fontSize: 12),
      ),
      const SizedBox(height: 3),
      Text(
        value,
        style: TextStyle(
          color: AppTheme.textPrimaryOf(context),
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    ],
  );
}

String _formatFileSize(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
  if (bytes < 1024 * 1024 * 1024) {
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
  return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
}

String _formatFileDate(DateTime date) {
  final hour = date.hour.toString().padLeft(2, '0');
  final minute = date.minute.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$hour:$minute $day/$month/${date.year}';
}

class _PdfMoreOption extends StatelessWidget {
  const _PdfMoreOption({required this.icon, required this.label, this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 43,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: AppTheme.textPrimaryOf(context),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Icon(icon, color: AppTheme.textPrimaryOf(context), size: 22),
            ],
          ),
        ),
      ),
    );
  }
}

class _PdfActionButton extends StatelessWidget {
  const _PdfActionButton({required this.icon, required this.label, this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: AppTheme.textPrimaryOf(context), size: 22),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              color: AppTheme.textPrimaryOf(context),
              fontSize: 12,
              fontWeight: FontWeight.w600,
              height: 1.05,
            ),
          ),
        ],
      ),
    );
  }
}

class _PdfSearchButton extends StatelessWidget {
  const _PdfSearchButton({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 38,
      height: 38,
      child: IconButton(
        onPressed: onPressed,
        padding: EdgeInsets.zero,
        visualDensity: VisualDensity.compact,
        iconSize: 24,
        color: AppTheme.textPrimaryOf(context),
        disabledColor: AppColors.mainGrey,
        style: IconButton.styleFrom(
          shape: const CircleBorder(),
          side: BorderSide(color: AppTheme.dividerOf(context)),
        ),
        icon: Icon(icon),
      ),
    );
  }
}

class _ScrollThumbLine extends StatelessWidget {
  const _ScrollThumbLine();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10,
      height: 2,
      decoration: BoxDecoration(
        color: AppColors.selectedBlue,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}

class _PdfCompressionOptionsSheet extends StatefulWidget {
  const _PdfCompressionOptionsSheet({
    required this.fileName,
    required this.fileSizeBytes,
    required this.coverFuture,
  });

  final String fileName;
  final int fileSizeBytes;
  final Future<Uint8List?> coverFuture;

  @override
  State<_PdfCompressionOptionsSheet> createState() =>
      _PdfCompressionOptionsSheetState();
}

class _PdfCompressionOptionsSheetState
    extends State<_PdfCompressionOptionsSheet> {
  PdfCompressionProfile _selected = PdfCompressionProfile.small;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * .88,
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
      decoration: BoxDecoration(
        color: AppTheme.backgroundOf(context),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 34,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.mainGrey,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              context.l10n.toolCompressPdf,
              style: TextStyle(
                color: AppTheme.textPrimaryOf(context),
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.cardOf(context),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(7),
                  child: SizedBox(
                    width: 58,
                    height: 74,
                    child: FutureBuilder<Uint8List?>(
                      future: widget.coverFuture,
                      builder: (context, snapshot) => snapshot.data == null
                          ? const ColoredBox(
                              color: Colors.white,
                              child: Icon(
                                Icons.picture_as_pdf,
                                color: AppColors.pdfHeader,
                              ),
                            )
                          : Image.memory(snapshot.data!, fit: BoxFit.contain),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.fileName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppTheme.textPrimaryOf(context),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${context.l10n.originalSizeLabel} · ${_formatCompressionSize(widget.fileSizeBytes)}',
                        style: const TextStyle(
                          color: AppColors.mainGrey,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          for (final profile in PdfCompressionProfile.values) ...[
            _CompressionProfileRow(
              profile: profile,
              selected: _selected == profile,
              onTap: () => setState(() => _selected = profile),
            ),
            if (profile != PdfCompressionProfile.values.last)
              const SizedBox(height: 9),
          ],
          const SizedBox(height: 15),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              onPressed: () => Navigator.of(context).pop(_selected),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.selectedBlue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'OK',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _CompressionProfileRow extends StatelessWidget {
  const _CompressionProfileRow({
    required this.profile,
    required this.selected,
    required this.onTap,
  });

  final PdfCompressionProfile profile;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(12),
    child: Container(
      height: 62,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppTheme.cardOf(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: selected ? AppColors.selectedBlue : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile.label,
                  style: TextStyle(
                    color: AppTheme.textPrimaryOf(context),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  profile.qualityLabel,
                  style: const TextStyle(
                    color: AppColors.mainGrey,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            selected ? Icons.check_circle : Icons.radio_button_unchecked,
            color: selected ? AppColors.selectedBlue : AppColors.mainGrey,
          ),
        ],
      ),
    ),
  );
}

String _formatCompressionSize(int bytes) {
  if (bytes < 1024) return '$bytes B';
  final kb = bytes / 1024;
  if (kb < 1024) return '${kb.toStringAsFixed(1)} KB';
  final mb = kb / 1024;
  if (mb < 1024) return '${mb.toStringAsFixed(2)} MB';
  return '${(mb / 1024).toStringAsFixed(2)} GB';
}
