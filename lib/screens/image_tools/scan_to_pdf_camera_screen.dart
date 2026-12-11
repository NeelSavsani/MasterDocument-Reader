import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';

/// Full-screen camera preview used by the Scan to PDF tool.
/// Capturing and converting pages are intentionally not wired up yet.
class ScanToPdfCameraScreen extends StatefulWidget {
  const ScanToPdfCameraScreen({super.key});

  @override
  State<ScanToPdfCameraScreen> createState() => _ScanToPdfCameraScreenState();
}

class _ScanToPdfCameraScreenState extends State<ScanToPdfCameraScreen>
    with WidgetsBindingObserver {
  CameraController? _controller;
  Future<void> _cameraQueue = Future<void>.value();
  bool _isForeground = true;
  bool _isInitializing = false;
  bool _flashEnabled = false;
  bool _showGrid = false;
  String? _cameraError;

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
    return Scaffold(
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
                      onPressed: () => Navigator.of(context).pop(),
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
                          onPressed: _toggleFlash,
                        ),
                        const SizedBox(height: 10),
                        _CameraControlButton(
                          icon: Icons.grid_3x3,
                          tooltip: _showGrid ? 'Hide grid' : 'Show grid',
                          onPressed: () =>
                              setState(() => _showGrid = !_showGrid),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              height: 156,
              width: double.infinity,
              color: AppColors.cardBackground,
              alignment: Alignment.center,
              child: _cameraError != null
                  ? _CameraErrorMessage(
                      message: _cameraError!,
                      onRetry: () => _queueCameraOperation(_initializeCamera),
                    )
                  : _ShutterButton(),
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
  const _ShutterButton();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Capture document (coming soon)',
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
        child: const DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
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
