
import 'dart:async';

import 'package:flutter/material.dart';

import 'package:masterdocumentreader/screens/dashboard_screen.dart';
import 'package:masterdocumentreader/screens/onboarding/language_screen.dart';
import 'package:masterdocumentreader/screens/viewers/pdf_viewer_screen.dart';
import 'package:masterdocumentreader/services/onboarding_service.dart';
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

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();

    _logoScale = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutBack,
      ),
    );

    _logoRotation = Tween<double>(
      begin: 0.25,
      end: 0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
      ),
    );

    _logoOpacity = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeIn,
    );

    _textSize = Tween<double>(
      begin: 1,
      end: 34,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
      ),
    );

    _textOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(
        0.45,
        1,
        curve: Curves.easeIn,
      ),
    );

    Future<void>.delayed(const Duration(seconds: 2), () {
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
        nextScreen = const LanguageScreen();
      }

      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => nextScreen,
        ),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF171C25),
      body: Stack(
        children: [
          // Main dark gradient background
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF171C25),
                    Color(0xFF222B38),
                    Color(0xFF171C25),
                  ],
                  stops: [0.0, 0.5, 1.0],
                ),
              ),
            ),
          ),

          // Subtle radial glow behind the logo
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0, -0.05),
                    radius: 0.65,
                    colors: [
                      const Color(0xFF344B68).withValues(alpha: 0.24),
                      const Color(0xFF344B68).withValues(alpha: 0.08),
                      Colors.transparent,
                    ],
                    stops: const [0.0, 0.45, 1.0],
                  ),
                ),
              ),
            ),
          ),

          // Logo and application title
          SafeArea(
            child: Center(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Opacity(
                        opacity: _logoOpacity.value,
                        child: Transform.rotate(
                          angle: _logoRotation.value *
                              2 *
                              3.141592653589793,
                          child: Transform.scale(
                            scale: _logoScale.value,
                            child: Image.asset(
                              'assets/images/LogoMasterDocumentReader.png',
                              width: 140,
                              height: 140,
                              fit: BoxFit.contain,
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
                  );
                },
              ),
            ),
          ),

          // Bottom loading indicator
          const SafeArea(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: EdgeInsets.only(bottom: 24),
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
          ),
        ],
      ),
    );
  }
}
