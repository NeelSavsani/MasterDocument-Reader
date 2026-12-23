import 'dart:async';
import 'dart:collection';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:masterdocumentreader/l10n/l10n_extension.dart';
import 'package:masterdocumentreader/screens/image_tools/pdf_success_screen.dart';
import 'package:masterdocumentreader/services/document_scanner_service.dart';
import 'package:masterdocumentreader/services/pdf_split_service.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/theme/app_theme.dart';
import 'package:masterdocumentreader/widgets/discard_changes_guard.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:masterdocumentreader/services/ad_service.dart';
import 'package:masterdocumentreader/widgets/anchored_banner_ad.dart';

class PdfSplitPageSelectionScreen extends StatefulWidget {
  const PdfSplitPageSelectionScreen({
    super.key,
    required this.document,
    required this.pageCount,
  });

  final SupportedDocument document;
  final int pageCount;

  @override
  State<PdfSplitPageSelectionScreen> createState() =>
      _PdfSplitPageSelectionScreenState();
}

class _PdfSplitPageSelectionScreenState
    extends State<PdfSplitPageSelectionScreen> {
  final LinkedHashMap<int, Uint8List> _thumbnailCache =
      LinkedHashMap<int, Uint8List>();
  final Set<Future<void>> _thumbnailTasks = <Future<void>>{};
  final Set<int> _selectedPages = <int>{};
  PdfDocument? _pdf;
  bool _loading = true;
  bool _processing = false;
  bool _loadFailed = false;

  List<PdfPage> get _pages => _pdf?.pages ?? const <PdfPage>[];
  bool get _allSelected =>
      _pages.isNotEmpty && _selectedPages.length == _pages.length;

  @override
  void initState() {
    super.initState();
    unawaited(_openPdf());
  }

  @override
  void dispose() {
    final document = _pdf;
    if (document != null) {
      unawaited(
        Future.wait(_thumbnailTasks.toList()).whenComplete(document.dispose),
      );
    }
    super.dispose();
  }

  Future<void> _openPdf() async {
    setState(() {
      _loading = true;
      _loadFailed = false;
    });
    try {
      await pdfrxFlutterInitialize();
      final document = await PdfDocument.openFile(
        widget.document.path,
        useProgressiveLoading: false,
      );
      if (!mounted) {
        await document.dispose();
        return;
      }
      if (document.pages.isEmpty || document.pages.length != widget.pageCount) {
        await document.dispose();
        throw const FormatException(
          'The PDF page count changed. Reopen the split tool.',
        );
      }
      setState(() {
        _pdf = document;
        _loading = false;
      });
    } catch (error) {
      if (mounted) {
        setState(() {
          _loadFailed = true;
          _loading = false;
        });
      }
      debugPrint('Could not load pages for PDF splitting: $error');
    }
  }

  Future<Uint8List?> _loadThumbnail(PdfPage page) async {
    final task = Completer<void>();
    _thumbnailTasks.add(task.future);
    try {
      final cached = _thumbnailCache.remove(page.pageNumber);
      if (cached != null) {
        _thumbnailCache[page.pageNumber] = cached;
        return cached;
      }
      final scale = 320 / math.max(page.width, page.height);
      final image = await page.renderForDisplay(
        fullWidth: page.width * scale,
        fullHeight: page.height * scale,
        backgroundColor: 0xFFFFFFFF,
      );
      if (image == null) return null;
      try {
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        if (data == null) return null;
        final bytes = data.buffer.asUint8List(
          data.offsetInBytes,
          data.lengthInBytes,
        );
        _thumbnailCache[page.pageNumber] = bytes;
        while (_thumbnailCache.length > 32) {
          _thumbnailCache.remove(_thumbnailCache.keys.first);
        }
        return bytes;
      } finally {
        image.dispose();
      }
    } finally {
      _thumbnailTasks.remove(task.future);
      task.complete();
    }
  }

  void _togglePage(int pageNumber, bool selected) {
    setState(() {
      if (selected) {
        _selectedPages.add(pageNumber);
      } else {
        _selectedPages.remove(pageNumber);
      }
    });
  }

  void _toggleAll() {
    setState(() {
      if (_allSelected) {
        _selectedPages.clear();
      } else {
        _selectedPages.addAll(_pages.map((page) => page.pageNumber));
      }
    });
  }

  Future<void> _extract() async {
    if (_processing || _selectedPages.isEmpty) return;
    final orderedPages = _pages
        .where((page) => _selectedPages.contains(page.pageNumber))
        .map((page) => page.pageNumber)
        .toList(growable: false);
    final baseName = widget.document.name.replaceFirst(
      RegExp(r'\.pdf$', caseSensitive: false),
      '',
    );
    setState(() => _processing = true);
    try {
      final path = await PdfSplitService.extractPages(
        sourcePath: widget.document.path,
        pageNumbers: orderedPages,
        outputBaseName: '${baseName}_selected_pages',
      );
      if (!mounted) return;
      final notice = context.l10n.extractedSelectedPagesNotice(
        orderedPages.length,
        widget.document.name,
      );
      await AdService.showInterstitial();
      if (!mounted) return;
      await Navigator.of(context).pushReplacement<void, void>(
        MaterialPageRoute<void>(
          builder: (_) => PdfSuccessScreen(
            filePath: path,
            fileName: path.split(Platform.pathSeparator).last,
            conversionNotice: notice,
          ),
        ),
      );
    } on FileSystemException catch (error) {
      if (mounted) _showError(_localizedExtractError(error.message));
    } on FormatException catch (error) {
      if (mounted) _showError(_localizedExtractError(error.message));
    } on PlatformException catch (error) {
      if (mounted) {
        _showError(
          error.code == 'FILE_EXISTS'
              ? context.l10n.mergeFileAlreadyExists
              : context.l10n.couldNotSaveExtractedPdfDownloads,
        );
      }
    } catch (error) {
      debugPrint('Could not extract PDF pages: $error');
      if (mounted) _showError(context.l10n.couldNotExtractPdfPages);
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  String _localizedExtractError(String message) {
    final l10n = context.l10n;
    return switch (message) {
      'The selected PDF is unavailable.' => l10n.selectedPdfUnavailable,
      'A selected page number is invalid.' => l10n.invalidSelectedPageNumber,
      'The extracted document is not a valid PDF.' => l10n.invalidExtractedPdf,
      _ => message,
    };
  }

  void _showError(String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));

  @override
  Widget build(BuildContext context) => DiscardChangesGuard(
    hasChanges: _selectedPages.isNotEmpty,
    isBusy: _processing || _loading,
    child: AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.overlayStyleOf(context),
      child: Scaffold(
        backgroundColor: AppTheme.backgroundOf(context),
        body: SafeArea(
          child: Column(
            children: [
              SizedBox(
                height: 54,
                child: Row(
                  children: [
                    IconButton(
                      tooltip: context.l10n.back,
                      onPressed: _processing
                          ? null
                          : () => Navigator.of(context).maybePop(),
                      icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                      color: AppTheme.textPrimaryOf(context),
                    ),
                    Expanded(
                      child: Text(
                        context.l10n.selectPages,
                        style: TextStyle(
                          color: AppTheme.textPrimaryOf(context),
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Checkbox(
                      tristate: true,
                      value: _allSelected
                          ? true
                          : (_selectedPages.isEmpty ? false : null),
                      activeColor: AppColors.selectedBlue,
                      onChanged: _processing || _loading
                          ? null
                          : (_) => _toggleAll(),
                    ),
                    const SizedBox(width: 8),
                  ],
                ),
              ),
              Expanded(child: _buildPageGrid()),
            ],
          ),
        ),
        bottomNavigationBar: BottomAdBar(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
            child: SizedBox(
              height: 54,
              child: FilledButton(
                onPressed: _selectedPages.isEmpty || _processing || _loading
                    ? null
                    : _extract,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.selectedBlue,
                  disabledBackgroundColor: AppTheme.cardOf(context),
                  foregroundColor: Colors.white,
                  disabledForegroundColor: AppColors.mainGrey,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
                child: _processing
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        _selectedPages.isEmpty
                            ? context.l10n.continueAction
                            : context.l10n.continueWithCount(
                                _selectedPages.length,
                              ),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _buildPageGrid() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.selectedBlue),
      );
    }
    if (_loadFailed || _pdf == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              context.l10n.couldNotLoadPdfPages,
              style: const TextStyle(color: AppColors.mainGrey),
            ),
            TextButton(onPressed: _openPdf, child: Text(context.l10n.tryAgain)),
          ],
        ),
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 20),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: .7,
      ),
      itemCount: _pages.length,
      itemBuilder: (context, index) {
        final page = _pages[index];
        final pageNumber = page.pageNumber;
        final selected = _selectedPages.contains(pageNumber);
        return _SplitPageThumbnail(
          key: ValueKey<String>('split-page-$pageNumber'),
          page: page,
          selected: selected,
          load: () => _loadThumbnail(page),
          onSelected: (value) => _togglePage(pageNumber, value),
        );
      },
    );
  }
}

class _SplitPageThumbnail extends StatefulWidget {
  const _SplitPageThumbnail({
    super.key,
    required this.page,
    required this.selected,
    required this.load,
    required this.onSelected,
  });

  final PdfPage page;
  final bool selected;
  final Future<Uint8List?> Function() load;
  final ValueChanged<bool> onSelected;

  @override
  State<_SplitPageThumbnail> createState() => _SplitPageThumbnailState();
}

class _SplitPageThumbnailState extends State<_SplitPageThumbnail> {
  late Future<Uint8List?> _bytes;

  @override
  void initState() {
    super.initState();
    _bytes = widget.load();
  }

  @override
  void didUpdateWidget(covariant _SplitPageThumbnail oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.page, widget.page)) _bytes = widget.load();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: Material(
      color: AppTheme.cardOf(context),
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => widget.onSelected(!widget.selected),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(
              color: widget.selected
                  ? AppColors.selectedBlue
                  : AppTheme.borderOf(context),
              width: widget.selected ? 2 : 1,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              FutureBuilder<Uint8List?>(
                future: _bytes,
                builder: (context, snapshot) {
                  if (snapshot.hasData) {
                    return Padding(
                      padding: const EdgeInsets.all(8),
                      child: Image.memory(
                        snapshot.data!,
                        fit: BoxFit.contain,
                        gaplessPlayback: true,
                      ),
                    );
                  }
                  if (snapshot.hasError) {
                    return const Center(
                      child: Icon(
                        Icons.broken_image_outlined,
                        color: AppColors.mainGrey,
                      ),
                    );
                  }
                  return const Center(
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.selectedBlue,
                      ),
                    ),
                  );
                },
              ),
              Positioned(
                top: 6,
                right: 6,
                child: Checkbox(
                  value: widget.selected,
                  activeColor: AppColors.selectedBlue,
                  onChanged: (value) => widget.onSelected(value ?? false),
                ),
              ),
              Positioned(
                bottom: 8,
                left: 8,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.mainBackground.withValues(alpha: .8),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    child: Text(
                      '${widget.page.pageNumber}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
