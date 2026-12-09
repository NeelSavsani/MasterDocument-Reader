import 'package:flutter/material.dart';

import 'app_colors.dart';

class FileCategoryTabs extends StatelessWidget {
  const FileCategoryTabs({
    super.key,
    required this.selectedCategory,
    required this.onSelected,
  });

  final String selectedCategory;
  final ValueChanged<String> onSelected;

  static const _categories = <(String, String)>[
    ('All', 'all'),
    ('PDF', 'pdf'),
    ('Word', 'word'),
    ('Excel', 'excel'),
    ('PPT', 'ppt'),
    ('TXT', 'txt'),
  ];

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 54,
    child: ListView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      children: [
        for (final (label, key) in _categories)
          InkWell(
            onTap: () => onSelected(key),
            child: SizedBox(
              width: 88,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: selectedCategory == key
                          ? Colors.white
                          : AppColors.mainGrey,
                      fontSize: 16,
                      fontWeight: selectedCategory == key
                          ? FontWeight.w600
                          : FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    width: selectedCategory == key ? 40 : 0,
                    height: 3,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(3),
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
