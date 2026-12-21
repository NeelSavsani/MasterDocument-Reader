import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:masterdocumentreader/l10n/l10n_extension.dart';
import 'package:masterdocumentreader/screens/onboarding/language_screen.dart';
import 'package:masterdocumentreader/services/file_access_permission_service.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/theme/app_theme.dart';

class PermissionRequiredScreen extends StatefulWidget {
  const PermissionRequiredScreen({
    super.key,
    this.hasFileAccess,
    this.openFileAccessSettings,
    this.onPermissionGranted,
  });

  /// Optional override for checking broad storage access (defaults to
  /// [FileAccessPermissionService.hasFileAccess]).
  final Future<bool> Function()? hasFileAccess;

  /// Optional override for opening Android All files access settings (defaults
  /// to [FileAccessPermissionService.openFileAccessSettings]).
  final Future<void> Function()? openFileAccessSettings;

  /// Optional callback invoked once permission is verified as granted. When
  /// omitted, replaces the route with [LanguageScreen].
  final VoidCallback? onPermissionGranted;

  @override
  State<PermissionRequiredScreen> createState() =>
      _PermissionRequiredScreenState();
}

class _PermissionRequiredScreenState extends State<PermissionRequiredScreen>
    with WidgetsBindingObserver {
  static const _appName = 'Master Document Reader';
  bool _launchingSettings = false;
  bool _checkingPermission = false;
  bool _navigated = false;

  bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<bool> _checkAccess() =>
      (widget.hasFileAccess ?? FileAccessPermissionService.hasFileAccess)();

  Future<void> _openSettings() =>
      (widget.openFileAccessSettings ??
      FileAccessPermissionService.openFileAccessSettings)();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_syncPermissionAndContinueIfGranted());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_syncPermissionAndContinueIfGranted());
    }
  }

  Future<void> _syncPermissionAndContinueIfGranted() async {
    if (_checkingPermission || _navigated) return;
    if (!_isAndroid && widget.hasFileAccess == null) {
      await Future<void>.microtask(_completeFlow);
      return;
    }

    _checkingPermission = true;
    try {
      final granted = await _checkAccess();
      if (!mounted) return;
      if (granted) {
        _completeFlow();
        return;
      }
      if (_launchingSettings) {
        setState(() => _launchingSettings = false);
      }
    } catch (error) {
      debugPrint('Failed to check file access permission: $error');
      if (mounted && _launchingSettings) {
        setState(() => _launchingSettings = false);
      }
    } finally {
      _checkingPermission = false;
    }
  }

  Future<void> _allowAccess() async {
    if (_launchingSettings || _checkingPermission || _navigated) return;
    if (!_isAndroid && widget.hasFileAccess == null) {
      _completeFlow();
      return;
    }

    setState(() => _launchingSettings = true);
    try {
      final alreadyGranted = await _checkAccess();
      if (!mounted) return;
      if (alreadyGranted) {
        _completeFlow();
        return;
      }
      await _openSettings();
      if (!mounted || _navigated) return;
      // Re-check once after returning control in case the settings call
      // resolved synchronously or the runtime prompt returned immediately.
      final grantedAfter = await _checkAccess();
      if (!mounted) return;
      if (grantedAfter) {
        _completeFlow();
      } else {
        setState(() => _launchingSettings = false);
      }
    } catch (error) {
      debugPrint('Could not open Android file access settings: $error');
      if (!mounted) return;
      setState(() => _launchingSettings = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(context.l10n.couldNotOpenPermissionSettings)),
        );
    }
  }

  void _completeFlow() {
    if (!mounted || _navigated) return;
    _navigated = true;
    if (widget.onPermissionGranted != null) {
      widget.onPermissionGranted!();
      return;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const LanguageScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bg = AppTheme.backgroundOf(context);
    final textPrimary = AppTheme.textPrimaryOf(context);
    final permissionBody = context.l10n.permissionRequiredBody(_appName);
    final appNameIndex = permissionBody.indexOf(_appName);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.overlayStyleOf(context),
      child: Scaffold(
        backgroundColor: bg,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final maxHeight = constraints.maxHeight;
              final compactHeight = maxHeight < 520;
              final illustrationMinHeight = compactHeight ? 140.0 : 200.0;
              final illustrationMaxHeight = math.max(
                illustrationMinHeight,
                maxHeight * 0.65,
              );

              return CustomScrollView(
                slivers: [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        20,
                        compactHeight ? 12 : 20,
                        20,
                        compactHeight ? 16 : 24,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Center(
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                  vertical: compactHeight ? 8 : 16,
                                ),
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    minHeight: illustrationMinHeight,
                                    maxHeight: illustrationMaxHeight,
                                    maxWidth: math.max(
                                      0.0,
                                      math.min(
                                        420.0,
                                        constraints.maxWidth - 24,
                                      ),
                                    ),
                                  ),
                                  child: SizedBox.expand(
                                    child: Image.asset(
                                      'assets/images/permission_required.png',
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: compactHeight ? 14 : 20),
                          Text(
                            context.l10n.permissionRequiredTitle,
                            style: TextStyle(
                              color: textPrimary,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              height: 1.25,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text.rich(
                            TextSpan(
                              style: TextStyle(
                                color: textPrimary,
                                fontSize: 15.5,
                                height: 1.45,
                              ),
                              children: appNameIndex < 0
                                  ? [TextSpan(text: permissionBody)]
                                  : [
                                      TextSpan(
                                        text: permissionBody.substring(
                                          0,
                                          appNameIndex,
                                        ),
                                      ),
                                      const TextSpan(
                                        text: _appName,
                                        style: TextStyle(
                                          color: AppColors.excelHeader,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      TextSpan(
                                        text: permissionBody.substring(
                                          appNameIndex + _appName.length,
                                        ),
                                      ),
                                    ],
                            ),
                          ),
                          SizedBox(height: compactHeight ? 20 : 28),
                          SizedBox(
                            width: double.infinity,
                            height: 54,
                            child: FilledButton(
                              onPressed: _launchingSettings
                                  ? null
                                  : _allowAccess,
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.selectedBlue,
                                disabledBackgroundColor: AppColors.selectedBlue
                                    .withValues(alpha: 0.7),
                                foregroundColor: AppColors.textWhite,
                                disabledForegroundColor: AppColors.textWhite,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                textStyle: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              child: Text(context.l10n.allow),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
