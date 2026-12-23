
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:masterdocumentreader/l10n/l10n_extension.dart';
import 'package:masterdocumentreader/services/theme_controller.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/theme/app_theme.dart';
import 'package:masterdocumentreader/widgets/anchored_banner_ad.dart';
import 'package:masterdocumentreader/widgets/editor_confirm_button.dart';

class AppThemeScreen extends StatefulWidget {
  const AppThemeScreen({super.key});

  @override
  State<AppThemeScreen> createState() => _AppThemeScreenState();
}

class _AppThemeScreenState extends State<AppThemeScreen> {
  late ThemeMode _pendingThemeMode;

  @override
  void initState() {
    super.initState();
    _pendingThemeMode = ThemeController.instance.value;
  }

  Future<void> _applyTheme() async {
    await ThemeController.instance.setThemeMode(_pendingThemeMode);

    if (!mounted) return;
    Navigator.of(context).pop();
  }

  void _discardChanges() {
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bg = AppTheme.backgroundOf(context);
    final textPrimary = AppTheme.textPrimaryOf(context);
    final options = <(String, ThemeMode)>[
      (l10n.themeSystemDefault, ThemeMode.system),
      (l10n.themeLight, ThemeMode.light),
      (l10n.themeDark, ThemeMode.dark),
    ];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.overlayStyleOf(context),
      child: Scaffold(
        backgroundColor: bg,
        bottomNavigationBar: const BottomAdBar(),
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(2, 2, 6, 0),
                child: SizedBox(
                  height: 52,
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: _discardChanges,
                        icon: const Icon(
                          Icons.arrow_back_ios_new,
                          size: 19,
                        ),
                        color: textPrimary,
                      ),
                      Expanded(
                        child: Text(
                          l10n.appTheme,
                          style: TextStyle(
                            color: textPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(right: 4),
                        child: EditorConfirmButton(
                          onPressed: _applyTheme,
                          tooltip: l10n.applyTheme,
                        ),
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
                    for (var index = 0;
                    index < options.length;
                    index++) ...[
                      if (index > 0) const SizedBox(height: 10),
                      _ThemeOption(
                        title: options[index].$1,
                        selected:
                        _pendingThemeMode == options[index].$2,
                        onTap: () {
                          setState(() {
                            _pendingThemeMode = options[index].$2;
                          });
                        },
                      ),
                    ],
                  ],
                ),
              ),
            ],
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
          color: selected
              ? AppColors.selectedBlue
              : AppColors.mainGrey,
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
