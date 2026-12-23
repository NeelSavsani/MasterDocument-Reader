import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Centralized AdMob configuration and initialization.
///
/// Serves Google's official test ad unit IDs in debug/profile builds and
/// production ad unit IDs in release builds.
class AdService {
  AdService._();

  // Android AdMob IDs
  static const String _androidTestBannerAdUnitId =
      'ca-app-pub-3940256099942544/6300978111';
  static const String _androidProdBannerAdUnitId =
      'ca-app-pub-7562230933785658/8175416487';
  static const String _androidTestInterstitialAdUnitId =
      'ca-app-pub-3940256099942544/1033173712';
  static const String _androidProdInterstitialAdUnitId =
      _androidTestInterstitialAdUnitId;
  static const String _androidTestNativeAdUnitId =
      'ca-app-pub-3940256099942544/2247696110';
  static const String _androidProdNativeAdUnitId = _androidTestNativeAdUnitId;

  // iOS AdMob IDs (replace prod IDs before publishing on iOS)
  static const String _iosTestBannerAdUnitId =
      'ca-app-pub-3940256099942544/2934735716';
  static const String _iosProdBannerAdUnitId = _iosTestBannerAdUnitId;
  static const String _iosTestInterstitialAdUnitId =
      'ca-app-pub-3940256099942544/4411468910';
  static const String _iosProdInterstitialAdUnitId =
      _iosTestInterstitialAdUnitId;
  static const String _iosTestNativeAdUnitId =
      'ca-app-pub-3940256099942544/3986624511';
  static const String _iosProdNativeAdUnitId = _iosTestNativeAdUnitId;

  /// Automatically uses test ads outside release builds to protect your
  /// AdMob account from invalid traffic during development.
  static bool get useTestAds => !kReleaseMode;

  static Future<void>? _initialization;
  static InterstitialAd? _interstitialAd;
  static bool _isLoadingInterstitial = false;
  static bool _isShowingInterstitial = false;

  static bool get isSupportedPlatform =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  static String get bannerAdUnitId {
    if (Platform.isIOS) {
      return useTestAds ? _iosTestBannerAdUnitId : _iosProdBannerAdUnitId;
    }
    return useTestAds
        ? _androidTestBannerAdUnitId
        : _androidProdBannerAdUnitId;
  }

  static String get interstitialAdUnitId {
    if (Platform.isIOS) {
      return useTestAds
          ? _iosTestInterstitialAdUnitId
          : _iosProdInterstitialAdUnitId;
    }
    return useTestAds
        ? _androidTestInterstitialAdUnitId
        : _androidProdInterstitialAdUnitId;
  }

  static String get nativeAdUnitId {
    if (Platform.isIOS) {
      return useTestAds ? _iosTestNativeAdUnitId : _iosProdNativeAdUnitId;
    }
    return useTestAds ? _androidTestNativeAdUnitId : _androidProdNativeAdUnitId;
  }

  /// Returns true when DNS lookup succeeds quickly, avoiding stuck ad shimmers offline.
  static Future<bool> hasInternetConnection() async {
    if (kIsWeb) return true;
    try {
      final result = await InternetAddress.lookup(
        'google.com',
      ).timeout(const Duration(seconds: 2));
      return result.isNotEmpty && result.first.rawAddress.isNotEmpty;
    } on SocketException {
      return false;
    } on TimeoutException {
      return false;
    } catch (_) {
      return false;
    }
  }

  /// Initializes the Google Mobile Ads SDK once on supported mobile platforms.
  static Future<void> initialize() {
    if (!isSupportedPlatform) return Future<void>.value();
    return _initialization ??= _initializeSdk();
  }

  static Future<void> _initializeSdk() async {
    try {
      await MobileAds.instance.initialize();
      preloadInterstitial();
    } catch (error) {
      debugPrint('Could not initialize Google Mobile Ads: $error');
    }
  }

  /// Silently downloads one interstitial ad in the background (never shows it).
  static void preloadInterstitial() {
    if (!isSupportedPlatform ||
        _interstitialAd != null ||
        _isLoadingInterstitial) {
      return;
    }
    _isLoadingInterstitial = true;
    unawaited(
      initialize().then((_) {
        if (_interstitialAd != null) {
          _isLoadingInterstitial = false;
          return;
        }
        InterstitialAd.load(
          adUnitId: interstitialAdUnitId,
          request: const AdRequest(),
          adLoadCallback: InterstitialAdLoadCallback(
            onAdLoaded: (ad) {
              _isLoadingInterstitial = false;
              _interstitialAd?.dispose();
              _interstitialAd = ad;
            },
            onAdFailedToLoad: (error) {
              _isLoadingInterstitial = false;
              debugPrint('Interstitial ad failed to load: $error');
            },
          ),
        );
      }),
    );
  }

  /// Shows a preloaded interstitial ad if ready and completes once dismissed.
  ///
  /// If no ad is ready (offline, still loading, or failed), returns immediately
  /// without blocking navigation and triggers a background preload for next time.
  static Future<void> showInterstitial() async {
    if (!isSupportedPlatform || _isShowingInterstitial) return;
    final ad = _interstitialAd;
    if (ad == null) {
      preloadInterstitial();
      return;
    }

    _interstitialAd = null;
    _isShowingInterstitial = true;
    final completer = Completer<void>();

    void finish() {
      if (!completer.isCompleted) {
        _isShowingInterstitial = false;
        preloadInterstitial();
        completer.complete();
      }
    }

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (dismissedAd) {
        dismissedAd.dispose();
        finish();
      },
      onAdFailedToShowFullScreenContent: (failedAd, error) {
        debugPrint('Interstitial ad failed to show: $error');
        failedAd.dispose();
        finish();
      },
    );

    try {
      await ad.show();
    } catch (error) {
      debugPrint('Could not show interstitial ad: $error');
      ad.dispose();
      finish();
    }

    await completer.future;
  }
}