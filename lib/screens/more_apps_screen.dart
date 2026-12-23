import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:masterdocumentreader/l10n/l10n_extension.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/theme/app_theme.dart';
import 'package:masterdocumentreader/widgets/anchored_banner_ad.dart';

class MoreAppsScreen extends StatelessWidget {
  const MoreAppsScreen({super.key});

  Future<void> _openSamvibhag() async {
    final uri = Uri.parse(
      'https://play.google.com/store/apps/details?id=com.neelsavsani.samvibhag&hl=en',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final textPrimary = AppTheme.textPrimaryOf(context);
    return Scaffold(
      backgroundColor: AppTheme.backgroundOf(context),
      bottomNavigationBar: const BottomAdBar(),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 2, 10, 8),
              child: SizedBox(
                height: 48,
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                      color: textPrimary,
                    ),
                    Expanded(
                      child: Text(
                        context.l10n.moreApps,
                        style: TextStyle(
                          color: textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 13),
            _MoreAppRow(
              name: 'SamVibhag',
              imagePath: 'assets/images/SamVibhag.png',
              onTap: _openSamvibhag,
            ),
            _MoreAppRow(
              name: 'HisaabMitra',
              imagePath: 'assets/images/HisaabMitra.png',
              onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Coming soon on PlayStore...'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MoreAppRow extends StatelessWidget {
  const _MoreAppRow({required this.name, required this.imagePath, this.onTap});

  final String name;
  final String imagePath;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                SizedBox(
                  width: 30,
                  height: 30,
                  child: ClipOval(
                    child: Image.asset(imagePath, fit: BoxFit.cover),
                  ),
                ),
                const SizedBox(width: 19),
                Expanded(
                  child: Text(
                    name,
                    style: TextStyle(
                      color: AppTheme.textPrimaryOf(context),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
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
      ),
    );
  }
}
