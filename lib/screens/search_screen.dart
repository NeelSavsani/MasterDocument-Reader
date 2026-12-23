import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:masterdocumentreader/l10n/l10n_extension.dart';
import 'package:masterdocumentreader/services/bookmark_service.dart';
import 'package:masterdocumentreader/services/document_scanner_service.dart';
import 'package:masterdocumentreader/services/file_access_permission_service.dart';
import 'package:masterdocumentreader/services/file_actions_service.dart';
import 'package:masterdocumentreader/services/recent_files_service.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/theme/app_theme.dart';
import 'package:masterdocumentreader/theme/file_actions_menu.dart';
import 'package:masterdocumentreader/widgets/anchored_banner_ad.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.initialCategoryKey = 'all'});

  final String initialCategoryKey;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen>
    with WidgetsBindingObserver {
  final _searchController = TextEditingController();
  List<SupportedDocument> _documents = const [];
  final Set<String> _bookmarkedPaths = {};
  String _selectedCategory = 'all';
  bool _isLoading = true;
  bool _hasAccess = false;
  bool _isRequestingAccess = false;

  bool get _isSavedCollection =>
      _selectedCategory == 'bookmarks' || _selectedCategory == 'recent';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _selectedCategory =
        const {'bookmarks', 'recent'}.contains(widget.initialCategoryKey)
        ? widget.initialCategoryKey
        : 'all';
    DocumentScannerService.documentsNotifier.addListener(
      _onIndexedDocumentsChanged,
    );
    BookmarkService.changesNotifier.addListener(_onSavedCollectionsChanged);
    RecentFilesService.changesNotifier.addListener(_onSavedCollectionsChanged);
    _loadDocuments();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadDocuments(forceRefresh: false);
    }
  }

  void _onIndexedDocumentsChanged() {
    if (_isSavedCollection) return;
    final documents = DocumentScannerService.documentsNotifier.value;
    if (!mounted || documents == null) return;
    setState(() {
      _documents = documents;
      _hasAccess = true;
      _isLoading = false;
    });
  }

  void _onSavedCollectionsChanged() {
    if (!mounted) return;
    _loadDocuments(forceRefresh: false);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    DocumentScannerService.documentsNotifier.removeListener(
      _onIndexedDocumentsChanged,
    );
    BookmarkService.changesNotifier.removeListener(_onSavedCollectionsChanged);
    RecentFilesService.changesNotifier.removeListener(
      _onSavedCollectionsChanged,
    );
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadDocuments({bool forceRefresh = false}) async {
    if (_isSavedCollection) {
      if (_documents.isEmpty) setState(() => _isLoading = true);
      try {
        final values = await Future.wait([
          BookmarkService.getBookmarks(),
          RecentFilesService.getRecentDocuments(),
        ]);
        if (!mounted) return;
        final bookmarks = values[0] as List<SupportedDocument>;
        final recent = values[1] as List<RecentDocument>;
        setState(() {
          _hasAccess = true;
          _documents = _selectedCategory == 'bookmarks'
              ? bookmarks
              : recent.map((entry) => entry.document).toList();
          _bookmarkedPaths
            ..clear()
            ..addAll(bookmarks.map((document) => document.path));
          _isLoading = false;
        });
      } catch (error) {
        debugPrint('Could not load saved search results: $error');
        if (mounted) setState(() => _isLoading = false);
      }
      return;
    }
    if (_documents.isEmpty) setState(() => _isLoading = true);
    var hasAccess = false;
    var documents = const <SupportedDocument>[];
    try {
      hasAccess = await FileAccessPermissionService.hasFileAccess();
      if (hasAccess) {
        documents = await DocumentScannerService.findSupportedDocuments(
          forceRefresh: forceRefresh,
        );
      }
      final bookmarks = await BookmarkService.getBookmarks();
      if (!mounted) return;
      setState(() {
        _hasAccess = hasAccess;
        _documents = documents;
        _bookmarkedPaths
          ..clear()
          ..addAll(bookmarks.map((document) => document.path));
        _isLoading = false;
      });
    } catch (error) {
      debugPrint('Could not load search results: $error');
      if (!mounted) return;
      setState(() {
        _hasAccess = hasAccess;
        _documents = documents;
        _isLoading = false;
      });
    }
  }

  Future<void> _requestAccess() async {
    setState(() => _isRequestingAccess = true);
    await FileAccessPermissionService.requestFileAccess();
    if (!mounted) return;
    setState(() => _isRequestingAccess = false);
    await _loadDocuments();
  }

  List<SupportedDocument> get _results {
    final query = _searchController.text.trim().toLowerCase();
    return _documents.where((document) {
      final matchesCategory =
          _isSavedCollection ||
          _selectedCategory == 'all' ||
          document.category == _selectedCategory;
      return matchesCategory && document.name.toLowerCase().contains(query);
    }).toList()..sort((a, b) => b.modified.compareTo(a.modified));
  }

  Future<void> _toggleBookmark(SupportedDocument document) async {
    final bookmarked = !_bookmarkedPaths.contains(document.path);
    setState(() {
      if (bookmarked) {
        _bookmarkedPaths.add(document.path);
      } else {
        _bookmarkedPaths.remove(document.path);
      }
    });
    await BookmarkService.setBookmarked(document, bookmarked: bookmarked);
    if (_selectedCategory == 'bookmarks' && !bookmarked && mounted) {
      setState(
        () => _documents = _documents
            .where((item) => item.path != document.path)
            .toList(),
      );
    }
  }

  Future<void> _openDocument(SupportedDocument document) async {
    await FileActionsService.open(context, document);
  }

  @override
  Widget build(BuildContext context) {
    final results = _results;
    final textPrimary = AppTheme.textPrimaryOf(context);
    return Scaffold(
      backgroundColor: AppTheme.backgroundOf(context),
      bottomNavigationBar: const BottomAdBar(),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 12, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 40,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.cardOf(context),
                        borderRadius: BorderRadius.circular(27),
                      ),
                      child: TextField(
                        controller: _searchController,
                        autofocus: true,
                        onChanged: (_) => setState(() {}),
                        style: TextStyle(color: textPrimary),
                        textAlignVertical: TextAlignVertical.center,
                        cursorColor: AppColors.selectedBlue,
                        decoration: InputDecoration(
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                          hintText: context.l10n.searchForFiles,
                          hintStyle: const TextStyle(color: AppColors.mainGrey),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  tooltip: context.l10n.clearSearch,
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints.tightFor(
                                    width: 28,
                                    height: 28,
                                  ),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() {});
                                  },
                                  icon: Icon(
                                    Icons.close,
                                    color: textPrimary,
                                    size: 19,
                                  ),
                                )
                              : null,
                        ),
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    child: Text(
                      context.l10n.cancel,
                      style: TextStyle(
                        color: textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.selectedBlue,
                onRefresh: () => _loadDocuments(forceRefresh: true),
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.selectedBlue,
                        ),
                      )
                    : !_hasAccess
                    ? _SearchEmptyState(
                        message: context.l10n.storageAccessNeededToSearch,
                        buttonLabel: _isRequestingAccess
                            ? context.l10n.waitingForAccess
                            : context.l10n.allowStorageAccess,
                        onPressed: _isRequestingAccess ? null : _requestAccess,
                      )
                    : results.isEmpty
                    ? _SearchEmptyState(
                        message: _searchController.text.isEmpty
                            ? context.l10n.noFilesFound
                            : context.l10n.noMatchingFiles,
                        buttonLabel: '',
                        onPressed: null,
                      )
                    : ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount: results.length,
                        itemBuilder: (context, index) {
                          final document = results[index];
                          return _SearchResultRow(
                            document: document,
                            bookmarked: _bookmarkedPaths.contains(
                              document.path,
                            ),
                            onTap: () => _openDocument(document),
                            onBookmarkTap: () => _toggleBookmark(document),
                            onOpen: () => _openDocument(document),
                            onShare: () =>
                                FileActionsService.share(context, document),
                            onDetails: () => FileActionsService.showDetails(
                              context,
                              document,
                            ),
                            onDeleted: () {
                              if (!mounted) return;
                              setState(() {
                                _documents = _documents
                                    .where((item) => item.path != document.path)
                                    .toList();
                                _bookmarkedPaths.remove(document.path);
                              });
                            },
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchResultRow extends StatelessWidget {
  const _SearchResultRow({
    required this.document,
    required this.bookmarked,
    required this.onTap,
    required this.onBookmarkTap,
    required this.onOpen,
    required this.onShare,
    required this.onDetails,
    required this.onDeleted,
  });

  final SupportedDocument document;
  final bool bookmarked;
  final VoidCallback onTap;
  final VoidCallback onBookmarkTap;
  final VoidCallback onOpen;
  final VoidCallback onShare;
  final VoidCallback onDetails;
  final VoidCallback onDeleted;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 90,
        child: Row(
          children: [
            const SizedBox(width: 22),
            Image.asset(
              'assets/images/icons/${_iconForCategory(document.category)}',
              width: 40,
              height: 50,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => Icon(
                Icons.insert_drive_file_outlined,
                size: 42,
                color: _categoryColor(document.category),
              ),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    document.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppTheme.textPrimaryOf(context),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_formatDate(document.modified, Localizations.localeOf(context).toString())} · ${_formatBytes(document.sizeBytes, Localizations.localeOf(context).toString())}',
                    style: const TextStyle(
                      color: AppColors.mainGrey,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onBookmarkTap,
              icon: Icon(
                bookmarked ? Icons.bookmark : Icons.bookmark_border,
                color: AppColors.mainGrey,
                size: 25,
              ),
            ),
            FileActionsMenu(
              document: document,
              onOpen: onOpen,
              onShare: onShare,
              onDetails: onDetails,
              onDeleted: onDeleted,
            ),
            const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }
}

class _SearchEmptyState extends StatelessWidget {
  const _SearchEmptyState({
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
        height: 280,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(message, style: const TextStyle(color: AppColors.mainGrey)),
              if (buttonLabel.isNotEmpty) ...[
                const SizedBox(height: 8),
                TextButton(onPressed: onPressed, child: Text(buttonLabel)),
              ],
            ],
          ),
        ),
      ),
    ],
  );
}

String _iconForCategory(String category) => switch (category) {
  'pdf' => 'pdf.png',
  'word' => 'word.png',
  'excel' => 'excel.png',
  'ppt' => 'ppt.png',
  'txt' => 'txt.png',
  _ => 'all.png',
};

Color _categoryColor(String category) => switch (category) {
  'pdf' => const Color(0xFFFF2638),
  'word' => const Color(0xFF168DFF),
  'excel' => const Color(0xFF00A65A),
  'ppt' => const Color(0xFFFF7600),
  'txt' => const Color(0xFF7D8FBF),
  _ => const Color(0xFFFFB000),
};

String _formatDate(DateTime date, String localeName) =>
    DateFormat.yMd(localeName).format(date);

String _formatBytes(int bytes, String localeName) {
  final numberFormat = NumberFormat.decimalPattern(localeName)
    ..maximumFractionDigits = 1;
  if (bytes < 1024) return '${numberFormat.format(bytes)} B';
  if (bytes < 1024 * 1024) {
    return '${numberFormat.format(bytes / 1024)} KB';
  }
  if (bytes < 1024 * 1024 * 1024) {
    return '${numberFormat.format(bytes / (1024 * 1024))} MB';
  }
  return '${numberFormat.format(bytes / (1024 * 1024 * 1024))} GB';
}
