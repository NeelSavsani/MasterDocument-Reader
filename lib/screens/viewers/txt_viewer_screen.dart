import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:masterdocumentreader/l10n/l10n_extension.dart';
import 'package:masterdocumentreader/screens/viewers/pdf_viewer_screen.dart'
    show showDocumentDetailsSheet;
import 'package:masterdocumentreader/services/bookmark_service.dart';
import 'package:masterdocumentreader/services/document_scanner_service.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/theme/app_theme.dart';

enum _TextLayout { continuousVertical, pageVertical, pageHorizontal }

class TxtViewerScreen extends StatefulWidget {
  const TxtViewerScreen({super.key, required this.document});

  final SupportedDocument document;

  @override
  State<TxtViewerScreen> createState() => _TxtViewerScreenState();
}

class _TxtViewerScreenState extends State<TxtViewerScreen> {
  static const _sharingChannel = MethodChannel(
    'master_document_reader/sharing',
  );
  final _pageController = PageController();
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();

  String? _text;
  String? _error;
  bool _searchOpen = false;
  bool _chromeVisible = true;
  bool _bookmarked = false;
  int _currentPage = 0;
  int _currentMatch = 0;
  _TextLayout _layout = _TextLayout.continuousVertical;

  List<String> get _pages => _splitPages(_text ?? '');
  List<int> get _matches {
    final query = _searchController.text.trim();
    if (query.isEmpty) return const [];
    final needle = query.toLowerCase();
    final pages = <int>[];
    for (var page = 0; page < _pages.length; page++) {
      final lower = _pages[page].toLowerCase();
      var offset = 0;
      while ((offset = lower.indexOf(needle, offset)) >= 0) {
        pages.add(page);
        offset += needle.length;
      }
    }
    return pages;
  }

  @override
  void initState() {
    super.initState();
    unawaited(_loadText());
    unawaited(_loadBookmarkStatus());
  }

  Future<void> _loadText() async {
    try {
      var contents = await File(widget.document.path).readAsString();
      if (contents.startsWith('\uFEFF')) contents = contents.substring(1);
      if (mounted) setState(() => _text = contents);
    } on Object catch (error) {
      debugPrint('TEXT_FILE_READ_FAILED: $error');
      if (mounted) setState(() => _error = context.l10n.unableToReadTextFile);
    }
  }

  Future<void> _loadBookmarkStatus() async {
    final documents = await BookmarkService.getBookmarks();
    if (!mounted) return;
    setState(
      () => _bookmarked = documents.any(
        (item) => item.path == widget.document.path,
      ),
    );
  }

  Future<void> _toggleBookmark() async {
    final next = !_bookmarked;
    await BookmarkService.setBookmarked(
      SupportedDocument(
        path: widget.document.path,
        name: widget.document.name,
        category: 'txt',
        sizeBytes: widget.document.sizeBytes,
        modified: widget.document.modified,
      ),
      bookmarked: next,
    );
    if (!mounted) return;
    setState(() => _bookmarked = next);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            next
                ? context.l10n.addedToBookmark
                : context.l10n.removedFromBookmark,
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.textPrimaryOf(context)),
          ),
          width: 200,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(milliseconds: 1800),
          backgroundColor: AppTheme.cardOf(context),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
      );
  }

  Future<void> _share() async {
    try {
      await _sharingChannel.invokeMethod<void>('shareFile', {
        'path': widget.document.path,
        'fileName': widget.document.name,
      });
    } on PlatformException {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.unableToShareFile)));
    } on MissingPluginException {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.sharingNotAvailable)),
        );
    }
  }

  void _openSearch() {
    setState(() => _searchOpen = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _searchFocus.requestFocus();
    });
  }

  void _closeSearch() {
    setState(() {
      _searchOpen = false;
      _currentMatch = 0;
    });
    _searchController.clear();
    _searchFocus.unfocus();
  }

  void _moveToMatch(int delta) {
    final matches = _matches;
    if (matches.isEmpty) return;
    _currentMatch = (_currentMatch + delta) % matches.length;
    if (_currentMatch < 0) _currentMatch += matches.length;
    _goToPage(matches[_currentMatch]);
    setState(() {});
  }

  void _goToPage(int index) {
    final count = _pages.length;
    if (count == 0) return;
    final page = index.clamp(0, count - 1);
    setState(() => _currentPage = page);
    if (_layout == _TextLayout.continuousVertical) {
      final position = _scrollController.hasClients
          ? _scrollController.position
          : null;
      if (position != null && count > 1) {
        _scrollController.animateTo(
          position.maxScrollExtent * page / (count - 1),
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOut,
        );
      }
    } else if (_pageController.hasClients) {
      _pageController.animateToPage(
        page,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _showMoreMenu() async {
    var goToPage = false;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      isScrollControlled: true,
      builder: (sheetContext) => _TextMoreSheet(
        document: widget.document,
        isBookmarked: _bookmarked,
        onInfo: () {
          Navigator.pop(sheetContext);
          Future<void>.delayed(Duration.zero, () {
            if (!mounted) return;
            showDocumentDetailsSheet(
              context,
              fileName: widget.document.name,
              filePath: widget.document.path,
              category: 'txt',
            );
          });
        },
        onShare: () {
          Navigator.pop(sheetContext);
          _share();
        },
        onBookmark: () {
          Navigator.pop(sheetContext);
          _toggleBookmark();
        },
        onGoToPage: () {
          goToPage = true;
          Navigator.pop(sheetContext);
        },
        onPrint: () {
          Navigator.pop(sheetContext);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.l10n.printingNotAvailableTxt)),
          );
        },
      ),
    );
    if (goToPage && mounted) _showGoToPageDialog();
  }

  void _showGoToPageDialog() {
    if (_pages.isEmpty) return;
    showDialog<void>(
      context: context,
      builder: (context) => _TextGoToPageDialog(
        pageCount: _pages.length,
        initialPage: _currentPage + 1,
        onConfirm: (page) {
          Navigator.pop(context);
          _goToPage(page - 1);
        },
      ),
    );
  }

  Future<void> _showViewOptions() async {
    final selected = await showModalBottomSheet<_TextLayout>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      builder: (context) => _TextViewOptionsSheet(selected: _layout),
    );
    if (selected == null || selected == _layout) return;
    setState(() => _layout = selected);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_layout == _TextLayout.continuousVertical &&
          _scrollController.hasClients) {
        final count = _pages.length;
        if (count > 1)
          _scrollController.jumpTo(
            _scrollController.position.maxScrollExtent *
                _currentPage /
                (count - 1),
          );
      } else if (_pageController.hasClients) {
        _pageController.jumpToPage(_currentPage.clamp(0, _pages.length - 1));
      }
    });
  }

  Future<void> _rotate() async {
    final landscape = MediaQuery.orientationOf(context) == Orientation.portrait;
    await SystemChrome.setPreferredOrientations(
      landscape
          ? const [
              DeviceOrientation.landscapeLeft,
              DeviceOrientation.landscapeRight,
            ]
          : const [DeviceOrientation.portraitUp],
    );
  }

  void _toggleChrome() {
    if (_searchOpen) return;
    setState(() => _chromeVisible = !_chromeVisible);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _scrollController.dispose();
    _searchController.dispose();
    _searchFocus.dispose();
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = _pages;
    return Scaffold(
      backgroundColor: AppTheme.backgroundOf(context),
      body: SafeArea(
        child: Column(
          children: [
            if (_chromeVisible)
              SizedBox(
                height: 48,
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(
                        Icons.arrow_back_ios_new,
                        size: 18,
                        color: AppTheme.textPrimaryOf(context),
                      ),
                    ),
                    Expanded(
                      child: _searchOpen
                          ? TextField(
                              controller: _searchController,
                              focusNode: _searchFocus,
                              autofocus: true,
                              onChanged: (_) =>
                                  setState(() => _currentMatch = 0),
                              style: TextStyle(
                                color: AppTheme.textPrimaryOf(context),
                              ),
                              decoration: const InputDecoration(
                                hintText: 'Search in document',
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                hintStyle: TextStyle(color: AppColors.mainGrey),
                              ),
                            )
                          : Text(
                              widget.document.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: AppTheme.textPrimaryOf(context),
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                    if (_searchOpen) ...[
                      Text(
                        _matches.isEmpty
                            ? '0/0'
                            : '${_currentMatch + 1}/${_matches.length}',
                        style: TextStyle(
                          color: AppTheme.textPrimaryOf(context),
                          fontSize: 12,
                        ),
                      ),
                      IconButton(
                        onPressed: () => _moveToMatch(-1),
                        icon: Icon(
                          Icons.chevron_left,
                          color: AppTheme.textPrimaryOf(context),
                        ),
                      ),
                      IconButton(
                        onPressed: () => _moveToMatch(1),
                        icon: Icon(
                          Icons.chevron_right,
                          color: AppTheme.textPrimaryOf(context),
                        ),
                      ),
                      IconButton(
                        onPressed: _closeSearch,
                        icon: Icon(
                          Icons.close,
                          color: AppTheme.textPrimaryOf(context),
                        ),
                      ),
                    ] else ...[
                      IconButton(
                        onPressed: _openSearch,
                        icon: Icon(
                          Icons.search,
                          color: AppTheme.textPrimaryOf(context),
                        ),
                      ),
                      IconButton(
                        onPressed: _showMoreMenu,
                        icon: Icon(
                          Icons.more_vert,
                          color: AppTheme.textPrimaryOf(context),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            Expanded(
              child: _error != null
                  ? Center(
                      child: Text(
                        _error!,
                        style: TextStyle(
                          color: AppTheme.textPrimaryOf(context),
                        ),
                      ),
                    )
                  : pages.isEmpty
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.selectedBlue,
                      ),
                    )
                  : LayoutBuilder(
                      builder: (context, constraints) {
                        final height = constraints.maxHeight;
                        final body = _layout == _TextLayout.continuousVertical
                            ? NotificationListener<ScrollNotification>(
                                onNotification: (notification) {
                                  if (notification.metrics.maxScrollExtent >
                                      0) {
                                    final next =
                                        (notification.metrics.pixels /
                                                notification
                                                    .metrics
                                                    .maxScrollExtent *
                                                (pages.length - 1))
                                            .round();
                                    if (next != _currentPage)
                                      setState(() => _currentPage = next);
                                  }
                                  return false;
                                },
                                child: ListView.builder(
                                  controller: _scrollController,
                                  itemCount: pages.length,
                                  itemBuilder: (context, index) => SizedBox(
                                    height: height,
                                    child: _TextPage(
                                      text: pages[index],
                                      query: _searchController.text,
                                      onTap: _toggleChrome,
                                    ),
                                  ),
                                ),
                              )
                            : PageView.builder(
                                controller: _pageController,
                                scrollDirection:
                                    _layout == _TextLayout.pageHorizontal
                                    ? Axis.horizontal
                                    : Axis.vertical,
                                itemCount: pages.length,
                                onPageChanged: (page) =>
                                    setState(() => _currentPage = page),
                                itemBuilder: (context, index) => _TextPage(
                                  text: pages[index],
                                  query: _searchController.text,
                                  onTap: _toggleChrome,
                                ),
                              );
                        return Stack(
                          children: [
                            Positioned.fill(child: body),
                            Positioned.fill(
                              child: _TextScrollbar(
                                totalPages: pages.length,
                                currentPage: _currentPage,
                                horizontal:
                                    _layout == _TextLayout.pageHorizontal,
                                onPageSelected: _goToPage,
                                continuousVerticalController:
                                    _layout == _TextLayout.continuousVertical
                                    ? _scrollController
                                    : null,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: _chromeVisible ? 60 : 0,
          child: IgnorePointer(
            ignoring: !_chromeVisible,
            child: Container(
              color: AppTheme.cardOf(context),
              child: Row(
                children: [
                  Expanded(
                    child: _TextActionButton(
                      icon: Icons.grid_view_rounded,
                      label: context.l10n.viewOptions,
                      onTap: _showViewOptions,
                    ),
                  ),
                  Expanded(
                    child: _TextActionButton(
                      icon: Icons.crop_rotate,
                      label: context.l10n.rotate,
                      onTap: _rotate,
                    ),
                  ),
                  Expanded(
                    child: _TextActionButton(
                      icon: Icons.share,
                      label: context.l10n.share,
                      onTap: _share,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

List<String> _splitPages(String text) {
  if (text.isEmpty) return const [''];
  final pages = <String>[];
  var offset = 0;
  while (offset < text.length) {
    var end = (offset + 2400).clamp(0, text.length);
    if (end < text.length) {
      final breakAt = text.lastIndexOf('\n', end);
      if (breakAt > offset + 1200) end = breakAt + 1;
    }
    pages.add(text.substring(offset, end));
    offset = end;
  }
  return pages;
}

class _TextPage extends StatelessWidget {
  const _TextPage({
    required this.text,
    required this.query,
    required this.onTap,
  });
  final String text;
  final String query;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final spans = <TextSpan>[];
    if (query.isEmpty) {
      spans.add(TextSpan(text: text));
    } else {
      final lower = text.toLowerCase();
      final needle = query.toLowerCase();
      var cursor = 0;
      var found = lower.indexOf(needle);
      while (found >= 0) {
        if (found > cursor)
          spans.add(TextSpan(text: text.substring(cursor, found)));
        spans.add(
          TextSpan(
            text: text.substring(found, found + needle.length),
            style: const TextStyle(
              backgroundColor: AppColors.selectedBlue,
              color: Colors.white,
            ),
          ),
        );
        cursor = found + needle.length;
        found = lower.indexOf(needle, cursor);
      }
      if (cursor < text.length)
        spans.add(TextSpan(text: text.substring(cursor)));
    }
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        padding: const EdgeInsets.all(22),
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black54, blurRadius: 4)],
        ),
        child: SingleChildScrollView(
          child: SelectableText.rich(
            TextSpan(
              style: const TextStyle(
                color: Colors.black87,
                fontSize: 14,
                height: 1.45,
                fontFamily: 'monospace',
              ),
              children: spans,
            ),
          ),
        ),
      ),
    );
  }
}

class _TextScrollbar extends StatelessWidget {
  const _TextScrollbar({
    required this.totalPages,
    required this.currentPage,
    required this.horizontal,
    required this.onPageSelected,
    this.continuousVerticalController,
  });
  final int totalPages;
  final int currentPage;
  final bool horizontal;
  final ValueChanged<int> onPageSelected;
  final ScrollController? continuousVerticalController;

  @override
  Widget build(BuildContext context) {
    if (totalPages < 2) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, constraints) {
        const thumbLength = 30.0;
        final extent = horizontal
            ? constraints.maxWidth
            : constraints.maxHeight;
        final offset =
            (extent - thumbLength).clamp(0.0, extent) *
            currentPage /
            (totalPages - 1);
        void jump(double position) {
          final track = extent - thumbLength;
          if (track <= 0) return;
          final selected =
              (((position - thumbLength / 2) / track).clamp(0.0, 1.0) *
                      (totalPages - 1))
                  .round();
          if (continuousVerticalController case final controller?
              when controller.hasClients) {
            controller.jumpTo(
              controller.position.maxScrollExtent * selected / (totalPages - 1),
            );
          } else {
            onPageSelected(selected);
          }
        }

        return Stack(
          children: [
            if (horizontal)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 24,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (details) => jump(details.localPosition.dx),
                  onHorizontalDragStart: (details) =>
                      jump(details.localPosition.dx),
                  onHorizontalDragUpdate: (details) =>
                      jump(details.localPosition.dx),
                  child: Stack(
                    children: [
                      Positioned(
                        left: offset,
                        bottom: 2,
                        child: const _TextScrollThumb(horizontal: true),
                      ),
                    ],
                  ),
                ),
              )
            else
              Positioned(
                top: 0,
                bottom: 0,
                right: 0,
                width: 24,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (details) => jump(details.localPosition.dy),
                  onVerticalDragStart: (details) =>
                      jump(details.localPosition.dy),
                  onVerticalDragUpdate: (details) =>
                      jump(details.localPosition.dy),
                  child: Stack(
                    children: [
                      Positioned(
                        right: 2,
                        top: offset,
                        child: const _TextScrollThumb(),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _TextScrollThumb extends StatelessWidget {
  const _TextScrollThumb({this.horizontal = false});
  final bool horizontal;
  @override
  Widget build(BuildContext context) => Container(
    width: horizontal ? 30 : 18,
    height: horizontal ? 18 : 30,
    decoration: BoxDecoration(
      color: AppTheme.cardOf(context),
      borderRadius: BorderRadius.circular(3),
      border: Border.all(color: AppTheme.dividerOf(context), width: 1),
    ),
    child: horizontal
        ? const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _TextScrollLine(),
              SizedBox(width: 2),
              _TextScrollLine(),
              SizedBox(width: 2),
              _TextScrollLine(),
            ],
          )
        : const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _TextScrollLine(),
              SizedBox(height: 2),
              _TextScrollLine(),
              SizedBox(height: 2),
              _TextScrollLine(),
            ],
          ),
  );
}

class _TextScrollLine extends StatelessWidget {
  const _TextScrollLine();
  @override
  Widget build(BuildContext context) => Container(
    width: 10,
    height: 2,
    decoration: BoxDecoration(
      color: AppColors.selectedBlue,
      borderRadius: BorderRadius.circular(1),
    ),
  );
}

class _TextActionButton extends StatelessWidget {
  const _TextActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: SizedBox.expand(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: AppTheme.textPrimaryOf(context), size: 21),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(
              color: AppTheme.textPrimaryOf(context),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ),
  );
}

class _TextMoreSheet extends StatelessWidget {
  const _TextMoreSheet({
    required this.document,
    required this.isBookmarked,
    required this.onInfo,
    required this.onShare,
    required this.onBookmark,
    required this.onGoToPage,
    required this.onPrint,
  });
  final SupportedDocument document;
  final bool isBookmarked;
  final VoidCallback onInfo, onShare, onBookmark, onGoToPage, onPrint;
  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Container(
      padding: const EdgeInsets.fromLTRB(20, 10, 14, 18),
      decoration: BoxDecoration(
        color: AppTheme.backgroundOf(context),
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
          const SizedBox(height: 16),
          ListTile(
            contentPadding: EdgeInsets.zero,
            onTap: onInfo,
            leading: Image.asset(
              'assets/images/icons/txt.png',
              width: 28,
              height: 40,
            ),
            title: Text(
              document.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppTheme.textPrimaryOf(context),
                fontSize: 14,
              ),
            ),
            subtitle: Text(
              document.path,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppColors.mainGrey, fontSize: 11),
            ),
            trailing: const Icon(
              Icons.chevron_right,
              color: AppColors.mainGrey,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: AppTheme.cardOf(context),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _TextMenuAction(
                  icon: Icons.share,
                  label: context.l10n.share,
                  onTap: onShare,
                ),
                _TextMenuAction(
                  icon: Icons.pageview_outlined,
                  label: context.l10n.goToPage,
                  onTap: onGoToPage,
                ),
                _TextMenuAction(
                  icon: isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                  label: isBookmarked
                      ? context.l10n.removeBookmark
                      : context.l10n.categoryBookmark,
                  onTap: onBookmark,
                ),
                _TextMenuAction(
                  icon: Icons.print_outlined,
                  label: context.l10n.printAction,
                  onTap: onPrint,
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _TextMenuAction extends StatelessWidget {
  const _TextMenuAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: SizedBox(
      height: 43,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: AppTheme.textPrimaryOf(context),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Icon(icon, color: AppTheme.textPrimaryOf(context), size: 21),
          ],
        ),
      ),
    ),
  );
}

class _TextViewOptionsSheet extends StatelessWidget {
  const _TextViewOptionsSheet({required this.selected});
  final _TextLayout selected;
  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
      decoration: BoxDecoration(
        color: AppTheme.backgroundOf(context),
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
              context.l10n.viewOptions,
              style: TextStyle(
                color: AppTheme.textPrimaryOf(context),
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              context.l10n.readingLayoutAndAppearance,
              style: TextStyle(color: AppColors.mainGrey, fontSize: 12),
            ),
          ),
          const SizedBox(height: 12),
          for (final item in _TextLayout.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: InkWell(
                onTap: () => Navigator.pop(context, item),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  height: 54,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: AppTheme.cardOf(context),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          switch (item) {
                            _TextLayout.continuousVertical =>
                              context.l10n.continuousVertical,
                            _TextLayout.pageVertical =>
                              context.l10n.pageByPageVertical,
                            _TextLayout.pageHorizontal =>
                              context.l10n.pageByPageHorizontal,
                          },
                          style: TextStyle(
                            color: AppTheme.textPrimaryOf(context),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Icon(
                        selected == item
                            ? Icons.radio_button_checked
                            : Icons.radio_button_off,
                        color: selected == item
                            ? AppColors.selectedBlue
                            : AppColors.mainGrey,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

class _TextGoToPageDialog extends StatefulWidget {
  const _TextGoToPageDialog({
    required this.pageCount,
    required this.initialPage,
    required this.onConfirm,
  });
  final int pageCount, initialPage;
  final ValueChanged<int> onConfirm;
  @override
  State<_TextGoToPageDialog> createState() => _TextGoToPageDialogState();
}

class _TextGoToPageDialogState extends State<_TextGoToPageDialog> {
  late final TextEditingController _controller;
  int? _page;
  @override
  void initState() {
    super.initState();
    _page = widget.initialPage;
    _controller = TextEditingController(text: '${widget.initialPage}');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final valid = _page != null && _page! >= 1 && _page! <= widget.pageCount;
    return AlertDialog(
      backgroundColor: AppTheme.cardOf(context),
      title: Text(
        context.l10n.enterPageNumberToJump,
        style: TextStyle(color: AppTheme.textPrimaryOf(context), fontSize: 15),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.pageNumberRange(widget.pageCount),
            style: TextStyle(
              color: AppTheme.textPrimaryOf(context),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            keyboardType: TextInputType.number,
            style: TextStyle(color: AppTheme.textPrimaryOf(context)),
            onChanged: (value) => setState(() => _page = int.tryParse(value)),
            decoration: const InputDecoration(
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: AppColors.mainGrey),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: AppColors.selectedBlue),
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.l10n.cancel),
        ),
        TextButton(
          onPressed: valid ? () => widget.onConfirm(_page!) : null,
          child: Text(context.l10n.ok),
        ),
      ],
    );
  }
}
