import 'package:flutter/material.dart';

import 'package:masterdocumentreader/l10n/app_localizations.dart';
import 'package:masterdocumentreader/l10n/l10n_extension.dart';
import 'package:masterdocumentreader/models/app_language.dart';
import 'package:masterdocumentreader/screens/onboarding/onboard_screen1.dart';
import 'package:masterdocumentreader/services/locale_catalog.dart';
import 'package:masterdocumentreader/services/locale_controller.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/theme/app_theme.dart';

class LanguageScreen extends StatefulWidget {
  const LanguageScreen({
    super.key,
    this.onLanguageConfirmed,
    this.openedFromSettings = false,
  });

  final ValueChanged<String>? onLanguageConfirmed;
  final bool openedFromSettings;

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  final TextEditingController _searchController = TextEditingController();
  late AppLanguage _selectedLanguage;
  String _searchQuery = '';
  bool _applying = false;

  @override
  void initState() {
    super.initState();
    _selectedLanguage = LocaleController.instance.appliedLanguage;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<AppLanguage> get _filteredLanguages {
    final allOptions = <AppLanguage>[
      LocaleCatalog.systemDefault,
      ...LocaleCatalog.languages,
    ];
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return allOptions;
    return allOptions.where((lang) {
      return lang.displayName.toLowerCase().contains(query) ||
          lang.nativeName.toLowerCase().contains(query) ||
          lang.iso639Code.toLowerCase().contains(query) ||
          lang.bcp47Tag.toLowerCase().contains(query);
    }).toList();
  }

  Future<void> _onApplyPressed(AppLanguage appliedLanguage) async {
    if (_applying) return;
    if (widget.openedFromSettings && _selectedLanguage.id == appliedLanguage.id) {
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _applying = true);
    final chosen = _selectedLanguage;
    await LocaleController.instance.applyLanguage(chosen);
    widget.onLanguageConfirmed?.call(chosen.displayName);
    if (!mounted) return;

    if (LocaleCatalog.translationStatusFor(chosen) ==
        TranslationStatus.awaitingTranslation) {
      final messenger = ScaffoldMessenger.maybeOf(context);
      messenger?.showSnackBar(
        SnackBar(
          content: Text(
            context.l10n.translationAwaitingNotice(chosen.displayName),
          ),
        ),
      );
    }

    if (widget.openedFromSettings) {
      Navigator.of(context).pop(chosen.id);
      return;
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const OnBoardScreen1()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textPrimary = AppTheme.textPrimaryOf(context);
    final textMuted = AppTheme.textMutedOf(context);
    final cardBg = AppTheme.cardOf(context);
    final borderColor = AppTheme.borderOf(context);
    final l10n = context.l10n;

    return ValueListenableBuilder<AppLanguage>(
      valueListenable: LocaleController.instance,
      builder: (context, appliedLanguage, _) {
        final options = _filteredLanguages;
        final hasPendingChange = _selectedLanguage.id != appliedLanguage.id;
        final canApply =
            !_applying && (!widget.openedFromSettings || hasPendingChange);

        return Scaffold(
          backgroundColor: AppTheme.backgroundOf(context),
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    widget.openedFromSettings ? 2 : 14,
                    8,
                    widget.openedFromSettings ? 10 : 14,
                    8,
                  ),
                  child: SizedBox(
                    height: 48,
                    child: Row(
                      children: [
                        if (widget.openedFromSettings)
                          IconButton(
                            onPressed: () {
                              FocusManager.instance.primaryFocus?.unfocus();
                              Navigator.of(context).pop();
                            },
                            tooltip: l10n.back,
                            icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                            color: textPrimary,
                          ),
                        Expanded(
                          child: Text(
                            l10n.languageTitle,
                            style: TextStyle(
                              color: textPrimary,
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
                  child: Container(
                    height: 46,
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: borderColor),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.search,
                          color: AppColors.mainGrey,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            key: const ValueKey('language_search_field'),
                            controller: _searchController,
                            onChanged: (value) =>
                                setState(() => _searchQuery = value),
                            style: TextStyle(color: textPrimary, fontSize: 15),
                            cursorColor: AppColors.selectedBlue,
                            decoration: InputDecoration(
                              hintText: l10n.searchLanguages,
                              hintStyle: const TextStyle(
                                color: AppColors.mainGrey,
                                fontSize: 14,
                              ),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              isDense: true,
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ),
                        if (_searchQuery.isNotEmpty)
                          IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                            tooltip: l10n.clearSearch,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 32,
                              minHeight: 32,
                            ),
                            icon: const Icon(
                              Icons.close,
                              color: AppColors.mainGrey,
                              size: 18,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: options.isEmpty
                      ? Center(
                          child: Text(
                            l10n.noMatchingLanguages,
                            style: TextStyle(color: textMuted, fontSize: 14),
                          ),
                        )
                      : ListView.builder(
                          padding: EdgeInsets.fromLTRB(
                            widget.openedFromSettings ? 11 : 14,
                            4,
                            widget.openedFromSettings ? 11 : 14,
                            10,
                          ),
                          itemCount: options.length,
                          itemBuilder: (context, index) {
                            final language = options[index];
                            final selected =
                                language.id == _selectedLanguage.id;
                            final isApplied =
                                language.id == appliedLanguage.id;
                            final showNative = !language.isSystemDefault &&
                                language.nativeName != language.displayName;
                            final displayTitle = language.isSystemDefault
                                ? l10n.systemDefault
                                : showNative
                                ? '${language.displayName} (${language.nativeName})'
                                : language.displayName;
                            final subtitleText = _subtitleForLanguage(
                              language,
                              l10n,
                            );

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Semantics(
                                inMutuallyExclusiveGroup: true,
                                checked: selected,
                                label: language.displayName,
                                child: Material(
                                  color: cardBg,
                                  borderRadius: BorderRadius.circular(8),
                                  clipBehavior: Clip.antiAlias,
                                  child: InkWell(
                                    key: ValueKey('language_item_${language.id}'),
                                    onTap: () => setState(
                                      () => _selectedLanguage = language,
                                    ),
                                    child: ConstrainedBox(
                                      constraints: const BoxConstraints(
                                        minHeight: 60,
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 20,
                                          vertical: 10,
                                        ),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Row(
                                                    children: [
                                                      Flexible(
                                                        child: Text(
                                                          displayTitle,
                                                          style: TextStyle(
                                                            color: textPrimary,
                                                            fontSize: 16,
                                                            fontWeight:
                                                                FontWeight.w500,
                                                          ),
                                                        ),
                                                      ),
                                                      if (isApplied) ...[
                                                        const SizedBox(width: 8),
                                                        Container(
                                                          padding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                            horizontal: 8,
                                                            vertical: 2,
                                                          ),
                                                          decoration:
                                                              BoxDecoration(
                                                            color: AppColors
                                                                .selectedBlue
                                                                .withValues(
                                                                  alpha: 0.16,
                                                                ),
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                  12,
                                                                ),
                                                          ),
                                                          child: Text(
                                                            l10n.currentlyApplied,
                                                            style:
                                                                const TextStyle(
                                                              color: AppColors
                                                                  .selectedBlue,
                                                              fontSize: 11,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ],
                                                  ),
                                                  if (subtitleText != null) ...[
                                                    const SizedBox(height: 2),
                                                    Text(
                                                      subtitleText,
                                                      style: TextStyle(
                                                        color: textMuted,
                                                        fontSize: 12,
                                                      ),
                                                    ),
                                                  ],
                                                ],
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            _SelectionRadio(selected: selected),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: cardBg,
                    border: Border(
                      top: BorderSide(color: AppTheme.dividerOf(context)),
                    ),
                  ),
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                  child: SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton(
                      key: const ValueKey('language_apply_button'),
                      onPressed: canApply
                          ? () => _onApplyPressed(appliedLanguage)
                          : null,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.selectedBlue,
                        disabledBackgroundColor: AppTheme.borderOf(context),
                        foregroundColor: AppColors.textWhite,
                        disabledForegroundColor: textMuted,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      child: Text(l10n.applyLanguage),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String? _subtitleForLanguage(AppLanguage language, AppLocalizations l10n) {
    if (language.isSystemDefault) {
      return l10n.systemDefaultSubtitle;
    }
    return switch (LocaleCatalog.translationStatusFor(language)) {
      TranslationStatus.complete => null,
      TranslationStatus.partial => l10n.translationPartial,
      TranslationStatus.awaitingTranslation => l10n.translationAwaiting,
    };
  }
}

class _SelectionRadio extends StatelessWidget {
  const _SelectionRadio({required this.selected});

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
      alignment: Alignment.center,
      child: selected
          ? Container(
              width: 11,
              height: 11,
              decoration: const BoxDecoration(
                color: AppColors.selectedBlue,
                shape: BoxShape.circle,
              ),
            )
          : null,
    );
  }
}
