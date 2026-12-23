import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:masterdocumentreader/l10n/app_localizations.dart';
import 'package:masterdocumentreader/l10n/l10n_extension.dart';
import 'package:masterdocumentreader/theme/exit_dialog.dart';
import 'package:masterdocumentreader/screens/all_files_screen.dart';
import 'package:masterdocumentreader/screens/directories_screen.dart';
import 'package:masterdocumentreader/screens/image_tools/image_to_pdf_screen.dart';
import 'package:masterdocumentreader/screens/image_tools/create_pdf_screen.dart';
import 'package:masterdocumentreader/screens/image_tools/pdf_to_word_screen.dart';
import 'package:masterdocumentreader/screens/image_tools/pdf_to_image_screen.dart';
import 'package:masterdocumentreader/screens/image_tools/pdf_merge_screen.dart';
import 'package:masterdocumentreader/screens/image_tools/pdf_merge_selection_screen.dart';
import 'package:masterdocumentreader/screens/image_tools/pdf_split_settings_screen.dart';
import 'package:masterdocumentreader/screens/viewers/pdf_viewer_screen.dart';
import 'package:masterdocumentreader/screens/image_tools/word_to_pdf_screen.dart';
import 'package:masterdocumentreader/screens/image_tools/ppt_to_pdf_screen.dart';
import 'package:masterdocumentreader/screens/image_tools/scan_to_pdf_camera_screen.dart';
import 'package:masterdocumentreader/services/bookmark_service.dart';
import 'package:masterdocumentreader/services/document_scanner_service.dart';
import 'package:masterdocumentreader/services/file_access_permission_service.dart';
import 'package:masterdocumentreader/services/recent_files_service.dart';
import 'package:masterdocumentreader/screens/recycle_bin_screen.dart';
import 'package:masterdocumentreader/screens/settings_screen.dart';
import 'package:masterdocumentreader/screens/search_screen.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/theme/app_theme.dart';
import 'package:masterdocumentreader/theme/bottom_menu_bar.dart';
import 'package:masterdocumentreader/theme/pdf_tool_icons.dart';
import 'package:masterdocumentreader/widgets/anchored_banner_ad.dart';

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
    _ToolDefinition('Image to PDF'),
    _ToolDefinition('Scan to PDF'),
    _ToolDefinition('Create PDF'),
    _ToolDefinition('PDF to Word'),
    _ToolDefinition('Word to PDF'),
    _ToolDefinition('PDF to Image'),
    _ToolDefinition('PPT to PDF'),
  ];

  static const _documentTools = <_ToolDefinition>[
    _ToolDefinition('Edit Text'),
    _ToolDefinition('Annotate PDF'),
    _ToolDefinition('Add Text'),
    _ToolDefinition('Fill & Sign PDF'),
    _ToolDefinition('Merge PDF'),
    _ToolDefinition('Split PDF'),
    _ToolDefinition('Manage Pages'),
    _ToolDefinition('Compress PDF'),
    _ToolDefinition('Recycle Bin'),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    DocumentScannerService.documentsNotifier.addListener(
      _onIndexedDocumentsChanged,
    );
    BookmarkService.changesNotifier.addListener(_onSavedListsChanged);
    RecentFilesService.changesNotifier.addListener(_onSavedListsChanged);
    _loadFileCounts();
    _loadSavedLists();
  }

  void _onSavedListsChanged() {
    if (!mounted) return;
    _loadSavedLists();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    DocumentScannerService.documentsNotifier.removeListener(
      _onIndexedDocumentsChanged,
    );
    BookmarkService.changesNotifier.removeListener(_onSavedListsChanged);
    RecentFilesService.changesNotifier.removeListener(_onSavedListsChanged);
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
    if (_selectedBottomTab != index) {
      setState(() => _selectedBottomTab = index);
    }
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
    required String title,
    String categoryKey = 'all',
  }) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => AllFilesScreen(title: title, categoryKey: categoryKey),
      ),
    );
    await _loadSavedLists();
  }

  Future<void> _startMergePdf() async {
    final selection = await Navigator.of(context).push<List<SupportedDocument>>(
      MaterialPageRoute<List<SupportedDocument>>(
        builder: (_) => const PdfMergeSelectionScreen(),
      ),
    );
    if (!mounted || selection == null) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => PdfMergeScreen(documents: selection),
      ),
    );
  }

  Future<void> _startSplitPdf() async {
    final document = await Navigator.of(context).push<SupportedDocument>(
      MaterialPageRoute<SupportedDocument>(
        builder: (_) => const PdfMergeSelectionScreen(singleSelection: true),
      ),
    );
    if (!mounted || document == null) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => PdfSplitSettingsScreen(document: document),
      ),
    );
  }

  Future<void> _startCompressPdf() async {
    final document = await Navigator.of(context).push<SupportedDocument>(
      MaterialPageRoute<SupportedDocument>(
        builder: (_) => const PdfMergeSelectionScreen(
          singleSelection: true,
          compressPdfMode: true,
        ),
      ),
    );
    if (!mounted || document == null) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => PdfViewerScreen(
          filePath: document.path,
          fileName: document.name,
          showCompressAction: true,
        ),
      ),
    );
  }

  Future<void> _startManagePages() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => const PdfMergeSelectionScreen(
          singleSelection: true,
          managePagesMode: true,
        ),
      ),
    );
  }

  Future<void> _startAnnotatePdf() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => const PdfMergeSelectionScreen(
          singleSelection: true,
          annotatePdfMode: true,
        ),
      ),
    );
  }

  Future<void> _startFillSignPdf() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => const PdfMergeSelectionScreen(
          singleSelection: true,
          fillSignPdfMode: true,
        ),
      ),
    );
  }

  Future<void> _startAddTextPdf() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => const PdfMergeSelectionScreen(
          singleSelection: true,
          documentEditPdfMode: true,
        ),
      ),
    );
  }

  Future<void> _startEditTextPdf() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => const PdfMergeSelectionScreen(
          singleSelection: true,
          editTextPdfMode: true,
        ),
      ),
    );
  }

  Future<void> _openScanToPdfCamera() async {
    try {
      var permission = await Permission.camera.status;
      if (!permission.isGranted) {
        permission = await Permission.camera.request();
      }
      if (permission.isGranted) {
        if (!mounted) return;
        await Navigator.of(context).push<void>(
          MaterialPageRoute<void>(
            builder: (_) => const ScanToPdfCameraScreen(),
          ),
        );
        return;
      }

      if (permission.isPermanentlyDenied || permission.isRestricted) {
        if (!mounted) return;
        final openSettings = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            backgroundColor: AppTheme.cardOf(context),
            title: Text(
              context.l10n.cameraPermissionRequired,
              style: TextStyle(color: AppTheme.textPrimaryOf(context)),
            ),
            content: Text(
              context.l10n.cameraPermissionMessage,
              style: TextStyle(color: AppTheme.textMutedOf(context)),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(context.l10n.cancel),
              ),
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: Text(context.l10n.openSettings),
              ),
            ],
          ),
        );
        if (openSettings == true) await openAppSettings();
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.l10n.cameraAccessNeeded),
          ),
        );
      }
    } catch (error) {
      debugPrint('Could not request camera access: $error');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.l10n.couldNotOpenCamera),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        final shouldExit = await showExitDialog(context);

        if (shouldExit == true) {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        backgroundColor: AppTheme.backgroundOf(context),
        bottomNavigationBar: ColoredBox(
          color: AppTheme.cardOf(context),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                BottomMenuBar(
                  selectedIndex: _selectedBottomTab,
                  onItemTap: _onBottomTabSelected,
                  useSafeArea: false,
                ),
                const AnchoredBannerAd(),
              ],
            ),
          ),
        ),
        body: IndexedStack(
          index: _selectedBottomTab,
          children: [
            _buildDashboardHome(),
            const DirectoriesScreen(),
            const SettingsScreen(),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboardHome() => SafeArea(
    child: Column(
      children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(19, 4, 14, 8),
                      child: SizedBox(
                        height: 48,
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                context.l10n.appName,
                                style: TextStyle(
                                  color: AppTheme.textPrimaryOf(context),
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
                              tooltip: context.l10n.search,
                              icon: Icon(
                                Icons.search,
                                color: AppTheme.textPrimaryOf(context),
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
                            title: _localizedCategoryLabel(
                              context.l10n,
                              category,
                            ),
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
                                ? context.l10n.waitingForStorageAccess
                                : context.l10n.allowStorageAccessToCount,
                          ),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.selectedBlue,
                          ),
                        ),
                      ),
                    Divider(
                      height: 1,
                      thickness: 1,
                      color: AppTheme.dividerOf(context),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(8, 12, 8, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(left: 11, bottom: 8),
                              child: Text(
                                context.l10n.converterSection,
                                style: const TextStyle(
                                  color: AppColors.mainGrey,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            _buildToolsGrid(_topTools),
                            Padding(
                              padding: const EdgeInsets.only(
                                left: 11,
                                top: 5,
                                bottom: 8,
                              ),
                              child: Text(
                                context.l10n.toolsSection,
                                style: const TextStyle(
                                  color: AppColors.mainGrey,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            _buildToolsGrid(_documentTools),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );

  Widget _buildToolsGrid(List<_ToolDefinition> tools) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisExtent: 92,
      ),
      itemCount: tools.length,
      itemBuilder: (context, index) => _ToolTile(
        tool: tools[index],
        onTap: tools[index].label == 'Image to PDF'
            ? () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const ImageToPdfScreen(),
                ),
              )
            : tools[index].label == 'Scan to PDF'
            ? _openScanToPdfCamera
            : tools[index].label == 'PDF to Word'
            ? () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const PdfToWordScreen(),
                ),
              )
            : tools[index].label == 'Create PDF'
            ? () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const CreatePdfScreen(),
                ),
              )
            : tools[index].label == 'PDF to Image'
            ? () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const PdfToImageScreen(),
                ),
              )
            : tools[index].label == 'Word to PDF'
            ? () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const WordToPdfScreen(),
                ),
              )
            : tools[index].label == 'PPT to PDF'
            ? () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const PptToPdfScreen()),
              )
            : tools[index].label == 'Merge PDF'
            ? _startMergePdf
            : tools[index].label == 'Split PDF'
            ? _startSplitPdf
            : tools[index].label == 'Compress PDF'
            ? _startCompressPdf
            : tools[index].label == 'Manage Pages'
            ? _startManagePages
            : tools[index].label == 'Annotate PDF'
            ? _startAnnotatePdf
            : tools[index].label == 'Fill & Sign PDF'
            ? _startFillSignPdf
            : tools[index].label == 'Add Text'
            ? _startAddTextPdf
            : tools[index].label == 'Edit Text'
            ? _startEditTextPdf
            : tools[index].label == 'Recycle Bin'
            ? () => Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => const RecycleBinScreen(),
                ),
              )
            : null,
      ),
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
            _localizedCategoryLabel(context.l10n, category),
            style: TextStyle(
              color: AppTheme.textPrimaryOf(context),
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
                ? context.l10n.accessNeeded
                : context.l10n.filesCount(fileCount),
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
  const _ToolDefinition(this.label);

  final String label;
}

class _ToolTile extends StatelessWidget {
  const _ToolTile({required this.tool, this.onTap});

  final _ToolDefinition tool;
  final VoidCallback? onTap;

  Widget _leading() {
    for (final icon in PdfToolIcons.all) {
      if (icon.label == tool.label) {
        return SvgPicture.string(icon.svg, width: 25, height: 25);
      }
    }
    return const SizedBox(width: 36, height: 36);
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppTheme.cardOf(context),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.borderOf(context)),
            ),
            child: Stack(alignment: Alignment.center, children: [_leading()]),
          ),
          const SizedBox(height: 4),
          Flexible(
            child: Text(
              _localizedToolLabel(context.l10n, tool.label),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.ubuntu(
                color: AppTheme.textPrimaryOf(context),
                fontWeight: FontWeight.w500,
                fontSize: 12,
                height: 1.1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _localizedCategoryLabel(
  AppLocalizations l10n,
  _DocumentCategory category,
) => switch (category.countKey) {
  'all' => l10n.categoryAll,
  'pdf' => l10n.categoryPdf,
  'word' => l10n.categoryWord,
  'excel' => l10n.categoryExcel,
  'ppt' => l10n.categoryPpt,
  'txt' => l10n.categoryTxt,
  'bookmarks' => l10n.categoryBookmark,
  'recent' => l10n.categoryRecent,
  _ => category.label,
};

String _localizedToolLabel(AppLocalizations l10n, String id) => switch (id) {
  'Image to PDF' => l10n.toolImageToPdf,
  'Scan to PDF' => l10n.toolScanToPdf,
  'Create PDF' => l10n.toolCreatePdf,
  'PDF to Word' => l10n.toolPdfToWord,
  'Word to PDF' => l10n.toolWordToPdf,
  'PDF to Image' => l10n.toolPdfToImage,
  'PPT to PDF' => l10n.toolPptToPdf,
  'Edit Text' => l10n.toolEditText,
  'Annotate PDF' => l10n.toolAnnotatePdf,
  'Add Text' => l10n.toolAddText,
  'Fill & Sign PDF' => l10n.toolFillSignPdf,
  'Merge PDF' => l10n.toolMergePdf,
  'Split PDF' => l10n.toolSplitPdf,
  'Manage Pages' => l10n.toolManagePages,
  'Compress PDF' => l10n.toolCompressPdf,
  'Recycle Bin' => l10n.toolRecycleBin,
  _ => id,
};
