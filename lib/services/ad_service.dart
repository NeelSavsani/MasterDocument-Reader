import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Centralized AdMob configuration and initialization.
///
/// Uses Google's official test ad unit IDs during development. Replace the
/// production constants below (and the App ID in AndroidManifest.xml /
/// Info.plist) before publishing a release build.
class AdService {
  AdService._();

  // Android AdMob IDs
  static const String _androidTestBannerAdUnitId =
      'ca-app-pub-3940256099942544/9214589741';
  static const String _androidProdBannerAdUnitId = _androidTestBannerAdUnitId;

  // iOS AdMob IDs
  static const String _iosTestBannerAdUnitId =
      'ca-app-pub-3940256099942544/2435281174';
  static const String _iosProdBannerAdUnitId = _iosTestBannerAdUnitId;

  /// Set to `false` when ready to serve real production ads in release builds.
  static const bool useTestAds = true;

  static Future<void>? _initialization;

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

  /// Initializes the Google Mobile Ads SDK once on supported mobile platforms.
  static Future<void> initialize() {
    if (!isSupportedPlatform) return Future<void>.value();
    return _initialization ??= _initializeSdk();
  }

  static Future<void> _initializeSdk() async {
    try {
      await MobileAds.instance.initialize();
    } catch (error) {
      debugPrint('Could not initialize Google Mobile Ads: $error');
    }
  }
}
