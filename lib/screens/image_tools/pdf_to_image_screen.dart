import 'dart:async';
import 'dart:collection';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:masterdocumentreader/l10n/l10n_extension.dart';
import 'package:masterdocumentreader/screens/all_files_screen.dart';
import 'package:masterdocumentreader/screens/image_tools/pdf_success_screen.dart';
import 'package:masterdocumentreader/services/bookmark_service.dart';
import 'package:masterdocumentreader/services/document_scanner_service.dart';
import 'package:masterdocumentreader/services/file_access_permission_service.dart';
import 'package:masterdocumentreader/services/file_actions_service.dart';
import 'package:masterdocumentreader/services/pdf_to_image_conversion_service.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/theme/app_theme.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:masterdocumentreader/services/ad_service.dart';
import 'package:masterdocumentreader/widgets/anchored_banner_ad.dart';

class PdfToImageScreen extends StatefulWidget {
  const PdfToImageScreen({super.key});

  @override
  State<PdfToImageScreen> createState() => _PdfToImageScreenState();
}

class _PdfToImageScreenState extends State<PdfToImageScreen>
    with WidgetsBindingObserver {
  final TextEditingController _searchController = TextEditingController();
  final Set<String> _bookmarkedPaths = {};
  List<SupportedDocument> _documents = const [];
  bool _isLoading = true;
  bool _hasAccess = false;
  bool _isSearchOpen = false;
  bool _isRequestingAccess = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    DocumentScannerService.documentsNotifier.addListener(
      _onIndexedDocumentsChanged,
    );
    unawaited(_loadDocuments());
    unawaited(_loadBookmarks());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    DocumentScannerService.documentsNotifier.removeListener(
      _onIndexedDocumentsChanged,
    );
    _searchController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_loadDocuments(showLoading: false));
    }
  }

  List<SupportedDocument> _pdfsFrom(Iterable<SupportedDocument> documents) =>
      documents.where((document) => document.category == 'pdf').toList()
        ..sort((a, b) => b.modified.compareTo(a.modified));

  void _onIndexedDocumentsChanged() {
    final indexed = DocumentScannerService.documentsNotifier.value;
    if (!mounted || indexed == null) return;
    setState(() {
      _documents = _pdfsFrom(indexed);
      _hasAccess = true;
      _isLoading = false;
    });
  }

  Future<void> _loadDocuments({bool showLoading = true}) async {
    if (showLoading && mounted) setState(() => _isLoading = true);
    var access = false;
    List<SupportedDocument> documents = const [];
    try {
      access = await FileAccessPermissionService.hasFileAccess();
      if (access) {
        documents = _pdfsFrom(
          await DocumentScannerService.findSupportedDocuments(),
        );
      }
    } catch (error) {
      debugPrint('Could not load PDFs for image conversion: $error');
    }
    if (!mounted) return;
    setState(() {
      _hasAccess = access;
      _documents = documents;
      _isLoading = false;
    });
  }

  Future<void> _loadBookmarks() async {
    try {
      final bookmarks = await BookmarkService.getBookmarks();
      if (mounted) {
        setState(() {
          _bookmarkedPaths.addAll(bookmarks.map((document) => document.path));
        });
      }
    } catch (error) {
      debugPrint('Could not load PDF bookmarks: $error');
    }
  }

  Future<void> _requestAccess() async {
    setState(() => _isRequestingAccess = true);
    try {
      await FileAccessPermissionService.requestFileAccess();
      if (mounted) await _loadDocuments();
    } catch (error) {
      if (mounted) _showMessage(context.l10n.couldNotAccessStorage);
    } finally {
      if (mounted) setState(() => _isRequestingAccess = false);
    }
  }

  Future<void> _toggleBookmark(SupportedDocument document) async {
    final next = !_bookmarkedPaths.contains(document.path);
    setState(() {
      if (next) {
        _bookmarkedPaths.add(document.path);
      } else {
        _bookmarkedPaths.remove(document.path);
      }
    });
    try {
      await BookmarkService.setBookmarked(document, bookmarked: next);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        if (next) {
          _bookmarkedPaths.remove(document.path);
        } else {
          _bookmarkedPaths.add(document.path);
        }
      });
      _showMessage(context.l10n.unableToUpdateBookmark);
    }
  }

  Future<void> _selectPdf(SupportedDocument document) async {
    if (!await File(document.path).exists()) {
      if (mounted) _showMessage(context.l10n.pdfNoLongerAvailable);
      await _loadDocuments();
      return;
    }
    if (!mounted) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => PdfToImagePageSelectionScreen(document: document),
      ),
    );
    if (mounted) unawaited(_loadDocuments(showLoading: false));
  }

  List<SupportedDocument> get _visibleDocuments {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return _documents;
    return _documents
        .where((document) => document.name.toLowerCase().contains(query))
        .toList();
  }

  void _toggleSearch() {
    setState(() {
      _isSearchOpen = !_isSearchOpen;
      if (!_isSearchOpen) _searchController.clear();
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: AppTheme.overlayStyleOf(context),
    child: Scaffold(
      backgroundColor: AppTheme.backgroundOf(context),
      bottomNavigationBar: const BottomAdBar(),
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 52,
              child: Row(
                children: [
                  IconButton(
                    tooltip: context.l10n.back,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                    color: AppTheme.textPrimaryOf(context),
                  ),
                  Expanded(
                    child: _isSearchOpen
                        ? TextField(
                            controller: _searchController,
                            autofocus: true,
                            onChanged: (_) => setState(() {}),
                            textAlignVertical: TextAlignVertical.center,
                            style: TextStyle(
                              color: AppTheme.textPrimaryOf(context),
                            ),
                            cursorColor: AppColors.selectedBlue,
                            decoration: InputDecoration(
                              hintText: context.l10n.searchPdfs,
                              hintStyle: const TextStyle(
                                color: AppColors.mainGrey,
                              ),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              isDense: true,
                            ),
                          )
                        : Text(
                            context.l10n.toolPdfToImage,
                            style: TextStyle(
                              color: AppTheme.textPrimaryOf(context),
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                  IconButton(
                    onPressed: _toggleSearch,
                    tooltip: _isSearchOpen
                        ? context.l10n.closeSearch
                        : context.l10n.search,
                    icon: Icon(
                      _isSearchOpen ? Icons.close : Icons.search,
                      color: AppTheme.textPrimaryOf(context),
                      size: 24,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.selectedBlue,
                onRefresh: () => _loadDocuments(),
                child: _buildContent(),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.selectedBlue),
      );
    }
    if (!_hasAccess) {
      return _emptyList(
        context.l10n.storageAccessNeededToShowPdfs,
        button: TextButton(
          onPressed: _isRequestingAccess ? null : _requestAccess,
          child: Text(
            _isRequestingAccess
                ? context.l10n.waitingForAccess
                : context.l10n.allowStorageAccess,
          ),
        ),
      );
    }
    final documents = _visibleDocuments;
    if (documents.isEmpty) {
      return _emptyList(
        _searchController.text.trim().isEmpty
            ? context.l10n.noPdfFilesFound
            : context.l10n.noMatchingPdfsFound,
      );
    }
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: documents.length,
      itemBuilder: (context, index) {
        final document = documents[index];
        return DocumentListTile(
          document: document,
          bookmarked: _bookmarkedPaths.contains(document.path),
          onBookmarkTap: () => _toggleBookmark(document),
          onTap: () => _selectPdf(document),
          onOpen: () => _selectPdf(document),
          onShare: () => FileActionsService.share(context, document),
          onDetails: () => FileActionsService.showDetails(context, document),
        );
      },
    );
  }

  Widget _emptyList(String message, {Widget? button}) => ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    children: [
      SizedBox(
        height: MediaQuery.sizeOf(context).height * .55,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(message, style: const TextStyle(color: AppColors.mainGrey)),
              ?button,
            ],
          ),
        ),
      ),
    ],
  );
}

class PdfToImagePageSelectionScreen extends StatefulWidget {
  const PdfToImagePageSelectionScreen({super.key, required this.document});

  final SupportedDocument document;

  @override
  State<PdfToImagePageSelectionScreen> createState() =>
      _PdfToImagePageSelectionScreenState();
}

class _PdfToImagePageSelectionScreenState
    extends State<PdfToImagePageSelectionScreen> {
  final LinkedHashMap<int, Uint8List> _thumbnailCache = LinkedHashMap();
  final Set<Future<void>> _thumbnailTasks = {};
  PdfDocument? _pdf;
  Set<int> _selectedPages = {};
  String? _loadError;
  bool _loading = true;
  bool _converting = false;
  int _completedPages = 0;
  int _conversionPageCount = 0;

  List<PdfPage> get _pages => _pdf?.pages ?? const <PdfPage>[];
  int get _selectedCount => _selectedPages.length;

  @override
  void initState() {
    super.initState();
    unawaited(_openPdf());
  }

  @override
  void dispose() {
    final document = _pdf;
    if (document != null) {
      final pending = Future.wait(_thumbnailTasks.toList());
      unawaited(pending.whenComplete(document.dispose));
    }
    super.dispose();
  }

  Future<void> _openPdf() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      await pdfrxFlutterInitialize();
      final document = await PdfDocument.openFile(widget.document.path);
      if (!mounted) {
        await document.dispose();
        return;
      }
      if (document.pages.isEmpty) {
        await document.dispose();
        throw const FormatException('This PDF has no pages.');
      }
      setState(() {
        _pdf = document;
        _selectedPages = {for (final page in document.pages) page.pageNumber};
        _loading = false;
      });
    } catch (error) {
      if (mounted) {
        setState(() {
          _loadError =
              error is FormatException &&
                  error.message == 'This PDF has no pages.'
              ? context.l10n.pdfHasNoPages
              : context.l10n.couldNotOpenPdfDamagedOrProtected;
          _loading = false;
        });
      }
      debugPrint('Could not open PDF for image conversion: $error');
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
      final thumbScale =
          320 / (page.width > page.height ? page.width : page.height);
      final image = await page.renderForDisplay(
        fullWidth: page.width * thumbScale,
        fullHeight: page.height * thumbScale,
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
        while (_thumbnailCache.length > 24) {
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

  void _togglePage(int pageNumber, bool? selected) {
    setState(() {
      if (selected ?? false) {
        _selectedPages.add(pageNumber);
      } else {
        _selectedPages.remove(pageNumber);
      }
    });
  }

  void _toggleAll(bool? _) {
    setState(() {
      if (_selectedPages.length == _pages.length) {
        _selectedPages.clear();
      } else {
        _selectedPages = {for (final page in _pages) page.pageNumber};
      }
    });
  }

  Future<void> _convert() async {
    if (_converting || _selectedPages.isEmpty) return;
    setState(() {
      _converting = true;
      _completedPages = 0;
      _conversionPageCount = _selectedPages.length;
    });
    try {
      final result = await PdfToImageConversionService.convert(
        pdfPath: widget.document.path,
        pdfFileName: widget.document.name,
        selectedPageNumbers: _pages
            .where((page) => _selectedPages.contains(page.pageNumber))
            .map((page) => page.pageNumber)
            .toList(),
        onProgress: (complete, total) {
          if (mounted) {
            setState(() {
              _completedPages = complete;
              _conversionPageCount = total;
            });
          }
        },
      );
      if (!mounted) return;
      await AdService.showInterstitial();
      if (!mounted) return;
      await Navigator.of(context).pushReplacement<void, void>(
        MaterialPageRoute<void>(
          builder: (_) => PdfSuccessScreen(
            filePath: result.paths.first,
            fileName: result.fileNames.first,
            documentType: PdfSuccessDocumentType.images,
            generatedImagePaths: result.paths,
            generatedImageCount: result.paths.length,
          ),
        ),
      );
    } on PlatformException catch (error) {
      if (mounted) {
        _showMessage(
          error.code == 'FILE_EXISTS'
              ? context.l10n.imageAlreadyExistsDownloads
              : context.l10n.couldNotSaveConvertedImages,
        );
      }
    } catch (error) {
      debugPrint('PDF to image conversion failed: $error');
      if (mounted) _showMessage(_localizedConversionError(error));
    } finally {
      if (mounted) setState(() => _converting = false);
    }
  }

  String _localizedConversionError(Object error) {
    final l10n = context.l10n;
    if (error is FileSystemException &&
        error.message == 'The selected PDF is unavailable.') {
      return l10n.selectedPdfUnavailable;
    }
    if (error is FormatException) {
      final message = error.message;
      switch (message) {
        case 'Select at least one PDF page.':
          return l10n.selectAtLeastOnePdfPage;
        case 'A selected page number is invalid.':
          return l10n.invalidSelectedPageNumber;
        case 'The PDF filename is invalid.':
          return l10n.validPdfFilename;
      }
      final render = RegExp(r'^Could not render PDF page (\d+)\.$')
          .firstMatch(message);
      if (render != null) {
        return l10n.couldNotRenderPdfPage(int.parse(render.group(1)!));
      }
      final encode = RegExp(r'^Could not encode PDF page (\d+)\.$')
          .firstMatch(message);
      if (encode != null) {
        return l10n.couldNotEncodePdfPage(int.parse(encode.group(1)!));
      }
    }
    return l10n.couldNotConvertPdf;
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: AppTheme.overlayStyleOf(context),
    child: Scaffold(
      backgroundColor: AppTheme.backgroundOf(context),
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                SizedBox(
                  height: 52,
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: context.l10n.back,
                        onPressed: _converting
                            ? null
                            : () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                        color: AppTheme.textPrimaryOf(context),
                      ),
                      Expanded(
                        child: Text(
                          context.l10n.toolPdfToImage,
                          style: TextStyle(
                            color: AppTheme.textPrimaryOf(context),
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (!_loading && _loadError == null)
                        Checkbox(
                          tristate: true,
                          value: _selectedCount == 0
                              ? false
                              : _selectedCount == _pages.length
                              ? true
                              : null,
                          onChanged: _converting ? null : _toggleAll,
                          activeColor: AppColors.selectedBlue,
                          side: BorderSide(
                            color: AppTheme.textMutedOf(context),
                          ),
                        ),
                      const SizedBox(width: 8),
                    ],
                  ),
                ),
                Expanded(child: _buildPageContent()),
              ],
            ),
            if (_converting)
              Positioned.fill(
                child: ColoredBox(
                  color: Colors.black.withValues(alpha: .62),
                  child: Center(
                    child: Container(
                      width: 260,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppTheme.cardOf(context),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const CircularProgressIndicator(
                            color: AppColors.selectedBlue,
                          ),
                          const SizedBox(height: 14),
                          Text(
                            context.l10n.convertingPageOfTotal(
                              _completedPages,
                              _conversionPageCount,
                            ),
                            style: TextStyle(
                              color: AppTheme.textPrimaryOf(context),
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
      bottomNavigationBar: BottomAdBar(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: SizedBox(
            height: 52,
            child: FilledButton(
              onPressed: _converting || _loading || _selectedPages.isEmpty
                  ? null
                  : _convert,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.selectedBlue,
                foregroundColor: Colors.white,
                disabledBackgroundColor: AppColors.selectedBlue.withValues(
                  alpha: .35,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
              child: Text(
                _converting
                    ? context.l10n.converting
                    : _selectedPages.isEmpty
                    ? context.l10n.convertAction
                    : context.l10n.convertSelectedCount(_selectedCount),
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
  );

  Widget _buildPageContent() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.selectedBlue),
      );
    }
    if (_loadError != null || _pdf == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _loadError ?? context.l10n.couldNotOpenPdfDamagedOrProtected,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.mainGrey),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: _openPdf,
                child: Text(context.l10n.tryAgain),
              ),
            ],
          ),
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
        final selected = _selectedPages.contains(page.pageNumber);
        return _PdfPageThumbnail(
          key: ValueKey('pdf-page-${page.pageNumber}'),
          page: page,
          selected: selected,
          onSelected: (value) => _togglePage(page.pageNumber, value),
          load: () => _loadThumbnail(page),
        );
      },
    );
  }
}

class _PdfPageThumbnail extends StatefulWidget {
  const _PdfPageThumbnail({
    super.key,
    required this.page,
    required this.selected,
    required this.onSelected,
    required this.load,
  });

  final PdfPage page;
  final bool selected;
  final ValueChanged<bool?> onSelected;
  final Future<Uint8List?> Function() load;

  @override
  State<_PdfPageThumbnail> createState() => _PdfPageThumbnailState();
}

class _PdfPageThumbnailState extends State<_PdfPageThumbnail> {
  late Future<Uint8List?> _bytes;

  @override
  void initState() {
    super.initState();
    _bytes = widget.load();
  }

  @override
  void didUpdateWidget(covariant _PdfPageThumbnail oldWidget) {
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
              Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  height: 28,
                  alignment: Alignment.center,
                  color: Colors.black.withValues(alpha: .68),
                  child: Text(
                    context.l10n.pageNumber(widget.page.pageNumber),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 2,
                right: 2,
                child: Checkbox(
                  value: widget.selected,
                  onChanged: widget.onSelected,
                  activeColor: AppColors.selectedBlue,
                  side: BorderSide(color: AppTheme.textMutedOf(context)),
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
