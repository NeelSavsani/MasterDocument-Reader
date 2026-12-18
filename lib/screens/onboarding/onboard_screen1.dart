import 'package:flutter/material.dart';

import 'package:masterdocumentreader/l10n/l10n_extension.dart';
import 'package:masterdocumentreader/screens/dashboard_screen.dart';
import 'package:masterdocumentreader/screens/onboarding/onboard_screen2.dart';
import 'package:masterdocumentreader/screens/onboarding/onboard_screen3.dart';
import 'package:masterdocumentreader/services/onboarding_service.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/theme/app_theme.dart';

class OnBoardScreen1 extends StatefulWidget {
  const OnBoardScreen1({super.key, this.onStart});

  final VoidCallback? onStart;

  @override
  State<OnBoardScreen1> createState() => _OnBoardScreen1State();
}

class _OnBoardScreen1State extends State<OnBoardScreen1> {
  int _currentPage = 0;

  Future<void> _advance() async {
    if (_currentPage < 2) {
      setState(() => _currentPage++);
    } else {
      await OnboardingService.markCompleted();
      if (!mounted) return;
      if (widget.onStart != null) {
        widget.onStart!.call();
        return;
      }
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const DashboardScreen()),
      );
    }
  }

  Widget _artwork() {
    switch (_currentPage) {
      case 1:
        return const OnBoardScreen2(key: ValueKey(1));
      case 2:
        return const OnBoardScreen3(key: ValueKey(2));
      default:
        return Image.asset(
          'assets/images/OnBoard1.png',
          key: const ValueKey(0),
          fit: BoxFit.cover,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundOf(context),
      body: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            transitionBuilder: (child, animation) =>
                FadeTransition(opacity: animation, child: child),
            child: SizedBox.expand(
              key: ValueKey(_currentPage),
              child: _artwork(),
            ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 28),
                child: Row(
                  children: [
                    _PageIndicator(currentPage: _currentPage),
                    const Spacer(),
                    SizedBox(
                      width: 104,
                      height: 48,
                      child: FilledButton(
                        onPressed: _advance,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.selectedBlue,
                          foregroundColor: Colors.white,
                          shape: const StadiumBorder(),
                          textStyle: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        child: Text(
                          _currentPage == 2
                              ? context.l10n.start
                              : context.l10n.next,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PageIndicator extends StatelessWidget {
  const _PageIndicator({required this.currentPage});

  final int currentPage;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(3, (index) {
        final isActive = index == currentPage;
        return Padding(
          padding: EdgeInsets.only(right: index < 2 ? 6 : 0),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: isActive ? 20 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: isActive ? AppColors.selectedBlue : AppColors.mainGrey,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      }),
    );
  }
}
