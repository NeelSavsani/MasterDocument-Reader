import 'package:flutter/material.dart';

import 'package:masterdocumentreader/l10n/l10n_extension.dart';
import 'app_colors.dart';
import 'app_theme.dart';

class FileActionsMenu extends StatelessWidget {
  const FileActionsMenu({
    super.key,
    required this.onOpen,
    required this.onShare,
    required this.onDetails,
  });

  final VoidCallback onOpen;
  final VoidCallback onShare;
  final VoidCallback onDetails;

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
            _showDeleteOptions(context);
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

Future<void> _showDeleteOptions(BuildContext context) {
  final l10n = context.l10n;
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black54,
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
              l10n.recycleBinRetentionMessage(30),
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
                onPressed: () => Navigator.of(sheetContext).pop(),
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
                onPressed: () => Navigator.of(sheetContext).pop(),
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
