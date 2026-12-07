import 'package:flutter/material.dart';

import 'services/directory_scanner_service.dart';
import 'services/file_access_permission_service.dart';
import 'theme/app_colors.dart';

class DirectoriesScreen extends StatefulWidget {
  const DirectoriesScreen({super.key});

  @override
  State<DirectoriesScreen> createState() => _DirectoriesScreenState();
}

class _DirectoriesScreenState extends State<DirectoriesScreen> {
  static const _storageRoot = '/storage/emulated/0';

  String _currentPath = _storageRoot;
  List<StorageDirectory> _directories = const [];
  bool _isLoading = true;
  bool _hasAccess = false;
  bool _isRequestingAccess = false;
  bool _isSearching = false;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _loadDirectories();
  }

  Future<void> _loadDirectories({bool showLoading = true}) async {
    if (showLoading) setState(() => _isLoading = true);
    var hasAccess = false;
    var directories = const <StorageDirectory>[];
    try {
      hasAccess = await FileAccessPermissionService.hasFileAccess();
      if (hasAccess) {
        directories = await DirectoryScannerService.listDirectories(_currentPath);
      }
    } catch (error) {
      debugPrint('Could not load storage directories: $error');
    }
    if (!mounted) return;
    setState(() {
      _hasAccess = hasAccess;
      _directories = directories;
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
    setState(() => _currentPath = directory.path);
    await _loadDirectories();
  }

  Future<void> _openStorageRoot() async {
    setState(() => _currentPath = _storageRoot);
    await _loadDirectories();
  }

  List<StorageDirectory> get _visibleDirectories => _directories
      .where((directory) => directory.name.toLowerCase().contains(_query.toLowerCase()))
      .toList();

  String get _currentDirectoryName => _currentPath
      .replaceAll('\\', '/')
      .split('/')
      .where((segment) => segment.isNotEmpty)
      .last;

  @override
  Widget build(BuildContext context) {
    final directories = _visibleDirectories;
    final atRoot = _currentPath == _storageRoot;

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
                        onChanged: (value) => setState(() => _query = value),
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          hintText: 'Search folders',
                          hintStyle: TextStyle(color: AppColors.mainGrey),
                          border: InputBorder.none,
                        ),
                      ),
                    )
                  else
                    const Expanded(
                      child: Text(
                        'Directories',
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
                    tooltip: 'Search folders',
                    icon: Icon(
                      _isSearching ? Icons.close : Icons.search,
                      color: Colors.white,
                      size: 25,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(19, 4, 16, 8),
            child: Row(
              children: [
                InkWell(
                  onTap: atRoot ? null : _openStorageRoot,
                  child: Text(
                    'Internal Storage',
                    style: TextStyle(
                      color: atRoot ? AppColors.mainGrey : Colors.white,
                      fontSize: 14,
                    ),
                  ),
                ),
                const Icon(
                  Icons.chevron_right,
                  color: AppColors.mainGrey,
                  size: 20,
                ),
                if (!atRoot)
                  Expanded(
                    child: Text(
                      _currentDirectoryName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: AppColors.mainGrey, fontSize: 14),
                    ),
                  ),
              ],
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
                        message: 'Storage access is needed to show directories',
                        buttonLabel: _isRequestingAccess
                            ? 'Waiting for access…'
                            : 'Allow storage access',
                        onPressed: _isRequestingAccess ? null : _requestAccess,
                      ),
                    )
                  else if (directories.isEmpty)
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Text(
                          'No directories found',
                          style: TextStyle(color: AppColors.mainGrey),
                        ),
                      ),
                    )
                  else
                    SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final directory = directories[index];
                          return _DirectoryRow(
                            directory: directory,
                            onTap: () => _openDirectory(directory),
                          );
                        },
                        childCount: directories.length,
                      ),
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
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${directory.fileCount} files',
                      style: const TextStyle(
                        color: AppColors.mainGrey,
                        fontSize: 12,
                        height: 1,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.mainGrey, size: 22),
            ],
          ),
        ),
      ),
    );
  }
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
