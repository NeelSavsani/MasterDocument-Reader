import 'package:flutter/material.dart';

import 'theme/app_colors.dart';
import 'theme/bottom_menu_bar.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedSection = 0;

  static const _categories = [
    _DocumentCategory('All', 'all.png'),
    _DocumentCategory('PDF', 'pdf.png'),
    _DocumentCategory('Word', 'word.png'),
    _DocumentCategory('Excel', 'excel.png'),
    _DocumentCategory('PPT', 'ppt.png'),
    _DocumentCategory('TXT', 'txt.png'),
    _DocumentCategory('Image', 'img.png'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.mainBackground,
      bottomNavigationBar: const BottomMenuBar(),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(19, 4, 14, 8),
              child: SizedBox(
                height: 48,
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Master Document Reader',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () {},
                      tooltip: 'Search',
                      icon: const Icon(
                        Icons.search,
                        color: Colors.white,
                        size: 26,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            GridView.builder(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 10),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisExtent: 88,
              ),
              itemCount: _categories.length,
              itemBuilder: (context, index) =>
                  _CategoryTile(category: _categories[index]),
            ),
            const Divider(height: 1, thickness: 1, color: Color(0xFF252A33)),
            Padding(
              padding: const EdgeInsets.fromLTRB(19, 13, 19, 0),
              child: Row(
                children: [
                  _SectionLabel(
                    label: 'Recent',
                    selected: _selectedSection == 0,
                    onTap: () => setState(() => _selectedSection = 0),
                  ),
                  const SizedBox(width: 24),
                  _SectionLabel(
                    label: 'Bookmarks',
                    selected: _selectedSection == 1,
                    onTap: () => setState(() => _selectedSection = 1),
                  ),
                ],
              ),
            ),
            Expanded(child: Container()),
          ],
        ),
      ),
    );
  }
}

class _DocumentCategory {
  const _DocumentCategory(this.label, this.iconFile);

  final String label;
  final String iconFile;
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.category});

  final _DocumentCategory category;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Image.asset(
          'assets/images/icons/${category.iconFile}',
          width: 27,
          height: 38,
          fit: BoxFit.contain,
        ),
        const SizedBox(height: 5),
        Text(
          category.label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 3),
        const Text(
          '4,256 files',
          style: TextStyle(
            color: AppColors.mainGrey,
            fontSize: 8,
            fontWeight: FontWeight.w600,
            height: 1,
          ),
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 7),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : AppColors.mainGrey,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 5),
            AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              height: 3,
              width: selected ? 22 : 0,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
