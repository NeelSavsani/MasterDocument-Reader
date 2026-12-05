import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Static bottom menu artwork. Items are intentionally not interactive yet.
class BottomMenuBar extends StatelessWidget {
  const BottomMenuBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.cardBackground,
        border: Border(top: BorderSide(color: Color(0xFF252A33))),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60,
          child: const Row(
            children: [
              Expanded(
                child: _BottomMenuItem(
                  icon: Icons.file_copy_rounded,
                  label: 'All Files',
                  selected: true,
                ),
              ),
              Expanded(
                child: _BottomMenuItem(
                  icon: Icons.folder,
                  label: 'Directories',
                ),
              ),
              Expanded(
                child: _BottomMenuItem(
                  icon: Icons.tune,
                  label: 'Settings',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomMenuItem extends StatelessWidget {
  const _BottomMenuItem({
    required this.icon,
    required this.label,
    this.selected = false,
  });

  final IconData icon;
  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.selectedBlue : AppColors.mainGrey;

    return Column(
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
    );
  }
}
