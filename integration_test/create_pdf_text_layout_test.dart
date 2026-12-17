import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:masterdocumentreader/models/create_pdf_configuration.dart';
import 'package:masterdocumentreader/models/document_editor_objects.dart';
import 'package:masterdocumentreader/screens/image_tools/create_pdf_editor_screen.dart';
import 'package:masterdocumentreader/screens/image_tools/pdf_success_screen.dart';
import 'package:masterdocumentreader/services/create_pdf_text_layout.dart';
import 'package:pdfrx/pdfrx.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  final List<String> exportedPdfPaths = <String>[];

  tearDownAll(() async {
    for (final path in exportedPdfPaths) {
      try {
        final file = File(path);
        if (await file.exists()) await file.delete();
      } on Object {
        // Best-effort cleanup of test PDF exports.
      }
    }
  });

  group('Create PDF Text Auto-Fit, Full-Container Alignment & Dynamic Underline', () {
    testWidgets(
      'CreatePdfTextLayout unit rules: Auto/Manual matrix, alignment, color, underline scaling & multiline',
      (tester) async {
        const pageW = 595.28; // A4 width in points
        const pageH = 841.89; // A4 height in points

        // 1. Default Auto/Auto fits short content tightly without wasted width.
        final shortAuto = CreatePdfTextLayout.resolveTextBox(
          const DocumentEditorObject(
            id: 1,
            type: DocumentObjectType.text,
            x: 0.1,
            y: 0.1,
            width: 0.72,
            height: 0.16,
            text: 'Hi',
            fontSize: 24,
            autoWidth: true,
            autoHeight: true,
          ),
          pageWidthPoints: pageW,
          pageHeightPoints: pageH,
        );
        expect(shortAuto.width, lessThan(0.15));
        expect(shortAuto.height, lessThan(0.08));

        // 2. Auto/Auto expands both width and height when text grows.
        final longAuto = CreatePdfTextLayout.resolveTextBox(
          shortAuto.copyWith(text: 'Auto sizing adjusts width and height\nLine two'),
          pageWidthPoints: pageW,
          pageHeightPoints: pageH,
        );
        expect(longAuto.width, greaterThan(shortAuto.width * 2));
        expect(longAuto.height, greaterThan(shortAuto.height * 1.5));

        // 3. Manual Width + Auto Height: preserves manual width & expands height when wrapping.
        final manualWAutoH = CreatePdfTextLayout.resolveTextBox(
          longAuto.copyWith(
            width: 0.25,
            autoWidth: false,
            autoHeight: true,
            text: 'Word1 Word2 Word3 Word4 Word5 Word6 Word7 Word8 Word9 Word10',
          ),
          pageWidthPoints: pageW,
          pageHeightPoints: pageH,
        );
        expect(manualWAutoH.width, closeTo(0.25, 0.001));
        expect(manualWAutoH.height, greaterThan(shortAuto.height * 2));

        // 4. Auto Width + Manual Height: preserves manual height & adjusts width cleanly.
        final autoWManualH = CreatePdfTextLayout.resolveTextBox(
          const DocumentEditorObject(
            id: 2,
            type: DocumentObjectType.text,
            x: 0.1,
            y: 0.1,
            width: 0.5,
            height: 0.22,
            text: 'Compact width',
            fontSize: 18,
            autoWidth: true,
            autoHeight: false,
          ),
          pageWidthPoints: pageW,
          pageHeightPoints: pageH,
        );
        expect(autoWManualH.height, closeTo(0.22, 0.001));
        expect(autoWManualH.width, lessThan(0.35));

        // 5. Manual/Manual preserves both dimensions unchanged.
        final manualBoth = CreatePdfTextLayout.resolveTextBox(
          autoWManualH.copyWith(
            width: 0.44,
            height: 0.18,
            autoWidth: false,
            autoHeight: false,
            text: 'Much longer text inside manual width and manual height box',
          ),
          pageWidthPoints: pageW,
          pageHeightPoints: pageH,
        );
        expect(manualBoth.width, closeTo(0.44, 0.001));
        expect(manualBoth.height, closeTo(0.18, 0.001));

        // 6. Full-container alignment across Left, Center, Right, and Justify.
        const containerW = 400.0;
        for (final align in const [
          TextAlign.left,
          TextAlign.center,
          TextAlign.right,
          TextAlign.justify,
        ]) {
          final obj = DocumentEditorObject(
            id: 3,
            type: DocumentObjectType.text,
            x: 0.1,
            y: 0.2,
            width: 0.65,
            height: 0.2,
            text:
                align == TextAlign.justify
                    ? 'First full wrapped line with multiple words that spans container width easily and wraps next'
                    : 'Hello',
            fontSize: 20,
            alignment: align,
            underline: true,
            color: const Color(0xFF1E88E5),
            autoWidth: false,
            autoHeight: true,
          );
          final painter = CreatePdfTextLayout.buildTextPainter(
            obj,
            containerWidthPx: containerW,
            renderedFontSize: 20,
          );
          final lines = painter.computeLineMetrics();
          final segments = CreatePdfTextLayout.computeUnderlineSegments(
            painter,
            renderedFontSize: 20,
          );
          expect(segments.length, equals(lines.length));
          if (align == TextAlign.left) {
            expect(lines.first.left, closeTo(0, 1));
            expect(segments.first.left, closeTo(0, 1));
          } else if (align == TextAlign.center) {
            expect(lines.first.left, greaterThan(100));
            expect(
              segments.first.left + (segments.first.right - segments.first.left) / 2,
              closeTo(containerW / 2, 2),
            );
          } else if (align == TextAlign.right) {
            expect(lines.first.left + lines.first.width, closeTo(containerW, 2));
            expect(segments.first.right, closeTo(containerW, 2));
          } else if (align == TextAlign.justify) {
            expect(lines.length, greaterThan(1));
            expect(segments.first.right - segments.first.left, closeTo(containerW, 4));
          }
          // Underline Y lies strictly beneath baseline.
          expect(segments.first.y, greaterThan(lines.first.baseline));
        }

        // 7. Underline thickness scales monotonically with rendered font size.
        final thin = CreatePdfTextLayout.underlineThickness(8);
        final medium = CreatePdfTextLayout.underlineThickness(24);
        final thick = CreatePdfTextLayout.underlineThickness(48);
        expect(medium, greaterThan(thin * 2));
        expect(thick, greaterThan(medium * 1.8));

        // 8. "This this is the testing" inside a wide box must NOT extend underline into empty container space.
        for (final family in const ['Roboto', 'serif', 'monospace']) {
          final wideObj = DocumentEditorObject(
            id: 4,
            type: DocumentObjectType.text,
            x: 0.1,
            y: 0.2,
            width: 0.72,
            height: 0.12,
            text: 'This this is the testing',
            fontSize: 16,
            fontFamily: family,
            alignment: TextAlign.left,
            underline: true,
            color: Colors.red,
            autoWidth: false,
            autoHeight: true,
          );
          final tp = CreatePdfTextLayout.buildTextPainter(
            wideObj,
            containerWidthPx: 400,
            renderedFontSize: 16,
          );
          final segs = CreatePdfTextLayout.computeUnderlineSegments(
            tp,
            renderedFontSize: 16,
          );
          expect(segs, hasLength(1));
          expect(segs.single.right, lessThan(260));

          // Verify actual rendered canvas pixels have red glyphs+underline only <= segs.single.right + 4.
          final rec = ui.PictureRecorder();
          final c = Canvas(rec);
          c.drawRect(
            const Rect.fromLTWH(0, 0, 400, 60),
            Paint()..color = Colors.white,
          );
          tp.paint(c, Offset.zero);
          final img = await rec.endRecording().toImage(400, 60);
          final px = (await img.toByteData(format: ui.ImageByteFormat.rawRgba))!
              .buffer
              .asUint8List();
          img.dispose();
          var trailingRedPixels = 0;
          final cutoffX = (segs.single.right + 6).ceil();
          for (var y = 0; y < 60; y++) {
            for (var x = cutoffX; x < 400; x++) {
              final idx = (y * 400 + x) * 4;
              if (px[idx] > 180 && px[idx + 1] < 100 && px[idx + 2] < 100) {
                trailingRedPixels++;
              }
            }
          }
          expect(trailingRedPixels, 0);
        }

        // 9. Multiline underlined text gives each line its own independent glyph-bounded underline length.
        final multilineObj = DocumentEditorObject(
          id: 5,
          type: DocumentObjectType.text,
          x: 0.1,
          y: 0.2,
          width: 0.72,
          height: 0.2,
          text: 'Hi\nMuch longer second line',
          fontSize: 18,
          alignment: TextAlign.left,
          underline: true,
          color: Colors.green,
          autoWidth: false,
          autoHeight: true,
        );
        final multiTp = CreatePdfTextLayout.buildTextPainter(
          multilineObj,
          containerWidthPx: 400,
          renderedFontSize: 18,
        );
        final multiSegs = CreatePdfTextLayout.computeUnderlineSegments(
          multiTp,
          renderedFontSize: 18,
        );
        expect(multiSegs, hasLength(2));
        expect(
          multiSegs[0].right - multiSegs[0].left,
          lessThan((multiSegs[1].right - multiSegs[1].left) * 0.35),
        );
      },
    );

    testWidgets(
      'Editor interactive flow: auto-fit, independent resize + Auto fit reset, full-container alignment, underline color/thickness & PDF export',
      (tester) async {
        final runId = DateTime.now().millisecondsSinceEpoch;
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData.dark(),
            home: CreatePdfEditorScreen(
              configuration: CreatePdfConfiguration(
                template: 'Blank',
                fileName: 'TextLayoutTest_$runId.pdf',
                paperSize: 'A4',
                pageWidthMm: 210,
                pageHeightMm: 297,
                pageColor: Colors.white,
                orientation: CreatePdfOrientation.portrait,
                pageCount: 1,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // 1. Add Text -> box auto-fits 'Tap to edit' cleanly (much smaller than 72% width).
        await tester.tap(find.text('Add Text'));
        await tester.pumpAndSettle();
        final objectFinder = find.byKey(const ValueKey('object-0'));
        expect(objectFinder, findsOneWidget);
        final initialRect = tester.getRect(objectFinder);
        final pageCanvasRect = tester.getRect(
          find.byKey(const ValueKey('page-canvas-0')),
        );
        expect(initialRect.width, lessThan(pageCanvasRect.width * 0.45));
        expect(initialRect.height, lessThan(pageCanvasRect.height * 0.12));

        // 2. Edit text to multiline string -> Auto/Auto expands width and height automatically.
        await tester.tap(objectFinder);
        await tester.pump(const Duration(milliseconds: 350));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byType(TextField),
          'Underlined Centered Title\nSecond Line Text',
        );
        await tester.tap(find.text('Apply'));
        await tester.pumpAndSettle();
        final expandedRect = tester.getRect(objectFinder);
        expect(expandedRect.width, greaterThan(initialRect.width * 1.2));
        expect(expandedRect.height, greaterThan(initialRect.height * 1.4));

        // 3. Manually resize ONLY right edge handle -> width increases, Auto Height stays active.
        final rightEdgeCenter = Offset(
          expandedRect.right - 4,
          expandedRect.center.dy,
        );
        await tester.dragFrom(rightEdgeCenter, const Offset(90, 0));
        await tester.pumpAndSettle();
        final afterManualWidthRect = tester.getRect(objectFinder);
        expect(afterManualWidthRect.width, greaterThan(expandedRect.width + 60));

        // Enable Underline + Blue text color + Center alignment + larger font size.
        await tester.tap(find.byIcon(Icons.format_underline));
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(Icons.format_align_center));
        await tester.pumpAndSettle();

        // Change color to Blue from palette.
        final blueSwatch = find.byWidgetPredicate(
          (w) =>
              w is Container &&
              w.decoration is BoxDecoration &&
              (w.decoration as BoxDecoration).shape == BoxShape.circle &&
              (w.decoration as BoxDecoration).color?.toARGB32() ==
                  Colors.blue.toARGB32(),
        );
        await tester.ensureVisible(blueSwatch.first);
        await tester.tap(blueSwatch.first);
        await tester.pumpAndSettle();

        // Inspect native TextStyle underline directly inside preview Text widget.
        final previewTextFinder = find.descendant(
          of: objectFinder,
          matching: find.byType(Text),
        );
        expect(previewTextFinder, findsOneWidget);
        final previewText = tester.widget<Text>(previewTextFinder);
        expect(previewText.style?.color?.toARGB32(), Colors.blue.toARGB32());
        expect(previewText.style?.decoration, TextDecoration.underline);
        expect(
          previewText.style?.decorationColor?.toARGB32(),
          Colors.blue.toARGB32(),
        );
        expect(
          previewText.style?.decorationThickness,
          CreatePdfTextLayout.underlineThicknessScale,
        );
        expect(previewText.textAlign, TextAlign.center);
        final smallUnderlineThickness = CreatePdfTextLayout.underlineThickness(
          previewText.style!.fontSize!,
        );

        // Increase font size via Slider -> underline thickness increases & auto height expands!
        final sizeSlider = find.byType(Slider);
        await tester.drag(sizeSlider, const Offset(110, 0));
        await tester.pumpAndSettle();
        final enlargedText = tester.widget<Text>(previewTextFinder);
        expect(
          CreatePdfTextLayout.underlineThickness(enlargedText.style!.fontSize!),
          greaterThan(smallUnderlineThickness),
        );
        // Manual width remained preserved while auto height grew!
        final afterFontIncreaseRect = tester.getRect(objectFinder);
        expect(afterFontIncreaseRect.width, closeTo(afterManualWidthRect.width, 3));
        expect(afterFontIncreaseRect.height, greaterThan(afterManualWidthRect.height));

        // Tap 'Auto fit' button -> resets dimensions back to Auto & fits full 45pt title!
        expect(find.text('Auto fit'), findsOneWidget);
        await tester.tap(find.text('Auto fit'));
        await tester.pumpAndSettle();
        expect(find.text('Auto fit'), findsNothing);
        final afterAutoFitRect = tester.getRect(objectFinder);
        expect(afterAutoFitRect.width, greaterThan(afterFontIncreaseRect.width));

        // Edit to shorter text while Auto/Auto -> box shrinks back cleanly!
        await tester.tap(objectFinder);
        await tester.pump(const Duration(milliseconds: 350));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), 'This this is the testing');
        await tester.tap(find.text('Apply'));
        await tester.pumpAndSettle();
        final shrunkRect = tester.getRect(objectFinder);
        expect(shrunkRect.height, lessThan(afterAutoFitRect.height));

        // Manually widen again & switch to Right align before exporting PDF so PDF pixel alignment can be verified cleanly.
        final preExportRect = tester.getRect(objectFinder);
        await tester.dragFrom(
          Offset(preExportRect.right - 4, preExportRect.center.dy),
          const Offset(80, 0),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(Icons.format_align_right));
        await tester.pumpAndSettle();

        // Export PDF and inspect rendered output page pixels to verify blue pixels in right-aligned region!
        await tester.tap(find.byTooltip('Create PDF'));
        await tester.pump(const Duration(milliseconds: 200));
        for (var i = 0; i < 80; i++) {
          await tester.pump(const Duration(milliseconds: 150));
          if (find.byType(PdfSuccessScreen).evaluate().isNotEmpty) break;
        }
        expect(find.byType(PdfSuccessScreen), findsOneWidget);
        final success = tester.widget<PdfSuccessScreen>(
          find.byType(PdfSuccessScreen),
        );
        exportedPdfPaths.add(success.filePath);

        await pdfrxFlutterInitialize();
        final doc = await PdfDocument.openFile(success.filePath);
        try {
          expect(doc.pages.length, 1);
          final page = doc.pages.first;
          final rendered = await page.renderForDisplay(
            fullWidth: 600,
            fullHeight: 600 * page.height / page.width,
            backgroundColor: 0xFFFFFFFF,
          );
          expect(rendered, isNotNull);
          try {
            final rgba = (await rendered!.toByteData(
              format: ui.ImageByteFormat.rawRgba,
            ))!
                .buffer
                .asUint8List();
            var rightSideBluePixels = 0;
            for (var y = 0; y < rendered.height; y++) {
              for (var x = rendered.width ~/ 2; x < rendered.width; x++) {
                final idx = (y * rendered.width + x) * 4;
                final r = rgba[idx];
                final g = rgba[idx + 1];
                final b = rgba[idx + 2];
                if (b > 180 && r < 90 && g > 100 && g < 200) {
                  rightSideBluePixels++;
                }
              }
            }
            expect(rightSideBluePixels, greaterThan(40));
          } finally {
            rendered?.dispose();
          }
        } finally {
          await doc.dispose();
        }
      },
    );
  });
}
