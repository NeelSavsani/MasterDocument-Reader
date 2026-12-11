import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:masterdocumentreader/screens/image_tools/image_edit_screen.dart';
import 'package:masterdocumentreader/screens/image_tools/pdf_success_screen.dart';
import 'package:masterdocumentreader/services/image_gallery_service.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:path_provider/path_provider.dart';

/// Full-screen camera preview used by the Scan to PDF tool.
/// Captured pages continue through the existing image-to-PDF editor workflow.
class ScanToPdfCameraScreen extends StatefulWidget {
  const ScanToPdfCameraScreen({super.key});

  @override
  State<ScanToPdfCameraScreen> createState() => _ScanToPdfCameraScreenState();
}

class _ScanToPdfCameraScreenState extends State<ScanToPdfCameraScreen>
    with WidgetsBindingObserver {
  static const MethodChannel _soundChannel = MethodChannel(
    'master_document_reader/sharing',
  );

  CameraController? _controller;
  Future<void> _cameraQueue = Future<void>.value();
  Future<void> _shutterSoundQueue = Future<void>.value();
  bool _isForeground = true;
  bool _isInitializing = false;
  bool _flashEnabled = false;
  bool _showGrid = false;
  bool _isCapturing = false;
  bool _isConfirming = false;
  bool _shutterPressed = false;
  String? _cameraError;
  final List<GalleryImage> _capturedImages = <GalleryImage>[];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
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

  Future<void> _initializeCamera() async {
    if (!mounted || !_isForeground || _controller != null || _isInitializing) {
      return;
    }
    _isInitializing = true;
    if (mounted) {
      setState(() => _cameraError = null);
    }

    CameraController? candidate;
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        throw CameraException('NoCamera', 'No camera is available.');
      }
      final camera = cameras.firstWhere(
        (item) => item.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      candidate = CameraController(
        camera,
        ResolutionPreset.high,
        enableAudio: false,
      );
      await candidate.initialize();
      await candidate.setFlashMode(FlashMode.off);

      if (!mounted || !_isForeground) {
        await candidate.dispose();
        return;
      }
      _controller = candidate;
      candidate = null;
      setState(() {});
    } on CameraException catch (error) {
      if (mounted && _isForeground) {
        setState(() => _cameraError = _cameraErrorMessage(error));
      }
    } catch (error) {
      if (mounted && _isForeground) {
        setState(
          () => _cameraError = 'Could not start the camera. Please try again.',
        );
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
      return 'Camera access is required to scan documents.';
    }
    return error.description ?? 'Could not start the camera. Please try again.';
  }

  Future<void> _disposeCamera() async {
    final controller = _controller;
    _controller = null;
    _flashEnabled = false;
    if (mounted) setState(() {});
    await controller?.dispose();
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
    if (controller == null || !controller.value.isInitialized) return;
    final enable = !_flashEnabled;
    try {
      await controller.setFlashMode(enable ? FlashMode.torch : FlashMode.off);
      if (mounted) setState(() => _flashEnabled = enable);
    } on CameraException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.description ?? 'Flash is unavailable.')),
      );
    }
  }

  Future<void> _captureImage() async {
    if (_isCapturing || _isConfirming) return;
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
          const SnackBar(
            content: Text('Could not capture the image. Try again.'),
          ),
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
        const SnackBar(content: Text('Capture at least one image first.')),
      );
      return;
    }

    setState(() => _isConfirming = true);
    await _stopCameraSafely();
    if (!mounted) return;

    final pagesInCaptureOrder = List<GalleryImage>.unmodifiable(
      _capturedImages,
    );
    String? pdfPath;
    try {
      pdfPath = await Navigator.of(context).push<String>(
        MaterialPageRoute<String>(
          builder: (_) => ImageEditScreen(
            images: pagesInCaptureOrder,
            albumName: 'Scanned pages',
            onImageRemoved: (_) {},
            onImageAdded: (_) {},
          ),
        ),
      );
    } catch (error) {
      debugPrint('Could not open captured pages workflow: $error');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not continue with these images.'),
          ),
        );
      }
    }

    await _deleteCapturedImages();
    if (!mounted) return;
    if (pdfPath != null) {
      final fileName = pdfPath.split(Platform.pathSeparator).last;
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
    final controller = _controller;
    _controller = null;
    if (controller != null) unawaited(controller.dispose());
    unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isCapturing && !_isConfirming,
      child: Scaffold(
        backgroundColor: AppColors.mainBackground,
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _buildPreview(),
                    if (_showGrid)
                      const Positioned.fill(
                        child: IgnorePointer(
                          child: CustomPaint(painter: _CameraGridPainter()),
                        ),
                      ),
                    Positioned(
                      left: 20,
                      top: 20,
                      child: _CameraControlButton(
                        icon: Icons.close,
                        tooltip: 'Close camera',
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
                                ? 'Turn flash off'
                                : 'Turn flash on',
                            onPressed: _isCapturing ? () {} : _toggleFlash,
                          ),
                          const SizedBox(height: 10),
                          _CameraControlButton(
                            icon: Icons.grid_3x3,
                            tooltip: _showGrid ? 'Hide grid' : 'Show grid',
                            onPressed: _isCapturing
                                ? () {}
                                : () => setState(() => _showGrid = !_showGrid),
                          ),
                        ],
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
        color: AppColors.cardBackground,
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
      color: AppColors.cardBackground,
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
            onPressed: _controller != null && !_isConfirming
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
                color: AppColors.mainBackground,
                borderRadius: BorderRadius.circular(9),
                border: Border.all(color: Colors.white24),
              ),
              child: const Icon(Icons.photo_outlined, color: Colors.white54),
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
      return const ColoredBox(color: AppColors.mainBackground);
    }
    return const ColoredBox(
      color: AppColors.mainBackground,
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
  final VoidCallback onPressed;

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
            child: Icon(icon, color: Colors.white, size: 22),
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
      label: 'Capture page',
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
    return Material(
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
            style: const TextStyle(color: Colors.white),
          ),
          const SizedBox(height: 8),
          TextButton(onPressed: onRetry, child: const Text('Retry')),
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
