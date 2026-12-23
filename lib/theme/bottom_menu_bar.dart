import 'package:flutter/material.dart';

import 'package:masterdocumentreader/l10n/l10n_extension.dart';
import 'app_colors.dart';
import 'app_theme.dart';

class BottomMenuBar extends StatelessWidget {
  const BottomMenuBar({
    super.key,
    required this.selectedIndex,
    required this.onItemTap,
    this.useSafeArea = true,
  });

  final int selectedIndex;
  final ValueChanged<int> onItemTap;
  final bool useSafeArea;

  @override
  Widget build(BuildContext context) {
    final content = SizedBox(
      height: 60,
      child: Row(
        children: [
          Expanded(
            child: _item(0, Icons.file_copy_rounded, context.l10n.allFiles),
          ),
          Expanded(
            child: _item(1, Icons.folder, context.l10n.directories),
          ),
          Expanded(child: _item(2, Icons.tune, context.l10n.settings)),
        ],
      ),
    );
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardOf(context),
        border: Border(top: BorderSide(color: AppTheme.dividerOf(context))),
      ),
      child: useSafeArea ? SafeArea(top: false, child: content) : content,
    );
  }

  Widget _item(int index, IconData icon, String label) {
    return _BottomMenuItem(
      icon: icon,
      label: label,
      selected: selectedIndex == index,
      onTap: () => onItemTap(index),
    );
  }
}

class _BottomMenuItem extends StatelessWidget {
  const _BottomMenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.selectedBlue : AppColors.mainGrey;

    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 14,
              fontWeight: FontWeight.w500,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}
