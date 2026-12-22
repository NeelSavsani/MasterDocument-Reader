import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:masterdocumentreader/l10n/l10n_extension.dart';
import 'package:masterdocumentreader/screens/app_theme_screen.dart';
import 'package:masterdocumentreader/screens/more_apps_screen.dart';
import 'package:masterdocumentreader/screens/onboarding/language_screen.dart';
import 'package:masterdocumentreader/services/file_access_permission_service.dart';
import 'package:masterdocumentreader/services/locale_controller.dart';
import 'package:masterdocumentreader/services/theme_controller.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with WidgetsBindingObserver {
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;
  String _query = '';
  String _appVersion = '';
  bool? _hasFileAccess;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refreshFileAccess();
    _loadAppVersion();
  }

  Future<void> _loadAppVersion() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      if (mounted) setState(() => _appVersion = packageInfo.version);
    } catch (error) {
      debugPrint('Could not load app version: $error');
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refreshFileAccess();
  }

  Future<void> _refreshFileAccess() async {
    try {
      final hasAccess = await FileAccessPermissionService.hasFileAccess();
      if (mounted) setState(() => _hasFileAccess = hasAccess);
    } catch (error) {
      debugPrint('Could not check file access: $error');
    }
  }

  Future<void> _manageFileAccess() async {
    try {
      await FileAccessPermissionService.openFileAccessSettings();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.unableOpenFileAccessSettings)),
      );
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AnimatedBuilder(
      animation: Listenable.merge([
        ThemeController.instance,
        LocaleController.instance,
      ]),
      builder: (context, _) {
        final themeMode = ThemeController.instance.value;
        final appliedLanguage = LocaleController.instance.appliedLanguage;
        final themeLabel = switch (themeMode) {
          ThemeMode.system => l10n.themeSystemDefault,
          ThemeMode.light => l10n.themeLight,
          ThemeMode.dark => l10n.themeDark,
        };
        final languageSubtitle = appliedLanguage.isSystemDefault
            ? l10n.systemDefault
            : appliedLanguage.nativeName != appliedLanguage.displayName
            ? '${appliedLanguage.displayName} (${appliedLanguage.nativeName})'
            : appliedLanguage.displayName;
        final textPrimary = AppTheme.textPrimaryOf(context);
        final generalItems = <_SettingsEntry>[
          _SettingsEntry(
            icon: Icons.settings_suggest_outlined,
            title: l10n.appTheme,
            subtitle: themeLabel,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const AppThemeScreen()),
            ),
          ),
          _SettingsEntry(
            icon: Icons.language,
            title: l10n.appLanguage,
            subtitle: languageSubtitle,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const LanguageScreen(openedFromSettings: true),
              ),
            ),
          ),
          _SettingsEntry(
            icon: Icons.star_border,
            title: l10n.rateUs,
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Feature coming soon...")),
            ),
          ),
          _SettingsEntry(
            icon: Icons.feedback_outlined,
            title: l10n.feedbackOrSuggestions,
            onTap: () => _openFeedbackEmail(context),
          ),
        ];
        final otherItems = <_SettingsEntry>[
          _SettingsEntry(
            icon: Icons.explore_outlined,
            title: l10n.moreApps,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const MoreAppsScreen()),
            ),
          ),
          _SettingsEntry(
            icon: Icons.policy_outlined,
            title: l10n.privacyAndPolicy,
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Feature coming soon...")),
            ),
          ),
          _SettingsEntry(
            icon: Icons.share_outlined,
            title: l10n.shareApp,
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Feature coming soon...")),
            ),
          ),
        ];
        final query = _query.trim().toLowerCase();
        bool matches(_SettingsEntry item) =>
            query.isEmpty ||
            item.title.toLowerCase().contains(query) ||
            (item.subtitle?.toLowerCase().contains(query) ?? false);
        final visibleGeneral = generalItems.where(matches).toList();
        final visibleOthers = otherItems.where(matches).toList();

        return SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 2, 14, 8),
                child: SizedBox(
                  height: 48,
                  child: Row(
                    children: [
                      if (_isSearching)
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            autofocus: true,
                            onChanged: (value) =>
                                setState(() => _query = value),
                            textAlignVertical: TextAlignVertical.center,
                            style: TextStyle(color: textPrimary),
                            cursorColor: AppColors.selectedBlue,
                            decoration: InputDecoration(
                              hintText: l10n.searchSettings,
                              hintStyle: const TextStyle(
                                color: AppColors.mainGrey,
                              ),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                            ),
                          ),
                        )
                      else
                        Expanded(
                          child: Text(
                            l10n.settings,
                            style: TextStyle(
                              color: textPrimary,
                              fontSize: 19,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      IconButton(
                        onPressed: () {
                          if (_isSearching) {
                            _searchController.clear();
                            setState(() {
                              _query = '';
                              _isSearching = false;
                            });
                          } else {
                            setState(() => _isSearching = true);
                          }
                        },
                        tooltip: _isSearching
                            ? l10n.closeSearch
                            : l10n.searchSettings,
                        icon: Icon(
                          _isSearching ? Icons.close : Icons.search,
                          color: textPrimary,
                          size: 26,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (query.isNotEmpty &&
                  visibleGeneral.isEmpty &&
                  visibleOthers.isEmpty)
                Expanded(
                  child: Center(
                    child: Text(
                      l10n.noMatchingSettings,
                      style: const TextStyle(color: AppColors.mainGrey),
                    ),
                  ),
                )
              else
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (visibleGeneral.isNotEmpty) ...[
                          Padding(
                            padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                            child: _SettingsSectionLabel(l10n.generalSection),
                          ),
                          for (final item in visibleGeneral)
                            _SettingsItem.fromEntry(item),
                        ],
                        if (visibleOthers.isNotEmpty) ...[
                          Padding(
                            padding: EdgeInsets.fromLTRB(
                              14,
                              visibleGeneral.isEmpty ? 10 : 20,
                              14,
                              12,
                            ),
                            child: _SettingsSectionLabel(l10n.othersSection),
                          ),
                          for (final item in visibleOthers)
                            _SettingsItem.fromEntry(item),
                        ],
                      ],
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.only(top: 4, bottom: 40),
                child: Center(
                  child: Text(
                    'Version: ${_appVersion.isEmpty ? '...' : _appVersion}',
                    style: const TextStyle(
                      color: AppColors.mainGrey,
                      fontSize: 12,
                      fontWeight: FontWeight.bold
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SettingsEntry {
  const _SettingsEntry({
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
}

Future<void> _openFeedbackEmail(BuildContext context) async {
  final subject = Uri.encodeComponent(context.l10n.feedbackEmailSubject);

  final emailUri = Uri.parse('mailto:neelsavsani7@gmail.com?subject=$subject');

  try {
    final opened = await launchUrl(
      emailUri,
      mode: LaunchMode.externalApplication,
    );

    if (!opened && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.noEmailAppAvailable)));
    }
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.unableOpenEmailApp)));
    }
  }
}

class _SettingsSectionLabel extends StatelessWidget {
  const _SettingsSectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        color: AppColors.mainGrey,
        fontSize: 16,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}

class _SettingsItem extends StatelessWidget {
  _SettingsItem.fromEntry(_SettingsEntry entry)
    : icon = entry.icon,
      title = entry.title,
      subtitle = entry.subtitle,
      onTap = entry.onTap;

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textPrimary = AppTheme.textPrimaryOf(context);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        height: subtitle == null ? 52 : 54,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              Icon(icon, color: textPrimary, size: 22),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: const TextStyle(
                          color: AppColors.mainGrey,
                          fontSize: 12,
                          height: 1,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: AppColors.mainGrey,
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
