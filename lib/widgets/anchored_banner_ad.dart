import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'package:masterdocumentreader/services/ad_service.dart';
import 'package:masterdocumentreader/theme/app_theme.dart';

/// Displays a fixed standard 320x50 AdMob banner ad with a theme-aware shimmer
/// placeholder while loading so surrounding content never shifts position.
///
/// If an ad is already loaded and the user goes offline, the loaded ad stays
/// visible. If a new screen opens offline or loading times out/fails, the
/// shimmer stops and the slot collapses cleanly.
class AnchoredBannerAd extends StatefulWidget {
  const AnchoredBannerAd({super.key, this.adUnitId});

  /// Optional override; defaults to [AdService.bannerAdUnitId].
  final String? adUnitId;

  @override
  State<AnchoredBannerAd> createState() => _AnchoredBannerAdState();
}

class _AnchoredBannerAdState extends State<AnchoredBannerAd>
    with WidgetsBindingObserver {
  static const Duration _loadTimeout = Duration(seconds: 8);

  BannerAd? _bannerAd;
  Timer? _timeoutTimer;
  bool _isLoaded = false;
  bool _isLoading = false;
  bool _showPlaceholder = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadAd();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // If no ad is loaded yet when returning to the app, retry once in case
    // connectivity was turned back on. Already-loaded ads stay untouched.
    if (state == AppLifecycleState.resumed && !_isLoaded && !_isLoading) {
      _loadAd();
    }
  }

  Future<void> _loadAd() async {
    if (!AdService.isSupportedPlatform || _isLoaded || _isLoading) return;
    _isLoading = true;

    final hasInternet = await AdService.hasInternetConnection();
    if (!mounted || _isLoaded) {
      _isLoading = false;
      return;
    }
    if (!hasInternet) {
      setState(() {
        _isLoading = false;
        _showPlaceholder = false;
      });
      return;
    }

    setState(() => _showPlaceholder = true);

    await AdService.initialize();
    if (!mounted || _isLoaded) {
      _isLoading = false;
      return;
    }

    final banner = BannerAd(
      adUnitId: widget.adUnitId ?? AdService.bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          _timeoutTimer?.cancel();
          _timeoutTimer = null;
          if (!mounted || !identical(ad, _bannerAd)) {
            ad.dispose();
            return;
          }
          setState(() {
            _isLoaded = true;
            _isLoading = false;
            _showPlaceholder = false;
          });
        },
        onAdFailedToLoad: (ad, error) {
          _timeoutTimer?.cancel();
          _timeoutTimer = null;
          debugPrint('Banner ad failed to load: $error');
          ad.dispose();
          if (!mounted) return;
          if (identical(ad, _bannerAd)) {
            setState(() {
              _bannerAd = null;
              _isLoaded = false;
              _isLoading = false;
              _showPlaceholder = false;
            });
          }
        },
      ),
    );
    _bannerAd = banner;
    _timeoutTimer?.cancel();
    _timeoutTimer = Timer(_loadTimeout, () {
      if (!mounted || _isLoaded || !identical(banner, _bannerAd)) return;
      debugPrint('Banner ad load timed out; stopping shimmer.');
      banner.dispose();
      setState(() {
        _bannerAd = null;
        _isLoaded = false;
        _isLoading = false;
        _showPlaceholder = false;
      });
    });

    await banner.load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timeoutTimer?.cancel();
    _timeoutTimer = null;
    _bannerAd?.dispose();
    _bannerAd = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!AdService.isSupportedPlatform) {
      return const SizedBox.shrink();
    }
    final width = AdSize.banner.width.toDouble();
    final height = AdSize.banner.height.toDouble();
    final banner = _bannerAd;

    if (!_isLoaded && !_showPlaceholder) {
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
        width: width,
        height: height,
        child: (_isLoaded && banner != null)
            ? AdWidget(ad: banner)
            : _BannerAdPlaceholder(width: width, height: height),
      ),
    );
  }
}

/// Theme-aware 320x50 shimmer placeholder shown while an ad is actively loading.
class _BannerAdPlaceholder extends StatefulWidget {
  const _BannerAdPlaceholder({required this.width, required this.height});

  final double width;
  final double height;

  @override
  State<_BannerAdPlaceholder> createState() => _BannerAdPlaceholderState();
}

class _BannerAdPlaceholderState extends State<_BannerAdPlaceholder>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final baseColor = AppTheme.subtleFillOf(context);
    final highlightColor = AppTheme.textPrimaryOf(context).withValues(
      alpha: AppTheme.isDark(context) ? 0.16 : 0.10,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final progress = _controller.value * 2.4 - 1.2;
            return DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment(progress - 0.8, 0),
                  end: Alignment(progress + 0.8, 0),
                  colors: [baseColor, highlightColor, baseColor],
                  stops: const [0.0, 0.5, 1.0],
                ),
              ),
              child: SizedBox(width: widget.width, height: widget.height),
            );
          },
        ),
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
