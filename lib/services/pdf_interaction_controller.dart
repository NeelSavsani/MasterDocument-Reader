import 'package:flutter/material.dart';
import 'package:pdfrx/pdfrx.dart';

/// Authoritative interaction mode shared across all PDF editing and annotation
/// screens.
enum PdfInteractionMode {
  /// Hand/Finger icon active: scrolling, zooming, and page navigation enabled;
  /// freehand drawing disabled.
  navigation,

  /// Pencil icon active: scrolling and zooming disabled; freehand drawing /
  /// erasing enabled.
  drawing,
}

/// Single source of truth for document navigation vs. drawing mode and
/// temporary object-drag scroll locking.
class PdfInteractionController extends ChangeNotifier {
  PdfInteractionController({
    PdfInteractionMode initialMode = PdfInteractionMode.navigation,
  }) : _mode = initialMode;

  PdfInteractionMode _mode;
  bool _objectInteractionLocked = false;

  PdfInteractionMode get mode => _mode;
  bool get isNavigationMode => _mode == PdfInteractionMode.navigation;
  bool get isDrawingMode => _mode == PdfInteractionMode.drawing;
  bool get isObjectInteractionLocked => _objectInteractionLocked;

  /// True only when the document viewer may scroll, pan, pinch-zoom, or
  /// double-tap zoom.
  bool get canNavigateDocument => isNavigationMode && !_objectInteractionLocked;

  /// True only when freehand strokes / erasing are allowed.
  bool get canDraw => isDrawingMode && !_objectInteractionLocked;

  void setMode(PdfInteractionMode nextMode) {
    if (_mode == nextMode) return;
    _mode = nextMode;
    notifyListeners();
  }

  void setDrawingEnabled(bool enabled) => setMode(
    enabled ? PdfInteractionMode.drawing : PdfInteractionMode.navigation,
  );

  void toggleMode() => setMode(
    isNavigationMode
        ? PdfInteractionMode.drawing
        : PdfInteractionMode.navigation,
  );

  void setObjectInteractionLocked(bool locked) {
    if (_objectInteractionLocked == locked) return;
    _objectInteractionLocked = locked;
    notifyListeners();
  }

  void resetToNavigation() {
    final changed =
        _mode != PdfInteractionMode.navigation || _objectInteractionLocked;
    _mode = PdfInteractionMode.navigation;
    _objectInteractionLocked = false;
    if (changed) notifyListeners();
  }
}

/// Shared [pdfrx] viewer configuration adapter so every PDF editor screen
/// respects [PdfInteractionController] identically.
abstract final class PdfViewerInteractionAdapter {
  static bool handleGeneralTap(
    PdfViewerController controller,
    PdfViewerGeneralTapHandlerDetails details,
    PdfInteractionController interaction, {
    bool Function(PdfViewerGeneralTapHandlerDetails details)? onTap,
  }) {
    if (!interaction.canNavigateDocument || !controller.isReady) return false;
    if (details.type == PdfViewerGeneralTapType.doubleTap) {
      final baseZoom = controller.minScale;
      final isZoomed = controller.currentZoom > baseZoom * 1.05;
      final targetZoom = isZoomed
          ? baseZoom
          : (baseZoom * 2.5).clamp(baseZoom, controller.maxScale).toDouble();
      controller.setZoom(details.documentPosition, targetZoom);
      return true;
    }
    if (details.type == PdfViewerGeneralTapType.tap && onTap != null) {
      return onTap(details);
    }
    return false;
  }

  static PdfViewerParams buildParams(
    BuildContext context, {
    required PdfInteractionController interaction,
    required PdfViewerController controller,
    required Color backgroundColor,
    PdfPageOverlaysBuilder? pageOverlaysBuilder,
    PdfViewerReadyCallback? onViewerReady,
    PdfPageChangedCallback? onPageChanged,
    bool Function(PdfViewerGeneralTapHandlerDetails details)? onTap,
  }) {
    final canNavigate = interaction.canNavigateDocument;
    return PdfViewerParams(
      backgroundColor: backgroundColor,
      panEnabled: canNavigate,
      scaleEnabled: canNavigate,
      panAxis: PanAxis.free,
      scrollPhysics: canNavigate
          ? PdfViewerParams.getScrollPhysics(context)
          : const NeverScrollableScrollPhysics(),
      textSelectionParams: const PdfTextSelectionParams(enabled: false),
      onGeneralTap: (_, ctrl, details) =>
          handleGeneralTap(ctrl, details, interaction, onTap: onTap),
      onViewerReady: onViewerReady,
      onPageChanged: onPageChanged,
      pageOverlaysBuilder: pageOverlaysBuilder,
    );
  }
}
