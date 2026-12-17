import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:masterdocumentreader/screens/dashboard_screen.dart';
import 'package:masterdocumentreader/screens/onboarding/language_screen.dart';
import 'package:masterdocumentreader/screens/viewers/pdf_viewer_screen.dart';
import 'package:masterdocumentreader/services/file_access_permission_service.dart';
import 'package:masterdocumentreader/services/onboarding_service.dart';
import 'package:masterdocumentreader/screens/onboarding/permission_required_screen.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/theme/app_theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.hasCompletedOnboarding,
    this.initialPdf,
  });

  final bool hasCompletedOnboarding;
  final Map<String, String>? initialPdf;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoRotation;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _textSize;
  late final Animation<double> _textOpacity;

  @override
  void initState() {
    super.initState();
    if (!widget.hasCompletedOnboarding) {
      unawaited(OnboardingService.markStarted());
    }
    Future<void>.delayed(const Duration(seconds: 2), () async {
      if (!mounted) return;
      final initialPdf = widget.initialPdf;
      Widget nextScreen;
      if (initialPdf != null) {
        nextScreen = PdfViewerScreen(
          filePath: initialPdf['path']!,
          fileName: initialPdf['name']!,
        );
      } else if (widget.hasCompletedOnboarding) {
        nextScreen = const DashboardScreen();
      } else {
        final isAndroid =
            !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
        final hasAccess = !isAndroid ||
            await FileAccessPermissionService.hasFileAccess();
        if (!mounted) return;
        nextScreen = hasAccess
            ? const LanguageScreen()
            : const PermissionRequiredScreen();
      }
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => nextScreen),
      );
    });
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();
    _logoScale = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));
    _logoRotation = Tween<double>(
      begin: 0.25,
      end: 0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _logoOpacity = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _textSize = Tween<double>(
      begin: 1,
      end: 34,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _textOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.45, 1, curve: Curves.easeIn),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundOf(context),
      body: Stack(
        children: [
          Center(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Opacity(
                    opacity: _logoOpacity.value,
                    child: Transform.rotate(
                      angle: _logoRotation.value * 2 * 3.141592653589793,
                      child: Transform.scale(
                        scale: _logoScale.value,
                        child: Image.asset(
                          'assets/images/LogoMasterDocumentReader.png',
                          width: 140,
                          height: 140,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Opacity(
                    opacity: _textOpacity.value,
                    child: Text(
                      'Master\nDocument Reader',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppTheme.textPrimaryOf(context),
                        fontSize: _textSize.value,
                        fontWeight: FontWeight.bold,
                        height: 1.2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: EdgeInsets.only(bottom: 36),
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppColors.selectedBlue,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
