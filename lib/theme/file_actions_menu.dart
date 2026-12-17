import 'package:flutter/material.dart';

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
    return PopupMenuButton<_FileAction>(
      tooltip: 'More options',
      padding: EdgeInsets.zero,
      iconSize: 21,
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
        }
      },
      itemBuilder: (context) => const [
        PopupMenuItem(
          value: _FileAction.open,
          child: _FileActionItem(icon: Icons.open_in_new, label: 'Open'),
        ),
        PopupMenuItem(
          value: _FileAction.share,
          child: _FileActionItem(icon: Icons.share_outlined, label: 'Share'),
        ),
        PopupMenuItem(
          value: _FileAction.details,
          child: _FileActionItem(icon: Icons.info_outline, label: 'Details'),
        ),
      ],
    );
  }
}

enum _FileAction { open, share, details }

class _FileActionItem extends StatelessWidget {
  const _FileActionItem({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final textPrimary = AppTheme.textPrimaryOf(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: textPrimary, size: 20),
        const SizedBox(width: 12),
        Text(label, style: TextStyle(color: textPrimary)),
      ],
    );
  }
}
