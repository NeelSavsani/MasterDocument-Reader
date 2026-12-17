import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:masterdocumentreader/models/create_pdf_configuration.dart';
import 'package:masterdocumentreader/screens/image_tools/create_pdf_editor_screen.dart';
import 'package:masterdocumentreader/screens/image_tools/pdf_annotate_screen.dart';
import 'package:masterdocumentreader/screens/image_tools/pdf_document_edit_screen.dart';
import 'package:masterdocumentreader/screens/image_tools/pdf_fill_sign_screen.dart';
import 'package:masterdocumentreader/services/pdf_live_annotation_controller.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdfrx/pdfrx.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late String smallPdfPath;
  late String largePdfPath;

  setUpAll(() async {
    final dir = await getTemporaryDirectory();
    final smallFile = File(p.join(dir.path, 'mdr_test_single.pdf'));
    await smallFile.writeAsBytes(_buildTestPdf(pageCount: 1));
    smallPdfPath = smallFile.path;

    final largeFile = File(p.join(dir.path, 'mdr_test_large.pdf'));
    await largeFile.writeAsBytes(_buildTestPdf(pageCount: 12));
    largePdfPath = largeFile.path;
  });

  group('PDF Navigation, Zoom & Live Annotation Workflows', () {
    testWidgets('Create PDF: Hand scroll+zoom, Pencil live drawing, cancel & mode switch', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: CreatePdfEditorScreen(
            configuration: const CreatePdfConfiguration(
              template: 'Line',
              fileName: 'TestCreate.pdf',
              paperSize: 'A4',
              pageWidthMm: 210,
              pageHeightMm: 297,
              pageColor: Colors.white,
              orientation: CreatePdfOrientation.portrait,
              pageCount: 4,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Switch to Annotate tool -> Hand/Finger mode must be active by default.
      await tester.tap(find.text('Annotate'));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.pan_tool_alt), findsOneWidget);

      final ivFinder = find.byType(InteractiveViewer);
      final ivWidget = tester.widget<InteractiveViewer>(ivFinder);
      final txController = ivWidget.transformationController!;
      expect(txController.value.getMaxScaleOnAxis(), closeTo(1.0, 0.01));

      // 1. Scroll vertically all the way to the last page in Hand/Finger mode.
      await tester.timedDrag(ivFinder, const Offset(0, -600), const Duration(milliseconds: 250));
      await tester.pumpAndSettle();
      await tester.timedDrag(ivFinder, const Offset(0, -800), const Duration(milliseconds: 250));
      await tester.pumpAndSettle();
      await tester.timedDrag(ivFinder, const Offset(0, -800), const Duration(milliseconds: 250));
      await tester.pumpAndSettle();
      expect(txController.value.getTranslation().y, lessThan(-500));

      // Scroll back to top.
      await tester.timedDrag(ivFinder, const Offset(0, 1500), const Duration(milliseconds: 250));
      await tester.pumpAndSettle();

      // 2. Pinch-to-zoom + horizontal pan in Hand/Finger mode.
      final center = tester.getCenter(ivFinder);
      final f1 = await tester.startGesture(center + const Offset(-30, 0));
      final f2 = await tester.startGesture(center + const Offset(30, 0));
      await tester.pump();
      await f1.moveBy(const Offset(-70, 0));
      await f2.moveBy(const Offset(70, 0));
      await tester.pump();
      await f1.up();
      await f2.up();
      await tester.pumpAndSettle();
      expect(txController.value.getMaxScaleOnAxis(), greaterThan(1.3));

      final beforePanX = txController.value.getTranslation().x;
      await tester.drag(ivFinder, const Offset(-80, 0));
      await tester.pumpAndSettle();
      expect(txController.value.getTranslation().x, isNot(equals(beforePanX)));

      final page0Painter = _findPageInkPainter(tester, 0);
      expect(page0Painter.externalStrokesForPage!(0), isEmpty);

      // 3. Switch to Pencil mode while zoomed -> draw continuously.
      await tester.tap(find.byTooltip('Switch to drawing mode'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Switch to navigation mode'), findsOneWidget);

      final matrixBeforeDraw = txController.value.clone();
      final page0Rect = tester.getRect(find.byKey(const ValueKey('page-canvas-0')));
      final drawStart = page0Rect.center;
      final drawGesture = await tester.startGesture(drawStart);
      await tester.pump();
      await drawGesture.moveBy(const Offset(40, 35));
      await tester.pump();

      // Must NOT scroll/zoom while drawing, and live stroke is visible BEFORE up().
      expect(txController.value, equals(matrixBeforeDraw));
      expect(page0Painter.controller.hasActiveInteraction, isTrue);

      await drawGesture.up();
      await tester.pumpAndSettle();
      expect(page0Painter.externalStrokesForPage!(0), hasLength(1));
      final savedStrokePoints =
          List<Offset>.from(page0Painter.externalStrokesForPage!(0).first.points);

      // Cancelled pointer must NOT add a corrupt stroke.
      final cancelGesture = await tester.startGesture(drawStart + const Offset(0, 20));
      await tester.pump();
      await cancelGesture.moveBy(const Offset(25, 25));
      await tester.pump();
      await cancelGesture.cancel();
      await tester.pumpAndSettle();
      expect(page0Painter.externalStrokesForPage!(0), hasLength(1));

      // Draw a second stroke.
      final g2 = await tester.startGesture(drawStart + const Offset(0, 30));
      await tester.pump();
      await g2.moveBy(const Offset(35, 0));
      await g2.up();
      await tester.pumpAndSettle();
      expect(page0Painter.externalStrokesForPage!(0), hasLength(2));

      // Switch back to Hand/Finger -> navigation works & page-relative coordinates stay exact.
      await tester.tap(find.byTooltip('Switch to navigation mode'));
      await tester.pumpAndSettle();
      await tester.drag(ivFinder, const Offset(0, -200));
      await tester.pumpAndSettle();
      expect(txController.value, isNot(equals(matrixBeforeDraw)));
      expect(page0Painter.externalStrokesForPage!(0), hasLength(2));
      expect(
        page0Painter.externalStrokesForPage!(0).first.points,
        equals(savedStrokePoints),
      );

      // 4. Selecting predefined swatch in Hand/Finger mode auto-activates Pencil mode.
      expect(find.byTooltip('Switch to drawing mode'), findsOneWidget);
      await _tapColorSwatch(tester, const Color(0xFFE91E63));
      expect(find.byTooltip('Switch to navigation mode'), findsOneWidget);

      final visiblePage0 = tester
          .getRect(ivFinder)
          .intersect(tester.getRect(find.byKey(const ValueKey('page-canvas-0'))));
      final colorDrawStart = visiblePage0.center + const Offset(-20, -20);
      final matrixForPink = txController.value.clone();
      final pinkGesture = await tester.startGesture(colorDrawStart);
      await tester.pump();
      await pinkGesture.moveBy(const Offset(45, 0));
      await pinkGesture.up();
      await tester.pumpAndSettle();
      expect(txController.value, equals(matrixForPink));
      expect(page0Painter.externalStrokesForPage!(0), hasLength(3));
      expect(
        page0Painter.externalStrokesForPage!(0).last.color,
        equals(const Color(0xFFE91E63)),
      );

      // Switch back to Hand/Finger, then pick Custom color -> auto-activates Pencil mode.
      await tester.tap(find.byTooltip('Switch to navigation mode'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Switch to drawing mode'), findsOneWidget);

      await _selectCustomColorFromDialog(tester, confirmLabel: 'Apply');
      expect(find.byTooltip('Switch to navigation mode'), findsOneWidget);

      final customDrawStart = colorDrawStart + const Offset(0, 32);
      final matrixForCustom = txController.value.clone();
      final customGesture = await tester.startGesture(customDrawStart);
      await tester.pump();
      await customGesture.moveBy(const Offset(45, 0));
      await customGesture.up();
      await tester.pumpAndSettle();
      expect(txController.value, equals(matrixForCustom));
      expect(page0Painter.externalStrokesForPage!(0), hasLength(4));

      // Switch back to Hand/Finger, tap Eraser -> auto-activates Pencil mode & erases.
      await tester.tap(find.byTooltip('Switch to navigation mode'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Eraser'));
      await tester.tap(find.text('Eraser'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Switch to navigation mode'), findsOneWidget);

      final matrixForErase = txController.value.clone();
      final eraseGesture = await tester.startGesture(customDrawStart + const Offset(-4, 0));
      await tester.pump();
      await eraseGesture.moveBy(const Offset(55, 0));
      await tester.pump();
      expect(txController.value, equals(matrixForErase));
      await eraseGesture.up();
      await tester.pumpAndSettle();
      expect(page0Painter.externalStrokesForPage!(0), hasLength(3));

      // Switch back to Hand/Finger -> scrolling works and remaining strokes stay.
      await tester.tap(find.byTooltip('Switch to navigation mode'));
      await tester.pumpAndSettle();
      await tester.drag(ivFinder, const Offset(0, 120));
      await tester.pumpAndSettle();
      expect(txController.value, isNot(equals(matrixForErase)));
      expect(page0Painter.externalStrokesForPage!(0), hasLength(3));
    });

    testWidgets(
      'Add Text to PDF: Hand scroll+zoom, live drawing before pointer-up, cancel & text placement',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData.dark(),
            home: PdfDocumentEditScreen(
              filePath: largePdfPath,
              fileName: 'TestEditLarge.pdf',
            ),
          ),
        );
        await _pumpUntilPdfReady(tester);

        final viewer = tester.widget<PdfViewer>(find.byType(PdfViewer));
        final controller = viewer.controller!;

        // 1. Scroll down through multi-page PDF to reach later pages.
        final startY = controller.value.getTranslation().y;
        await tester.timedDrag(find.byType(PdfViewer), const Offset(0, -600), const Duration(milliseconds: 250));
        await tester.pumpAndSettle();
        expect(controller.value.getTranslation().y, lessThan(startY - 100));

        // 2. Pinch-to-zoom + horizontal pan.
        final baseZoom = controller.currentZoom;
        final center = tester.getCenter(find.byType(PdfViewer));
        final f1 = await tester.startGesture(center + const Offset(-30, 0));
        final f2 = await tester.startGesture(center + const Offset(30, 0));
        await tester.pump();
        await f1.moveBy(const Offset(-70, 0));
        await f2.moveBy(const Offset(70, 0));
        await tester.pump();
        await f1.up();
        await f2.up();
        await tester.pumpAndSettle();
        expect(controller.currentZoom, greaterThan(baseZoom * 1.2));

        final zoomedX = controller.value.getTranslation().x;
        await tester.timedDrag(find.byType(PdfViewer), const Offset(-90, 0), const Duration(milliseconds: 200));
        await tester.pumpAndSettle();
        expect(controller.value.getTranslation().x, isNot(equals(zoomedX)));

        // Double-tap zoom reset.
        await tester.tapAt(center);
        await tester.pump(const Duration(milliseconds: 40));
        await tester.tapAt(center);
        await tester.pumpAndSettle();
        expect(controller.currentZoom, closeTo(controller.minScale, 0.08));

        // 3. Open Annotate tab -> Hand/Finger mode is default.
        await tester.tap(find.text('Annotate'));
        await tester.pumpAndSettle();
        expect(find.byTooltip('Switch to drawing mode'), findsOneWidget);

        // Swiping in Hand mode scrolls and creates NO strokes.
        final yInAnnotateHand = controller.value.getTranslation().y;
        await tester.timedDrag(find.byType(PdfViewer), const Offset(0, -300), const Duration(milliseconds: 250));
        await tester.pumpAndSettle();
        expect(controller.value.getTranslation().y, lessThan(yInAnnotateHand - 50));

        // Switch to Pencil mode.
        await tester.tap(find.byTooltip('Switch to drawing mode'));
        await tester.pumpAndSettle();
        expect(find.byTooltip('Switch to navigation mode'), findsOneWidget);

        final matrixBeforeDraw = controller.value.clone();
        final drawGesture = await tester.startGesture(center);
        await tester.pump();
        await drawGesture.moveBy(const Offset(55, 45));
        await tester.pump();

        // Must NOT scroll/zoom while drawing.
        expect(controller.value, equals(matrixBeforeDraw));

        // CRITICAL CHECK: Stroke must be visible in CustomPainter BEFORE up()!
        final activePainters = _findPdfEditPainters(tester);
        expect(
          activePainters.any((p) => _liveStrokesFromEditPainter(p).isNotEmpty),
          isTrue,
        );

        await drawGesture.up();
        await tester.pumpAndSettle();
        expect(
          activePainters.any((p) => _liveStrokesFromEditPainter(p).isNotEmpty),
          isTrue,
        );

        // Pointer cancel discards partial stroke safely without corrupting history.
        final cancelGesture = await tester.startGesture(center + const Offset(0, 40));
        await tester.pump();
        await cancelGesture.moveBy(const Offset(30, 20));
        await tester.pump();
        await cancelGesture.cancel();
        await tester.pumpAndSettle();

        // Draw 2nd stroke -> Undo -> Redo.
        final g2 = await tester.startGesture(center + const Offset(0, 50));
        await tester.pump();
        await g2.moveBy(const Offset(40, 0));
        await g2.up();
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Undo'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Redo'));
        await tester.pumpAndSettle();

        // Switch back to Hand/Finger -> scrolling works again and strokes stay.
        await tester.tap(find.byTooltip('Switch to navigation mode'));
        await tester.pumpAndSettle();
        await tester.timedDrag(find.byType(PdfViewer), const Offset(0, -300), const Duration(milliseconds: 250));
        await tester.pumpAndSettle();
        expect(controller.value, isNot(equals(matrixBeforeDraw)));

        // 4. Selecting predefined swatch in Hand/Finger mode auto-activates Pencil mode.
        expect(find.byTooltip('Switch to drawing mode'), findsOneWidget);
        await _tapColorSwatch(tester, const Color(0xFFE91E63));
        expect(find.byTooltip('Switch to navigation mode'), findsOneWidget);

        final beforePinkCount = _totalEditStrokeCount(tester);
        final editMatrixPink = controller.value.clone();
        final pinkDrawStart = center + const Offset(-25, -20);
        final editPinkGesture = await tester.startGesture(pinkDrawStart);
        await tester.pump();
        await editPinkGesture.moveBy(const Offset(50, 0));
        await tester.pump();
        expect(controller.value, equals(editMatrixPink));
        await editPinkGesture.up();
        await tester.pumpAndSettle();
        expect(_totalEditStrokeCount(tester), equals(beforePinkCount + 1));

        // Switch back to Hand/Finger, then pick Custom color -> auto-activates Pencil mode.
        await tester.tap(find.byTooltip('Switch to navigation mode'));
        await tester.pumpAndSettle();
        await _selectCustomColorFromDialog(tester, confirmLabel: 'Apply');
        expect(find.byTooltip('Switch to navigation mode'), findsOneWidget);

        final customEditStart = center + const Offset(-25, 25);
        final editMatrixCustom = controller.value.clone();
        final editCustomGesture = await tester.startGesture(customEditStart);
        await tester.pump();
        await editCustomGesture.moveBy(const Offset(50, 0));
        await editCustomGesture.up();
        await tester.pumpAndSettle();
        expect(controller.value, equals(editMatrixCustom));
        expect(_totalEditStrokeCount(tester), equals(beforePinkCount + 2));

        // Switch back to Hand/Finger, tap Eraser -> auto-activates Pencil mode & erases live.
        await tester.tap(find.byTooltip('Switch to navigation mode'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Eraser'));
        await tester.tap(find.text('Eraser'));
        await tester.pumpAndSettle();
        expect(find.byTooltip('Switch to navigation mode'), findsOneWidget);

        final editMatrixErase = controller.value.clone();
        final editEraseGesture = await tester.startGesture(customEditStart + const Offset(-4, 0));
        await tester.pump();
        await editEraseGesture.moveBy(const Offset(60, 0));
        await tester.pump();
        expect(controller.value, equals(editMatrixErase));
        await editEraseGesture.up();
        await tester.pumpAndSettle();
        expect(_totalEditStrokeCount(tester), equals(beforePinkCount + 1));

        // Undo/Redo history stays intact, and switching to Hand restores scroll.
        await tester.tap(find.byTooltip('Undo'));
        await tester.pumpAndSettle();
        expect(_totalEditStrokeCount(tester), equals(beforePinkCount + 2));
        await tester.tap(find.byTooltip('Switch to navigation mode'));
        await tester.pumpAndSettle();
        await tester.timedDrag(find.byType(PdfViewer), const Offset(0, 200), const Duration(milliseconds: 250));
        await tester.pumpAndSettle();
        expect(controller.value, isNot(equals(editMatrixErase)));
      },
    );

    testWidgets('Annotate PDF: Large 12-page & small 1-page navigation, zoom & live drawing', (
      tester,
    ) async {
      // Large 12-page PDF.
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: PdfAnnotateScreen(
            filePath: largePdfPath,
            fileName: 'TestAnnotateLarge.pdf',
          ),
        ),
      );
      await _pumpUntilPdfReady(tester);

      final viewer = tester.widget<PdfViewer>(find.byType(PdfViewer));
      final controller = viewer.controller!;
      expect(find.byTooltip('Switch to drawing mode'), findsOneWidget);

      // Navigate to the last page (page 12).
      await controller.goToPage(pageNumber: 12, duration: Duration.zero);
      await tester.pumpAndSettle();
      expect(controller.pageNumber, 12);

      // Swipe up/down from last page.
      final yAt12 = controller.value.getTranslation().y;
      await tester.timedDrag(find.byType(PdfViewer), const Offset(0, 350), const Duration(milliseconds: 250));
      await tester.pumpAndSettle();
      expect(controller.value.getTranslation().y, greaterThan(yAt12 + 50));

      // Pinch-to-zoom.
      final baseZoom = controller.currentZoom;
      final center = tester.getCenter(find.byType(PdfViewer));
      final f1 = await tester.startGesture(center + const Offset(-25, 0));
      final f2 = await tester.startGesture(center + const Offset(25, 0));
      await tester.pump();
      await f1.moveBy(const Offset(-65, 0));
      await f2.moveBy(const Offset(65, 0));
      await tester.pump();
      await f1.up();
      await f2.up();
      await tester.pumpAndSettle();
      expect(controller.currentZoom, greaterThan(baseZoom * 1.2));

      // Switch to Pencil mode while zoomed -> live draw.
      await tester.tap(find.byTooltip('Switch to drawing mode'));
      await tester.pumpAndSettle();

      final matrixBeforeDraw = controller.value.clone();
      final drawGesture = await tester.startGesture(center);
      await tester.pump();
      await drawGesture.moveBy(const Offset(-40, 50));
      await tester.pump();

      expect(controller.value, equals(matrixBeforeDraw));
      final painters = tester
          .widgetList<CustomPaint>(find.byType(CustomPaint))
          .map((w) => w.painter)
          .whereType<PdfPageInkPainter>()
          .toList();
      expect(painters.any((p) => p.controller.hasActiveInteraction), isTrue);

      await drawGesture.up();
      await tester.pumpAndSettle();
      expect(painters.any((p) => p.controller.hasAnyStrokes), isTrue);

      // Switch back to Hand/Finger and verify scroll & zoom work + strokes stay.
      await tester.tap(find.byTooltip('Switch to navigation mode'));
      await tester.pumpAndSettle();
      await tester.timedDrag(find.byType(PdfViewer), const Offset(0, 300), const Duration(milliseconds: 250));
      await tester.pumpAndSettle();
      expect(controller.value, isNot(equals(matrixBeforeDraw)));
      expect(painters.any((p) => p.controller.hasAnyStrokes), isTrue);

      // Selecting predefined color swatch from Hand/Finger activates Pencil mode.
      expect(find.byTooltip('Switch to drawing mode'), findsOneWidget);
      await _tapColorSwatch(tester, const Color(0xFF2196F3));
      expect(find.byTooltip('Switch to navigation mode'), findsOneWidget);

      final beforeBlueCount = _totalAnnotateStrokeCount(tester);
      final blueStart = center + const Offset(-25, -20);
      final matrixBlue = controller.value.clone();
      final blueGesture = await tester.startGesture(blueStart);
      await tester.pump();
      await blueGesture.moveBy(const Offset(50, 0));
      await blueGesture.up();
      await tester.pumpAndSettle();
      expect(controller.value, equals(matrixBlue));
      expect(_totalAnnotateStrokeCount(tester), equals(beforeBlueCount + 1));

      // Switch to Hand/Finger, then pick Custom color -> auto-activates Pencil mode.
      await tester.tap(find.byTooltip('Switch to navigation mode'));
      await tester.pumpAndSettle();
      await _selectCustomColorFromDialog(tester, confirmLabel: 'Select');
      expect(find.byTooltip('Switch to navigation mode'), findsOneWidget);

      final customAnnotateStart = center + const Offset(-25, 25);
      final matrixAnnotateCustom = controller.value.clone();
      final customAnnotateGesture = await tester.startGesture(customAnnotateStart);
      await tester.pump();
      await customAnnotateGesture.moveBy(const Offset(50, 0));
      await customAnnotateGesture.up();
      await tester.pumpAndSettle();
      expect(controller.value, equals(matrixAnnotateCustom));
      expect(_totalAnnotateStrokeCount(tester), equals(beforeBlueCount + 2));

      // Switch to Hand/Finger, tap Eraser -> auto-activates Pencil mode & erases.
      await tester.tap(find.byTooltip('Switch to navigation mode'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Eraser'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Switch to navigation mode'), findsOneWidget);

      final matrixAnnotateErase = controller.value.clone();
      final annotateEraseGesture = await tester.startGesture(
        customAnnotateStart + const Offset(-4, 0),
      );
      await tester.pump();
      await annotateEraseGesture.moveBy(const Offset(60, 0));
      await tester.pump();
      expect(controller.value, equals(matrixAnnotateErase));
      await annotateEraseGesture.up();
      await tester.pumpAndSettle();
      expect(_totalAnnotateStrokeCount(tester), equals(beforeBlueCount + 1));

      // Switch back to Hand/Finger -> scrolling works & remaining strokes stay.
      await tester.tap(find.byTooltip('Switch to navigation mode'));
      await tester.pumpAndSettle();
      await tester.timedDrag(find.byType(PdfViewer), const Offset(0, -250), const Duration(milliseconds: 250));
      await tester.pumpAndSettle();
      expect(controller.value, isNot(equals(matrixAnnotateErase)));
      expect(_totalAnnotateStrokeCount(tester), equals(beforeBlueCount + 1));

      // Small 1-page PDF: zoom & draw.
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: PdfAnnotateScreen(
            key: const ValueKey('small-annotate'),
            filePath: smallPdfPath,
            fileName: 'TestAnnotateSmall.pdf',
          ),
        ),
      );
      await _pumpUntilPdfReady(tester);
      final smallController =
          tester.widget<PdfViewer>(find.byType(PdfViewer)).controller!;
      final smallCenter = tester.getCenter(find.byType(PdfViewer));
      await tester.tapAt(smallCenter);
      await tester.pump(const Duration(milliseconds: 40));
      await tester.tapAt(smallCenter);
      await tester.pumpAndSettle();
      expect(smallController.currentZoom, greaterThan(smallController.minScale * 1.3));
    });

    testWidgets(
      'Fill & Sign PDF: Hand scroll+zoom, place & drag Checkmark, resize, delete',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData.dark(),
            home: PdfFillSignScreen(
              filePath: largePdfPath,
              fileName: 'TestFillSign.pdf',
            ),
          ),
        );
        await _pumpUntilPdfReady(tester);

        final viewer = tester.widget<PdfViewer>(find.byType(PdfViewer));
        final controller = viewer.controller!;

        // 1. Vertical scroll works.
        final startY = controller.value.getTranslation().y;
        await tester.timedDrag(find.byType(PdfViewer), const Offset(0, -500), const Duration(milliseconds: 250));
        await tester.pumpAndSettle();
        expect(controller.value.getTranslation().y, lessThan(startY - 100));

        // 2. Pinch-to-zoom works.
        final baseZoom = controller.currentZoom;
        final center = tester.getCenter(find.byType(PdfViewer));
        final f1 = await tester.startGesture(center + const Offset(-25, 0));
        final f2 = await tester.startGesture(center + const Offset(25, 0));
        await tester.pump();
        await f1.moveBy(const Offset(-65, 0));
        await f2.moveBy(const Offset(65, 0));
        await tester.pump();
        await f1.up();
        await f2.up();
        await tester.pumpAndSettle();
        expect(controller.currentZoom, greaterThan(baseZoom * 1.2));

        // Double-tap back to minScale.
        await tester.tapAt(center);
        await tester.pump(const Duration(milliseconds: 40));
        await tester.tapAt(center);
        await tester.pumpAndSettle();

        // 3. Choose Checkmark tool -> still able to scroll before tapping!
        await tester.tap(find.text('Check'));
        await tester.pumpAndSettle();
        final beforePendingScrollY = controller.value.getTranslation().y;
        await tester.timedDrag(find.byType(PdfViewer), const Offset(0, -250), const Duration(milliseconds: 250));
        await tester.pumpAndSettle();
        expect(
          controller.value.getTranslation().y,
          lessThan(beforePendingScrollY - 50),
        );

        // Tap to place Checkmark (wait kDoubleTapTimeout for PdfViewer tap).
        await tester.tapAt(center);
        await tester.pump(const Duration(milliseconds: 350));
        await tester.pumpAndSettle();
        expect(find.byType(Slider), findsOneWidget);
        expect(find.text('Size'), findsOneWidget);
        expect(find.text('Duplicate'), findsOneWidget);
        expect(find.text('Delete'), findsOneWidget);

        // Drag the placed Checkmark -> PDF must NOT scroll while moving item!
        final matrixDuringDrag = controller.value.clone();
        await tester.dragFrom(center, const Offset(35, 35));
        await tester.pumpAndSettle();
        expect(controller.value, equals(matrixDuringDrag));

        // Resize via unified Size slider works without deselecting.
        final sliderRect = tester.getRect(find.byType(Slider));
        await tester.dragFrom(
          Offset(sliderRect.left + sliderRect.width * 0.25, sliderRect.center.dy),
          Offset(sliderRect.width * 0.45, 0),
        );
        await tester.pumpAndSettle();
        expect(find.text('Delete'), findsOneWidget);

        // Dragging on empty space below still scrolls!
        final beforeScrollWithItemY = controller.value.getTranslation().y;
        await tester.timedDragFrom(
          center + const Offset(0, 180),
          const Offset(0, -220),
          const Duration(milliseconds: 250),
        );
        await tester.pumpAndSettle();
        expect(
          controller.value.getTranslation().y,
          lessThan(beforeScrollWithItemY - 50),
        );

        // Scroll back and delete item.
        await tester.timedDragFrom(
          center + const Offset(0, -180),
          const Offset(0, 220),
          const Duration(milliseconds: 250),
        );
        await tester.pumpAndSettle();
        if (find.text('Delete').evaluate().isNotEmpty) {
          await tester.tap(find.text('Delete'));
          await tester.pumpAndSettle();
          expect(find.text('Delete'), findsNothing);
        }
      },
    );
  });
}

PdfPageInkPainter _findPageInkPainter(WidgetTester tester, int pageIndex) {
  final painters = tester
      .widgetList<CustomPaint>(find.byType(CustomPaint))
      .map((w) => w.painter)
      .whereType<PdfPageInkPainter>()
      .where((p) => p.pageIndex == pageIndex)
      .toList();
  expect(painters, isNotEmpty);
  return painters.first;
}

List<dynamic> _findPdfEditPainters(WidgetTester tester) => tester
    .widgetList<CustomPaint>(find.byType(CustomPaint))
    .map((w) => w.painter)
    .where((p) => p != null && p.runtimeType.toString() == '_PdfEditPainter')
    .toList();

List<dynamic> _liveStrokesFromEditPainter(dynamic painter) {
  final dynamic live = painter.liveAnnotations;
  final int pageIndex = painter.pageIndex as int;
  return live.buildPaintStrokes(pageIndex) as List<dynamic>;
}

Future<void> _pumpUntilPdfReady(WidgetTester tester) async {
  for (var i = 0; i < 60; i++) {
    await tester.pump(const Duration(milliseconds: 100));
    final finder = find.byType(PdfViewer);
    if (finder.evaluate().isNotEmpty) {
      final viewer = tester.widget<PdfViewer>(finder);
      if (viewer.controller?.isReady == true &&
          viewer.controller!.layout.pageLayouts.isNotEmpty) {
        await tester.pump(const Duration(milliseconds: 300));
        return;
      }
    }
  }
  fail('PdfViewer did not become ready in time.');
}

Uint8List _buildTestPdf({required int pageCount}) {
  final objects = <String>['<< /Type /Catalog /Pages 2 0 R >>'];
  final pageIds = <int>[];
  for (var index = 0; index < pageCount; index++) {
    final pageId = 3 + index * 2;
    final contentId = pageId + 1;
    pageIds.add(pageId);
    objects.add(
      '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] '
      '/Resources << >> /Contents $contentId 0 R >>',
    );
    objects.add('<< /Length 0 >>\nstream\n\nendstream');
  }
  objects.insert(
    1,
    '<< /Type /Pages /Kids [${pageIds.map((id) => '$id 0 R').join(' ')}] '
    '/Count ${pageIds.length} >>',
  );

  final output = BytesBuilder(copy: false)
    ..add(ascii.encode('%PDF-1.4\n'))
    ..add(<int>[0x25, 0xE2, 0xE3, 0xCF, 0xD3, 0x0A]);
  final offsets = <int>[0];
  for (var index = 0; index < objects.length; index++) {
    offsets.add(output.length);
    output.add(ascii.encode('${index + 1} 0 obj\n${objects[index]}\nendobj\n'));
  }
  final xrefOffset = output.length;
  final xref = StringBuffer('xref\n0 ${objects.length + 1}\n')
    ..write('0000000000 65535 f \n');
  for (final offset in offsets.skip(1)) {
    xref.write('${offset.toString().padLeft(10, '0')} 00000 n \n');
  }
  output
    ..add(ascii.encode(xref.toString()))
    ..add(
      ascii.encode(
        'trailer\n<< /Size ${objects.length + 1} /Root 1 0 R >>\n'
        'startxref\n$xrefOffset\n%%EOF\n',
      ),
    );
  return output.takeBytes();
}

Future<void> _tapColorSwatch(WidgetTester tester, Color color) async {
  final swatchFinder = find.byWidgetPredicate(
    (widget) =>
        widget is DecoratedBox &&
        widget.decoration is BoxDecoration &&
        (widget.decoration as BoxDecoration).shape == BoxShape.circle &&
        (widget.decoration as BoxDecoration).color == color,
  );
  await tester.ensureVisible(swatchFinder.first);
  await tester.pumpAndSettle();
  await tester.tap(swatchFinder.first);
  await tester.pumpAndSettle();
}

Future<void> _selectCustomColorFromDialog(
  WidgetTester tester, {
  required String confirmLabel,
}) async {
  final customBtn = find.byTooltip('Custom color');
  await tester.ensureVisible(customBtn);
  await tester.pumpAndSettle();
  await tester.tap(customBtn);
  await tester.pumpAndSettle();

  final sliders = find.descendant(
    of: find.byType(AlertDialog),
    matching: find.byType(Slider),
  );
  if (sliders.evaluate().isNotEmpty) {
    await tester.drag(sliders.first, const Offset(60, 0));
    await tester.pumpAndSettle();
  }
  await tester.tap(find.text(confirmLabel));
  await tester.pumpAndSettle();
}

int _totalEditStrokeCount(WidgetTester tester) {
  final seenPages = <int>{};
  var count = 0;
  for (final dynamic painter in _findPdfEditPainters(tester)) {
    final int pageIndex = painter.pageIndex as int;
    if (seenPages.add(pageIndex)) {
      count += _liveStrokesFromEditPainter(painter).length;
    }
  }
  return count;
}

int _totalAnnotateStrokeCount(WidgetTester tester) {
  final painters = tester
      .widgetList<CustomPaint>(find.byType(CustomPaint))
      .map((w) => w.painter)
      .whereType<PdfPageInkPainter>();
  final seenPages = <int>{};
  var count = 0;
  for (final painter in painters) {
    if (seenPages.add(painter.pageIndex)) {
      count += painter.controller.strokesForPage(painter.pageIndex).length;
    }
  }
  return count;
}
