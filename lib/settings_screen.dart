import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'app_theme.dart';
import 'more_apps_screen.dart';
import 'onboard/language_screen.dart';
import 'theme/app_colors.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
                  const Expanded(
                    child: Text(
                      'Settings',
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
          const Padding(
            padding: EdgeInsets.fromLTRB(14, 10, 14, 12),
            child: _SettingsSectionLabel('General'),
          ),
          _SettingsItem(
            icon: Icons.settings_suggest_outlined,
            title: 'App Theme',
            subtitle: 'System default',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const AppThemeScreen()),
            ),
          ),
          _SettingsItem(
            icon: Icons.language,
            title: 'App Language',
            subtitle: 'English',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const LanguageScreen(openedFromSettings: true),
              ),
            ),
          ),
          const _SettingsItem(icon: Icons.star_border, title: 'Rate Us'),
          _SettingsItem(
            icon: Icons.feedback_outlined,
            title: 'Feedback or Suggestions',
            onTap: () => _openFeedbackEmail(context),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(14, 20, 14, 12),
            child: _SettingsSectionLabel('Others'),
          ),
          _SettingsItem(
            icon: Icons.explore_outlined,
            title: 'More Apps',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const MoreAppsScreen(),
              ),
            ),
          ),
          const _SettingsItem(
            icon: Icons.policy_outlined,
            title: 'Privacy and Policy',
          ),
          const _SettingsItem(icon: Icons.share_outlined, title: 'Share App'),
          const Expanded(child: SizedBox()),
        ],
      ),
    );
  }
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
  const _SettingsItem({
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        height: subtitle == null ? 52 : 54,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              Icon(icon, color: Colors.white, size: 22),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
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
