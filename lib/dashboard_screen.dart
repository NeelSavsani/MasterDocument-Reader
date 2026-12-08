import 'dart:async';

import 'package:flutter/material.dart';

import 'all_files_screen.dart';
import 'directories_screen.dart';
import 'services/bookmark_service.dart';
import 'services/document_scanner_service.dart';
import 'services/file_access_permission_service.dart';
import 'services/recent_files_service.dart';
import 'services/file_actions_service.dart';
import 'settings_screen.dart';
import 'search_screen.dart';
import 'theme/app_colors.dart';
import 'theme/bottom_menu_bar.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with WidgetsBindingObserver {
  int _selectedSection = 0;
  int _selectedBottomTab = 0;
  bool _isLoadingCounts = true;
  bool _hasStorageAccess = false;
  bool _isRequestingAccess = false;
  Map<String, int> _fileCounts = const {};
  List<SupportedDocument> _bookmarkedDocuments = const [];
  List<RecentDocument> _recentDocuments = const [];

  static const _categories = [
    _DocumentCategory('All', 'all.png', 'all'),
    _DocumentCategory('PDF', 'pdf.png', 'pdf'),
    _DocumentCategory('Word', 'word.png', 'word'),
    _DocumentCategory('Excel', 'excel.png', 'excel'),
    _DocumentCategory('PPT', 'ppt.png', 'ppt'),
    _DocumentCategory('TXT', 'txt.png', 'txt'),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    DocumentScannerService.documentsNotifier.addListener(
      _onIndexedDocumentsChanged,
    );
    _loadFileCounts();
    _loadBookmarks();
    _loadRecentFiles();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    DocumentScannerService.documentsNotifier.removeListener(
      _onIndexedDocumentsChanged,
    );
    super.dispose();
  }

  void _onIndexedDocumentsChanged() {
    final documents = DocumentScannerService.documentsNotifier.value;
    if (!mounted || documents == null) return;
    setState(() {
      _fileCounts = DocumentScannerService.countsForDocuments(documents);
      _hasStorageAccess = true;
      _isLoadingCounts = false;
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        !_isLoadingCounts &&
        !_isRequestingAccess) {
      _loadFileCounts(showLoading: false);
      unawaited(DocumentScannerService.refreshSupportedDocuments());
    }
  }

  Future<void> _loadFileCounts({bool showLoading = true}) async {
    if (showLoading && _fileCounts.isEmpty) {
      setState(() => _isLoadingCounts = true);
    }
    var hasAccess = false;
    var counts = const <String, int>{};
    try {
      hasAccess = await FileAccessPermissionService.hasFileAccess();
      if (hasAccess) {
        final documents = await DocumentScannerService.findSupportedDocuments();
        counts = DocumentScannerService.countsForDocuments(documents);
      }
    } catch (error) {
      debugPrint('Could not load device file counts: $error');
    }
    if (!mounted) return;
    setState(() {
      _hasStorageAccess = hasAccess;
      _fileCounts = counts;
      _isLoadingCounts = false;
    });
  }

  Future<void> _requestStorageAccess() async {
    setState(() => _isRequestingAccess = true);
    await FileAccessPermissionService.requestFileAccess();
    if (!mounted) return;
    setState(() => _isRequestingAccess = false);
    await _loadFileCounts();
  }

  void _onBottomTabSelected(int index) {
    setState(() => _selectedBottomTab = index);
  }

  Future<void> _loadBookmarks() async {
    final bookmarks = await BookmarkService.getBookmarks();
    if (!mounted) return;
    setState(() => _bookmarkedDocuments = bookmarks);
  }

  Future<void> _loadRecentFiles() async {
    final recent = await RecentFilesService.getRecentDocuments();
    if (!mounted) return;
    setState(() => _recentDocuments = recent);
  }

  Future<void> _removeBookmark(SupportedDocument document) async {
    await BookmarkService.setBookmarked(document, bookmarked: false);
    await _loadBookmarks();
  }

  Future<void> _openPdf(SupportedDocument document) async {
    if (!mounted) return;
    await FileActionsService.open(context, document);
    await _loadBookmarks();
    await _loadRecentFiles();
  }

  Future<void> _openAllFiles({
    String title = 'All Files',
    String categoryKey = 'all',
  }) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => AllFilesScreen(title: title, categoryKey: categoryKey),
      ),
    );
    await _loadBookmarks();
    await _loadRecentFiles();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.mainBackground,
      bottomNavigationBar: BottomMenuBar(
        selectedIndex: _selectedBottomTab,
        onItemTap: _onBottomTabSelected,
      ),
      body: _selectedBottomTab == 2
          ? const SettingsScreen()
          : _selectedBottomTab == 1
          ? const DirectoriesScreen()
          : SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(19, 4, 14, 8),
                    child: SizedBox(
                      height: 48,
                      child: Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Master Document Reader',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 19,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.of(context).push<void>(
                              MaterialPageRoute<void>(
                                builder: (_) => const SearchScreen(),
                              ),
                            ),
                            tooltip: 'Search',
                            icon: const Icon(
                              Icons.search,
                              color: Colors.white,
                              size: 26,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  GridView.builder(
                    padding: const EdgeInsets.fromLTRB(8, 0, 8, 10),
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          mainAxisExtent: 88,
                        ),
                    itemCount: _categories.length,
                    itemBuilder: (context, index) {
                      final category = _categories[index];
                      return _CategoryTile(
                        category: category,
                        fileCount: _fileCounts[category.countKey] ?? 0,
                isLoading: _isLoadingCounts,
                        hasStorageAccess: _hasStorageAccess,
                        onTap: () => _openAllFiles(
                          title: category.countKey == 'all'
                              ? 'All Files'
                              : category.label,
                          categoryKey: category.countKey,
                        ),
                      );
                    },
                  ),
                  if (!_isLoadingCounts && !_hasStorageAccess)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                      child: TextButton.icon(
                        onPressed: _isRequestingAccess
                            ? null
                            : _requestStorageAccess,
                        icon: const Icon(Icons.folder_open, size: 18),
                        label: Text(
                          _isRequestingAccess
                              ? 'Waiting for storage access…'
                              : 'Allow storage access to count files',
                        ),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.selectedBlue,
                        ),
                      ),
                    ),
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: Color(0xFF252A33),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(19, 13, 19, 0),
                    child: Row(
                      children: [
                        _SectionLabel(
                          label: 'Recent',
                          selected: _selectedSection == 0,
                          onTap: () => setState(() => _selectedSection = 0),
                        ),
                        const SizedBox(width: 24),
                        _SectionLabel(
                          label: 'Bookmarks',
                          selected: _selectedSection == 1,
                          onTap: () => setState(() => _selectedSection = 1),
                        ),
                      ],
                    ),
                  ),
                  Expanded(child: _buildFileSection()),
                ],
              ),
            ),
    );
  }

  Widget _buildFileSection() {
    if (_selectedSection == 0) {
      if (_recentDocuments.isEmpty) {
        return const Center(
          child: Text(
            'No recent files',
            style: TextStyle(
              color: AppColors.mainGrey,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        );
      }

      return ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        itemCount: _recentDocuments.length,
        itemBuilder: (context, index) {
          final entry = _recentDocuments[index];
          final document = entry.document;
          return DocumentListTile(
            document: document,
            bookmarked: _bookmarkedDocuments.any(
              (bookmark) => bookmark.path == document.path,
            ),
            accessedAt: entry.openedAt,
            onBookmarkTap: () => _toggleBookmarkFromRecent(document),
            onTap: () => _openPdf(document),
            onOpen: () => _openPdf(document),
            onShare: () => FileActionsService.share(context, document),
            onDetails: () =>
                FileActionsService.showDetails(context, document),
          );
        },
      );
    }

    if (_bookmarkedDocuments.isEmpty) {
      return const Center(
        child: Text(
          'No bookmarked files',
          style: TextStyle(
            color: AppColors.mainGrey,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      );
    }

    return ListView.builder(
      itemCount: _bookmarkedDocuments.length,
      itemBuilder: (context, index) {
        final document = _bookmarkedDocuments[index];
        return DocumentListTile(
          document: document,
          bookmarked: true,
          onBookmarkTap: () => _removeBookmark(document),
          onTap: () => _openPdf(document),
          onOpen: () => _openPdf(document),
          onShare: () => FileActionsService.share(context, document),
          onDetails: () => FileActionsService.showDetails(context, document),
        );
      },
    );
  }

  Future<void> _toggleBookmarkFromRecent(SupportedDocument document) async {
    final isBookmarked = _bookmarkedDocuments.any(
      (bookmark) => bookmark.path == document.path,
    );
    await BookmarkService.setBookmarked(document, bookmarked: !isBookmarked);
    await _loadBookmarks();
  }
}

class _DocumentCategory {
  const _DocumentCategory(this.label, this.iconFile, this.countKey);

  final String label;
  final String iconFile;
  final String countKey;
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.category,
    required this.fileCount,
    required this.isLoading,
    required this.hasStorageAccess,
    this.onTap,
  });

  final _DocumentCategory category;
  final int fileCount;
  final bool isLoading;
  final bool hasStorageAccess;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          const SizedBox(height: 10),
          Image.asset(
            'assets/images/icons/${category.iconFile}',
            width: 27,
            height: 38,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 5),
          Text(
            category.label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            isLoading
                ? ''
                : !hasStorageAccess
                ? 'Access needed'
                : '${_formatCount(fileCount)} files',
            style: const TextStyle(
              color: AppColors.mainGrey,
              fontSize: 8,
              fontWeight: FontWeight.w600,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }
}

String _formatCount(int count) {
  return count.toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 7),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : AppColors.mainGrey,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 5),
            AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              height: 3,
              width: selected ? 22 : 0,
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
}
