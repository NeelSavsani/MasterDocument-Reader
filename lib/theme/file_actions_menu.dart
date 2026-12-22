import 'package:flutter/material.dart';

import 'package:masterdocumentreader/l10n/l10n_extension.dart';
import 'package:masterdocumentreader/services/document_scanner_service.dart';
import 'package:masterdocumentreader/services/recycle_bin_service.dart';
import 'app_colors.dart';
import 'app_theme.dart';

class FileActionsMenu extends StatelessWidget {
  const FileActionsMenu({
    super.key,
    required this.onOpen,
    required this.onShare,
    required this.onDetails,
    this.document,
    this.onDeleted,
  });

  final VoidCallback onOpen;
  final VoidCallback onShare;
  final VoidCallback onDetails;
  final SupportedDocument? document;
  final VoidCallback? onDeleted;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PopupMenuButton<_FileAction>(
      tooltip: l10n.moreOptions,
      padding: EdgeInsets.zero,
      iconSize: 21,
      constraints: const BoxConstraints(minWidth: 140, maxWidth: 140),
      icon: const Icon(Icons.more_vert, color: AppColors.mainGrey),
      color: AppTheme.cardOf(context),
      onSelected: (action) {
        switch (action) {
          case _FileAction.open:
            onOpen();
          case _FileAction.share:
            onShare();
          case _FileAction.details:
            onDetails();
          case _FileAction.delete:
            _handleDelete(context, document: document, onDeleted: onDeleted);
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: _FileAction.open,
          child: _FileActionItem(icon: Icons.open_in_new, label: l10n.open),
        ),
        PopupMenuItem(
          value: _FileAction.share,
          child: _FileActionItem(icon: Icons.share_outlined, label: l10n.share),
        ),
        PopupMenuItem(
          value: _FileAction.details,
          child: _FileActionItem(icon: Icons.info_outline, label: l10n.details),
        ),
        PopupMenuItem(
          value: _FileAction.delete,
          child: _FileActionItem(
            icon: Icons.delete_outline,
            label: l10n.delete,
          ),
        ),
      ],
    );
  }
}

enum _FileAction { open, share, details, delete }

enum _DeleteChoice { recycleBin, permanent }

/// Confirmation dialog shown before permanently deleting one or more files.
/// Returns `true` only when the user taps "Yes".
Future<bool> showPermanentDeleteConfirmDialog(BuildContext context) async {
  final l10n = context.l10n;
  final result = await showDialog<bool>(
    context: context,
    barrierColor: AppTheme.barrierScrim,
    builder: (dialogContext) => Dialog(
      backgroundColor: AppTheme.cardOf(dialogContext),
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.deleteConfirmTitle,
              style: TextStyle(
                color: AppTheme.textPrimaryOf(dialogContext),
                fontSize: 19,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              l10n.deleteConfirmMessage,
              style: TextStyle(
                color: AppTheme.textPrimaryOf(dialogContext),
                fontSize: 15,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 46,
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(dialogContext).pop(false),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.textPrimaryOf(dialogContext),
                        side: BorderSide(
                          color: AppTheme.outlineOf(dialogContext),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        l10n.no,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: SizedBox(
                    height: 46,
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(dialogContext).pop(true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.selectedBlue,
                        foregroundColor: AppColors.textWhite,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        l10n.yes,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  return result == true;
}

Future<void> _handleDelete(
  BuildContext context, {
  SupportedDocument? document,
  VoidCallback? onDeleted,
}) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.maybeOf(context);
  final choice = await _showDeleteOptions(context);
  if (choice == null || document == null) return;

  if (choice == _DeleteChoice.permanent) {
    if (!context.mounted) return;
    final confirmed = await showPermanentDeleteConfirmDialog(context);
    if (!confirmed) return;
  }

  try {
    if (choice == _DeleteChoice.recycleBin) {
      await RecycleBinService.moveToRecycleBin(document);
      onDeleted?.call();
      messenger?.showSnackBar(SnackBar(content: Text(l10n.movedToRecycleBin)));
    } else {
      await RecycleBinService.deleteFilePermanently(document);
      onDeleted?.call();
      messenger?.showSnackBar(
        SnackBar(content: Text(l10n.fileDeletedPermanently)),
      );
    }
  } catch (error) {
    debugPrint('Could not delete file "${document.name}": $error');
    messenger?.showSnackBar(
      SnackBar(
        content: Text(
          choice == _DeleteChoice.recycleBin
              ? l10n.couldNotMoveToRecycleBin
              : l10n.couldNotDeleteFile,
        ),
      ),
    );
  }
}

Future<_DeleteChoice?> _showDeleteOptions(BuildContext context) {
  final l10n = context.l10n;
  return showModalBottomSheet<_DeleteChoice>(
    context: context,
    backgroundColor: Colors.transparent,
    barrierColor: AppTheme.barrierScrim,
    builder: (sheetContext) => SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.fromLTRB(20, 22, 16, 16),
        decoration: BoxDecoration(
          color: AppTheme.cardOf(sheetContext),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.moveToRecycleBinTitle,
              style: TextStyle(
                color: AppTheme.textPrimaryOf(sheetContext),
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.recycleBinRetentionMessage(RecycleBinService.retentionDays),
              style: TextStyle(
                color: AppTheme.textPrimaryOf(sheetContext),
                fontSize: 16,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () =>
                    Navigator.of(sheetContext).pop(_DeleteChoice.recycleBin),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.selectedBlue,
                  foregroundColor: AppColors.textWhite,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  l10n.moveToRecycleBin,
                  style: const TextStyle(fontSize: 17),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: OutlinedButton(
                onPressed: () =>
                    Navigator.of(sheetContext).pop(_DeleteChoice.permanent),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.selectedBlue,
                  side: const BorderSide(
                    color: AppColors.selectedBlue,
                    width: 2,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  l10n.deletePermanently,
                  style: const TextStyle(fontSize: 17),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _FileActionItem extends StatelessWidget {
  const _FileActionItem({required this.icon, required this.label, this.color});

  final IconData icon;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final textPrimary = AppTheme.textPrimaryOf(context);
    return SizedBox(
      width: double.infinity,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Icon(icon, color: color ?? textPrimary, size: 20),
          const SizedBox(width: 20),
          Flexible(
            child: Text(
              label,
              textAlign: TextAlign.right,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: color ?? textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
