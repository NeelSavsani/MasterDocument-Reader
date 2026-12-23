import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:masterdocumentreader/l10n/l10n_extension.dart';
import 'package:masterdocumentreader/services/document_scanner_service.dart';
import 'package:masterdocumentreader/services/bookmark_service.dart';
import 'package:masterdocumentreader/services/recent_files_service.dart';
import 'package:masterdocumentreader/services/file_access_permission_service.dart';
import 'package:masterdocumentreader/services/file_actions_service.dart';
import 'package:masterdocumentreader/screens/search_screen.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/theme/app_theme.dart';
import 'package:masterdocumentreader/theme/file_category_tabs.dart';
import 'package:masterdocumentreader/theme/file_actions_menu.dart';
import 'package:masterdocumentreader/widgets/anchored_banner_ad.dart';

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
  PageController? _pageController;
  int? _animatingTargetPage;

  bool get _isSavedCollection =>
      _selectedCategoryKey == 'bookmarks' || _selectedCategoryKey == 'recent';

  @override
  void initState() {
    super.initState();
    _selectedCategoryKey = widget.categoryKey;
    WidgetsBinding.instance.addObserver(this);
    if (_isSavedCollection) {
      BookmarkService.changesNotifier.addListener(_onSavedCollectionsChanged);
      RecentFilesService.changesNotifier.addListener(_onSavedCollectionsChanged);
      _loadSavedCollection();
    } else {
      _pageController = PageController(
        initialPage: FileCategoryTabs.indexForKey(_selectedCategoryKey),
      );
      DocumentScannerService.documentsNotifier.addListener(
        _onIndexedDocumentsChanged,
      );
      BookmarkService.changesNotifier.addListener(_loadBookmarks);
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

  void _onSavedCollectionsChanged() {
    if (!mounted || !_isSavedCollection) return;
    _loadSavedCollection(showLoading: false);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pageController?.dispose();
    if (_isSavedCollection) {
      BookmarkService.changesNotifier.removeListener(
        _onSavedCollectionsChanged,
      );
      RecentFilesService.changesNotifier.removeListener(
        _onSavedCollectionsChanged,
      );
    } else {
      DocumentScannerService.documentsNotifier.removeListener(
        _onIndexedDocumentsChanged,
      );
      BookmarkService.changesNotifier.removeListener(_loadBookmarks);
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

  List<SupportedDocument> _documentsForCategory(String categoryKey) {
    final source = switch (categoryKey) {
      'bookmarks' => _savedBookmarks,
      'recent' => _recentDocuments.map((entry) => entry.document).toList(),
      _ => _documents,
    };
    final isSaved = categoryKey == 'bookmarks' || categoryKey == 'recent';
    final filtered = source
        .where(
          (document) =>
              isSaved ||
              categoryKey == 'all' ||
              document.category == categoryKey,
        )
        .toList();
    filtered.sort((a, b) {
      final comparison = switch (_sortBy) {
        'name' => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        'fileSize' => a.sizeBytes.compareTo(b.sizeBytes),
        'fileType' => a.category.compareTo(b.category),
        _ =>
          categoryKey == 'recent'
              ? _recentIndex(b.path).compareTo(_recentIndex(a.path))
              : a.modified.compareTo(b.modified),
      };
      if (_sortBy == 'fileType' && comparison == 0) {
        return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      }
      if (categoryKey == 'recent' && _sortBy == 'date') {
        return comparison;
      }
      return _sortAscending ? comparison : -comparison;
    });
    if (categoryKey == 'recent' && _sortBy == 'date') return filtered;
    return filtered;
  }

  void _selectCategoryTab(String categoryKey) {
    final targetIndex = FileCategoryTabs.indexForKey(categoryKey);
    if (_selectedCategoryKey != categoryKey) {
      setState(() => _selectedCategoryKey = categoryKey);
    }
    final controller = _pageController;
    if (controller == null || !controller.hasClients) return;
    final currentPage = controller.page?.round();
    if (currentPage == targetIndex) return;
    _animatingTargetPage = targetIndex;
    controller
        .animateToPage(
          targetIndex,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
        )
        .whenComplete(() {
          if (_animatingTargetPage == targetIndex) {
            _animatingTargetPage = null;
          }
        });
  }

  void _onPageChanged(int index) {
    if (_animatingTargetPage != null && index != _animatingTargetPage) {
      return;
    }
    _animatingTargetPage = null;
    final nextKey = FileCategoryTabs.categories[index].$2;
    if (nextKey != _selectedCategoryKey) {
      setState(() => _selectedCategoryKey = nextKey);
    }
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

  String _titleForCategory(String categoryKey) {
    final l10n = context.l10n;
    return switch (categoryKey) {
      'all' => l10n.allFiles,
      'pdf' => l10n.categoryPdf,
      'word' => l10n.categoryWord,
      'excel' => l10n.categoryExcel,
      'ppt' => l10n.categoryPpt,
      'txt' => l10n.categoryTxt,
      'bookmarks' => l10n.categoryBookmark,
      'recent' => l10n.categoryRecent,
      _ => widget.title,
    };
  }

  Color _headerColorOf(BuildContext context) => AppTheme.cardOf(context);

  Color _headerForegroundOf(BuildContext context) =>
      AppTheme.textPrimaryOf(context);

  Future<void> _refreshCurrentCategory() => _isSavedCollection
      ? _loadSavedCollection(showLoading: false)
      : _loadDocuments(showLoading: false, forceRefresh: true);

  Widget _buildCategoryPage(String categoryKey) => _CategoryFilesPage(
    key: PageStorageKey<String>('category_files_$categoryKey'),
    categoryKey: categoryKey,
    emptyTitle: _titleForCategory(categoryKey),
    isSavedCollection:
        categoryKey == 'bookmarks' || categoryKey == 'recent',
    isLoading: _isLoading,
    hasAccess: _hasAccess,
    isRequestingAccess: _isRequestingAccess,
    documents: _documentsForCategory(categoryKey),
    bookmarkedPaths: _bookmarkedPaths,
    openedAtFor: _openedAtFor,
    onRefresh: _refreshCurrentCategory,
    onRequestAccess: _requestAccess,
    onBookmarkTap: _toggleBookmark,
    onOpenDocument: _openDocument,
    onShareDocument: (doc) => FileActionsService.share(context, doc),
    onDetailsDocument: (doc) => FileActionsService.showDetails(context, doc),
    onDeletedDocument: (doc) {
      if (!mounted) return;
      setState(() {
        _documents = _documents.where((item) => item.path != doc.path).toList();
        _savedBookmarks = _savedBookmarks
            .where((item) => item.path != doc.path)
            .toList();
        _recentDocuments = _recentDocuments
            .where((entry) => entry.document.path != doc.path)
            .toList();
        _bookmarkedPaths.remove(doc.path);
      });
    },
  );

  @override
  Widget build(BuildContext context) {
    final headerColor = _headerColorOf(context);
    final headerFg = _headerForegroundOf(context);
    final bg = AppTheme.backgroundOf(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.overlayStyleOf(context),
      child: Scaffold(
        backgroundColor: bg,
        bottomNavigationBar: const BottomAdBar(),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              Container(
                color: headerColor,
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(2, 2, 6, 4),
                    child: SizedBox(
                      height: 48,
                      child: Row(
                        children: [
                          IconButton(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                            color: headerFg,
                          ),
                          Expanded(
                            child: Text(
                              _titleForCategory(_selectedCategoryKey),
                              style: TextStyle(
                                color: headerFg,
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
                            tooltip: context.l10n.search,
                            icon: Icon(
                              Icons.search,
                              color: headerFg,
                              size: 24,
                            ),
                          ),
                          IconButton(
                            onPressed: _showSortOptions,
                            tooltip: context.l10n.sortFiles,
                            icon: Icon(
                              Icons.sort,
                              color: headerFg,
                              size: 23,
                            ),
                          ),
                        ],
                      ),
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
                    color: bg,
                    child: Column(
                      children: [
                        if (!_isSavedCollection)
                          FileCategoryTabs(
                            selectedCategory: _selectedCategoryKey,
                            onSelected: _selectCategoryTab,
                          ),
                        Expanded(
                          child: _isSavedCollection
                              ? _buildCategoryPage(_selectedCategoryKey)
                              : PageView.builder(
                                  controller: _pageController,
                                  itemCount: FileCategoryTabs.categories.length,
                                  physics: const PageScrollPhysics(),
                                  onPageChanged: _onPageChanged,
                                  itemBuilder: (context, index) {
                                    final categoryKey =
                                        FileCategoryTabs.categories[index].$2;
                                    return _buildCategoryPage(categoryKey);
                                  },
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

class _CategoryFilesPage extends StatefulWidget {
  const _CategoryFilesPage({
    super.key,
    required this.categoryKey,
    required this.emptyTitle,
    required this.isSavedCollection,
    required this.isLoading,
    required this.hasAccess,
    required this.isRequestingAccess,
    required this.documents,
    required this.bookmarkedPaths,
    required this.openedAtFor,
    required this.onRefresh,
    required this.onRequestAccess,
    required this.onBookmarkTap,
    required this.onOpenDocument,
    required this.onShareDocument,
    required this.onDetailsDocument,
    required this.onDeletedDocument,
  });

  final String categoryKey;
  final String emptyTitle;
  final bool isSavedCollection;
  final bool isLoading;
  final bool hasAccess;
  final bool isRequestingAccess;
  final List<SupportedDocument> documents;
  final Set<String> bookmarkedPaths;
  final DateTime? Function(String path) openedAtFor;
  final Future<void> Function() onRefresh;
  final VoidCallback onRequestAccess;
  final ValueChanged<SupportedDocument> onBookmarkTap;
  final ValueChanged<SupportedDocument> onOpenDocument;
  final ValueChanged<SupportedDocument> onShareDocument;
  final ValueChanged<SupportedDocument> onDetailsDocument;
  final ValueChanged<SupportedDocument> onDeletedDocument;

  @override
  State<_CategoryFilesPage> createState() => _CategoryFilesPageState();
}

class _CategoryFilesPageState extends State<_CategoryFilesPage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return RefreshIndicator(
      color: AppColors.selectedBlue,
      onRefresh: widget.onRefresh,
      child: CustomScrollView(
        key: PageStorageKey<String>('category_scroll_${widget.categoryKey}'),
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          if (widget.isLoading)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: CircularProgressIndicator(color: AppColors.selectedBlue),
              ),
            )
          else if (!widget.hasAccess && !widget.isSavedCollection)
            SliverFillRemaining(
              hasScrollBody: false,
              child: _EmptyFileState(
                message: context.l10n.storageAccessNeededToShowFiles,
                buttonLabel: widget.isRequestingAccess
                    ? context.l10n.waitingForAccess
                    : context.l10n.allowStorageAccess,
                onPressed: widget.isRequestingAccess
                    ? null
                    : widget.onRequestAccess,
              ),
            )
          else if (widget.documents.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Text(
                  widget.categoryKey == 'recent'
                      ? context.l10n.noRecentFiles
                      : widget.categoryKey == 'bookmarks'
                      ? context.l10n.noBookmarkedFiles
                      : context.l10n.noCategoryFilesFound(widget.emptyTitle),
                  style: const TextStyle(
                    color: AppColors.mainGrey,
                    fontSize: 14,
                  ),
                ),
              ),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate((context, index) {
                final document = widget.documents[index];
                return DocumentListTile(
                  document: document,
                  accessedAt: widget.categoryKey == 'recent'
                      ? widget.openedAtFor(document.path)
                      : null,
                  bookmarked: widget.bookmarkedPaths.contains(document.path),
                  onBookmarkTap: () => widget.onBookmarkTap(document),
                  onTap: () => widget.onOpenDocument(document),
                  onOpen: () => widget.onOpenDocument(document),
                  onShare: () => widget.onShareDocument(document),
                  onDetails: () => widget.onDetailsDocument(document),
                  onDeleted: () => widget.onDeletedDocument(document),
                );
              }, childCount: widget.documents.length),
            ),
        ],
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
        decoration: BoxDecoration(
          color: AppTheme.cardOf(context),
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
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                context.l10n.sortBy,
                style: TextStyle(
                  color: AppTheme.textPrimaryOf(context),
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
                    label: context.l10n.sortName,
                    selected: selectedSort == 'name',
                    onTap: () => onSortChanged('name'),
                  ),
                ),
                Expanded(
                  child: _SortChoice(
                    label: context.l10n.sortDate,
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
                    label: context.l10n.sortFileSize,
                    selected: selectedSort == 'fileSize',
                    onTap: () => onSortChanged('fileSize'),
                  ),
                ),
                Expanded(
                  child: showFileType
                      ? _SortChoice(
                          label: context.l10n.sortFileType,
                          selected: selectedSort == 'fileType',
                          onTap: () => onSortChanged('fileType'),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(top: 14, bottom: 10),
              child: Divider(color: AppTheme.dividerOf(context), height: 1),
            ),
            Row(
              children: [
                Expanded(
                  child: _SortChoice(
                    label: context.l10n.sortAscending,
                    selected: ascending,
                    onTap: () => onOrderChanged(true),
                  ),
                ),
                Expanded(
                  child: _SortChoice(
                    label: context.l10n.sortDescending,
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
                child: Text(
                  context.l10n.apply,
                  style: const TextStyle(fontWeight: FontWeight.w600),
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
                  color: selected
                      ? AppColors.selectedBlue
                      : AppTheme.textPrimaryOf(context),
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
    this.onDeleted,
    this.onTap,
    this.accessedAt,
  });

  final SupportedDocument document;
  final bool bookmarked;
  final VoidCallback onBookmarkTap;
  final VoidCallback onOpen;
  final VoidCallback onShare;
  final VoidCallback onDetails;
  final VoidCallback? onDeleted;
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
                    style: TextStyle(
                      color: AppTheme.textPrimaryOf(context),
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
                color: bookmarked
                    ? AppTheme.textPrimaryOf(context)
                    : AppColors.mainGrey,
                size: 21,
              ),
            ),
            FileActionsMenu(
              document: document,
              onOpen: onOpen,
              onShare: onShare,
              onDetails: onDetails,
              onDeleted: onDeleted,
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
