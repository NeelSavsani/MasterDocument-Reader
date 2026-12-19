import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:office_viewer/office_viewer.dart';

import 'package:masterdocumentreader/l10n/l10n_extension.dart';
import 'package:masterdocumentreader/screens/viewers/pdf_viewer_screen.dart'
    show showDocumentDetailsSheet;
import 'package:masterdocumentreader/services/bookmark_service.dart';
import 'package:masterdocumentreader/services/document_scanner_service.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/theme/app_theme.dart';

class ExcelViewerScreen extends StatefulWidget {
  const ExcelViewerScreen({super.key, required this.document});

  final SupportedDocument document;

  @override
  State<ExcelViewerScreen> createState() => _ExcelViewerScreenState();
}

class _ExcelViewerScreenState extends State<ExcelViewerScreen> {
  static const _sharingChannel = MethodChannel(
    'master_document_reader/sharing',
  );

  late final OfficeDocumentController _controller;
  bool _searchOpen = false;
  bool _chromeVisible = true;
  bool _bookmarked = false;

  @override
  void initState() {
    super.initState();
    _controller = OfficeDocumentController(
      viewOptions: const OfficeViewOptions(
        scrollbarsEnabled: true,
        sheetsScrollMode: OfficeScrollMode.singlePart,
        sheetHeaders: true,
        directionalPanLock: false,
      ),
    );
    unawaited(_controller.load(DocumentSource.file(widget.document.path)));
    unawaited(_loadBookmarkStatus());
  }

  Future<void> _loadBookmarkStatus() async {
    final bookmarks = await BookmarkService.getBookmarks();
    if (!mounted) return;
    setState(
      () => _bookmarked = bookmarks.any(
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
        category: 'excel',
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

  Future<void> _shareFile() async {
    try {
      await _sharingChannel.invokeMethod<void>('shareFile', {
        'path': widget.document.path,
        'fileName': widget.document.name,
      });
    } on PlatformException catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.unableToShareFile)));
    } on MissingPluginException {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.sharingNotAvailable)));
    }
  }

  Future<void> _showMoreMenu() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      isScrollControlled: true,
      builder: (sheetContext) => _ExcelMoreSheet(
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
              category: 'excel',
            );
          });
        },
        onShare: () {
          Navigator.pop(sheetContext);
          _shareFile();
        },
        onBookmark: () {
          Navigator.pop(sheetContext);
          _toggleBookmark();
        },
        onPrint: () {
          Navigator.pop(sheetContext);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.l10n.printingNotAvailableExcel)),
          );
        },
      ),
    );
  }

  void _openSearch() => setState(() => _searchOpen = true);

  void _closeSearch() {
    setState(() => _searchOpen = false);
    _controller.search.clear();
  }

  void _toggleChrome() {
    if (_searchOpen) return;
    setState(() => _chromeVisible = !_chromeVisible);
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

  @override
  void dispose() {
    _controller.dispose();
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppTheme.backgroundOf(context),
    body: SafeArea(
      child: Column(
        children: [
          if (_chromeVisible)
            SizedBox(
              height: 52,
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
                        ? OfficeSearchBar(controller: _controller)
                        : Text(
                            widget.document.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: AppTheme.textPrimaryOf(context),
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                  IconButton(
                    onPressed: _searchOpen ? _closeSearch : _openSearch,
                    icon: Icon(
                      _searchOpen ? Icons.close : Icons.search,
                      color: AppTheme.textPrimaryOf(context),
                    ),
                  ),
                  if (!_searchOpen)
                    IconButton(
                      onPressed: _showMoreMenu,
                      icon: Icon(
                        Icons.more_vert,
                        color: AppTheme.textPrimaryOf(context),
                      ),
                    ),
                ],
              ),
            ),
          _buildSheetTabs(),
          Expanded(
            child: OfficeDocumentView(
              controller: _controller,
              partDecoration: OfficePartDecoration.none,
              onFindRequested: _openSearch,
              onTap: _toggleChrome,
            ),
          ),
        ],
      ),
    ),
    bottomNavigationBar: SafeArea(
      top: false,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: _chromeVisible ? 62 : 0,
        child: IgnorePointer(
          ignoring: !_chromeVisible,
          child: Container(
            color: AppTheme.cardOf(context),
            child: Row(
              children: [
                Expanded(
                  child: _ExcelActionButton(
                    icon: Icons.crop_rotate,
                    label: context.l10n.rotate,
                    onTap: _rotate,
                  ),
                ),
                Expanded(
                  child: _ExcelActionButton(
                    icon: Icons.share,
                    label: context.l10n.share,
                    onTap: _shareFile,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  Widget _buildSheetTabs() => ValueListenableBuilder<List<PartInfo>>(
    valueListenable: _controller.partsListenable,
    builder: (context, parts, _) {
      final sheets = parts
          .where((part) => part.kind == PartKind.sheet)
          .toList();
      if (sheets.isEmpty) return const SizedBox.shrink();
      return SizedBox(
        height: 48,
        child: ValueListenableBuilder<int>(
          valueListenable: _controller.currentPartListenable,
          builder: (context, currentPart, _) => ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            scrollDirection: Axis.horizontal,
            itemCount: sheets.length,
            separatorBuilder: (_, _) => const SizedBox(width: 4),
            itemBuilder: (context, index) {
              final sheet = sheets[index];
              final selected = sheet.index == currentPart;
              return InkWell(
                onTap: () => _controller.goToPart(sheet.index),
                borderRadius: BorderRadius.circular(6),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 120),
                  constraints: const BoxConstraints(minWidth: 88),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.selectedBlue.withValues(alpha: 0.14)
                        : AppTheme.cardOf(context),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: selected
                          ? AppColors.selectedBlue
                          : Colors.transparent,
                    ),
                  ),
                  child: Text(
                    sheet.name?.isNotEmpty == true
                        ? sheet.name!
                        : 'Sheet ${index + 1}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: selected
                          ? AppColors.selectedBlue
                          : AppTheme.textPrimaryOf(context),
                      fontSize: 13,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      );
    },
  );
}

class _ExcelActionButton extends StatelessWidget {
  const _ExcelActionButton({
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
      height: double.infinity,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: AppTheme.textPrimaryOf(context), size: 21),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: AppTheme.textPrimaryOf(context),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    ),
  );
}

class _ExcelMoreSheet extends StatelessWidget {
  const _ExcelMoreSheet({
    required this.document,
    required this.isBookmarked,
    required this.onInfo,
    required this.onShare,
    required this.onBookmark,
    required this.onPrint,
  });

  final SupportedDocument document;
  final bool isBookmarked;
  final VoidCallback onInfo, onShare, onBookmark, onPrint;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Container(
      padding: const EdgeInsets.fromLTRB(20, 10, 16, 22),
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
          InkWell(
            onTap: onInfo,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  const _ExcelFileIcon(),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          document.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppTheme.textPrimaryOf(context),
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          document.path,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.mainGrey,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: AppColors.mainGrey),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: AppTheme.cardOf(context),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _ExcelMoreOption(
                  icon: Icons.share,
                  label: context.l10n.share,
                  onTap: onShare,
                ),
                _ExcelMoreOption(
                  icon: isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                  label: isBookmarked
                      ? context.l10n.removeBookmark
                      : context.l10n.categoryBookmark,
                  onTap: onBookmark,
                ),
                _ExcelMoreOption(
                  icon: Icons.print,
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

class _ExcelMoreOption extends StatelessWidget {
  const _ExcelMoreOption({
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
      height: 48,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: AppTheme.textPrimaryOf(context),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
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

class _ExcelFileIcon extends StatelessWidget {
  const _ExcelFileIcon();

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/images/icons/excel.png',
    width: 32,
    height: 38,
    fit: BoxFit.contain,
  );
}
