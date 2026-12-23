import 'dart:async';
import 'dart:io';
import 'utils/debug_route_observer.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import 'package:masterdocumentreader/l10n/app_localizations.dart';
import 'package:masterdocumentreader/l10n/l10n_extension.dart';
import 'package:masterdocumentreader/screens/onboarding/splash_screen.dart';
import 'package:masterdocumentreader/screens/viewers/pdf_viewer_screen.dart';
import 'package:masterdocumentreader/services/ad_service.dart';
import 'package:masterdocumentreader/services/document_scanner_service.dart';
import 'package:masterdocumentreader/services/locale_controller.dart';
import 'package:masterdocumentreader/services/onboarding_service.dart';
import 'package:masterdocumentreader/services/recent_files_service.dart';
import 'package:masterdocumentreader/services/recycle_bin_service.dart';
import 'package:masterdocumentreader/services/theme_controller.dart';
import 'package:masterdocumentreader/theme/app_theme.dart';

const _incomingPdfMethodChannel = MethodChannel(
  'master_document_reader/sharing',
);
const _incomingPdfEventChannel = EventChannel(
  'master_document_reader/incoming_pdf_events',
);
final _appNavigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(AppTheme.systemUiOverlayStyle);
  const sentryDsn = String.fromEnvironment('SENTRY_DSN');
  const sentryTracesSampleRate = String.fromEnvironment(
    'SENTRY_TRACES_SAMPLE_RATE',
    defaultValue: '0.1',
  );

  if (sentryDsn.isEmpty) {
    await _startApplication();
    return;
  }

  await SentryFlutter.init((options) {
    options.dsn = sentryDsn;
    options.sendDefaultPii = false;
    options.tracesSampleRate = (double.tryParse(sentryTracesSampleRate) ?? 0.1)
        .clamp(0.0, 1.0)
        .toDouble();
  }, appRunner: () => _startApplication());
}

Future<void> _startApplication() async {
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  DocumentScannerService.startWatchingForStorageChanges();
  unawaited(AdService.initialize());
  unawaited(
    RecycleBinService.purgeExpiredItems().catchError((Object error) {
      debugPrint('Could not purge expired recycle bin items: $error');
      return 0;
    }),
  );
  await ThemeController.instance.load();
  await LocaleController.instance.load();
  Map<String, String>? initialPdf;
  try {
    initialPdf = await _incomingPdfMethodChannel
        .invokeMapMethod<String, String>('getInitialPdf');
  } on PlatformException catch (error) {
    debugPrint('Could not read the incoming PDF: ${error.message}');
  } on MissingPluginException {
    // Keep normal app startup available on platforms without the Android bridge.
  }
  final hasCompletedOnboarding =
      await OnboardingService.hasCompletedOnboarding();
  runApp(
    MasterDocumentReaderApp(
      initialPdf: initialPdf,
      hasCompletedOnboarding: hasCompletedOnboarding,
    ),
  );
}

class MasterDocumentReaderApp extends StatefulWidget {
  const MasterDocumentReaderApp({
    super.key,
    this.initialPdf,
    required this.hasCompletedOnboarding,
  });

  final Map<String, String>? initialPdf;
  final bool hasCompletedOnboarding;

  @override
  State<MasterDocumentReaderApp> createState() =>
      _MasterDocumentReaderAppState();
}

class _MasterDocumentReaderAppState extends State<MasterDocumentReaderApp> {
  StreamSubscription<dynamic>? _incomingPdfSubscription;

  @override
  void initState() {
    super.initState();
    _incomingPdfSubscription = _incomingPdfEventChannel
        .receiveBroadcastStream()
        .listen(
          _openIncomingPdf,
          onError: (Object error) {
            debugPrint('Could not receive an incoming PDF: $error');
          },
        );
    if (widget.initialPdf != null) {
      _recordIncomingPdf(widget.initialPdf!);
    }
  }

  Future<void> _openIncomingPdf(dynamic event) async {
    if (event is! Map) return;
    final pdf = Map<String, String>.from(event);
    final path = pdf['path'];
    final name = pdf['name'];
    if (path == null || name == null) return;

    final file = File(path);
    if (!await file.exists()) return;
    final stat = await file.stat();
    await RecentFilesService.recordOpened(
      SupportedDocument(
        path: path,
        name: name,
        category: 'pdf',
        sizeBytes: stat.size,
        modified: stat.modified,
      ),
    );
    final navigator = _appNavigatorKey.currentState;
    if (navigator == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _openIncomingPdf(pdf);
      });
      return;
    }
    navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => PdfViewerScreen(filePath: path, fileName: name),
      ),
    );
  }

  void _recordIncomingPdf(Map<String, String> pdf) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _saveIncomingPdf(pdf);
    });
  }

  Future<void> _saveIncomingPdf(Map<String, String> pdf) async {
    final path = pdf['path'];
    final name = pdf['name'];
    if (path == null || name == null) return;
    final file = File(path);
    if (!await file.exists()) return;
    final stat = await file.stat();
    await RecentFilesService.recordOpened(
      SupportedDocument(
        path: path,
        name: name,
        category: 'pdf',
        sizeBytes: stat.size,
        modified: stat.modified,
      ),
    );
  }

  @override
  void dispose() {
    _incomingPdfSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final initialPdf = widget.initialPdf;
    return AnimatedBuilder(
      animation: Listenable.merge([
        ThemeController.instance,
        LocaleController.instance,
      ]),
      builder: (context, _) => MaterialApp(
        navigatorKey: _appNavigatorKey,
        navigatorObservers: [DebugRouteObserver()],
        onGenerateTitle: (context) => context.l10n.appName,
        debugShowCheckedModeBanner: false,
        locale: LocaleController.instance.effectiveUiLocale,
        supportedLocales: LocaleController.instance.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeController.instance.value,
        builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
          value: AppTheme.overlayStyleOf(context),
          child: child ?? const SizedBox.shrink(),
        ),
        home: SplashScreen(
          hasCompletedOnboarding: widget.hasCompletedOnboarding,
          initialPdf: initialPdf,
        ),
      ),
    );
  }
}
