import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'package:masterdocumentreader/l10n/l10n_extension.dart';
import 'package:masterdocumentreader/services/ad_service.dart';
import 'app_colors.dart';
import 'app_theme.dart';

Future<bool?> showExitDialog(BuildContext context) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => const _ExitDialog(),
  );
}

class _ExitDialog extends StatelessWidget {
  const _ExitDialog();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Dialog(
      backgroundColor: AppTheme.cardOf(context),
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Native Ad (replaces the exit icon)
            const _ExitNativeAd(),

            const SizedBox(height: 18),

            // Dialog Message
            Text(
              l10n.exitPrompt,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppTheme.textPrimaryOf(context),
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 22),

            // Action Buttons
            Row(
              children: [
                // No Button
                Expanded(
                  child: SizedBox(
                    height: 44,
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.textPrimaryOf(context),
                        side: const BorderSide(
                          color: AppColors.mainGrey,
                          width: 1,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      child: Text(
                        l10n.no,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 16),

                // Yes Button
                Expanded(
                  child: SizedBox(
                    height: 44,
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.selectedBlue,
                        foregroundColor: AppColors.textWhite,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      child: Text(
                        l10n.yes,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ExitNativeAd extends StatefulWidget {
  const _ExitNativeAd();

  @override
  State<_ExitNativeAd> createState() => _ExitNativeAdState();
}

class _ExitNativeAdState extends State<_ExitNativeAd> {
  static const Duration _loadTimeout = Duration(seconds: 8);
  static const double _adHeight = 320;

  NativeAd? _nativeAd;
  Timer? _timeoutTimer;
  bool _isLoaded = false;
  bool _showPlaceholder = false;
  bool _hasAttemptedLoad = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hasAttemptedLoad) {
      _hasAttemptedLoad = true;
      _loadAd();
    }
  }

  Future<void> _loadAd() async {
    if (!AdService.isSupportedPlatform) return;

    final hasInternet = await AdService.hasInternetConnection();
    if (!mounted) return;
    if (!hasInternet) {
      setState(() => _showPlaceholder = false);
      return;
    }

    setState(() => _showPlaceholder = true);

    await AdService.initialize();
    if (!mounted) return;

    final backgroundColor = AppTheme.backgroundOf(context);
    final primaryTextColor = AppTheme.textPrimaryOf(context);
    final mutedTextColor = AppTheme.textMutedOf(context);

    final ad = NativeAd(
      adUnitId: AdService.nativeAdUnitId,
      request: const AdRequest(),
      nativeTemplateStyle: NativeTemplateStyle(
        templateType: TemplateType.medium,
        mainBackgroundColor: backgroundColor,
        cornerRadius: 12,
        callToActionTextStyle: NativeTemplateTextStyle(
          textColor: AppColors.textWhite,
          backgroundColor: AppColors.selectedBlue,
          style: NativeTemplateFontStyle.bold,
          size: 15,
        ),
        primaryTextStyle: NativeTemplateTextStyle(
          textColor: primaryTextColor,
          backgroundColor: backgroundColor,
          style: NativeTemplateFontStyle.bold,
          size: 15,
        ),
        secondaryTextStyle: NativeTemplateTextStyle(
          textColor: mutedTextColor,
          backgroundColor: backgroundColor,
          style: NativeTemplateFontStyle.normal,
          size: 13,
        ),
        tertiaryTextStyle: NativeTemplateTextStyle(
          textColor: mutedTextColor,
          backgroundColor: backgroundColor,
          style: NativeTemplateFontStyle.normal,
          size: 12,
        ),
      ),
      listener: NativeAdListener(
        onAdLoaded: (loadedAd) {
          _timeoutTimer?.cancel();
          _timeoutTimer = null;
          if (!mounted || !identical(loadedAd, _nativeAd)) {
            loadedAd.dispose();
            return;
          }
          setState(() {
            _isLoaded = true;
            _showPlaceholder = false;
          });
        },
        onAdFailedToLoad: (failedAd, error) {
          _timeoutTimer?.cancel();
          _timeoutTimer = null;
          debugPrint('Exit native ad failed to load: $error');
          failedAd.dispose();
          if (!mounted) return;
          if (identical(failedAd, _nativeAd)) {
            setState(() {
              _nativeAd = null;
              _isLoaded = false;
              _showPlaceholder = false;
            });
          }
        },
      ),
    );

    _nativeAd = ad;
    _timeoutTimer?.cancel();
    _timeoutTimer = Timer(_loadTimeout, () {
      if (!mounted || _isLoaded || !identical(ad, _nativeAd)) return;
      debugPrint('Exit native ad load timed out; hiding placeholder.');
      ad.dispose();
      setState(() {
        _nativeAd = null;
        _isLoaded = false;
        _showPlaceholder = false;
      });
    });

    await ad.load();
  }

  @override
  void dispose() {
    _timeoutTimer?.cancel();
    _timeoutTimer = null;
    _nativeAd?.dispose();
    _nativeAd = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _nativeAd;
    if (!AdService.isSupportedPlatform || (!_isLoaded && !_showPlaceholder)) {
      return const SizedBox.shrink();
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: double.infinity,
        height: _adHeight,
        child: (_isLoaded && ad != null)
            ? AdWidget(ad: ad)
            : const _NativeAdShimmer(),
      ),
    );
  }
}

class _NativeAdShimmer extends StatefulWidget {
  const _NativeAdShimmer();

  @override
  State<_NativeAdShimmer> createState() => _NativeAdShimmerState();
}

class _NativeAdShimmerState extends State<_NativeAdShimmer>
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

    return AnimatedBuilder(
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
          child: const SizedBox.expand(),
        );
      },
    );
  }
}
