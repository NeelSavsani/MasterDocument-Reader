import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'package:masterdocumentreader/services/ad_service.dart';
import 'package:masterdocumentreader/theme/app_theme.dart';

/// Displays a fixed standard 320x50 AdMob banner ad.
///
/// Renders nothing while loading, on unsupported platforms, or if an ad fails
/// to load so layout stays clean without empty gaps.
class AnchoredBannerAd extends StatefulWidget {
  const AnchoredBannerAd({super.key, this.adUnitId});

  /// Optional override; defaults to [AdService.bannerAdUnitId].
  final String? adUnitId;

  @override
  State<AnchoredBannerAd> createState() => _AnchoredBannerAdState();
}

class _AnchoredBannerAdState extends State<AnchoredBannerAd> {
  BannerAd? _bannerAd;
  bool _isLoaded = false;
  bool _hasAttemptedLoad = false;

  @override
  void initState() {
    super.initState();
    _loadAd();
  }

  Future<void> _loadAd() async {
    if (!AdService.isSupportedPlatform || _hasAttemptedLoad) return;
    _hasAttemptedLoad = true;

    await AdService.initialize();
    if (!mounted) return;

    final banner = BannerAd(
      adUnitId: widget.adUnitId ?? AdService.bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (!mounted || !identical(ad, _bannerAd)) {
            ad.dispose();
            return;
          }
          setState(() => _isLoaded = true);
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('Banner ad failed to load: $error');
          ad.dispose();
          if (!mounted) return;
          if (identical(ad, _bannerAd)) {
            setState(() {
              _bannerAd = null;
              _isLoaded = false;
            });
          }
        },
      ),
    );
    _bannerAd = banner;
    await banner.load();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    _bannerAd = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final banner = _bannerAd;
    if (!_isLoaded || banner == null) {
      return const SizedBox.shrink();
    }
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppTheme.cardOf(context),
        border: Border(top: BorderSide(color: AppTheme.dividerOf(context))),
      ),
      alignment: Alignment.center,
      child: SizedBox(
        width: AdSize.banner.width.toDouble(),
        height: AdSize.banner.height.toDouble(),
        child: AdWidget(ad: banner),
      ),
    );
  }
}

/// Wraps an optional [child] bottom bar with [AnchoredBannerAd] underneath
/// inside a single bottom [SafeArea] matching the global theme surface.
class BottomAdBar extends StatelessWidget {
  const BottomAdBar({super.key, this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final content = child;
    return ColoredBox(
      color: AppTheme.cardOf(context),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ?content,
            const AnchoredBannerAd(),
          ],
        ),
      ),
    );
  }
}