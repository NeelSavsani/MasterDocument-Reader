import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:masterdocumentreader/l10n/l10n_extension.dart';
import 'package:masterdocumentreader/screens/all_files_screen.dart';
import 'package:masterdocumentreader/screens/viewers/word_viewer_screen.dart';
import 'package:masterdocumentreader/services/bookmark_service.dart';
import 'package:masterdocumentreader/services/document_scanner_service.dart';
import 'package:masterdocumentreader/services/file_access_permission_service.dart';
import 'package:masterdocumentreader/services/file_actions_service.dart';
import 'package:masterdocumentreader/services/recent_files_service.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/theme/app_theme.dart';
import 'package:masterdocumentreader/widgets/anchored_banner_ad.dart';

class WordToPdfScreen extends StatefulWidget {
  const WordToPdfScreen({super.key});

  @override
  State<WordToPdfScreen> createState() => _WordToPdfScreenState();
}

class _WordToPdfScreenState extends State<WordToPdfScreen>
    with WidgetsBindingObserver {
  final _searchController = TextEditingController();
  final Set<String> _bookmarkedPaths = {};
  List<SupportedDocument> _documents = const [];
  bool _loading = true;
  bool _hasAccess = false;
  bool _searchOpen = false;
  bool _requestingAccess = false;

  static bool _isSupportedWord(SupportedDocument document) {
    final extension = document.name.split('.').last.toLowerCase();
    return document.category == 'word' &&
        const {'doc', 'docx'}.contains(extension);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    DocumentScannerService.documentsNotifier.addListener(_onDocumentsChanged);
    unawaited(_loadDocuments());
    unawaited(_loadBookmarks());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    DocumentScannerService.documentsNotifier.removeListener(
      _onDocumentsChanged,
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

  void _onDocumentsChanged() {
    final indexed = DocumentScannerService.documentsNotifier.value;
    if (!mounted || indexed == null) return;
    setState(() {
      _documents = _sortedWords(indexed);
      _hasAccess = true;
      _loading = false;
    });
  }

  List<SupportedDocument> _sortedWords(Iterable<SupportedDocument> docs) =>
      docs.where(_isSupportedWord).toList()
        ..sort((a, b) => b.modified.compareTo(a.modified));

  Future<void> _loadDocuments({
    bool showLoading = true,
    bool forceRefresh = false,
  }) async {
    if (showLoading && mounted) setState(() => _loading = true);
    var hasAccess = false;
    List<SupportedDocument> words = const [];
    try {
      hasAccess = await FileAccessPermissionService.hasFileAccess();
      if (hasAccess) {
        words = _sortedWords(
          await DocumentScannerService.findSupportedDocuments(
            forceRefresh: forceRefresh,
          ),
        );
      }
    } catch (error) {
      debugPrint('Could not load Word documents for conversion: $error');
    }
    if (!mounted) return;
    setState(() {
      _hasAccess = hasAccess;
      _documents = words;
      _loading = false;
    });
  }

  Future<void> _loadBookmarks() async {
    try {
      final bookmarks = await BookmarkService.getBookmarks();
      if (mounted) {
        setState(() => _bookmarkedPaths.addAll(bookmarks.map((d) => d.path)));
      }
    } catch (error) {
      debugPrint('Could not load Word bookmarks: $error');
    }
  }

  Future<void> _requestAccess() async {
    setState(() => _requestingAccess = true);
    try {
      await FileAccessPermissionService.requestFileAccess();
      if (mounted) await _loadDocuments();
    } catch (error) {
      debugPrint('Could not request document access: $error');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.couldNotAccessStorage)),
        );
      }
    } finally {
      if (mounted) setState(() => _requestingAccess = false);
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
    } catch (error) {
      if (!mounted) return;
      setState(() {
        if (next) {
          _bookmarkedPaths.remove(document.path);
        } else {
          _bookmarkedPaths.add(document.path);
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.unableToUpdateBookmark)),
      );
    }
  }

  Future<void> _openWord(SupportedDocument document) async {
    try {
      if (!await File(document.path).exists()) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.l10n.wordDocumentUnavailable)),
          );
          await _loadDocuments(forceRefresh: true);
        }
        return;
      }
      await RecentFilesService.recordOpened(document);
      if (!mounted) return;
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => WordViewerScreen(
            document: document,
            showConvertToPdfAction: true,
          ),
        ),
      );
    } catch (error) {
      debugPrint('Could not open selected Word document: $error');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.unableToOpenWordDocument)),
        );
      }
    }
  }

  List<SupportedDocument> get _visibleDocuments {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return _documents;
    return _documents
        .where((document) => document.name.toLowerCase().contains(query))
        .toList();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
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
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                  color: AppTheme.textPrimaryOf(context),
                ),
                Expanded(
                  child: _searchOpen
                      ? TextField(
                          controller: _searchController,
                          autofocus: true,
                          onChanged: (_) => setState(() {}),
                          style: TextStyle(
                            color: AppTheme.textPrimaryOf(context),
                          ),
                          cursorColor: AppColors.selectedBlue,
                          decoration: InputDecoration(
                            hintText: context.l10n.searchWordDocuments,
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
                          context.l10n.toolWordToPdf,
                          style: TextStyle(
                            color: AppTheme.textPrimaryOf(context),
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
                IconButton(
                  onPressed: () {
                    setState(() {
                      _searchOpen = !_searchOpen;
                      if (!_searchOpen) _searchController.clear();
                    });
                  },
                  tooltip: _searchOpen
                      ? context.l10n.closeSearch
                      : context.l10n.search,
                  icon: Icon(
                    _searchOpen ? Icons.close : Icons.search,
                    color: AppTheme.textPrimaryOf(context),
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
              child: _buildList(),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _buildList() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.selectedBlue),
      );
    }
    if (!_hasAccess) {
      return _emptyState(
        context.l10n.storageAccessNeededToShowWordDocuments,
        _requestingAccess
            ? context.l10n.waitingForAccess
            : context.l10n.allowStorageAccess,
        _requestingAccess ? null : _requestAccess,
      );
    }
    final documents = _visibleDocuments;
    if (documents.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: MediaQuery.sizeOf(context).height * .55,
            child: Center(
              child: Text(
                _searchController.text.trim().isEmpty
                    ? context.l10n.noWordDocumentsFound
                    : context.l10n.noMatchingWordDocumentsFound,
                style: const TextStyle(color: AppColors.mainGrey),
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
          onTap: () => _openWord(document),
          onOpen: () => _openWord(document),
          onShare: () => FileActionsService.share(context, document),
          onDetails: () => FileActionsService.showDetails(context, document),
        );
      },
    );
  }

  Widget _emptyState(String message, String button, VoidCallback? onPressed) =>
      ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: MediaQuery.sizeOf(context).height * .55,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    message,
                    style: const TextStyle(color: AppColors.mainGrey),
                  ),
                  const SizedBox(height: 8),
                  TextButton(onPressed: onPressed, child: Text(button)),
                ],
              ),
            ),
          ),
        ],
      );
}
