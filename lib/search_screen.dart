import 'package:flutter/material.dart';

import 'services/bookmark_service.dart';
import 'services/document_scanner_service.dart';
import 'services/file_access_permission_service.dart';
import 'services/file_actions_service.dart';
import 'services/recent_files_service.dart';
import 'theme/app_colors.dart';
import 'theme/file_actions_menu.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.initialCategoryKey = 'all'});

  final String initialCategoryKey;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen>
    with WidgetsBindingObserver {
  static const _categories = <(String, String)>[
    ('All', 'all'),
    ('PDF', 'pdf'),
    ('Word', 'word'),
    ('Excel', 'excel'),
    ('PPT', 'ppt'),
    ('TXT', 'txt'),
  ];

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
    _selectedCategory = widget.initialCategoryKey;
    DocumentScannerService.documentsNotifier.addListener(
      _onIndexedDocumentsChanged,
    );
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

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    DocumentScannerService.documentsNotifier.removeListener(
      _onIndexedDocumentsChanged,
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
    return Scaffold(
      backgroundColor: AppColors.mainBackground,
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
                        color: AppColors.cardBackground,
                        borderRadius: BorderRadius.circular(27),
                      ),
                      child: TextField(
                        controller: _searchController,
                        autofocus: true,
                        onChanged: (_) => setState(() {}),
                        style: const TextStyle(color: Colors.white),
                        textAlignVertical: TextAlignVertical.center,
                        cursorColor: AppColors.selectedBlue,
                        decoration: InputDecoration(
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                          hintText: 'Search for files...',
                          hintStyle: const TextStyle(color: AppColors.mainGrey),
                          border: InputBorder.none,
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  tooltip: 'Clear search',
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints.tightFor(
                                    width: 28,
                                    height: 28,
                                  ),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() {});
                                  },
                                  icon: const Icon(
                                    Icons.close,
                                    color: AppColors.textWhite,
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
                    child: const Text(
                      'Cancel',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (!_isSavedCollection)
              SizedBox(
                height: 58,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 0),
                  children: [
                    for (final (label, key) in _categories)
                      _SearchCategoryTab(
                        label: label,
                        selected: _selectedCategory == key,
                        onTap: () => setState(() => _selectedCategory = key),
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
                        message: 'Storage access is needed to search files',
                        buttonLabel: _isRequestingAccess
                            ? 'Waiting for access…'
                            : 'Allow storage access',
                        onPressed: _isRequestingAccess ? null : _requestAccess,
                      )
                    : results.isEmpty
                    ? _SearchEmptyState(
                        message: _searchController.text.isEmpty
                            ? 'No files found'
                            : 'No matching files',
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

class _SearchCategoryTab extends StatelessWidget {
  const _SearchCategoryTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: SizedBox(
      width: 88,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : AppColors.mainGrey,
              fontSize: 16,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            width: selected ? 40 : 0,
            height: 3,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ],
      ),
    ),
  );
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
  });

  final SupportedDocument document;
  final bool bookmarked;
  final VoidCallback onTap;
  final VoidCallback onBookmarkTap;
  final VoidCallback onOpen;
  final VoidCallback onShare;
  final VoidCallback onDetails;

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
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_formatDate(document.modified)} · ${_formatBytes(document.sizeBytes)}',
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
              onOpen: onOpen,
              onShare: onShare,
              onDetails: onDetails,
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

String _formatDate(DateTime date) =>
    '${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}/${date.year}';

String _formatBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
  if (bytes < 1024 * 1024 * 1024) {
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
  return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
}
