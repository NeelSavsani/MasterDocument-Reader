import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:masterdocumentreader/services/file_access_permission_service.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/screens/onboarding/language_screen.dart';

class PermissionRequiredScreen extends StatefulWidget {
  const PermissionRequiredScreen({super.key});

  @override
  State<PermissionRequiredScreen> createState() =>
      _PermissionRequiredScreenState();
}

class _PermissionRequiredScreenState extends State<PermissionRequiredScreen>
    with WidgetsBindingObserver {
  bool _openingSettings = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_continueIfPermissionIsAlreadyGranted());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _openingSettings) {
      unawaited(_continueIfPermissionIsGranted());
    }
  }

  Future<void> _continueIfPermissionIsAlreadyGranted() async {
    if (!_isAndroid) return;
    await _continueIfPermissionIsGranted();
  }

  Future<void> _continueIfPermissionIsGranted() async {
    final granted = await FileAccessPermissionService.hasFileAccess();
    if (!mounted || !granted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const LanguageScreen()),
    );
  }

  Future<void> _allowAccess() async {
    if (!_isAndroid) {
      _openLanguageSelection();
      return;
    }

    setState(() => _openingSettings = true);
    try {
      await FileAccessPermissionService.openFileAccessSettings();
    } catch (error) {
      if (!mounted) return;
      setState(() => _openingSettings = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not open Android permission settings'),
        ),
      );
    }
  }

  void _openLanguageSelection() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const LanguageScreen()),
    );
  }

  bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.mainBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 6,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 340),
                    child: const _PermissionIllustration(),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Permission Required',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 20),
              const Text.rich(
                TextSpan(
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    height: 1.25,
                  ),
                  children: [
                    TextSpan(
                      text:
                          'To read and edit documents on your device,\n'
                          'please allow ',
                    ),
                    TextSpan(
                      text: 'Master Document Reader',
                      style: TextStyle(color: AppColors.bookmarkHeader, fontWeight: FontWeight.bold),
                    ),
                    TextSpan(text: ' to access\nall your files'),
                  ],
                ),
              ),
              const SizedBox(height: 50),
              SizedBox(
                width: double.infinity,
                height: 58,
                child: FilledButton(
                  onPressed: _openingSettings ? null : _allowAccess,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.selectedBlue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: Text(
                    _openingSettings ? 'Waiting for access…' : 'Allow',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PermissionIllustration extends StatelessWidget {
  const _PermissionIllustration();

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 274,
          height: 326,
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 20),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFDFE2E8), width: 2),
            borderRadius: BorderRadius.circular(34),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(25),
            child: Column(
              children: [
                Container(
                  height: 56,
                  color: AppColors.cardBackground,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.arrow_back_ios_new,
                        color: Colors.white,
                        size: 17,
                      ),
                      SizedBox(width: 15),
                      Text(
                        'All file access',
                        style: TextStyle(color: Colors.white, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Container(
                    width: double.infinity,
                    color: AppColors.mainBackground,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Wrap(
                          spacing: 3,
                          runSpacing: 3,
                          children: [
                            for (final icon in const [
                              'pdf.png',
                              'ppt.png',
                              'word.png',
                              'excel.png',
                            ])
                              Image.asset(
                                'assets/images/icons/$icon',
                                width: 31,
                                height: 31,
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Master Document\nReader',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.mainGrey,
                            fontSize: 12,
                            height: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: 176,
          child: Container(
            height: 70,
            padding: const EdgeInsets.symmetric(horizontal: 22),
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              border: Border.all(color: AppColors.selectedBlue),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Allow access to all files',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Container(
                  width: 36,
                  height: 21,
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: AppColors.mainGrey,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  alignment: Alignment.centerLeft,
                  child: const CircleAvatar(
                    radius: 7,
                    backgroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
