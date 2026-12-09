import 'dart:async';

import 'package:flutter/material.dart';

import 'all_files_screen.dart';
import 'directories_screen.dart';
import 'services/bookmark_service.dart';
import 'services/document_scanner_service.dart';
import 'services/file_access_permission_service.dart';
import 'services/recent_files_service.dart';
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
  int _selectedBottomTab = 0;
  bool _isLoadingCounts = true;
  bool _isLoadingSavedLists = true;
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
    _DocumentCategory('Bookmark', 'bookmark.png', 'bookmarks'),
    _DocumentCategory('Recent', 'recent.png', 'recent'),
  ];

  static const _topTools = <_ToolDefinition>[
    _ToolDefinition(
      'Image to PDF',
      icon: Icons.image_outlined,
      color: Color(0xFFFFA98F),
      badgeAsset: 'pdf.png',
    ),
    _ToolDefinition(
      'Scan to PDF',
      icon: Icons.document_scanner_outlined,
      color: Color(0xFF00D6BE),
    ),
    _ToolDefinition(
      'Create PDF',
      asset: 'pdf.png',
      badgeIcon: Icons.add_circle,
      badgeColor: Color(0xFFFF625A),
    ),
    _ToolDefinition('PDF to Word', asset: 'pdf.png', badgeAsset: 'word.png'),
    _ToolDefinition('Word To PDF', asset: 'word.png', badgeAsset: 'pdf.png'),
    _ToolDefinition(
      'PDF to Image',
      asset: 'pdf.png',
      badgeIcon: Icons.image,
      badgeColor: Color(0xFF4CC8E8),
    ),
    _ToolDefinition('PPT to PDF', asset: 'ppt.png', badgeAsset: 'pdf.png'),
  ];

  static const _documentTools = <_ToolDefinition>[
    _ToolDefinition(
      'Edit Text',
      asset: 'pdf.png',
      badgeIcon: Icons.edit,
      badgeColor: Color(0xFFFF875F),
    ),
    _ToolDefinition(
      'Annotate',
      icon: Icons.document_scanner_outlined,
      color: Color(0xFF00D6BE),
    ),
    _ToolDefinition(
      'Add Text',
      asset: 'pdf.png',
      badgeIcon: Icons.add_circle,
      badgeColor: Color(0xFFFF625A),
    ),
    _ToolDefinition(
      'Fill & Sign',
      asset: 'word.png',
      badgeIcon: Icons.draw,
      badgeColor: Color(0xFF2196F3),
    ),
    _ToolDefinition(
      'Merge PDF',
      asset: 'pdf.png',
      badgeIcon: Icons.call_merge,
      badgeColor: Color(0xFFFF875F),
    ),
    _ToolDefinition(
      'Split PDF',
      icon: Icons.document_scanner_outlined,
      color: Color(0xFF00D6BE),
    ),
    _ToolDefinition(
      'Manage Pages',
      asset: 'pdf.png',
      badgeIcon: Icons.auto_awesome_mosaic,
      badgeColor: Color(0xFFFF625A),
    ),
    _ToolDefinition(
      'Compress PDF',
      asset: 'word.png',
      badgeIcon: Icons.compress,
      badgeColor: Color(0xFF2196F3),
    ),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    DocumentScannerService.documentsNotifier.addListener(
      _onIndexedDocumentsChanged,
    );
    _loadFileCounts();
    _loadSavedLists();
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

  Future<void> _loadSavedLists() async {
    final results = await Future.wait([
      BookmarkService.getBookmarks(),
      RecentFilesService.getRecentDocuments(),
    ]);
    if (!mounted) return;
    setState(() {
      _bookmarkedDocuments = results[0] as List<SupportedDocument>;
      _recentDocuments = results[1] as List<RecentDocument>;
      _isLoadingSavedLists = false;
    });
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
    await _loadSavedLists();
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
                      final isSavedList =
                          category.countKey == 'bookmarks' ||
                          category.countKey == 'recent';
                      final savedCount = category.countKey == 'bookmarks'
                          ? _bookmarkedDocuments.length
                          : _recentDocuments.length;
                      return _CategoryTile(
                        category: category,
                        fileCount: isSavedList
                            ? savedCount
                            : _fileCounts[category.countKey] ?? 0,
                        isLoading: isSavedList
                            ? _isLoadingSavedLists
                            : _isLoadingCounts,
                        hasStorageAccess: isSavedList || _hasStorageAccess,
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
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(8, 12, 8, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(left: 11, bottom: 8),
                            child: Text(
                              'Tools',
                              style: TextStyle(
                                color: AppColors.mainGrey,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          _buildToolsGrid(_topTools),
                          const SizedBox(height: 30),
                          _buildToolsGrid(_documentTools),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildToolsGrid(List<_ToolDefinition> tools) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisExtent: 88,
      ),
      itemCount: tools.length,
      itemBuilder: (context, index) => _ToolTile(tool: tools[index]),
    );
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

class _ToolDefinition {
  const _ToolDefinition(
    this.label, {
    this.asset,
    this.icon,
    this.color = Colors.white,
    this.badgeAsset,
    this.badgeIcon,
    this.badgeColor = AppColors.selectedBlue,
  });

  final String label;
  final String? asset;
  final IconData? icon;
  final Color color;
  final String? badgeAsset;
  final IconData? badgeIcon;
  final Color badgeColor;
}

class _ToolTile extends StatelessWidget {
  const _ToolTile({required this.tool});

  final _ToolDefinition tool;

  Widget _leading() {
    if (tool.asset != null) {
      return Image.asset(
        'assets/images/icons/${tool.asset}',
        width: 26,
        height: 31,
        fit: BoxFit.contain,
      );
    }
    return Icon(tool.icon, color: tool.color, size: 27);
  }

  Widget _badge() {
    if (tool.badgeAsset != null) {
      return Image.asset(
        'assets/images/icons/${tool.badgeAsset}',
        width: 19,
        height: 23,
        fit: BoxFit.contain,
      );
    }
    return Icon(tool.badgeIcon, color: tool.badgeColor, size: 17);
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {},
      borderRadius: BorderRadius.circular(12),
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                _leading(),
                if (tool.badgeAsset != null || tool.badgeIcon != null)
                  Positioned(right: 5, bottom: 4, child: _badge()),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            tool.label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              height: 1.1,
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
