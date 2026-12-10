import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:masterdocumentreader/services/document_scanner_service.dart';
import 'package:masterdocumentreader/services/bookmark_service.dart';
import 'package:masterdocumentreader/services/recent_files_service.dart';
import 'package:masterdocumentreader/services/file_access_permission_service.dart';
import 'package:masterdocumentreader/services/file_actions_service.dart';
import 'package:masterdocumentreader/screens/search_screen.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/theme/file_category_tabs.dart';
import 'package:masterdocumentreader/theme/file_actions_menu.dart';

class AllFilesScreen extends StatefulWidget {
  const AllFilesScreen({
    super.key,
    this.title = 'All Files',
    this.categoryKey = 'all',
  });

  final String title;
  final String categoryKey;

  @override
  State<AllFilesScreen> createState() => _AllFilesScreenState();
}

class _AllFilesScreenState extends State<AllFilesScreen>
    with WidgetsBindingObserver {
  List<SupportedDocument> _documents = const [];
  List<SupportedDocument> _savedBookmarks = const [];
  List<RecentDocument> _recentDocuments = const [];
  final Set<String> _bookmarkedPaths = {};
  bool _isLoading = true;
  bool _hasAccess = false;
  bool _isRequestingAccess = false;
  String _sortBy = 'date';
  bool _sortAscending = false;
  late String _selectedCategoryKey;

  bool get _isSavedCollection =>
      _selectedCategoryKey == 'bookmarks' || _selectedCategoryKey == 'recent';

  @override
  void initState() {
    super.initState();
    _selectedCategoryKey = widget.categoryKey;
    WidgetsBinding.instance.addObserver(this);
    if (_isSavedCollection) {
      _loadSavedCollection();
    } else {
      DocumentScannerService.documentsNotifier.addListener(
        _onIndexedDocumentsChanged,
      );
      _loadDocuments();
      _loadBookmarks();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (_isSavedCollection) {
        _loadSavedCollection(showLoading: false);
      } else {
        _loadDocuments(showLoading: false);
      }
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
    if (!_isSavedCollection) {
      DocumentScannerService.documentsNotifier.removeListener(
        _onIndexedDocumentsChanged,
      );
    }
    super.dispose();
  }

  Future<void> _loadBookmarks() async {
    final bookmarks = await BookmarkService.getBookmarks();
    if (!mounted) return;
    setState(() {
      _savedBookmarks = bookmarks;
      _bookmarkedPaths
        ..clear()
        ..addAll(bookmarks.map((document) => document.path));
    });
  }

  Future<void> _loadSavedCollection({bool showLoading = true}) async {
    if (showLoading) setState(() => _isLoading = true);
    try {
      final values = await Future.wait([
        BookmarkService.getBookmarks(),
        RecentFilesService.getRecentDocuments(),
      ]);
      if (!mounted) return;
      final bookmarks = values[0] as List<SupportedDocument>;
      final recent = values[1] as List<RecentDocument>;
      setState(() {
        _savedBookmarks = bookmarks;
        _recentDocuments = recent;
        _bookmarkedPaths
          ..clear()
          ..addAll(bookmarks.map((document) => document.path));
        _hasAccess = true;
        _isLoading = false;
      });
    } catch (error) {
      debugPrint('Could not load saved documents: $error');
      if (mounted) setState(() => _isLoading = false);
    }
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
    if (_selectedCategoryKey == 'bookmarks' && !bookmarked && mounted) {
      setState(
        () => _savedBookmarks = _savedBookmarks
            .where((item) => item.path != document.path)
            .toList(),
      );
    }
  }

  Future<void> _openDocument(SupportedDocument document) async {
    await FileActionsService.open(context, document);
  }

  Future<void> _loadDocuments({
    bool showLoading = true,
    bool forceRefresh = false,
  }) async {
    if (showLoading) setState(() => _isLoading = true);
    var hasAccess = false;
    var documents = const <SupportedDocument>[];
    try {
      hasAccess = await FileAccessPermissionService.hasFileAccess();
      if (hasAccess) {
        documents = await DocumentScannerService.findSupportedDocuments(
          forceRefresh: forceRefresh,
        );
      }
    } catch (error) {
      debugPrint('Could not load device documents: $error');
    }
    if (!mounted) return;
    setState(() {
      _hasAccess = hasAccess;
      _documents = documents;
      _isLoading = false;
    });
  }

  Future<void> _requestAccess() async {
    setState(() => _isRequestingAccess = true);
    await FileAccessPermissionService.requestFileAccess();
    if (!mounted) return;
    setState(() => _isRequestingAccess = false);
    await _loadDocuments();
  }

  List<SupportedDocument> get _visibleDocuments {
    final source = switch (_selectedCategoryKey) {
      'bookmarks' => _savedBookmarks,
      'recent' => _recentDocuments.map((entry) => entry.document).toList(),
      _ => _documents,
    };
    final filtered = source
        .where(
          (document) =>
              _isSavedCollection ||
              _selectedCategoryKey == 'all' ||
              document.category == _selectedCategoryKey,
        )
        .toList();
    filtered.sort((a, b) {
      final comparison = switch (_sortBy) {
        'name' => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        'fileSize' => a.sizeBytes.compareTo(b.sizeBytes),
        'fileType' => a.category.compareTo(b.category),
        _ =>
          _selectedCategoryKey == 'recent'
              ? _recentIndex(b.path).compareTo(_recentIndex(a.path))
              : a.modified.compareTo(b.modified),
      };
      if (_sortBy == 'fileType' && comparison == 0) {
        return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      }
      if (_selectedCategoryKey == 'recent' && _sortBy == 'date') {
        return comparison;
      }
      return _sortAscending ? comparison : -comparison;
    });
    if (_selectedCategoryKey == 'recent' && _sortBy == 'date') return filtered;
    return filtered;
  }

  Future<void> _showSortOptions() async {
    var selectedSort = _sortBy;
    var sortAscending = _sortAscending;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => _SortOptionsSheet(
          selectedSort: selectedSort,
          ascending: sortAscending,
          showFileType: _selectedCategoryKey == 'all',
          onSortChanged: (value) => setSheetState(() => selectedSort = value),
          onOrderChanged: (value) => setSheetState(() => sortAscending = value),
          onApply: () {
            setState(() {
              _sortBy = selectedSort;
              _sortAscending = sortAscending;
            });
            Navigator.of(sheetContext).pop();
          },
        ),
      ),
    );
  }

  int _recentIndex(String path) =>
      _recentDocuments.indexWhere((entry) => entry.document.path == path);

  DateTime? _openedAtFor(String path) {
    for (final entry in _recentDocuments) {
      if (entry.document.path == path) return entry.openedAt;
    }
    return null;
  }

  String get _currentTitle => switch (_selectedCategoryKey) {
    'all' => 'All Files',
    'pdf' => 'PDF Files',
    'word' => 'Word Files',
    'excel' => 'Excel Files',
    'ppt' => 'PPT Files',
    'txt' => 'TXT Files',
    _ => widget.title,
  };

  Color get _headerColor => switch (_selectedCategoryKey) {
    'pdf' => AppColors.pdfHeader,
    'word' => AppColors.wordHeader,
    'excel' => AppColors.excelHeader,
    'ppt' => AppColors.pptHeader,
    'txt' => AppColors.txtHeader,
    'bookmarks' => AppColors.bookmarkHeader,
    'recent' => AppColors.recentHeader,
    _ => AppColors.allFilesHeader,
  };

  @override
  Widget build(BuildContext context) {
    final documents = _visibleDocuments;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: _headerColor,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: AppColors.mainBackground,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.mainBackground,
        body: SafeArea(
          child: Column(
            children: [
              Container(
                color: _headerColor,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(2, 2, 6, 4),
                  child: SizedBox(
                    height: 48,
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                          color: Colors.white,
                        ),
                        Expanded(
                          child: Text(
                            _currentTitle,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(context).push<void>(
                            MaterialPageRoute<void>(
                              builder: (_) => SearchScreen(
                                initialCategoryKey: _selectedCategoryKey,
                              ),
                            ),
                          ),
                          tooltip: 'Search',
                          icon: const Icon(
                            Icons.search,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                        IconButton(
                          onPressed: _showSortOptions,
                          tooltip: 'Sort files',
                          icon: const Icon(
                            Icons.sort,
                            color: Colors.white,
                            size: 23,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(18),
                  ),
                  child: ColoredBox(
                    color: AppColors.mainBackground,
                    child: Column(
                      children: [
                        if (!_isSavedCollection)
                          FileCategoryTabs(
                            selectedCategory: _selectedCategoryKey,
                            onSelected: (category) =>
                                setState(() => _selectedCategoryKey = category),
                          ),
                        Expanded(
                          child: RefreshIndicator(
                            color: AppColors.selectedBlue,
                            onRefresh: () => _isSavedCollection
                                ? _loadSavedCollection(showLoading: false)
                                : _loadDocuments(
                                    showLoading: false,
                                    forceRefresh: true,
                                  ),
                            child: CustomScrollView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              slivers: [
                                if (_isLoading)
                                  const SliverFillRemaining(
                                    hasScrollBody: false,
                                    child: Center(
                                      child: CircularProgressIndicator(
                                        color: AppColors.selectedBlue,
                                      ),
                                    ),
                                  )
                                else if (!_hasAccess && !_isSavedCollection)
                                  SliverFillRemaining(
                                    hasScrollBody: false,
                                    child: _EmptyFileState(
                                      message: 'Storage access is needed to show files',
                                      buttonLabel: _isRequestingAccess
                                          ? 'Waiting for access…'
                                          : 'Allow storage access',
                                      onPressed: _isRequestingAccess
                                          ? null
                                          : _requestAccess,
                                    ),
                                  )
                                else if (documents.isEmpty)
                                  SliverFillRemaining(
                                    hasScrollBody: false,
                                    child: Center(
                                      child: Text(
                                        _selectedCategoryKey == 'recent'
                                            ? 'No recent files'
                                            : _selectedCategoryKey ==
                                                  'bookmarks'
                                            ? 'No bookmarked files'
                                            : 'No ${_currentTitle.toLowerCase()} files found',
                                        style: const TextStyle(
                                          color: AppColors.mainGrey,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                  )
                                else
                                  SliverList(
                                    delegate: SliverChildBuilderDelegate((
                                      context,
                                      index,
                                    ) {
                                      final document = documents[index];
                                      return DocumentListTile(
                                        document: document,
                                        accessedAt:
                                            _selectedCategoryKey == 'recent'
                                            ? _openedAtFor(document.path)
                                            : null,
                                        bookmarked: _bookmarkedPaths.contains(
                                          document.path,
                                        ),
                                        onBookmarkTap: () =>
                                            _toggleBookmark(document),
                                        onTap: () => _openDocument(document),
                                        onOpen: () => _openDocument(document),
                                        onShare: () => FileActionsService.share(
                                          context,
                                          document,
                                        ),
                                        onDetails: () =>
                                            FileActionsService.showDetails(
                                              context,
                                              document,
                                            ),
                                      );
                                    }, childCount: documents.length),
                                  ),
                              ],
                            ),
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
      ),
    );
  }
}

class _SortOptionsSheet extends StatelessWidget {
  const _SortOptionsSheet({
    required this.selectedSort,
    required this.ascending,
    required this.showFileType,
    required this.onSortChanged,
    required this.onOrderChanged,
    required this.onApply,
  });

  final String selectedSort;
  final bool ascending;
  final bool showFileType;
  final ValueChanged<String> onSortChanged;
  final ValueChanged<bool> onOrderChanged;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        decoration: const BoxDecoration(
          color: AppColors.mainBackground,
          borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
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
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Filter by',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _SortChoice(
                    label: 'Name',
                    selected: selectedSort == 'name',
                    onTap: () => onSortChanged('name'),
                  ),
                ),
                Expanded(
                  child: _SortChoice(
                    label: 'Date',
                    selected: selectedSort == 'date',
                    onTap: () => onSortChanged('date'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _SortChoice(
                    label: 'File Size',
                    selected: selectedSort == 'fileSize',
                    onTap: () => onSortChanged('fileSize'),
                  ),
                ),
                Expanded(
                  child: showFileType
                      ? _SortChoice(
                          label: 'File Type',
                          selected: selectedSort == 'fileType',
                          onTap: () => onSortChanged('fileType'),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.only(top: 14, bottom: 10),
              child: Divider(color: AppColors.cardBackground, height: 1),
            ),
            Row(
              children: [
                Expanded(
                  child: _SortChoice(
                    label: 'Ascending',
                    selected: ascending,
                    onTap: () => onOrderChanged(true),
                  ),
                ),
                Expanded(
                  child: _SortChoice(
                    label: 'Descending',
                    selected: !ascending,
                    onTap: () => onOrderChanged(false),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton(
                onPressed: onApply,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.selectedBlue,
                  foregroundColor: Colors.white,
                  shape: const StadiumBorder(),
                  elevation: 0,
                ),
                child: const Text(
                  'Apply Filter',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SortChoice extends StatelessWidget {
  const _SortChoice({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.selectedBlue : AppColors.mainGrey;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        height: 34,
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: color, width: 3),
              ),
              child: selected
                  ? Center(
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                        ),
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: selected ? AppColors.selectedBlue : Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DocumentListTile extends StatelessWidget {
  const DocumentListTile({
    super.key,
    required this.document,
    required this.bookmarked,
    required this.onBookmarkTap,
    required this.onOpen,
    required this.onShare,
    required this.onDetails,
    this.onTap,
    this.accessedAt,
  });

  final SupportedDocument document;
  final bool bookmarked;
  final VoidCallback onBookmarkTap;
  final VoidCallback onOpen;
  final VoidCallback onShare;
  final VoidCallback onDetails;
  final VoidCallback? onTap;
  final DateTime? accessedAt;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 63,
        child: Row(
          children: [
            const SizedBox(width: 10),
            Image.asset(
              'assets/images/icons/${_iconForCategory(document.category)}',
              width: 27,
              height: 38,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 16),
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
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${_relativeTime(accessedAt ?? document.modified)} · ${_formatBytes(document.sizeBytes)}',
                    style: const TextStyle(
                      color: AppColors.mainGrey,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onBookmarkTap,
              tooltip: bookmarked ? 'Remove bookmark' : 'Bookmark',
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(width: 36, height: 48),
              icon: Icon(
                bookmarked ? Icons.bookmark : Icons.bookmark_border,
                color: bookmarked ? Colors.white : AppColors.mainGrey,
                size: 21,
              ),
            ),
            FileActionsMenu(
              onOpen: onOpen,
              onShare: onShare,
              onDetails: onDetails,
            ),
            const SizedBox(width: 7),
          ],
        ),
      ),
    );
  }
}

class _EmptyFileState extends StatelessWidget {
  const _EmptyFileState({
    required this.message,
    required this.buttonLabel,
    required this.onPressed,
  });

  final String message;
  final String buttonLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Center(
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
    );
  }
}

String _iconForCategory(String category) => switch (category) {
  'pdf' => 'pdf.png',
  'word' => 'word.png',
  'excel' => 'excel.png',
  'ppt' => 'ppt.png',
  'txt' => 'txt.png',
  _ => 'all.png',
};

String _relativeTime(DateTime modified) {
  final difference = DateTime.now().difference(modified);
  if (difference.inMinutes < 1) return 'Just now';
  if (difference.inMinutes < 60) return '${difference.inMinutes} minutes ago';
  if (difference.inHours < 24) return '${difference.inHours} hours ago';
  if (difference.inDays == 1) return 'Yesterday';
  if (difference.inDays < 30) return '${difference.inDays} days ago';
  return '${modified.day}/${modified.month}/${modified.year}';
}

String _formatBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
  if (bytes < 1024 * 1024 * 1024) {
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
  return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
}
