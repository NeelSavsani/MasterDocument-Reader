import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import 'package:masterdocumentreader/l10n/l10n_extension.dart';
import 'package:masterdocumentreader/services/recycle_bin_service.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/theme/app_theme.dart';
import 'package:masterdocumentreader/theme/file_actions_menu.dart';
import 'package:masterdocumentreader/widgets/anchored_banner_ad.dart';

class RecycleBinScreen extends StatefulWidget {
  const RecycleBinScreen({super.key});

  @override
  State<RecycleBinScreen> createState() => _RecycleBinScreenState();
}

class _RecycleBinScreenState extends State<RecycleBinScreen>
    with WidgetsBindingObserver {
  List<RecycleBinItem> _items = const [];
  final Set<String> _selectedIds = {};
  bool _isLoading = true;
  bool _isBulkBusy = false;
  String? _busyItemId;

  bool get _hasSelection => _selectedIds.isNotEmpty;
  bool get _allSelected =>
      _items.isNotEmpty && _selectedIds.length == _items.length;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    RecycleBinService.itemsNotifier.addListener(_onItemsChanged);
    _loadItems();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    RecycleBinService.itemsNotifier.removeListener(_onItemsChanged);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadItems(showLoading: false);
    }
  }

  void _pruneSelection(List<RecycleBinItem> items) {
    final validIds = items.map((item) => item.id).toSet();
    _selectedIds.removeWhere((id) => !validIds.contains(id));
  }

  void _onItemsChanged() {
    if (!mounted) return;
    final items = RecycleBinService.itemsNotifier.value;
    setState(() {
      _items = items;
      _pruneSelection(items);
      _isLoading = false;
    });
  }

  Future<void> _loadItems({bool showLoading = true}) async {
    if (showLoading && _items.isEmpty) {
      setState(() => _isLoading = true);
    }
    try {
      final items = await RecycleBinService.getItems();
      if (!mounted) return;
      setState(() {
        _items = items;
        _pruneSelection(items);
        _isLoading = false;
      });
    } catch (error) {
      debugPrint('Could not load recycle bin items: $error');
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  void _toggleSelectAll() {
    if (_items.isEmpty || _isBulkBusy) return;
    setState(() {
      if (_allSelected) {
        _selectedIds.clear();
      } else {
        _selectedIds
          ..clear()
          ..addAll(_items.map((item) => item.id));
      }
    });
  }

  void _toggleItemSelection(String id) {
    if (_isBulkBusy) return;
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
    });
  }

  void _clearSelection() {
    if (_selectedIds.isEmpty) return;
    setState(() => _selectedIds.clear());
  }

  void _handleBackPressed() {
    if (_hasSelection) {
      _clearSelection();
    } else {
      Navigator.of(context).pop();
    }
  }

  Future<void> _restoreSelected() async {
    if (_selectedIds.isEmpty || _isBulkBusy) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final idsToRestore = List<String>.from(_selectedIds);

    setState(() => _isBulkBusy = true);
    try {
      final result = await RecycleBinService.restoreItems(idsToRestore);
      if (!mounted) return;
      setState(() {
        _isBulkBusy = false;
        _selectedIds.removeWhere((id) => !result.failedIds.contains(id));
      });
      if (result.restored.isNotEmpty) {
        messenger?.showSnackBar(
          SnackBar(
            content: Text(l10n.filesRestoredCount(result.restored.length)),
          ),
        );
      } else if (result.failedIds.isNotEmpty) {
        messenger?.showSnackBar(
          SnackBar(content: Text(l10n.couldNotRestoreFile)),
        );
      }
      if (result.restored.isNotEmpty && result.failedIds.isNotEmpty) {
        messenger?.showSnackBar(
          SnackBar(content: Text(l10n.couldNotRestoreFile)),
        );
      }
    } catch (error) {
      debugPrint('Could not restore selected recycle bin items: $error');
      if (!mounted) return;
      setState(() => _isBulkBusy = false);
      messenger?.showSnackBar(
        SnackBar(content: Text(l10n.couldNotRestoreFile)),
      );
    }
  }

  Future<void> _deleteSelected() async {
    if (_selectedIds.isEmpty || _isBulkBusy) return;
    final confirmed = await showPermanentDeleteConfirmDialog(context);
    if (!confirmed || !mounted) return;

    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final idsToDelete = List<String>.from(_selectedIds);

    setState(() => _isBulkBusy = true);
    try {
      final result = await RecycleBinService.deletePermanentlyManyFromTrash(
        idsToDelete,
      );
      if (!mounted) return;
      setState(() {
        _isBulkBusy = false;
        _selectedIds.removeWhere((id) => !result.failedIds.contains(id));
      });
      if (result.deletedCount > 0) {
        messenger?.showSnackBar(
          SnackBar(
            content: Text(l10n.filesDeletedCount(result.deletedCount)),
          ),
        );
      }
      if (result.failedIds.isNotEmpty) {
        messenger?.showSnackBar(
          SnackBar(content: Text(l10n.couldNotDeleteFile)),
        );
      }
    } catch (error) {
      debugPrint('Could not delete selected recycle bin items: $error');
      if (!mounted) return;
      setState(() => _isBulkBusy = false);
      messenger?.showSnackBar(
        SnackBar(content: Text(l10n.couldNotDeleteFile)),
      );
    }
  }

  Future<void> _restoreSingleItem(RecycleBinItem item) async {
    if (_isBulkBusy || _busyItemId != null) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.maybeOf(context);
    setState(() => _busyItemId = item.id);
    try {
      await RecycleBinService.restoreItem(item.id);
      if (!mounted) return;
      setState(() {
        _items = _items.where((entry) => entry.id != item.id).toList();
        _selectedIds.remove(item.id);
        _busyItemId = null;
      });
      messenger?.showSnackBar(
        SnackBar(content: Text(l10n.filesRestoredCount(1))),
      );
    } catch (error) {
      debugPrint('Could not restore "${item.originalName}": $error');
      if (!mounted) return;
      setState(() => _busyItemId = null);
      messenger?.showSnackBar(
        SnackBar(content: Text(l10n.couldNotRestoreFile)),
      );
    }
  }

  Future<void> _showItemActionsSheet(RecycleBinItem item) async {
    if (_isBulkBusy || _busyItemId != null) return;
    final action = await showModalBottomSheet<_RecycleBinItemAction>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: AppTheme.barrierScrim,
      builder: (sheetContext) => _RecycleBinItemActionSheet(
        item: item,
        now: RecycleBinService.now(),
      ),
    );
    if (action == null || !mounted) return;
    switch (action) {
      case _RecycleBinItemAction.restore:
        await _restoreSingleItem(item);
      case _RecycleBinItemAction.delete:
        await _confirmPermanentDelete(item);
    }
  }

  Future<void> _confirmPermanentDelete(RecycleBinItem item) async {
    final confirmed = await showPermanentDeleteConfirmDialog(context);
    if (!confirmed || !mounted) return;

    final l10n = context.l10n;
    setState(() => _busyItemId = item.id);
    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      await RecycleBinService.deletePermanentlyFromTrash(item.id);
      if (!mounted) return;
      setState(() {
        _items = _items.where((entry) => entry.id != item.id).toList();
        _selectedIds.remove(item.id);
        _busyItemId = null;
      });
      messenger?.showSnackBar(
        SnackBar(content: Text(l10n.fileDeletedPermanently)),
      );
    } catch (error) {
      debugPrint('Could not permanently delete "${item.originalName}": $error');
      if (!mounted) return;
      setState(() => _busyItemId = null);
      messenger?.showSnackBar(
        SnackBar(content: Text(l10n.couldNotDeleteFile)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final headerColor = AppTheme.cardOf(context);
    final headerFg = AppTheme.textPrimaryOf(context);
    final backgroundColor = AppTheme.backgroundOf(context);
    final localeName = Localizations.localeOf(context).toString();
    final now = RecycleBinService.now();

    return PopScope(
      canPop: !_hasSelection,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _hasSelection) {
          _clearSelection();
        }
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: AppTheme.overlayStyleOf(context),
        child: Scaffold(
        backgroundColor: backgroundColor,
        bottomNavigationBar: BottomAdBar(
          child: _hasSelection
              ? _RecycleBinSelectionBar(
                  isBusy: _isBulkBusy,
                  onRestore: _restoreSelected,
                  onDelete: _deleteSelected,
                )
              : null,
        ),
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
                            onPressed: _handleBackPressed,
                            icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                            color: headerFg,
                          ),
                          Expanded(
                            child: Text(
                              _hasSelection
                                  ? l10n.selectedItemCount(_selectedIds.length)
                                  : l10n.toolRecycleBin,
                              style: TextStyle(
                                color: headerFg,
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          if (_items.isNotEmpty)
                            Tooltip(
                              message: _allSelected
                                  ? l10n.deselectAll
                                  : l10n.selectAll,
                              child: Checkbox(
                                key: const Key('recycle_bin_select_all'),
                                value: _allSelected,
                                onChanged: _isBulkBusy
                                    ? null
                                    : (_) => _toggleSelectAll(),
                                activeColor: AppColors.selectedBlue,
                                checkColor: AppColors.textWhite,
                                side: BorderSide(
                                  color: _allSelected
                                      ? AppColors.selectedBlue
                                      : AppColors.mainGrey,
                                  width: 1.5,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (_items.isNotEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.subtleFillOf(context),
                    border: Border(
                      bottom: BorderSide(color: AppTheme.dividerOf(context)),
                    ),
                  ),
                  child: Text(
                    l10n.recycleBinAutoDeleteNotice(
                      RecycleBinService.retentionDays,
                    ),
                    style: const TextStyle(
                      color: AppColors.mainGrey,
                      fontSize: 13,
                      height: 1.3,
                    ),
                  ),
                ),
              Expanded(
                child: RefreshIndicator(
                  color: AppColors.selectedBlue,
                  onRefresh: () => _loadItems(showLoading: false),
                  child: _isLoading
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.selectedBlue,
                          ),
                        )
                      : _items.isEmpty
                      ? const _RecycleBinEmptyState()
                      : ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          itemCount: _items.length,
                          separatorBuilder: (context, _) => Divider(
                            height: 1,
                            indent: 66,
                            color: AppTheme.dividerOf(context),
                          ),
                          itemBuilder: (context, index) {
                            final item = _items[index];
                            final selected = _selectedIds.contains(item.id);
                            return _RecycleBinListTile(
                              item: item,
                              localeName: localeName,
                              now: now,
                              selectionMode: _hasSelection,
                              selected: selected,
                              isBusy: _busyItemId == item.id || _isBulkBusy,
                              onTap: _hasSelection
                                  ? () => _toggleItemSelection(item.id)
                                  : () => _showItemActionsSheet(item),
                              onLongPress: () => _toggleItemSelection(item.id),
                              onToggleSelect: () =>
                                  _toggleItemSelection(item.id),
                              onDeletePermanently: () =>
                                  _confirmPermanentDelete(item),
                            );
                          },
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}

enum _RecycleBinItemAction { restore, delete }

class _RecycleBinItemActionSheet extends StatelessWidget {
  const _RecycleBinItemActionSheet({required this.item, required this.now});

  final RecycleBinItem item;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textPrimary = AppTheme.textPrimaryOf(context);
    return SafeArea(
      top: false,
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.cardOf(context),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
        ),
        padding: const EdgeInsets.fromLTRB(0, 18, 0, 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  if (item.category == 'other')
                    const Icon(
                      Icons.insert_drive_file_outlined,
                      color: AppColors.mainGrey,
                      size: 36,
                    )
                  else
                    Image.asset(
                      'assets/images/icons/${_iconForCategory(item.category)}',
                      width: 34,
                      height: 44,
                      fit: BoxFit.contain,
                      errorBuilder: (context, _, _) => const Icon(
                        Icons.insert_drive_file_outlined,
                        color: AppColors.mainGrey,
                        size: 36,
                      ),
                    ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.originalName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          l10n.recycleBinDaysLeft(item.daysRemaining(now)),
                          style: const TextStyle(
                            color: AppColors.mainGrey,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Divider(height: 1, color: AppTheme.dividerOf(context)),
            const SizedBox(height: 6),
            _SheetActionRow(
              icon: Icons.restore_page_outlined,
              label: l10n.restore,
              color: AppColors.selectedBlue,
              fontWeight: FontWeight.bold,
              onTap: () =>
                  Navigator.of(context).pop(_RecycleBinItemAction.restore),
            ),
            _SheetActionRow(
              icon: Icons.delete_outline,
              label: l10n.delete,
              fontWeight: FontWeight.bold,
              onTap: () =>
                  Navigator.of(context).pop(_RecycleBinItemAction.delete),
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetActionRow extends StatelessWidget {
  const _SheetActionRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
    this.fontWeight = FontWeight.w500,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;
  final FontWeight fontWeight;

  @override
  Widget build(BuildContext context) {
    final textColor = color ?? AppTheme.textPrimaryOf(context);
    final iconColor = color ?? AppColors.mainGrey;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 24),
            const SizedBox(width: 18),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: textColor,
                  fontSize: 16,
                  fontWeight: fontWeight,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecycleBinSelectionBar extends StatelessWidget {
  const _RecycleBinSelectionBar({
    required this.isBusy,
    required this.onRestore,
    required this.onDelete,
  });

  final bool isBusy;
  final VoidCallback onRestore;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardOf(context),
        border: Border(top: BorderSide(color: AppTheme.dividerOf(context))),
      ),
      child: SizedBox(
        height: 64,
        child: isBusy
              ? const Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: AppColors.selectedBlue,
                    ),
                  ),
                )
              : Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: onRestore,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.restore,
                              size: 22,
                              color: AppColors.selectedBlue,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              l10n.restore,
                              style: const TextStyle(
                                color: AppColors.selectedBlue,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: InkWell(
                        onTap: onDelete,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.delete_outline,
                              size: 22,
                              color: AppColors.pdfHeader,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              l10n.delete,
                              style: const TextStyle(
                                color: AppColors.pdfHeader,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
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

class _RecycleBinEmptyState extends StatelessWidget {
  const _RecycleBinEmptyState();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.65,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      color: AppTheme.cardOf(context),
                      shape: BoxShape.circle,
                      border: Border.all(color: AppTheme.borderOf(context)),
                    ),
                    child: const Icon(
                      Icons.delete_outline,
                      size: 36,
                      color: AppColors.mainGrey,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    l10n.recycleBinEmptyTitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppTheme.textPrimaryOf(context),
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.recycleBinEmptyDescription,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppTheme.textMutedOf(context),
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _RecycleBinListTile extends StatelessWidget {
  const _RecycleBinListTile({
    required this.item,
    required this.localeName,
    required this.now,
    required this.selectionMode,
    required this.selected,
    required this.isBusy,
    required this.onToggleSelect,
    required this.onDeletePermanently,
    this.onTap,
    this.onLongPress,
  });

  final RecycleBinItem item;
  final String localeName;
  final DateTime now;
  final bool selectionMode;
  final bool selected;
  final bool isBusy;
  final VoidCallback onToggleSelect;
  final VoidCallback onDeletePermanently;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final deletedDate = DateFormat.yMd(localeName).format(item.deletedAt);
    final daysLeftText = l10n.recycleBinDaysLeft(item.daysRemaining(now));

    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      child: SizedBox(
        height: 72,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 6, 0),
          child: Row(
            children: [
              if (item.category == 'other')
                const Icon(
                  Icons.insert_drive_file_outlined,
                  color: AppColors.mainGrey,
                  size: 32,
                )
              else
                Image.asset(
                  'assets/images/icons/${_iconForCategory(item.category)}',
                  width: 32,
                  height: 42,
                  fit: BoxFit.contain,
                  errorBuilder: (context, _, _) => const Icon(
                    Icons.insert_drive_file_outlined,
                    color: AppColors.mainGrey,
                    size: 32,
                  ),
                ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.originalName,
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
                      '${l10n.deletedOnDate(deletedDate)} · $daysLeftText',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.mainGrey,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              if (selectionMode)
                Checkbox(
                  value: selected,
                  onChanged: isBusy ? null : (_) => onToggleSelect(),
                  activeColor: AppColors.selectedBlue,
                  checkColor: AppColors.textWhite,
                  side: BorderSide(
                    color: selected
                        ? AppColors.selectedBlue
                        : AppColors.mainGrey,
                    width: 1.5,
                  ),
                )
              else if (isBusy)
                const Padding(
                  padding: EdgeInsets.all(12),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.selectedBlue,
                    ),
                  ),
                )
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
