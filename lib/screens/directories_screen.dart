import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:masterdocumentreader/l10n/l10n_extension.dart';
import 'package:masterdocumentreader/services/directory_scanner_service.dart';
import 'package:masterdocumentreader/services/document_scanner_service.dart';
import 'package:masterdocumentreader/services/file_actions_service.dart';
import 'package:masterdocumentreader/services/file_access_permission_service.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/theme/app_theme.dart';
import 'package:masterdocumentreader/theme/file_actions_menu.dart';

class DirectoriesScreen extends StatefulWidget {
  const DirectoriesScreen({super.key});

  @override
  State<DirectoriesScreen> createState() => _DirectoriesScreenState();
}

class _DirectoriesScreenState extends State<DirectoriesScreen>
    with WidgetsBindingObserver {
  static const _storageRoot = '/storage/emulated/0';

  String _currentPath = _storageRoot;
  List<StorageDirectory> _directories = const [];
  List<SupportedDocument> _files = const [];
  bool _isLoading = true;
  bool _hasAccess = false;
  bool _isRequestingAccess = false;
  bool _isSearching = false;
  String _query = '';
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;
  int _loadGeneration = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadDirectories();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadDirectories(showLoading: false);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadDirectories({bool showLoading = true}) async {
    final generation = ++_loadGeneration;
    final query = _query.trim();
    if (showLoading) setState(() => _isLoading = true);
    var hasAccess = false;
    var directories = const <StorageDirectory>[];
    var files = const <SupportedDocument>[];
    try {
      hasAccess = await FileAccessPermissionService.hasFileAccess();
      if (hasAccess) {
        if (query.isEmpty) {
          final contents = await DirectoryScannerService.listDirectoryContents(
            _currentPath,
          );
          directories = contents.directories;
          files = contents.files;
        } else {
          final results = await DirectoryScannerService.searchStorage(
            _storageRoot,
            query,
          );
          directories = results.directories;
          files = results.files;
        }
      }
    } catch (error) {
      debugPrint('Could not load storage directories: $error');
    }
    if (!mounted || generation != _loadGeneration) return;
    setState(() {
      _hasAccess = hasAccess;
      _directories = directories;
      _files = files;
      _isLoading = false;
    });
  }

  Future<void> _requestAccess() async {
    setState(() => _isRequestingAccess = true);
    await FileAccessPermissionService.requestFileAccess();
    if (!mounted) return;
    setState(() => _isRequestingAccess = false);
    await _loadDirectories();
  }

  Future<void> _openDirectory(StorageDirectory directory) async {
    _searchDebounce?.cancel();
    _searchController.clear();
    setState(() {
      _currentPath = directory.path;
      _query = '';
      _isSearching = false;
    });
    await _loadDirectories();
  }

  Future<void> _openStorageRoot() async {
    await _openPath(_storageRoot);
  }

  Future<void> _openPath(String path) async {
    setState(() => _currentPath = path);
    await _loadDirectories();
  }

  Future<void> _openFile(SupportedDocument document) async {
    await FileActionsService.open(context, document);
  }

  List<StorageDirectory> get _visibleDirectories => _directories
      .where(
        (directory) =>
            directory.name.toLowerCase().contains(_query.toLowerCase()),
      )
      .toList();

  List<SupportedDocument> get _visibleFiles => _files
      .where((file) => file.name.toLowerCase().contains(_query.toLowerCase()))
      .toList();

  void _onDirectorySearchChanged(String value) {
    setState(() => _query = value);
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) _loadDirectories(showLoading: false);
    });
  }

  void _toggleSearch() {
    _searchDebounce?.cancel();
    if (_isSearching) {
      _searchController.clear();
      setState(() {
        _isSearching = false;
        _query = '';
      });
      _loadDirectories(showLoading: false);
    } else {
      setState(() => _isSearching = true);
    }
  }

  List<(String, String)> get _breadcrumbSegments {
    final normalizedPath = _currentPath.replaceAll('\\', '/');
    final normalizedRoot = _storageRoot.replaceAll('\\', '/');
    final relativePath = normalizedPath.startsWith(normalizedRoot)
        ? normalizedPath.substring(normalizedRoot.length)
        : '';
    final names = relativePath.split('/').where((part) => part.isNotEmpty);
    var path = _storageRoot;
    final segments = <(String, String)>[];
    for (final name in names) {
      path = '$path/$name';
      segments.add((name, path));
    }
    return segments;
  }

  @override
  Widget build(BuildContext context) {
    final directories = _visibleDirectories;
    final files = _visibleFiles;
    final atRoot = _currentPath == _storageRoot;
    final breadcrumbSegments = _breadcrumbSegments;

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(19, 4, 14, 0),
            child: SizedBox(
              height: 48,
              child: Row(
                children: [
                  if (_isSearching)
                    Expanded(
                      child: TextField(
                        autofocus: true,
                        controller: _searchController,
                        onChanged: _onDirectorySearchChanged,
                        style: TextStyle(
                          color: AppTheme.textPrimaryOf(context),
                        ),
                        decoration: InputDecoration(
                          hintText: context.l10n.searchFolders,
                          hintStyle: const TextStyle(color: AppColors.mainGrey),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                        ),
                      ),
                    )
                  else
                    Expanded(
                      child: Text(
                        context.l10n.directories,
                        style: TextStyle(
                          color: AppTheme.textPrimaryOf(context),
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  IconButton(
                    onPressed: _toggleSearch,
                    tooltip: context.l10n.searchFolders,
                    icon: Icon(
                      _isSearching ? Icons.close : Icons.search,
                      color: AppTheme.textPrimaryOf(context),
                      size: 25,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(19, 4, 16, 8),
            child: SizedBox(
              height: 24,
              child: Align(
                alignment: Alignment.centerLeft,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      InkWell(
                        onTap: atRoot ? null : _openStorageRoot,
                        child: Text(
                          context.l10n.internalStorage,
                          style: TextStyle(
                            color: atRoot
                                ? AppColors.mainGrey
                                : AppTheme.textPrimaryOf(context),
                            fontSize: 14,
                          ),
                        ),
                      ),
                      for (
                        var index = 0;
                        index < breadcrumbSegments.length;
                        index++
                      ) ...[
                        const Icon(
                          Icons.chevron_right,
                          color: AppColors.mainGrey,
                          size: 20,
                        ),
                        InkWell(
                          onTap: index == breadcrumbSegments.length - 1
                              ? null
                              : () => _openPath(breadcrumbSegments[index].$2),
                          child: Text(
                            breadcrumbSegments[index].$1,
                            style: TextStyle(
                              color: index == breadcrumbSegments.length - 1
                                  ? AppColors.mainGrey
                                  : AppTheme.textPrimaryOf(context),
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              color: AppColors.selectedBlue,
              onRefresh: () => _loadDirectories(showLoading: false),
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
                      child: _DirectoryEmptyState(
                        message: context.l10n.storageAccessNeededDirectories,
                        buttonLabel: _isRequestingAccess
                            ? context.l10n.waitingForAccess
                            : context.l10n.allowStorageAccess,
                        onPressed: _isRequestingAccess ? null : _requestAccess,
                      ),
                    )
                  else if (directories.isEmpty && files.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Text(
                          _query.isEmpty
                              ? context.l10n.emptyDirectory
                              : context.l10n.noMatchingFoldersOrFiles,
                          style: const TextStyle(color: AppColors.mainGrey),
                        ),
                      ),
                    )
                  else
                    SliverList(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        if (index < directories.length) {
                          final directory = directories[index];
                          return _DirectoryRow(
                            directory: directory,
                            onTap: () => _openDirectory(directory),
                          );
                        }
                        final file = files[index - directories.length];
                        return _DirectorySearchFileRow(
                          document: file,
                          onTap: () => _openFile(file),
                          onOpen: () => _openFile(file),
                          onShare: () =>
                              FileActionsService.share(context, file),
                          onDetails: () =>
                              FileActionsService.showDetails(context, file),
                          onDeleted: () {
                            if (!mounted) return;
                            setState(() {
                              _files = _files
                                  .where((item) => item.path != file.path)
                                  .toList();
                            });
                          },
                        );
                      }, childCount: directories.length + files.length),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DirectoryRow extends StatelessWidget {
  const _DirectoryRow({required this.directory, required this.onTap});

  final StorageDirectory directory;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 50,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 19),
          child: Row(
            children: [
              const Icon(Icons.folder, color: AppColors.selectedBlue, size: 28),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      directory.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppTheme.textPrimaryOf(context),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${directory.itemCount}',
                      style: const TextStyle(
                        color: AppColors.mainGrey,
                        fontSize: 12,
                        height: 1,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: AppColors.mainGrey,
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DirectorySearchFileRow extends StatelessWidget {
  const _DirectorySearchFileRow({
    required this.document,
    required this.onTap,
    required this.onOpen,
    required this.onShare,
    required this.onDetails,
    required this.onDeleted,
  });

  final SupportedDocument document;
  final VoidCallback onTap;
  final VoidCallback onOpen;
  final VoidCallback onShare;
  final VoidCallback onDetails;
  final VoidCallback onDeleted;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 58,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 19),
          child: Row(
            children: [
              if (document.category == 'other')
                const Icon(
                  Icons.insert_drive_file_outlined,
                  color: AppColors.mainGrey,
                  size: 28,
                )
              else
                Image.asset(
                  'assets/images/icons/${_iconForCategory(document.category)}',
                  width: 28,
                  height: 40,
                  fit: BoxFit.contain,
                ),
              const SizedBox(width: 14),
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
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${_formatDate(document.modified, Localizations.localeOf(context).toString())} · ${_formatBytes(document.sizeBytes, Localizations.localeOf(context).toString())}',
                      style: const TextStyle(
                        color: AppColors.mainGrey,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              FileActionsMenu(
                document: document,
                onOpen: onOpen,
                onShare: onShare,
                onDetails: onDetails,
                onDeleted: onDeleted,
              ),
            ],
          ),
        ),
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

class _DirectoryEmptyState extends StatelessWidget {
  const _DirectoryEmptyState({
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
