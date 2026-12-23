import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:office_viewer/office_viewer.dart';

import 'package:masterdocumentreader/l10n/l10n_extension.dart';
import 'package:masterdocumentreader/screens/viewers/pdf_viewer_screen.dart'
    show showDocumentDetailsSheet;
import 'package:masterdocumentreader/services/ad_service.dart';
import 'package:masterdocumentreader/services/bookmark_service.dart';
import 'package:masterdocumentreader/services/document_scanner_service.dart';
import 'package:masterdocumentreader/services/image_pdf_generation_service.dart';
import 'package:masterdocumentreader/services/office_to_pdf_conversion_service.dart';
import 'package:masterdocumentreader/screens/image_tools/pdf_success_screen.dart';
import 'package:masterdocumentreader/theme/document_file_name_dialog.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/theme/app_theme.dart';

class PptViewerScreen extends StatefulWidget {
  const PptViewerScreen({
    super.key,
    required this.document,
    this.showConvertToPdfAction = false,
  });

  final SupportedDocument document;
  final bool showConvertToPdfAction;

  @override
  State<PptViewerScreen> createState() => _PptViewerScreenState();
}

class _PptViewerScreenState extends State<PptViewerScreen> {
  static const _sharingChannel = MethodChannel(
    'master_document_reader/sharing',
  );

  late final OfficeDocumentController _controller;
  bool _searchOpen = false;
  bool _bookmarked = false;
  bool _presenting = false;
  bool _convertingToPdf = false;

  @override
  void initState() {
    super.initState();
    _controller = OfficeDocumentController(
      viewOptions: const OfficeViewOptions(
        slidesScrollMode: OfficeScrollMode.pagedHorizontal,
        initialZoom: ZoomLevel.fitPage,
        directionalPanLock: false,
      ),
    );
    unawaited(_controller.load(DocumentSource.file(widget.document.path)));
    unawaited(_loadBookmarkStatus());
  }

  Future<void> _loadBookmarkStatus() async {
    final bookmarks = await BookmarkService.getBookmarks();
    if (!mounted) return;
    setState(
      () => _bookmarked = bookmarks.any(
        (item) => item.path == widget.document.path,
      ),
    );
  }

  Future<void> _toggleBookmark() async {
    final next = !_bookmarked;
    await BookmarkService.setBookmarked(widget.document, bookmarked: next);
    if (!mounted) return;
    setState(() => _bookmarked = next);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            next
                ? context.l10n.addedToBookmark
                : context.l10n.removedFromBookmark,
            textAlign: TextAlign.center,
          ),
          width: 210,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(milliseconds: 1800),
          backgroundColor: AppTheme.cardOf(context),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
      );
  }

  Future<void> _shareFile() async {
    try {
      await _sharingChannel.invokeMethod<void>('shareFile', {
        'path': widget.document.path,
        'fileName': widget.document.name,
      });
    } on PlatformException {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.unableToShareFile)));
    } on MissingPluginException {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.sharingNotAvailable)));
    }
  }

  Future<void> _printFile() async {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.printingNotAvailablePpt)),
    );
  }

  String get _suggestedPdfName => widget.document.name.replaceFirst(
    RegExp(r'\.(pptx|ppt)$', caseSensitive: false),
    '',
  );

  Future<void> _convertToPdf() async {
    if (_convertingToPdf || _presenting) return;
    String? temporaryPdf;
    setState(() => _convertingToPdf = true);
    try {
      temporaryPdf = await OfficeToPdfConversionService.createTemporaryPdf(
        widget.document.path,
        expectedPartKind: PartKind.slide,
      );
    } catch (error) {
      debugPrint('PPT_TO_PDF_CONVERSION_FAILED: $error');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(_conversionErrorMessage(error))));
      }
    } finally {
      if (mounted) setState(() => _convertingToPdf = false);
    }
    if (!mounted || temporaryPdf == null) return;

    try {
      final savedPdf = await showDialog<String>(
        context: context,
        barrierDismissible: false,
        builder: (_) => DocumentFileNameDialog(
          initialName: _suggestedPdfName.isEmpty
              ? 'Converted_Presentation'
              : _suggestedPdfName,
          extension: '.pdf',
          onCreate: (baseName) => ImagePdfGenerationService.publishTemporaryPdf(
            temporaryPdf!,
            '$baseName.pdf',
            profilingTag: 'PPT_TO_PDF',
          ),
          onError: (error) {
            if (error is PlatformException && error.code == 'FILE_EXISTS') {
              return context.l10n.pdfNameAlreadyExists;
            }
            return context.l10n.couldNotSaveConvertedPdf;
          },
        ),
      );
      if (savedPdf == null || !mounted) return;
      final notice = context.l10n.pptSlidesExportNotice;
      await AdService.showInterstitial();
      if (!mounted) return;
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => PdfSuccessScreen(
            filePath: savedPdf,
            fileName: savedPdf.split(Platform.pathSeparator).last,
            conversionNotice: notice,
          ),
        ),
      );
    } catch (error) {
      debugPrint('PPT_TO_PDF_SAVE_FAILED: $error');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.couldNotSaveConvertedPdf)),
        );
      }
    } finally {
      try {
        final temporary = File(temporaryPdf);
        if (await temporary.exists()) await temporary.delete();
      } on FileSystemException {
        // A published PDF remains available even if temporary cleanup fails.
      }
    }
  }

  String _conversionErrorMessage(Object error) {
    if (error is FileSystemException) {
      return context.l10n.couldNotReadPresentation;
    }
    if (error is FormatException) {
      return context.l10n.couldNotConvertPresentation;
    }
    if (error.toString().toLowerCase().contains('password')) {
      return context.l10n.passwordProtectedPresentationCannotConvert;
    }
    return context.l10n.couldNotConvertPresentation;
  }

  Future<void> _showMoreMenu() async {
    var openPageDialog = false;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      isScrollControlled: true,
      builder: (sheetContext) => _PptMoreSheet(
        document: widget.document,
        isBookmarked: _bookmarked,
        onInfo: () {
          Navigator.pop(sheetContext);
          Future<void>.delayed(Duration.zero, () {
            if (!mounted) return;
            showDocumentDetailsSheet(
              context,
              fileName: widget.document.name,
              filePath: widget.document.path,
              category: 'ppt',
            );
          });
        },
        onPresent: () {
          Navigator.pop(sheetContext);
          _enterPresentation();
        },
        onShare: () {
          Navigator.pop(sheetContext);
          _shareFile();
        },
        onGoToPage: () {
          openPageDialog = true;
          Navigator.pop(sheetContext);
        },
        onBookmark: () {
          Navigator.pop(sheetContext);
          _toggleBookmark();
        },
        onPrint: () {
          Navigator.pop(sheetContext);
          _printFile();
        },
      ),
    );
    if (openPageDialog && mounted) _showGoToSlideDialog();
  }

  void _showGoToSlideDialog() {
    final slideCount = _controller.partsListenable.value.length;
    if (slideCount == 0) return;
    showDialog<void>(
      context: context,
      builder: (context) => _GoToSlideDialog(
        slideCount: slideCount,
        onConfirm: (slide) {
          Navigator.pop(context);
          _controller.goToPart(slide - 1);
        },
      ),
    );
  }

  Future<void> _enterPresentation() async {
    setState(() => _presenting = true);
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    await SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  Future<void> _exitPresentation() async {
    if (mounted) setState(() => _presenting = false);
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    await SystemChrome.setPreferredOrientations(DeviceOrientation.values);
  }

  @override
  void dispose() {
    _controller.dispose();
    if (_presenting) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_presenting,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop && _presenting) unawaited(_exitPresentation());
    },
    child: Scaffold(
      backgroundColor: AppTheme.backgroundOf(context),
      body: Stack(
        children: [
          _buildReader(),
          if (_convertingToPdf)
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
                        context.l10n.convertingToPdf,
                        style: TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: widget.showConvertToPdfAction && !_presenting
          ? SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: SizedBox(
                  height: 52,
                  child: FilledButton(
                    onPressed: _convertingToPdf ? null : _convertToPdf,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.selectedBlue,
                      foregroundColor: Colors.white,
                    ),
                    child: Text(context.l10n.convertToPdf),
                  ),
                ),
              ),
            )
          : null,
    ),
  );

  Widget _buildReader() => SafeArea(
    top: !_presenting,
    bottom: !_presenting,
    child: Column(
      children: [
        SizedBox(
          height: _presenting ? 0 : 48,
          child: _presenting
              ? null
              : Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                      color: AppTheme.textPrimaryOf(context),
                    ),
                    Expanded(
                      child: _searchOpen
                          ? OfficeSearchBar(controller: _controller)
                          : Text(
                              widget.document.name,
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
                      onPressed: () {
                        setState(() => _searchOpen = !_searchOpen);
                        if (!_searchOpen) _controller.search.clear();
                      },
                      tooltip: context.l10n.searchInPresentation,
                      icon: Icon(
                        _searchOpen ? Icons.close : Icons.search,
                        color: AppTheme.textPrimaryOf(context),
                      ),
                    ),
                    if (!_searchOpen)
                      IconButton(
                        onPressed: _showMoreMenu,
                        tooltip: context.l10n.moreOptions,
                        icon: Icon(
                          Icons.more_vert,
                          color: AppTheme.textPrimaryOf(context),
                        ),
                      ),
                  ],
                ),
        ),
        Expanded(
          child: Stack(
            children: [
              Positioned.fill(
                child: OfficeDocumentView(
                  controller: _controller,
                  partDecoration: OfficePartDecoration.none,
                  onFindRequested: () => setState(() => _searchOpen = true),
                ),
              ),
              if (!_presenting)
                Positioned(
                  top: 14,
                  right: 16,
                  child: _SlideCounter(controller: _controller),
                ),
              if (_presenting) ...[
                Positioned(
                  top: 8,
                  right: 8,
                  child: IconButton.filledTonal(
                    onPressed: _exitPresentation,
                    tooltip: 'Exit presentation',
                    icon: const Icon(Icons.close),
                  ),
                ),
                Positioned(
                  bottom: 12,
                  right: 16,
                  child: _SlideCounter(controller: _controller),
                ),
              ],
            ],
          ),
        ),
        SizedBox(
          height: _presenting ? 0 : 94,
          child: _SlideThumbnailStrip(controller: _controller),
        ),
      ],
    ),
  );
}

class _SlideCounter extends StatelessWidget {
  const _SlideCounter({required this.controller});

  final OfficeDocumentController controller;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: controller.currentPartListenable,
    builder: (context, index, _) => ValueListenableBuilder<List<PartInfo>>(
      valueListenable: controller.partsListenable,
      builder: (context, parts, _) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppTheme.cardOf(context),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppTheme.borderOf(context)),
        ),
        child: Text(
          '${parts.isEmpty ? 0 : index + 1}/${parts.length}',
          style: TextStyle(
            color: AppTheme.textPrimaryOf(context),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    ),
  );
}

class _SlideThumbnailStrip extends StatelessWidget {
  const _SlideThumbnailStrip({required this.controller});

  final OfficeDocumentController controller;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<List<PartInfo>>(
    valueListenable: controller.partsListenable,
    builder: (context, parts, _) => ValueListenableBuilder<int>(
      valueListenable: controller.currentPartListenable,
      builder: (context, selected, _) => ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        scrollDirection: Axis.horizontal,
        itemCount: parts.length,
        separatorBuilder: (_, _) => const SizedBox(width: 7),
        itemBuilder: (context, index) => GestureDetector(
          onTap: () => controller.goToPart(index),
          child: Container(
            width: 116,
            height: 76,
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(9),
              border: Border.all(
                color: index == selected
                    ? AppColors.selectedBlue
                    : AppColors.mainGrey,
                width: index == selected ? 2 : 1,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  OfficeThumbnail(
                    controller: controller,
                    part: index,
                    width: 110,
                    height: 70,
                    decoration: const BoxDecoration(color: Colors.white),
                    placeholder: (_) =>
                        ColoredBox(color: AppTheme.cardOf(context)),
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.mainBackground.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '${index + 1}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _PptMoreSheet extends StatelessWidget {
  const _PptMoreSheet({
    required this.document,
    required this.isBookmarked,
    required this.onInfo,
    required this.onPresent,
    required this.onShare,
    required this.onGoToPage,
    required this.onBookmark,
    required this.onPrint,
  });

  final SupportedDocument document;
  final bool isBookmarked;
  final VoidCallback onInfo;
  final VoidCallback onPresent;
  final VoidCallback onShare;
  final VoidCallback onGoToPage;
  final VoidCallback onBookmark;
  final VoidCallback onPrint;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Container(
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
          const SizedBox(height: 12),
          ListTile(
            contentPadding: EdgeInsets.zero,
            onTap: onInfo,
            leading: Image.asset(
              'assets/images/icons/ppt.png',
              width: 28,
              height: 40,
              errorBuilder: (_, _, _) => const Icon(
                Icons.slideshow_outlined,
                size: 30,
                color: AppColors.selectedBlue,
              ),
            ),
            title: Text(
              document.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppTheme.textPrimaryOf(context),
                fontSize: 14,
              ),
            ),
            subtitle: Text(
              document.path,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppColors.mainGrey, fontSize: 11),
            ),
            trailing: const Icon(
              Icons.chevron_right,
              color: AppColors.mainGrey,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 5),
            decoration: BoxDecoration(
              color: AppTheme.cardOf(context),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _PptMenuAction(
                  icon: Icons.present_to_all,
                  label: context.l10n.presentInFullscreen,
                  onTap: onPresent,
                ),
                _PptMenuAction(
                  icon: Icons.share,
                  label: context.l10n.share,
                  onTap: onShare,
                ),
                _PptMenuAction(
                  icon: Icons.pageview_outlined,
                  label: context.l10n.goToPage,
                  onTap: onGoToPage,
                ),
                _PptMenuAction(
                  icon: isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                  label: isBookmarked
                      ? context.l10n.removeBookmark
                      : context.l10n.categoryBookmark,
                  onTap: onBookmark,
                ),
                _PptMenuAction(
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

class _PptMenuAction extends StatelessWidget {
  const _PptMenuAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: SizedBox(
      height: 43,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: AppTheme.textPrimaryOf(context),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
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

class _GoToSlideDialog extends StatefulWidget {
  const _GoToSlideDialog({required this.slideCount, required this.onConfirm});

  final int slideCount;
  final ValueChanged<int> onConfirm;

  @override
  State<_GoToSlideDialog> createState() => _GoToSlideDialogState();
}

class _GoToSlideDialogState extends State<_GoToSlideDialog> {
  final _textController = TextEditingController();

  int? get _slide => int.tryParse(_textController.text.trim());
  bool get _isValid => (_slide ?? 0) >= 1 && (_slide ?? 0) <= widget.slideCount;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: AppTheme.cardOf(context),
    title: Text(
      context.l10n.enterSlideNumberToJump,
      style: TextStyle(color: AppTheme.textPrimaryOf(context), fontSize: 16),
    ),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.slideNumberRange(widget.slideCount),
          style: TextStyle(color: AppTheme.textPrimaryOf(context)),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _textController,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: (_) => setState(() {}),
          style: TextStyle(color: AppTheme.textPrimaryOf(context)),
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.mainGrey),
            ),
          ),
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(context.l10n.cancel),
      ),
      FilledButton(
        onPressed: _isValid ? () => widget.onConfirm(_slide!) : null,
        child: Text(context.l10n.ok),
      ),
    ],
  );
}
