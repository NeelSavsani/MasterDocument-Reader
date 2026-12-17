import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:masterdocumentreader/screens/app_theme_screen.dart';
import 'package:masterdocumentreader/screens/more_apps_screen.dart';
import 'package:masterdocumentreader/screens/onboarding/language_screen.dart';
import 'package:masterdocumentreader/services/file_access_permission_service.dart';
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
  bool? _hasFileAccess;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refreshFileAccess();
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
        const SnackBar(content: Text('Unable to open Android file access settings.')),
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
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeController.instance,
      builder: (context, themeMode, _) {
        final textPrimary = AppTheme.textPrimaryOf(context);
        final generalItems = <_SettingsEntry>[
          _SettingsEntry(
            icon: Icons.settings_suggest_outlined,
            title: 'App Theme',
            subtitle: ThemeController.labelFor(themeMode),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const AppThemeScreen()),
            ),
          ),
      _SettingsEntry(
        icon: Icons.language,
        title: 'App Language',
        subtitle: 'English',
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const LanguageScreen(openedFromSettings: true),
          ),
        ),
      ),
      const _SettingsEntry(icon: Icons.star_border, title: 'Rate Us'),
      _SettingsEntry(
        icon: Icons.feedback_outlined,
        title: 'Feedback or Suggestions',
        onTap: () => _openFeedbackEmail(context),
      ),
    ];
    final otherItems = <_SettingsEntry>[
      _SettingsEntry(
        icon: Icons.explore_outlined,
        title: 'More Apps',
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const MoreAppsScreen()),
        ),
      ),
      const _SettingsEntry(
        icon: Icons.policy_outlined,
        title: 'Privacy and Policy',
      ),
      const _SettingsEntry(icon: Icons.share_outlined, title: 'Share App'),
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
                        onChanged: (value) => setState(() => _query = value),
                        textAlignVertical: TextAlignVertical.center,
                        style: TextStyle(color: textPrimary),
                        cursorColor: AppColors.selectedBlue,
                        decoration: const InputDecoration(
                          hintText: 'Search settings...',
                          hintStyle: TextStyle(color: AppColors.mainGrey),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                        ),
                      ),
                    )
                  else
                    Expanded(
                      child: Text(
                        'Settings',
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
                    tooltip: _isSearching ? 'Close search' : 'Search settings',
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
          if (visibleGeneral.isNotEmpty) ...[
            const Padding(
              padding: EdgeInsets.fromLTRB(14, 10, 14, 12),
              child: _SettingsSectionLabel('General'),
            ),
            for (final item in visibleGeneral) _SettingsItem.fromEntry(item),
          ],
          if (visibleOthers.isNotEmpty) ...[
            Padding(
              padding: EdgeInsets.fromLTRB(
                14,
                visibleGeneral.isEmpty ? 10 : 20,
                14,
                12,
              ),
              child: const _SettingsSectionLabel('Others'),
            ),
            for (final item in visibleOthers) _SettingsItem.fromEntry(item),
          ],
          if (query.isNotEmpty && visibleGeneral.isEmpty && visibleOthers.isEmpty)
            const Expanded(
              child: Center(
                child: Text(
                  'No matching settings',
                  style: TextStyle(color: AppColors.mainGrey),
                ),
              ),
            )
          else
            const Expanded(child: SizedBox()),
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
  final subject = Uri.encodeComponent(
    'Feedback or Suggestions - Master Document Reader',
  );

  final emailUri = Uri.parse(
    'mailto:neelsavsani7@gmail.com?subject=$subject',
  );

  try {
    final opened = await launchUrl(
      emailUri,
      mode: LaunchMode.externalApplication,
    );

    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No email app is available on this device.'),
        ),
      );
    }
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to open email application.'),
        ),
      );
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
        fontWeight: FontWeight.w500,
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
