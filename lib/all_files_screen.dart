import 'package:flutter/material.dart';

import 'services/document_scanner_service.dart';
import 'services/bookmark_service.dart';
import 'services/file_access_permission_service.dart';
import 'services/recent_files_service.dart';
import 'pdf_viewer_screen.dart';
import 'theme/app_colors.dart';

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

class _AllFilesScreenState extends State<AllFilesScreen> {
  List<SupportedDocument> _documents = const [];
  final Set<String> _bookmarkedPaths = {};
  bool _isLoading = true;
  bool _hasAccess = false;
  bool _isRequestingAccess = false;
  bool _isSearching = false;
  bool _sortNewestFirst = true;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _loadDocuments();
    _loadBookmarks();
  }

  Future<void> _loadBookmarks() async {
    final bookmarks = await BookmarkService.getBookmarks();
    if (!mounted) return;
    setState(() {
      _bookmarkedPaths
        ..clear()
        ..addAll(bookmarks.map((document) => document.path));
    });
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
  }

  Future<void> _openPdf(SupportedDocument document) async {
    await RecentFilesService.recordOpened(document);
    if (!mounted) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) =>
            PdfViewerScreen(filePath: document.path, fileName: document.name),
      ),
    );
  }

  Future<void> _loadDocuments({bool showLoading = true}) async {
    if (showLoading) setState(() => _isLoading = true);
    var hasAccess = false;
    var documents = const <SupportedDocument>[];
    try {
      hasAccess = await FileAccessPermissionService.hasFileAccess();
      if (hasAccess) {
        documents = await DocumentScannerService.findSupportedDocuments();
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
    final filtered = _documents
        .where(
          (document) =>
              (widget.categoryKey == 'all' ||
                  document.category == widget.categoryKey) &&
              document.name.toLowerCase().contains(_query.toLowerCase()),
        )
        .toList();
    filtered.sort(
      (a, b) => _sortNewestFirst
          ? b.modified.compareTo(a.modified)
          : a.modified.compareTo(b.modified),
    );
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final documents = _visibleDocuments;
    return Scaffold(
      backgroundColor: AppColors.mainBackground,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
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
                    if (_isSearching)
                      Expanded(
                        child: TextField(
                          autofocus: true,
                          onChanged: (value) => setState(() => _query = value),
                          style: const TextStyle(color: Colors.white),
                          decoration: const InputDecoration(
                            hintText: 'Search files',
                            hintStyle: TextStyle(color: AppColors.mainGrey),
                            border: InputBorder.none,
                          ),
                        ),
                      )
                    else
                      Expanded(
                        child: Text(
                          widget.title,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    IconButton(
                      onPressed: () => setState(() {
                        _isSearching = !_isSearching;
                        if (!_isSearching) _query = '';
                      }),
                      tooltip: 'Search',
                      icon: Icon(
                        _isSearching ? Icons.close : Icons.search,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    IconButton(
                      onPressed: () =>
                          setState(() => _sortNewestFirst = !_sortNewestFirst),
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
            Expanded(
              child: RefreshIndicator(
                color: AppColors.selectedBlue,
                onRefresh: () => _loadDocuments(showLoading: false),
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
                    else if (!_hasAccess)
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
                            _query.isEmpty
                                ? 'No ${widget.title.toLowerCase()} files found'
                                : 'No matching files',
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
                          final document = documents[index];
                          return DocumentListTile(
                            document: document,
                            bookmarked: _bookmarkedPaths.contains(
                              document.path,
                            ),
                            onBookmarkTap: () => _toggleBookmark(document),
                            onTap: document.category == 'pdf'
                                ? () => _openPdf(document)
                                : null,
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
    );
  }
}

class DocumentListTile extends StatelessWidget {
  const DocumentListTile({
    super.key,
    required this.document,
    required this.bookmarked,
    required this.onBookmarkTap,
    this.onTap,
    this.accessedAt,
  });

  final SupportedDocument document;
  final bool bookmarked;
  final VoidCallback onBookmarkTap;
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
            IconButton(
              onPressed: () {},
              tooltip: 'More options',
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(width: 29, height: 48),
              icon: const Icon(
                Icons.more_vert,
                color: AppColors.mainGrey,
                size: 21,
              ),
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
  _ => 'img.png',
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
