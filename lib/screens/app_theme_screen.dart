import 'dart:async';

import 'package:flutter/material.dart';

import 'package:masterdocumentreader/services/theme_controller.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/theme/app_theme.dart';

class AppThemeScreen extends StatelessWidget {
  const AppThemeScreen({super.key});

  static const _options = <(String, ThemeMode)>[
    ('System Default', ThemeMode.system),
    ('Light', ThemeMode.light),
    ('Dark', ThemeMode.dark),
  ];

  @override
  Widget build(BuildContext context) {
    final bg = AppTheme.backgroundOf(context);
    final textPrimary = AppTheme.textPrimaryOf(context);

    return AnnotatedRegion(
      value: AppTheme.overlayStyleOf(context),
      child: Scaffold(
        backgroundColor: bg,
        body: SafeArea(
          child: ValueListenableBuilder<ThemeMode>(
            valueListenable: ThemeController.instance,
            builder: (context, activeMode, _) => Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(2, 2, 6, 0),
                  child: SizedBox(
                    height: 52,
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.arrow_back_ios_new, size: 19),
                          color: textPrimary,
                        ),
                        Expanded(
                          child: Text(
                            'App Theme',
                            style: TextStyle(
                              color: textPrimary,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          tooltip: 'Confirm theme',
                          icon: const Icon(Icons.check, size: 23),
                          color: textPrimary,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  child: Column(
                    children: [
                      for (var index = 0; index < _options.length; index++) ...[
                        if (index > 0) const SizedBox(height: 10),
                        _ThemeOption(
                          title: _options[index].$1,
                          selected: activeMode == _options[index].$2,
                          onTap: () => unawaited(
                            ThemeController.instance.setThemeMode(
                              _options[index].$2,
                            ),
                          ),
                        ),
                      ],
                    ],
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

class _ThemeOption extends StatelessWidget {
  const _ThemeOption({
    required this.title,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textPrimary = AppTheme.textPrimaryOf(context);
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      label: title,
      child: Material(
        color: AppTheme.cardOf(context),
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            height: 60,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 21),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        color: textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  _ThemeRadio(selected: selected),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ThemeRadio extends StatelessWidget {
  const _ThemeRadio({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 25,
      height: 25,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? AppColors.selectedBlue : AppColors.mainGrey,
          width: 3,
        ),
      ),
      child: selected
          ? Center(
              child: Container(
                width: 11,
                height: 11,
                decoration: const BoxDecoration(
                  color: AppColors.selectedBlue,
                  shape: BoxShape.circle,
                ),
              ),
            )
          : null,
    );
  }
}
