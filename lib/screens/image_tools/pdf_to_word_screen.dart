import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:masterdocumentreader/screens/all_files_screen.dart';
import 'package:masterdocumentreader/screens/viewers/pdf_viewer_screen.dart';
import 'package:masterdocumentreader/services/bookmark_service.dart';
import 'package:masterdocumentreader/services/document_scanner_service.dart';
import 'package:masterdocumentreader/services/file_access_permission_service.dart';
import 'package:masterdocumentreader/services/file_actions_service.dart';
import 'package:masterdocumentreader/services/recent_files_service.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/theme/app_theme.dart';

class PdfToWordScreen extends StatefulWidget {
  const PdfToWordScreen({super.key});

  @override
  State<PdfToWordScreen> createState() => _PdfToWordScreenState();
}

class _PdfToWordScreenState extends State<PdfToWordScreen>
    with WidgetsBindingObserver {
  final TextEditingController _searchController = TextEditingController();
  List<SupportedDocument> _documents = const [];
  final Set<String> _bookmarkedPaths = {};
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

  void _onIndexedDocumentsChanged() {
    final documents = DocumentScannerService.documentsNotifier.value;
    if (!mounted || documents == null) return;
    setState(() {
      _documents = _pdfsFrom(documents);
      _hasAccess = true;
      _isLoading = false;
    });
  }

  List<SupportedDocument> _pdfsFrom(Iterable<SupportedDocument> documents) {
    final pdfs =
        documents.where((document) => document.category == 'pdf').toList()
          ..sort((a, b) => b.modified.compareTo(a.modified));
    return pdfs;
  }

  Future<void> _loadDocuments({
    bool showLoading = true,
    bool forceRefresh = false,
  }) async {
    if (showLoading && mounted) setState(() => _isLoading = true);
    var hasAccess = false;
    List<SupportedDocument> pdfs = const [];
    try {
      hasAccess = await FileAccessPermissionService.hasFileAccess();
      if (hasAccess) {
        final documents = await DocumentScannerService.findSupportedDocuments(
          forceRefresh: forceRefresh,
        );
        pdfs = _pdfsFrom(documents);
      }
    } catch (error) {
      debugPrint('Could not load PDFs for conversion: $error');
    }
    if (!mounted) return;
    setState(() {
      _hasAccess = hasAccess;
      _documents = pdfs;
      _isLoading = false;
    });
  }

  Future<void> _loadBookmarks() async {
    try {
      final bookmarks = await BookmarkService.getBookmarks();
      if (!mounted) return;
      setState(
        () =>
            _bookmarkedPaths.addAll(bookmarks.map((document) => document.path)),
      );
    } catch (error) {
      debugPrint('Could not load PDF bookmarks: $error');
    }
  }

  Future<void> _requestAccess() async {
    setState(() => _isRequestingAccess = true);
    try {
      await FileAccessPermissionService.requestFileAccess();
      if (!mounted) return;
      await _loadDocuments();
    } catch (error) {
      debugPrint('Could not request PDF access: $error');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not access storage.')),
        );
      }
    } finally {
      if (mounted) setState(() => _isRequestingAccess = false);
    }
  }

  Future<void> _toggleBookmark(SupportedDocument document) async {
    final nextValue = !_bookmarkedPaths.contains(document.path);
    setState(() {
      if (nextValue) {
        _bookmarkedPaths.add(document.path);
      } else {
        _bookmarkedPaths.remove(document.path);
      }
    });
    try {
      await BookmarkService.setBookmarked(document, bookmarked: nextValue);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        if (nextValue) {
          _bookmarkedPaths.remove(document.path);
        } else {
          _bookmarkedPaths.add(document.path);
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to update bookmark.')),
      );
    }
  }

  Future<void> _openPdf(SupportedDocument document) async {
    try {
      if (!await File(document.path).exists()) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('This PDF is no longer available.')),
        );
        await _loadDocuments(forceRefresh: true);
        return;
      }
      await RecentFilesService.recordOpened(document);
      if (!mounted) return;
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => PdfViewerScreen(
            filePath: document.path,
            fileName: document.name,
            showConvertToWordAction: true,
          ),
        ),
      );
    } catch (error) {
      debugPrint('Could not open selected PDF: $error');
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Unable to open this PDF.')));
    }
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

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.overlayStyleOf(context),
      child: Scaffold(
        backgroundColor: AppTheme.backgroundOf(context),
        body: SafeArea(
          child: Column(
            children: [
              SizedBox(
                height: 52,
                child: Row(
                  children: [
                    IconButton(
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
                              decoration: const InputDecoration(
                                hintText: 'Search PDFs',
                                hintStyle: TextStyle(color: AppColors.mainGrey),
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                isDense: true,
                              ),
                            )
                          : Text(
                              'Select a PDF',
                              style: TextStyle(
                                color: AppTheme.textPrimaryOf(context),
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                    IconButton(
                      onPressed: _toggleSearch,
                      tooltip: _isSearchOpen ? 'Close search' : 'Search',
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
                  onRefresh: () =>
                      _loadDocuments(showLoading: false, forceRefresh: true),
                  child: _buildContent(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.selectedBlue),
      );
    }
    if (!_hasAccess) {
      return _PdfSelectionEmptyState(
        message: 'Storage access is needed to show PDFs',
        buttonLabel: _isRequestingAccess
            ? 'Waiting for access…'
            : 'Allow storage access',
        onPressed: _isRequestingAccess ? null : _requestAccess,
      );
    }
    final documents = _visibleDocuments;
    if (documents.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.55,
            child: Center(
              child: Text(
                _searchController.text.trim().isEmpty
                    ? 'No PDF files found'
                    : 'No matching PDFs found',
                style: const TextStyle(color: AppColors.mainGrey, fontSize: 14),
              ),
            ),
          ),
        ],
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
          onTap: () => _openPdf(document),
          onOpen: () => _openPdf(document),
          onShare: () => FileActionsService.share(context, document),
          onDetails: () => FileActionsService.showDetails(context, document),
        );
      },
    );
  }
}

class _PdfSelectionEmptyState extends StatelessWidget {
  const _PdfSelectionEmptyState({
    required this.message,
    required this.buttonLabel,
    required this.onPressed,
  });

  final String message;
  final String buttonLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    children: [
      SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.55,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                message,
                style: const TextStyle(color: AppColors.mainGrey, fontSize: 14),
              ),
              const SizedBox(height: 8),
              TextButton(onPressed: onPressed, child: Text(buttonLabel)),
            ],
          ),
        ),
      ),
    ],
  );
}
