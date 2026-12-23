import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:masterdocumentreader/l10n/l10n_extension.dart';
import 'package:masterdocumentreader/screens/image_tools/image_edit_screen.dart';
import 'package:masterdocumentreader/screens/image_tools/pdf_success_screen.dart';
import 'package:masterdocumentreader/services/image_gallery_service.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/theme/app_theme.dart';
import 'package:masterdocumentreader/widgets/discard_changes_guard.dart';
import 'package:path_provider/path_provider.dart';
import 'package:masterdocumentreader/services/ad_service.dart';
import 'package:masterdocumentreader/widgets/anchored_banner_ad.dart';

/// Full-screen camera preview used by the Scan to PDF tool.
/// Captured pages continue through the existing image-to-PDF editor workflow.
class ScanToPdfCameraScreen extends StatefulWidget {
  const ScanToPdfCameraScreen({
    super.key,
    this.returnCapturedImagesToCaller = false,
  });

  /// When true, confirm returns captured files to the calling image workflow
  /// instead of starting the Scan to PDF editor/export flow.
  final bool returnCapturedImagesToCaller;

  @override
  State<ScanToPdfCameraScreen> createState() => _ScanToPdfCameraScreenState();
}

class _ScanToPdfCameraScreenState extends State<ScanToPdfCameraScreen>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  static const MethodChannel _soundChannel = MethodChannel(
    'master_document_reader/sharing',
  );

  CameraController? _controller;
  CameraDescription? _activeCamera;
  CameraLensDirection _preferredLensDirection = CameraLensDirection.back;
  List<CameraDescription>? _availableCameraDescriptions;
  Future<void> _cameraQueue = Future<void>.value();
  Future<void> _shutterSoundQueue = Future<void>.value();
  Future<void> _focusQueue = Future<void>.value();
  late final AnimationController _focusAnimationController;
  late final Animation<double> _focusOpacity;
  late final Animation<double> _focusScale;
  Timer? _focusHideTimer;
  Offset? _focusIndicatorPosition;
  bool? _focusSucceeded;
  int _focusRequestId = 0;
  bool _isForeground = true;
  bool _isInitializing = false;
  bool _isSwitchingCamera = false;
  bool _flashAvailable = false;
  bool _flashEnabled = false;
  bool _showGrid = false;
  bool _isCapturing = false;
  bool _isConfirming = false;
  bool _isClosing = false;
  bool _shutterPressed = false;
  String? _cameraError;
  final List<GalleryImage> _capturedImages = <GalleryImage>[];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _focusAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
    );
    _focusOpacity = CurvedAnimation(
      parent: _focusAnimationController,
      curve: Curves.easeOut,
    );
    _focusScale = Tween<double>(begin: 1.22, end: 1).animate(
      CurvedAnimation(
        parent: _focusAnimationController,
        curve: Curves.easeOutCubic,
      ),
    );
    unawaited(
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky),
    );
    _queueCameraOperation(_initializeCamera);
  }

  void _queueCameraOperation(Future<void> Function() operation) {
    _cameraQueue = _cameraQueue.then((_) => operation()).catchError((
      Object error,
    ) {
      debugPrint('Camera lifecycle operation failed: $error');
    });
  }

  Future<void> _initializeCamera({CameraDescription? requestedCamera}) async {
    if (!mounted || !_isForeground || _controller != null || _isInitializing) {
      return;
    }
    _isInitializing = true;
    if (mounted) {
      setState(() => _cameraError = null);
    }

    CameraController? candidate;
    try {
      final cameras = _availableCameraDescriptions ??= await availableCameras();
      if (cameras.isEmpty) {
        throw CameraException('NoCamera', null);
      }
      final camera =
          requestedCamera ??
          cameras.firstWhere(
            (item) => item.lensDirection == _preferredLensDirection,
            orElse: () => cameras.first,
          );
      candidate = CameraController(
        camera,
        ResolutionPreset.high,
        enableAudio: false,
      );
      await candidate.initialize();
      var flashAvailable = true;
      try {
        await candidate.setFlashMode(FlashMode.off);
      } on CameraException catch (error) {
        flashAvailable = false;
        debugPrint('Flash is unavailable on this camera: $error');
      }

      if (!mounted || !_isForeground) {
        await candidate.dispose();
        return;
      }
      _controller = candidate;
      _activeCamera = camera;
      _preferredLensDirection = camera.lensDirection;
      _flashAvailable = flashAvailable;
      _flashEnabled = false;
      candidate = null;
      setState(() {});
    } on CameraException catch (error) {
      if (mounted && _isForeground) {
        setState(() => _cameraError = _cameraErrorMessage(error));
      }
    } catch (error) {
      if (mounted && _isForeground) {
        setState(() => _cameraError = context.l10n.couldNotOpenCamera);
      }
      debugPrint('Could not initialize scan camera: $error');
    } finally {
      try {
        await candidate?.dispose();
      } catch (error) {
        debugPrint('Could not dispose temporary camera: $error');
      }
      _isInitializing = false;
    }
  }

  String _cameraErrorMessage(CameraException error) {
    if (error.code == 'CameraAccessDenied' ||
        error.code == 'CameraAccessDeniedWithoutPrompt') {
      return context.l10n.cameraAccessNeeded;
    }
    if (error.code == 'NoCamera') return context.l10n.noCameraAvailable;
    debugPrint('Could not initialize scan camera: $error');
    return context.l10n.couldNotOpenCamera;
  }

  Future<void> _disposeCamera() async {
    await _focusQueue;
    final controller = _controller;
    _controller = null;
    _flashEnabled = false;
    _flashAvailable = false;
    if (mounted) setState(() {});
    await controller?.dispose();
  }

  void _switchCamera() {
    if (_isSwitchingCamera ||
        _isCapturing ||
        _isConfirming ||
        _controller == null ||
        !_isForeground) {
      return;
    }
    setState(() => _isSwitchingCamera = true);
    ++_focusRequestId;
    _focusHideTimer?.cancel();
    _focusIndicatorPosition = null;
    _focusSucceeded = null;

    _queueCameraOperation(() async {
      final previousCamera = _activeCamera;
      try {
        await _focusQueue;
        final cameras = _availableCameraDescriptions ??=
            await availableCameras();
        final targetDirection =
            previousCamera?.lensDirection == CameraLensDirection.front
            ? CameraLensDirection.back
            : CameraLensDirection.front;
        final targetCamera = cameras.cast<CameraDescription?>().firstWhere(
          (camera) => camera?.lensDirection == targetDirection,
          orElse: () => null,
        );
        if (targetCamera == null) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(context.l10n.otherCameraUnavailable)),
            );
          }
          return;
        }

        await _disposeCamera();
        _preferredLensDirection = targetCamera.lensDirection;
        await _initializeCamera(requestedCamera: targetCamera);
        if (!mounted) return;
        if (_controller == null) {
          final switchError = _cameraError ?? context.l10n.couldNotSwitchCamera;
          if (previousCamera != null && mounted && _isForeground) {
            _preferredLensDirection = previousCamera.lensDirection;
            await _initializeCamera(requestedCamera: previousCamera);
          }
          if (mounted) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(switchError)));
          }
        }
      } catch (error) {
        debugPrint('Could not switch scan camera: $error');
        if (_controller == null &&
            previousCamera != null &&
            mounted &&
            _isForeground) {
          _preferredLensDirection = previousCamera.lensDirection;
          await _initializeCamera(requestedCamera: previousCamera);
        }
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.l10n.couldNotSwitchCamera)),
          );
        }
      } finally {
        if (mounted) setState(() => _isSwitchingCamera = false);
      }
    });
  }

  Future<void> _stopCameraSafely() async {
    _isForeground = false;
    _cameraQueue = _cameraQueue.then((_) => _disposeCamera()).catchError((
      Object error,
    ) {
      debugPrint('Could not stop scan camera: $error');
    });
    await _cameraQueue;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _isForeground = true;
      _queueCameraOperation(_initializeCamera);
    } else {
      _isForeground = false;
      _queueCameraOperation(_disposeCamera);
    }
  }

  Future<void> _toggleFlash() async {
    final controller = _controller;
    if (controller == null ||
        !controller.value.isInitialized ||
        !_flashAvailable ||
        _isSwitchingCamera) {
      return;
    }
    final enable = !_flashEnabled;
    try {
      await controller.setFlashMode(enable ? FlashMode.torch : FlashMode.off);
      if (mounted) setState(() => _flashEnabled = enable);
    } on CameraException catch (error) {
      if (!mounted) return;
      debugPrint('Could not change camera flash: $error');
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.flashUnavailable)));
    }
  }

  void _onPreviewTap(TapDownDetails details, Size previewSize) {
    final controller = _controller;
    if (controller == null ||
        _isSwitchingCamera ||
        !controller.value.isInitialized ||
        previewSize.isEmpty) {
      return;
    }

    final localPosition = details.localPosition;
    if (localPosition.dx < 0 ||
        localPosition.dy < 0 ||
        localPosition.dx > previewSize.width ||
        localPosition.dy > previewSize.height) {
      return;
    }

    final requestId = ++_focusRequestId;
    _focusHideTimer?.cancel();
    final normalizedPoint = _previewPointToCameraPoint(
      localPosition,
      previewSize,
      controller,
    );
    setState(() {
      _focusIndicatorPosition = _indicatorCenter(localPosition, previewSize);
      _focusSucceeded = null;
    });
    _focusAnimationController.forward(from: 0);

    _focusQueue = _focusQueue
        .then((_) => _focusAtPoint(controller, normalizedPoint, requestId))
        .catchError((Object error) {
          debugPrint('Camera focus request failed: $error');
        });
  }

  Offset _indicatorCenter(Offset tappedPoint, Size previewSize) {
    const radius = 40.0;
    double keepWithin(double value, double extent) {
      if (extent <= radius * 2) return extent / 2;
      return value.clamp(radius, extent - radius).toDouble();
    }

    return Offset(
      keepWithin(tappedPoint.dx, previewSize.width),
      keepWithin(tappedPoint.dy, previewSize.height),
    );
  }

  Offset _previewPointToCameraPoint(
    Offset localPosition,
    Size previewSize,
    CameraController controller,
  ) {
    final cameraAspect = controller.value.aspectRatio;
    final orientation =
        controller.value.previewPauseOrientation ??
        controller.value.lockedCaptureOrientation ??
        controller.value.deviceOrientation;
    final isLandscape =
        orientation == DeviceOrientation.landscapeLeft ||
        orientation == DeviceOrientation.landscapeRight;
    final uprightPreviewAspect = isLandscape ? cameraAspect : 1 / cameraAspect;
    final viewportAspect = previewSize.width / previewSize.height;

    // CameraPreview is scaled to cover its box. Undo the centered crop so that
    // focus and exposure points target the corresponding camera-image pixels.
    double x = localPosition.dx / previewSize.width;
    double y = localPosition.dy / previewSize.height;
    if (uprightPreviewAspect > viewportAspect) {
      final renderedWidth = previewSize.height * uprightPreviewAspect;
      final horizontalCrop = (renderedWidth - previewSize.width) / 2;
      x = (localPosition.dx + horizontalCrop) / renderedWidth;
    } else if (uprightPreviewAspect < viewportAspect) {
      final renderedHeight = previewSize.width / uprightPreviewAspect;
      final verticalCrop = (renderedHeight - previewSize.height) / 2;
      y = (localPosition.dy + verticalCrop) / renderedHeight;
    }

    return Offset(x.clamp(0, 1).toDouble(), y.clamp(0, 1).toDouble());
  }

  Future<void> _focusAtPoint(
    CameraController controller,
    Offset normalizedPoint,
    int requestId,
  ) async {
    var succeeded = false;
    try {
      if (!mounted ||
          requestId != _focusRequestId ||
          !controller.value.isInitialized) {
        return;
      }

      if (controller.value.focusPointSupported) {
        if (controller.value.focusMode != FocusMode.auto) {
          await controller.setFocusMode(FocusMode.auto);
        }
        if (requestId != _focusRequestId) return;
        await controller.setFocusPoint(normalizedPoint);
        succeeded = true;
      }

      if (controller.value.exposurePointSupported &&
          requestId == _focusRequestId) {
        try {
          if (controller.value.exposureMode != ExposureMode.auto) {
            await controller.setExposureMode(ExposureMode.auto);
          }
          if (requestId == _focusRequestId) {
            await controller.setExposurePoint(normalizedPoint);
          }
        } on CameraException catch (error) {
          debugPrint('Camera exposure-point adjustment unavailable: $error');
        }
      }
    } on CameraException catch (error) {
      debugPrint('Camera autofocus unavailable: $error');
    } catch (error) {
      debugPrint('Could not autofocus at tapped position: $error');
    }

    if (!mounted || requestId != _focusRequestId) return;
    setState(() => _focusSucceeded = succeeded);
    _focusHideTimer = Timer(const Duration(milliseconds: 950), () {
      if (mounted && requestId == _focusRequestId) {
        _focusAnimationController.reverse();
      }
    });
  }

  Widget _buildFocusIndicator() {
    final position = _focusIndicatorPosition;
    if (position == null) return const SizedBox.shrink();
    final color = _focusSucceeded == true
        ? const Color(0xFF35D07F)
        : const Color(0xFFFFD54F);

    return Positioned(
      left: position.dx - 40,
      top: position.dy - 40,
      width: 80,
      height: 80,
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _focusAnimationController,
          builder: (context, child) => Opacity(
            opacity: _focusOpacity.value,
            child: Transform.scale(scale: _focusScale.value, child: child),
          ),
          child: CustomPaint(painter: _FocusIndicatorPainter(color: color)),
        ),
      ),
    );
  }

  Future<void> _captureImage() async {
    if (_isCapturing || _isConfirming || _isSwitchingCamera) return;
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;

    setState(() => _isCapturing = true);
    String? savedPath;
    String? cameraTempPath;
    try {
      final capture = await controller.takePicture();
      cameraTempPath = capture.path;
      final cacheDirectory = await getTemporaryDirectory();
      final sessionDirectory = Directory(
        '${cacheDirectory.path}${Platform.pathSeparator}master_document_reader${Platform.pathSeparator}scan_to_pdf',
      );
      await sessionDirectory.create(recursive: true);

      final captureNumber = _capturedImages.length + 1;
      final uniqueName =
          'scan_${DateTime.now().microsecondsSinceEpoch}_$captureNumber.jpg';
      final destination = File(
        '${sessionDirectory.path}${Platform.pathSeparator}$uniqueName',
      );
      await File(capture.path).copy(destination.path);
      savedPath = destination.path;

      final image = GalleryImage(
        id: 'scan_${DateTime.now().microsecondsSinceEpoch}_$captureNumber',
        path: destination.path,
        name: uniqueName,
      );
      if (!mounted) {
        await _deleteFile(destination.path);
        return;
      }
      setState(() => _capturedImages.add(image));
      _queueShutterSound();
    } catch (error) {
      if (savedPath != null) await _deleteFile(savedPath);
      debugPrint('Could not capture scan page: $error');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.couldNotCaptureImage)),
        );
      }
    } finally {
      if (cameraTempPath != null) await _deleteFile(cameraTempPath);
      if (mounted) {
        setState(() {
          _isCapturing = false;
          _shutterPressed = false;
        });
      }
    }
  }

  void _queueShutterSound() {
    _shutterSoundQueue = _shutterSoundQueue
        .then((_) async {
          await _playShutterSound();
          await Future<void>.delayed(const Duration(milliseconds: 250));
        })
        .catchError((Object error) {
          debugPrint('Could not queue camera shutter sound: $error');
        });
  }

  Future<void> _playShutterSound() async {
    try {
      await _soundChannel.invokeMethod<void>('playCameraShutterSound');
    } on PlatformException catch (error) {
      debugPrint('Native camera shutter sound failed: ${error.message}');
      try {
        await SystemSound.play(SystemSoundType.click);
      } catch (fallbackError) {
        debugPrint('Camera shutter sound fallback failed: $fallbackError');
      }
    } on MissingPluginException {
      try {
        await SystemSound.play(SystemSoundType.click);
      } catch (error) {
        debugPrint('Camera shutter sound fallback failed: $error');
      }
    }
  }

  Future<void> _confirmCapturedImages() async {
    if (_isConfirming || _isCapturing) return;
    if (_capturedImages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.captureAtLeastOneImage)),
      );
      return;
    }

    setState(() => _isConfirming = true);
    await _stopCameraSafely();
    if (!mounted) return;

    final pagesInCaptureOrder = List<GalleryImage>.unmodifiable(
      _capturedImages,
    );
    if (widget.returnCapturedImagesToCaller) {
      // Ownership of these app-managed temporary files transfers to the
      // caller. The Image-to-PDF flow removes them after export or when closed.
      _capturedImages.clear();
      if (mounted) Navigator.of(context).pop(pagesInCaptureOrder);
      return;
    }

    final scannedPagesLabel = context.l10n.scannedPages;
    String? pdfPath;
    try {
      pdfPath = await Navigator.of(context).push<String>(
        MaterialPageRoute<String>(
          builder: (_) => ImageEditScreen(
            images: pagesInCaptureOrder,
            albumName: scannedPagesLabel,
            onImageRemoved: (_) {},
            onImageAdded: (_) {},
          ),
        ),
      );
    } catch (error) {
      debugPrint('Could not open captured pages workflow: $error');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.couldNotContinueWithImages)),
        );
      }
    }

    await _deleteCapturedImages();
    if (!mounted) return;
    if (pdfPath != null) {
      final fileName = pdfPath.split(Platform.pathSeparator).last;
      await AdService.showInterstitial();
      if (!mounted) return;
      await Navigator.of(context).pushAndRemoveUntil<void>(
        MaterialPageRoute<void>(
          builder: (_) =>
              PdfSuccessScreen(filePath: pdfPath!, fileName: fileName),
        ),
        (route) => route.isFirst,
      );
    } else {
      Navigator.of(context).pop();
    }
  }

  Future<void> _closeCamera() async {
    if (_isCapturing || _isConfirming) return;
    if (_capturedImages.isNotEmpty) {
      final discard = await showDiscardChangesDialog(context);
      if (!discard || !mounted) return;
    }
    setState(() => _isClosing = true);
    await _stopCameraSafely();
    await _deleteCapturedImages();
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _deleteCapturedImages() async {
    final images = List<GalleryImage>.of(_capturedImages);
    _capturedImages.clear();
    for (final image in images) {
      await _deleteFile(image.path);
    }
  }

  Future<void> _deleteFile(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) await file.delete();
    } catch (error) {
      debugPrint('Could not remove temporary scan image: $error');
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _focusHideTimer?.cancel();
    _focusAnimationController.dispose();
    final controller = _controller;
    _controller = null;
    if (controller != null) unawaited(controller.dispose());
    if (_capturedImages.isNotEmpty) unawaited(_deleteCapturedImages());
    unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DiscardChangesGuard(
      hasChanges: _capturedImages.isNotEmpty,
      isBusy: _isCapturing || _isConfirming || _isClosing,
      child: Scaffold(
        backgroundColor: AppTheme.backgroundOf(context),
        bottomNavigationBar: const BottomAdBar(),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Positioned.fill(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final previewSize = Size(
                            constraints.maxWidth,
                            constraints.maxHeight,
                          );
                          return GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTapDown: (details) =>
                                _onPreviewTap(details, previewSize),
                            child: _buildPreview(),
                          );
                        },
                      ),
                    ),
                    if (_showGrid)
                      const Positioned.fill(
                        child: IgnorePointer(
                          child: CustomPaint(painter: _CameraGridPainter()),
                        ),
                      ),
                    if (_focusIndicatorPosition != null) _buildFocusIndicator(),
                    Positioned(
                      left: 20,
                      top: 20,
                      child: _CameraControlButton(
                        icon: Icons.close,
                        tooltip: context.l10n.closeCamera,
                        onPressed: _closeCamera,
                      ),
                    ),
                    Positioned(
                      top: 20,
                      right: 20,
                      child: Column(
                        children: [
                          _CameraControlButton(
                            icon: _flashEnabled
                                ? Icons.flash_on
                                : Icons.flash_off,
                            tooltip: _flashEnabled
                                ? context.l10n.turnFlashOff
                                : context.l10n.turnFlashOn,
                            onPressed:
                                !_flashAvailable ||
                                    _isCapturing ||
                                    _isSwitchingCamera
                                ? null
                                : _toggleFlash,
                          ),
                          const SizedBox(height: 10),
                          _CameraControlButton(
                            icon: Icons.grid_3x3,
                            tooltip: _showGrid
                                ? context.l10n.hideGrid
                                : context.l10n.showGrid,
                            onPressed: _isCapturing || _isSwitchingCamera
                                ? null
                                : () => setState(() => _showGrid = !_showGrid),
                          ),
                          const SizedBox(height: 10),
                          _CameraControlButton(
                            icon: Icons.flip_camera_android,
                            tooltip: context.l10n.switchCamera,
                            onPressed: _isSwitchingCamera || _isCapturing
                                ? null
                                : _switchCamera,
                          ),
                        ],
                      ),
                    ),
                    if (_isSwitchingCamera)
                      Positioned.fill(
                        child: ColoredBox(
                          color: Colors.black38,
                          child: Center(
                            child: Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                color: AppTheme.cardOf(context),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              alignment: Alignment.center,
                              child: const SizedBox(
                                width: 32,
                                height: 32,
                                child: CircularProgressIndicator(
                                  strokeWidth: 3,
                                  color: AppColors.selectedBlue,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              _buildCapturePanel(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCapturePanel() {
    if (_cameraError != null) {
      return Container(
        height: 156,
        width: double.infinity,
        color: AppTheme.cardOf(context),
        alignment: Alignment.center,
        child: _CameraErrorMessage(
          message: _cameraError!,
          onRetry: () => _queueCameraOperation(_initializeCamera),
        ),
      );
    }
    return Container(
      height: 156,
      width: double.infinity,
      color: AppTheme.cardOf(context),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(left: 20, child: _buildCapturedThumbnail()),
          Positioned(
            right: 20,
            child: _ConfirmCaptureButton(
              enabled: !_isConfirming,
              loading: _isConfirming,
              onPressed: _confirmCapturedImages,
            ),
          ),
          _ShutterButton(
            capturing: _isCapturing,
            pressed: _shutterPressed,
            onPressed:
                _controller != null && !_isConfirming && !_isSwitchingCamera
                ? _captureImage
                : null,
            onPressChanged: (pressed) {
              if (!_isCapturing && mounted) {
                setState(() => _shutterPressed = pressed);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCapturedThumbnail() {
    final latest = _capturedImages.isEmpty ? null : _capturedImages.last;
    return SizedBox(
      width: 62,
      height: 62,
      child: latest == null
          ? DecoratedBox(
              decoration: BoxDecoration(
                color: AppTheme.backgroundOf(context),
                borderRadius: BorderRadius.circular(9),
                border: Border.all(color: AppTheme.borderOf(context)),
              ),
              child: Icon(
                Icons.photo_outlined,
                color: AppTheme.textMutedOf(context),
              ),
            )
          : ClipRRect(
              borderRadius: BorderRadius.circular(9),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.file(
                    File(latest.path),
                    key: ValueKey(latest.path),
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const ColoredBox(
                      color: AppColors.mainBackground,
                      child: Icon(
                        Icons.broken_image_outlined,
                        color: Colors.white54,
                      ),
                    ),
                  ),
                  Positioned(
                    right: 3,
                    bottom: 3,
                    child: Container(
                      constraints: const BoxConstraints(
                        minWidth: 22,
                        minHeight: 22,
                      ),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: const BoxDecoration(
                        color: AppColors.selectedBlue,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${_capturedImages.length}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildPreview() {
    final controller = _controller;
    if (controller != null && controller.value.isInitialized) {
      return CameraPreview(controller);
    }
    if (_cameraError != null) {
      return ColoredBox(color: AppTheme.backgroundOf(context));
    }
    return ColoredBox(
      color: AppTheme.backgroundOf(context),
      child: Center(
        child: CircularProgressIndicator(color: AppColors.selectedBlue),
      ),
    );
  }
}

class _CameraControlButton extends StatelessWidget {
  const _CameraControlButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.mainGrey.withValues(alpha: 0.88),
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(6),
        child: SizedBox(
          width: 32,
          height: 32,
          child: Tooltip(
            message: tooltip,
            child: Icon(
              icon,
              color: onPressed == null ? Colors.white54 : Colors.white,
              size: 22,
            ),
          ),
        ),
      ),
    );
  }
}

class _ShutterButton extends StatelessWidget {
  const _ShutterButton({
    required this.capturing,
    required this.pressed,
    required this.onPressed,
    required this.onPressChanged,
  });

  final bool capturing;
  final bool pressed;
  final VoidCallback? onPressed;
  final ValueChanged<bool> onPressChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: context.l10n.capturePage,
      child: GestureDetector(
        onTap: capturing ? null : onPressed,
        onTapDown: onPressed == null ? null : (_) => onPressChanged(true),
        onTapUp: onPressed == null ? null : (_) => onPressChanged(false),
        onTapCancel: onPressed == null ? null : () => onPressChanged(false),
        child: AnimatedScale(
          scale: pressed ? 0.93 : 1,
          duration: const Duration(milliseconds: 90),
          child: Container(
            width: 80,
            height: 80,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.55),
                width: 2,
              ),
            ),
            child: DecoratedBox(
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: capturing
                  ? const Center(
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.selectedBlue,
                        ),
                      ),
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}

class _ConfirmCaptureButton extends StatelessWidget {
  const _ConfirmCaptureButton({
    required this.enabled,
    required this.loading,
    required this.onPressed,
  });

  final bool enabled;
  final bool loading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: context.l10n.continueAction,
      child: Material(
        color: enabled ? AppColors.selectedBlue : AppColors.mainGrey,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: enabled ? onPressed : null,
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            width: 50,
            height: 46,
            child: Center(
              child: loading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.check, color: Colors.white, size: 27),
            ),
          ),
        ),
      ),
    );
  }
}

class _CameraErrorMessage extends StatelessWidget {
  const _CameraErrorMessage({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.textPrimaryOf(context)),
          ),
          const SizedBox(height: 8),
          TextButton(onPressed: onRetry, child: Text(context.l10n.retry)),
        ],
      ),
    );
  }
}

class _CameraGridPainter extends CustomPainter {
  const _CameraGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.55)
      ..strokeWidth = 1;
    for (var division = 1; division < 3; division++) {
      final x = size.width * division / 3;
      final y = size.height * division / 3;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _CameraGridPainter oldDelegate) => false;
}

class _FocusIndicatorPainter extends CustomPainter {
  const _FocusIndicatorPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outline = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;
    canvas.drawCircle(center, size.shortestSide / 2 - 2, outline);
    final centerMarker = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 2.2, centerMarker);
  }

  @override
  bool shouldRepaint(covariant _FocusIndicatorPainter oldDelegate) =>
      color != oldDelegate.color;
}
