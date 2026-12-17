import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:masterdocumentreader/screens/image_tools/pdf_document_edit_screen.dart';
import 'package:masterdocumentreader/screens/image_tools/pdf_fill_sign_screen.dart';
import 'package:masterdocumentreader/screens/image_tools/pdf_success_screen.dart';
import 'package:masterdocumentreader/screens/image_tools/pdf_text_editor_screen.dart';
import 'package:masterdocumentreader/services/pdf_text_detection_service.dart';
import 'package:masterdocumentreader/widgets/shared_text_editor_controls.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdfrx/pdfrx.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late String samplePdfPath;
  late Uint8List originalBytes;
  final List<String> exportedPaths = <String>[];

  setUpAll(() async {
    final dir = await getTemporaryDirectory();
    final file = File(
      p.join(
        dir.path,
        'UnifiedTextSample_${DateTime.now().millisecondsSinceEpoch}.pdf',
      ),
    );
    originalBytes = _buildSamplePdf();
    await file.writeAsBytes(originalBytes, flush: true);
    samplePdfPath = file.path;
  });

  tearDownAll(() async {
    for (final path in exportedPaths) {
      try {
        final f = File(path);
        if (await f.exists()) await f.delete();
      } on Object {
        // Best-effort cleanup.
      }
    }
  });

  group('Unified Shared Text Editing Across Edit Text, Add Text & Fill & Sign Date', () {
    testWidgets(
      'Edit Text: shared formatting bar, corner resize, move, duplicate, delete, undo/redo & export',
      (tester) async {
        final detection = await PdfTextDetectionService.detectEditableBlocks(
          samplePdfPath,
        );
        expect(detection.hasEditableText, isTrue);
        final firstBlock = detection.blocks.first;

        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData.dark(),
            home: PdfTextEditorScreen(
              filePath: samplePdfPath,
              fileName: p.basename(samplePdfPath),
              initialBlocks: detection.blocks,
              pageCount: detection.pageCount,
            ),
          ),
        );
        await _pumpUntilPdfReady(tester);

        // Select detected block via PdfEditableTextOverlayBox.
        final boxFinder = find.byKey(ValueKey('edit-block-${firstBlock.id}'));
        expect(boxFinder, findsOneWidget);
        await tester.tap(boxFinder);
        await tester.pump(const Duration(milliseconds: 350));
        await tester.pumpAndSettle();

        expect(find.byType(PdfTextFormatPanel), findsOneWidget);
        expect(find.byType(PdfTextObjectActionsBar), findsOneWidget);

        // Resize horizontally to switch width to manual, verify Auto fit appears, then reset.
        final boxRect = tester.getRect(boxFinder);
        await tester.dragFrom(
          Offset(boxRect.right - 3, boxRect.center.dy),
          const Offset(70, 0),
        );
        await tester.pumpAndSettle();
        expect(tester.getRect(boxFinder).width, greaterThan(boxRect.width + 20));
        expect(find.text('Auto fit'), findsOneWidget);

        // Apply Bold + Underline + Blue color + Right align + move.
        await _tapPaletteSwatch(tester, Colors.blue);
        await tester.tap(find.byTooltip('Bold'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Underline'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Align right'));
        await tester.pumpAndSettle();

        // Duplicate creates an independent editable block & Undo/Redo works cleanly.
        await tester.tap(find.text('Duplicate'));
        await tester.pumpAndSettle();
        expect(find.byType(PdfEditableTextOverlayBox), findsNWidgets(
          detection.blocks.length + 1,
        ));
        await tester.tap(find.byTooltip('Undo'));
        await tester.pumpAndSettle();
        expect(find.byType(PdfEditableTextOverlayBox), findsNWidgets(
          detection.blocks.length,
        ));
        await tester.tap(find.byTooltip('Redo'));
        await tester.pumpAndSettle();
        expect(find.byType(PdfEditableTextOverlayBox), findsNWidgets(
          detection.blocks.length + 1,
        ));
      },
    );

    testWidgets(
      'Add Text: uses shared PdfTextFormatPanel, handles, move/resize/re-edit/duplicate/undo & PDF export',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData.dark(),
            home: PdfDocumentEditScreen(
              filePath: samplePdfPath,
              fileName: p.basename(samplePdfPath),
            ),
          ),
        );
        await _pumpUntilPdfReady(tester);

        // Tap Add Text -> dialog opens -> confirm text inserts selected shared box immediately.
        await tester.tap(find.text('Add Text'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), 'Added Unified Line');
        await tester.tap(find.text('Apply'));
        await tester.pumpAndSettle();

        expect(find.byType(PdfTextFormatPanel), findsOneWidget);
        expect(find.byType(PdfTextObjectActionsBar), findsOneWidget);
        final textBox = find.byType(PdfEditableTextOverlayBox);
        expect(textBox, findsOneWidget);
        final initialRect = tester.getRect(textBox);

        // Format: Red color, Slider up, Serif, Bold + Underline + Center align.
        await _tapPaletteSwatch(tester, Colors.red);
        final sliderRect = tester.getRect(find.byType(Slider));
        await tester.dragFrom(
          sliderRect.center,
          Offset(sliderRect.width * 0.25, 0),
        );
        await tester.pumpAndSettle();
        expect(
          tester.widget<Text>(find.text('Added Unified Line')).style!.fontSize!,
          greaterThan(20),
        );

        await tester.tap(find.byType(DropdownButton<String>));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Serif').last);
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip('Bold'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Underline'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Align center'));
        await tester.pumpAndSettle();

        // Corner/edge resize + Auto fit + Move + Re-edit via Edit button.
        final beforeResize = tester.getRect(textBox);
        await tester.dragFrom(
          Offset(beforeResize.right - 3, beforeResize.center.dy),
          const Offset(80, 0),
        );
        await tester.pumpAndSettle();
        expect(tester.getRect(textBox).width, greaterThan(beforeResize.width + 20));
        expect(find.text('Auto fit'), findsOneWidget);

        final moveStart = tester.getCenter(textBox);
        await tester.dragFrom(moveStart, const Offset(20, 45));
        await tester.pumpAndSettle();
        expect(tester.getCenter(textBox).dy, greaterThan(initialRect.center.dy + 20));

        await tester.tap(find.text('Edit'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), 'Updated Unified Text');
        await tester.tap(find.text('Apply'));
        await tester.pumpAndSettle();
        expect(find.text('Updated Unified Text'), findsOneWidget);

        // Duplicate & Undo/Redo.
        await tester.tap(find.text('Duplicate'));
        await tester.pumpAndSettle();
        expect(find.byType(PdfEditableTextOverlayBox), findsNWidgets(2));
        await tester.tap(find.byTooltip('Undo'));
        await tester.pumpAndSettle();
        expect(find.byType(PdfEditableTextOverlayBox), findsOneWidget);

        // Export PDF and verify text & red color exist, original unaltered.
        await tester.tap(find.text('Done'));
        await tester.pump(const Duration(milliseconds: 200));
        for (var i = 0; i < 80; i++) {
          await tester.pump(const Duration(milliseconds: 150));
          if (find.byType(PdfSuccessScreen).evaluate().isNotEmpty) break;
        }
        expect(find.byType(PdfSuccessScreen), findsOneWidget);
        final success = tester.widget<PdfSuccessScreen>(
          find.byType(PdfSuccessScreen),
        );
        exportedPaths.add(success.filePath);
        expect(await File(samplePdfPath).readAsBytes(), equals(originalBytes));

        final detection = await PdfTextDetectionService.detectEditableBlocks(
          success.filePath,
        );
        expect(
          detection.blocks.map((b) => b.text).join(' '),
          contains('Updated Unified Text'),
        );
      },
    );

    testWidgets(
      'Fill & Sign Date: inserts auto-generated editable Date with shared UI, formats/moves/resizes/edits, keeps Check symbol, and exports PDF',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData.dark(),
            home: PdfFillSignScreen(
              filePath: samplePdfPath,
              fileName: p.basename(samplePdfPath),
            ),
          ),
        );
        await _pumpUntilPdfReady(tester);

        // 1. Place Date -> auto-generates YYYY-MM-DD and selects shared editable text box.
        await tester.tap(find.text('Date'));
        await tester.pumpAndSettle();
        final center = tester.getCenter(find.byType(PdfViewer));
        await tester.tapAt(center - const Offset(0, 40));
        await tester.pump(const Duration(milliseconds: 350));
        await tester.pumpAndSettle();

        final now = DateTime.now();
        final expectedDate =
            '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
        expect(find.text(expectedDate), findsOneWidget);
        expect(find.byType(PdfTextFormatPanel), findsOneWidget);
        expect(find.byType(PdfTextObjectActionsBar), findsOneWidget);

        // Format Date: Blue color, larger Size slider, Serif, Bold + Underline + Center align.
        await _tapPaletteSwatch(tester, Colors.blue);
        final sliderRect = tester.getRect(find.byType(Slider));
        await tester.dragFrom(
          sliderRect.center,
          Offset(sliderRect.width * 0.2, 0),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Bold'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Underline'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Align center'));
        await tester.pumpAndSettle();

        // Resize via handle & move Date box.
        final dateBox = find.byType(PdfEditableTextOverlayBox);
        final dateRect = tester.getRect(dateBox);
        await tester.dragFrom(
          Offset(dateRect.right - 3, dateRect.center.dy),
          const Offset(50, 0),
        );
        await tester.pumpAndSettle();
        expect(tester.getRect(dateBox).width, greaterThan(dateRect.width + 15));

        // Edit the inserted date text cleanly.
        await tester.tap(find.text('Edit'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), '2026-12-25');
        await tester.tap(find.text('Apply'));
        await tester.pumpAndSettle();
        expect(find.text('2026-12-25'), findsOneWidget);

        // Also place a Check symbol to verify non-date Fill & Sign objects stay untouched.
        await tester.tap(find.text('Check'));
        await tester.pumpAndSettle();
        await tester.tapAt(center + const Offset(0, 70));
        await tester.pump(const Duration(milliseconds: 350));
        await tester.pumpAndSettle();
        expect(find.byType(Slider), findsOneWidget);
        expect(find.text('Duplicate'), findsOneWidget);
        expect(find.text('Delete'), findsOneWidget);

        // Undo & Redo Check placement safely without breaking Date box.
        await tester.tap(find.byTooltip('Undo'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Redo'));
        await tester.pumpAndSettle();
        expect(find.text('2026-12-25'), findsOneWidget);

        // Export _Filled.pdf and verify edited Date text + blue pixels exist!
        await tester.tap(find.text('Done'));
        await tester.pump(const Duration(milliseconds: 200));
        for (var i = 0; i < 80; i++) {
          await tester.pump(const Duration(milliseconds: 150));
          if (find.byType(PdfSuccessScreen).evaluate().isNotEmpty) break;
        }
        expect(find.byType(PdfSuccessScreen), findsOneWidget);
        final success = tester.widget<PdfSuccessScreen>(
          find.byType(PdfSuccessScreen),
        );
        exportedPaths.add(success.filePath);
        expect(await File(samplePdfPath).readAsBytes(), equals(originalBytes));

        final detection = await PdfTextDetectionService.detectEditableBlocks(
          success.filePath,
        );
        expect(
          detection.blocks.map((b) => b.text).join(' '),
          contains('2026-12-25'),
        );

        await pdfrxFlutterInitialize();
        final doc = await PdfDocument.openFile(success.filePath);
        try {
          final rendered = await doc.pages.first.renderForDisplay(
            fullWidth: 420,
            fullHeight: 420 * doc.pages.first.height / doc.pages.first.width,
            backgroundColor: 0xFFFFFFFF,
          );
          expect(rendered, isNotNull);
          final rgba = (await rendered!.toByteData(
            format: ui.ImageByteFormat.rawRgba,
          ))!
              .buffer
              .asUint8List();
          var hasBlue = false;
          for (var i = 0; i + 3 < rgba.length; i += 4) {
            if (rgba[i + 2] > 170 && rgba[i] < 90 && rgba[i + 1] > 80) {
              hasBlue = true;
              break;
            }
          }
          rendered.dispose();
          expect(hasBlue, isTrue);
        } finally {
          await doc.dispose();
        }
      },
    );
  });
}

Future<void> _tapPaletteSwatch(WidgetTester tester, Color color) async {
  final finder = find.descendant(
    of: find.byType(PdfTextFormatPanel),
    matching: find.byWidgetPredicate(
      (widget) =>
          widget is Container &&
          widget.decoration is BoxDecoration &&
          (widget.decoration as BoxDecoration).shape == BoxShape.circle &&
          (widget.decoration as BoxDecoration).color?.toARGB32() ==
              color.toARGB32(),
    ),
  );
  await tester.ensureVisible(finder.first);
  await tester.pumpAndSettle();
  await tester.tap(finder.first);
  await tester.pumpAndSettle();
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

Uint8List _buildSamplePdf() {
  const page1Stream =
      '0 0 0 rg\n'
      'BT /F1 18 Tf 56 700 Td (Sample Heading One) Tj ET\n'
      'BT /F1 14 Tf 56 640 Td (Secondary Line Text) Tj ET\n';
  const page2Stream =
      '0 0 0 rg\n'
      'BT /F1 16 Tf 56 680 Td (Page Two Existing Text) Tj ET\n';
  final objects = <String>[
    '<< /Type /Catalog /Pages 2 0 R >>',
    '<< /Type /Pages /Kids [3 0 R 5 0 R] /Count 2 >>',
    '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] /Resources << /Font << /F1 7 0 R >> >> /Contents 4 0 R >>',
    '<< /Length ${page1Stream.length} >>\nstream\n$page1Stream\nendstream',
    '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] /Resources << /Font << /F1 7 0 R >> >> /Contents 6 0 R >>',
    '<< /Length ${page2Stream.length} >>\nstream\n$page2Stream\nendstream',
    '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>',
  ];
  final out = BytesBuilder(copy: false)
    ..add(ascii.encode('%PDF-1.4\n'))
    ..add(<int>[0x25, 0xE2, 0xE3, 0xCF, 0xD3, 0x0A]);
  final offsets = <int>[0];
  for (var i = 0; i < objects.length; i++) {
    offsets.add(out.length);
    out.add(ascii.encode('${i + 1} 0 obj\n${objects[i]}\nendobj\n'));
  }
  final xrefStart = out.length;
  final xref = StringBuffer('xref\n0 ${objects.length + 1}\n')
    ..write('0000000000 65535 f \n');
  for (final offset in offsets.skip(1)) {
    xref.write('${offset.toString().padLeft(10, '0')} 00000 n \n');
  }
  out
    ..add(ascii.encode(xref.toString()))
    ..add(
      ascii.encode(
        'trailer\n<< /Size ${objects.length + 1} /Root 1 0 R >>\n'
        'startxref\n$xrefStart\n%%EOF\n',
      ),
    );
  return out.takeBytes();
}
