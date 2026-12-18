import 'package:flutter/material.dart';

import 'package:masterdocumentreader/l10n/l10n_extension.dart';
import 'app_colors.dart';
import 'app_theme.dart';

class FileCategoryTabs extends StatefulWidget {
  const FileCategoryTabs({
    super.key,
    required this.selectedCategory,
    required this.onSelected,
  });

  final String selectedCategory;
  final ValueChanged<String> onSelected;

  static const double _tabWidth = 88;
  static const double _horizontalPadding = 4;

  static const List<(String, String)> categories = <(String, String)>[
    ('All', 'all'),
    ('PDF', 'pdf'),
    ('Word', 'word'),
    ('Excel', 'excel'),
    ('PPT', 'ppt'),
    ('TXT', 'txt'),
  ];

  static int indexForKey(String key) {
    final index = categories.indexWhere((entry) => entry.$2 == key);
    return index < 0 ? 0 : index;
  }

  @override
  State<FileCategoryTabs> createState() => _FileCategoryTabsState();
}

class _FileCategoryTabsState extends State<FileCategoryTabs> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToSelected(animate: false);
    });
  }

  @override
  void didUpdateWidget(covariant FileCategoryTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedCategory != widget.selectedCategory) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToSelected(animate: true);
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToSelected({required bool animate}) {
    if (!mounted || !_scrollController.hasClients) return;
    final index = FileCategoryTabs.indexForKey(widget.selectedCategory);
    final viewportWidth = _scrollController.position.viewportDimension;
    final targetCenter =
        FileCategoryTabs._horizontalPadding +
        index * FileCategoryTabs._tabWidth +
        FileCategoryTabs._tabWidth / 2;
    final targetOffset = (targetCenter - viewportWidth / 2).clamp(
      0.0,
      _scrollController.position.maxScrollExtent,
    );
    if ((targetOffset - _scrollController.offset).abs() < 1.0) return;
    if (animate) {
      _scrollController.animateTo(
        targetOffset,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
      );
    } else {
      _scrollController.jumpTo(targetOffset);
    }
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 54,
    child: SingleChildScrollView(
      controller: _scrollController,
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(
        horizontal: FileCategoryTabs._horizontalPadding,
      ),
      child: Row(
        children: [
          for (final (label, key) in FileCategoryTabs.categories)
            InkWell(
              onTap: () => widget.onSelected(key),
              child: SizedBox(
                width: FileCategoryTabs._tabWidth,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      key == 'all' ? context.l10n.categoryAll : label,
                      style: TextStyle(
                        color: widget.selectedCategory == key
                            ? AppTheme.textPrimaryOf(context)
                            : AppColors.mainGrey,
                        fontSize: 16,
                        fontWeight: widget.selectedCategory == key
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      width: widget.selectedCategory == key ? 40 : 0,
                      height: 3,
                      decoration: BoxDecoration(
                        color: AppTheme.textPrimaryOf(context),
                        borderRadius: BorderRadius.circular(3),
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
