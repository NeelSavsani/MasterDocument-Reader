import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:masterdocumentreader/models/pdf_editable_text_block.dart';
import 'package:masterdocumentreader/screens/dashboard_screen.dart';
import 'package:masterdocumentreader/screens/image_tools/pdf_merge_selection_screen.dart';
import 'package:masterdocumentreader/screens/image_tools/pdf_success_screen.dart';
import 'package:masterdocumentreader/screens/image_tools/pdf_text_editor_screen.dart';
import 'package:masterdocumentreader/services/document_scanner_service.dart';
import 'package:masterdocumentreader/services/pdf_text_detection_service.dart';
import 'package:masterdocumentreader/services/pdf_text_edit_export_service.dart';
import 'package:masterdocumentreader/widgets/pdf_text_format_sheet.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdfrx/pdfrx.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late String nativeMixedOrientationPdfPath;
  late Uint8List nativeOriginalBytes;
  late String imageOnlyPdfPath;
  late String scannedColoredPdfPath;
  late String mixedDigitalScannedPdfPath;
  late int runTag;
  final List<String> exportedPaths = <String>[];

  setUpAll(() async {
    final dir = await getTemporaryDirectory();
    runTag = DateTime.now().millisecondsSinceEpoch;

    // 1. Multi-page portrait (page 1, colored header box + 2 native blocks) + landscape (page 2).
    nativeMixedOrientationPdfPath = p.join(dir.path, 'NativeEditSample_$runTag.pdf');
    nativeOriginalBytes = _buildNativeMixedOrientationPdf();
    await File(nativeMixedOrientationPdfPath).writeAsBytes(
      nativeOriginalBytes,
      flush: true,
    );

    // 2. Image-only PDF (graphic shapes with zero readable text).
    final graphicRgb = await _renderGraphicOnlyRgb(width: 600, height: 800);
    imageOnlyPdfPath = p.join(dir.path, 'GraphicOnlySample.pdf');
    await File(imageOnlyPdfPath).writeAsBytes(
      _buildSingleImagePdf(
        widthPts: 612,
        heightPts: 792,
        imageWidth: 600,
        imageHeight: 800,
        rgbBytes: graphicRgb,
      ),
      flush: true,
    );

    // 3. Scanned text on colored cream background (no PDF text objects).
    final scannedRgb = await _renderTextBannerRgb(
      width: 900,
      height: 1100,
      background: const Color(0xFFF3E7C9),
      textColor: const Color(0xFF1A2233),
      lines: const [
        'Scanned Receipt Title',
        'Total Amount USD 450',
      ],
    );
    scannedColoredPdfPath = p.join(dir.path, 'ScannedColoredSample_$runTag.pdf');
    await File(scannedColoredPdfPath).writeAsBytes(
      _buildSingleImagePdf(
        widthPts: 612,
        heightPts: 792,
        imageWidth: 900,
        imageHeight: 1100,
        rgbBytes: scannedRgb,
      ),
      flush: true,
    );

    // 4. Mixed PDF: Page 1 native text + Page 2 scanned text image.
    mixedDigitalScannedPdfPath = p.join(dir.path, 'MixedDigitalScanned_$runTag.pdf');
    await File(mixedDigitalScannedPdfPath).writeAsBytes(
      _buildMixedDigitalAndScannedPdf(
        scannedWidth: 900,
        scannedHeight: 1100,
        scannedRgb: scannedRgb,
      ),
      flush: true,
    );
  });

  tearDownAll(() async {
    for (final path in exportedPaths) {
      try {
        final file = File(path);
        if (await file.exists()) await file.delete();
      } on Object {
        // Best-effort cleanup of test exports.
      }
    }
  });

  group('Edit Text in PDF E2E', () {
    testWidgets(
      'Dashboard Edit Text button opens PDF file selection screen',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData.dark(),
            home: const DashboardScreen(),
          ),
        );
        await tester.pumpAndSettle();

        final editTextFinder = find.text('Edit Text');
        expect(editTextFinder, findsOneWidget);
        await tester.ensureVisible(editTextFinder);
        await tester.pumpAndSettle();
        await tester.tap(editTextFinder);
        await tester.pumpAndSettle();

        expect(find.byType(PdfMergeSelectionScreen), findsOneWidget);
        final selectionScreen = tester.widget<PdfMergeSelectionScreen>(
          find.byType(PdfMergeSelectionScreen),
        );
        expect(selectionScreen.singleSelection, isTrue);
        expect(selectionScreen.editTextPdfMode, isTrue);
      },
    );

    testWidgets(
      'Image-only PDF triggers exact "No editing text found" warning and blocks empty editor',
      (tester) async {
        final detection = await PdfTextDetectionService.detectEditableBlocks(
          imageOnlyPdfPath,
        );
        expect(detection.hasEditableText, isFalse);

        // Verify selection screen shows the exact required dialog when an
        // unreadable graphic-only PDF is selected.
        final previous = DocumentScannerService.documentsNotifier.value;
        try {
          await tester.pumpWidget(
            MaterialApp(
              theme: ThemeData.dark(),
              home: const PdfMergeSelectionScreen(
                singleSelection: true,
                editTextPdfMode: true,
              ),
            ),
          );
          await tester.pumpAndSettle();

          DocumentScannerService.documentsNotifier.value = [
            SupportedDocument(
              path: imageOnlyPdfPath,
              name: 'GraphicOnlySample.pdf',
              category: 'pdf',
              sizeBytes: await File(imageOnlyPdfPath).length(),
              modified: DateTime.now(),
            ),
          ];
          await tester.pumpAndSettle();

          await tester.tap(find.text('GraphicOnlySample.pdf'));
          await tester.pump(const Duration(milliseconds: 200));
          for (var i = 0; i < 60; i++) {
            await tester.pump(const Duration(milliseconds: 100));
            if (find
                .text('No editing text found. Please select another file')
                .evaluate()
                .isNotEmpty) {
              break;
            }
          }

          expect(
            find.text('No editing text found. Please select another file'),
            findsOneWidget,
          );
          expect(find.byType(PdfTextEditorScreen), findsNothing);

          await tester.tap(find.text('OK'));
          await tester.pumpAndSettle();
          expect(find.byType(PdfMergeSelectionScreen), findsOneWidget);
        } finally {
          DocumentScannerService.documentsNotifier.value = previous;
        }
      },
    );

    testWidgets(
      'Native PDF: selection, floating toolbar, all bottom & Format Sheet controls, Undo/Redo, zoom, landscape page & export',
      (tester) async {
        final detection = await PdfTextDetectionService.detectEditableBlocks(
          nativeMixedOrientationPdfPath,
        );
        expect(detection.hasEditableText, isTrue);
        expect(detection.pageCount, 2);
        expect(detection.nativePageCount, 2);
        expect(detection.ocrPageCount, 0);
        // Should extract distinct blocks rather than collapsing the whole page.
        expect(
          detection.blocks.where((b) => b.pageIndex == 0).length,
          greaterThanOrEqualTo(2),
        );
        expect(
          detection.blocks.where((b) => b.pageIndex == 1).length,
          greaterThanOrEqualTo(1),
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData.dark(),
            home: PdfTextEditorScreen(
              filePath: nativeMixedOrientationPdfPath,
              fileName: 'NativeEditSample_$runTag.pdf',
              initialBlocks: detection.blocks,
              pageCount: detection.pageCount,
            ),
          ),
        );
        await _pumpUntilPdfReady(tester);

        // Header shows filename, no unnecessary buttons initially, bottom toolbar hidden.
        expect(find.text('NativeEditSample_$runTag.pdf'), findsOneWidget);
        expect(find.text('T+'), findsNothing);
        expect(find.text('T-'), findsNothing);
        expect(find.text('Done'), findsNothing);

        final firstBlock = detection.blocks.firstWhere((b) => b.pageIndex == 0);
        final page1Block = detection.blocks.firstWhere((b) => b.pageIndex == 1);

        // Tap first block on page 1 to select it.
        await _tapBlock(tester, firstBlock);

        // Verify exact floating toolbar actions: Edit Text, Copy, Delete.
        expect(find.byTooltip('Edit Text'), findsOneWidget);
        expect(find.byTooltip('Copy'), findsOneWidget);
        expect(find.byTooltip('Delete'), findsOneWidget);

        // Verify all 5 bottom editing toolbar controls.
        expect(find.byTooltip('Keyboard'), findsOneWidget);
        expect(find.text('T+'), findsOneWidget);
        expect(find.text('T-'), findsOneWidget);
        expect(find.byTooltip('Text color'), findsOneWidget);
        expect(find.byTooltip('Format'), findsOneWidget);

        // Copy places text into clipboard and preserves selection.
        await Clipboard.setData(const ClipboardData(text: ''));
        await tester.tap(find.byTooltip('Copy'));
        await tester.pumpAndSettle();
        ClipboardData? clip;
        for (var i = 0; i < 12; i++) {
          clip = await Clipboard.getData(Clipboard.kTextPlain);
          if (clip?.text == firstBlock.originalText) break;
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(clip?.text, equals(firstBlock.originalText));
        expect(find.text('T+'), findsOneWidget);

        // Edit Text modifies content in preview immediately.
        await tester.tap(find.byTooltip('Edit Text'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), 'Updated Header Block');
        await tester.tap(find.text('Apply'));
        await tester.pumpAndSettle();
        expect(find.text('Updated Header Block'), findsOneWidget);
        expect(find.text('Done'), findsOneWidget);

        // Increase & decrease font size via T+ / T-.
        await tester.tap(find.text('T+'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('T+'));
        await tester.pumpAndSettle();
        final enlargedText = tester.widget<Text>(find.text('Updated Header Block'));
        final enlargedSize = enlargedText.style!.fontSize!;
        await tester.tap(find.text('T-'));
        await tester.pumpAndSettle();
        final reducedText = tester.widget<Text>(find.text('Updated Header Block'));
        expect(reducedText.style!.fontSize!, lessThan(enlargedSize));

        // Open horizontal Text Color palette & pick Red swatch while keeping selection.
        await tester.tap(find.byTooltip('Text color'));
        await tester.pumpAndSettle();
        await _tapPaletteSwatch(tester, const Color(0xFFE53935));
        final redPreview = tester.widget<Text>(find.text('Updated Header Block'));
        expect(redPreview.style!.color, equals(const Color(0xFFE53935)));
        expect(find.byTooltip('Format'), findsOneWidget);

        // Open Format Controller Sheet (Aa + alignment).
        await tester.tap(find.byTooltip('Format'));
        await tester.pumpAndSettle();
        expect(find.byType(PdfTextFormatSheet), findsOneWidget);
        expect(find.text('Format'), findsOneWidget);
        expect(find.byTooltip('Close format panel'), findsOneWidget);

        // Change font family to Serif, combine Bold + Italic + Underline + Strikethrough,
        // and switch through all 4 alignments ending on Justify.
        await tester.tap(find.byType(DropdownButton<String>));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Serif').last);
        await tester.pumpAndSettle();

        for (final tooltip in const [
          'Bold',
          'Italic',
          'Underline',
          'Strikethrough',
        ]) {
          await tester.tap(find.byTooltip(tooltip));
          await tester.pumpAndSettle();
        }
        for (final alignTooltip in const [
          'Align center',
          'Align right',
          'Justify',
          'Align left',
          'Align center',
        ]) {
          await tester.tap(find.byTooltip(alignTooltip));
          await tester.pumpAndSettle();
        }

        // Close Format Sheet -> selection must remain active!
        await tester.tap(find.byTooltip('Close format panel'));
        await tester.pumpAndSettle();
        expect(find.byType(PdfTextFormatSheet), findsNothing);
        expect(find.byTooltip('Edit Text'), findsOneWidget);

        final formattedPreview = tester.widget<Text>(
          find.text('Updated Header Block'),
        );
        expect(formattedPreview.style!.fontFamily, equals(PdfEditableFonts.serif));
        expect(formattedPreview.style!.fontWeight, equals(FontWeight.bold));
        expect(formattedPreview.style!.fontStyle, equals(FontStyle.italic));
        expect(formattedPreview.textAlign, equals(TextAlign.center));

        // Undo and Redo preserve formatting history.
        await tester.tap(find.byTooltip('Undo'));
        await tester.pumpAndSettle();
        expect(
          tester.widget<Text>(find.text('Updated Header Block')).textAlign,
          equals(TextAlign.left),
        );
        await tester.tap(find.byTooltip('Redo'));
        await tester.pumpAndSettle();
        expect(
          tester.widget<Text>(find.text('Updated Header Block')).textAlign,
          equals(TextAlign.center),
        );

        // Pinch zoom + scroll to page 2 (landscape) and verify selection & Delete work while zoomed.
        final viewerFinder = find.byType(PdfViewer);
        final viewer = tester.widget<PdfViewer>(viewerFinder);
        final pdfController = viewer.controller!;
        final baseZoom = pdfController.currentZoom;
        final center = tester.getCenter(viewerFinder);
        final f1 = await tester.startGesture(center + const Offset(-25, 0));
        final f2 = await tester.startGesture(center + const Offset(25, 0));
        await tester.pump();
        await f1.moveBy(const Offset(-55, 0));
        await f2.moveBy(const Offset(55, 0));
        await tester.pump();
        await f1.up();
        await f2.up();
        await tester.pumpAndSettle();
        expect(pdfController.currentZoom, greaterThan(baseZoom * 1.2));

        await pdfController.goToPage(pageNumber: 2, duration: Duration.zero);
        await tester.pumpAndSettle();
        await _tapBlock(tester, page1Block);
        expect(find.byTooltip('Delete'), findsOneWidget);
        await tester.tap(find.byTooltip('Delete'));
        await tester.pumpAndSettle();

        // Tap Done -> exports *_Edited.pdf without altering original PDF.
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
        expect(success.fileName, contains('NativeEditSample_${runTag}_Edited'));
        expect(await File(success.filePath).exists(), isTrue);

        // Original PDF must remain byte-for-byte unchanged.
        expect(
          await File(nativeMixedOrientationPdfPath).readAsBytes(),
          equals(nativeOriginalBytes),
        );

        // Re-inspect exported PDF: updated text is present, deleted text is absent,
        // and both portrait (page 1) and landscape (page 2) dimensions remain intact.
        final reDetected = await PdfTextDetectionService.detectEditableBlocks(
          success.filePath,
        );
        expect(reDetected.pageCount, 2);
        final exportedDoc = await PdfDocument.openFile(success.filePath);
        try {
          expect(exportedDoc.pages[0].width, closeTo(612, 1));
          expect(exportedDoc.pages[0].height, closeTo(792, 1));
          expect(exportedDoc.pages[1].width, closeTo(792, 1));
          expect(exportedDoc.pages[1].height, closeTo(612, 1));
        } finally {
          await exportedDoc.dispose();
        }
        final page0Text = reDetected.blocks
            .where((b) => b.pageIndex == 0)
            .map((b) => b.text)
            .join(' ');
        final page1Text = reDetected.blocks
            .where((b) => b.pageIndex == 1)
            .map((b) => b.text)
            .join(' ');
        expect(page0Text, contains('Updated Header Block'));
        expect(page1Text, isNot(contains(page1Block.originalText)));
      },
    );

    testWidgets(
      'Scanned PDF with colored background & Mixed PDF run OCR fallback, reconstruct background, and export',
      (tester) async {
        // A. Pure scanned PDF with cream colored background.
        final scannedResult = await PdfTextDetectionService.detectEditableBlocks(
          scannedColoredPdfPath,
        );
        expect(scannedResult.hasEditableText, isTrue);
        expect(scannedResult.ocrPageCount, 1);
        final scannedBlock = scannedResult.blocks.first;
        // Reconstructed background should reflect cream (warm, high red > blue, not blank white unless close, definitely not dark).
        expect((scannedBlock.reconstructedBgColor.r * 255).round(), greaterThan(220));
        expect(
          (scannedBlock.reconstructedBgColor.r * 255).round() -
              (scannedBlock.reconstructedBgColor.b * 255).round(),
          greaterThan(15),
        );

        final editedScanned = scannedBlock.copyWith(text: 'Edited OCR Title');
        final tempExportPath = await PdfTextEditExportService.saveEditedCopy(
          sourcePath: scannedColoredPdfPath,
          pageCount: scannedResult.pageCount,
          blocks: [editedScanned],
        );
        exportedPaths.add(tempExportPath);
        expect(
          p.basename(tempExportPath),
          contains('ScannedColoredSample_${runTag}_Edited'),
        );
        final reScanned = await PdfTextDetectionService.detectEditableBlocks(
          tempExportPath,
        );
        expect(
          reScanned.blocks.map((b) => b.text).join(' '),
          contains('Edited OCR Title'),
        );

        // B. Mixed digital (page 1) + scanned (page 2) PDF.
        final mixedResult = await PdfTextDetectionService.detectEditableBlocks(
          mixedDigitalScannedPdfPath,
        );
        expect(mixedResult.pageCount, 2);
        expect(mixedResult.nativePageCount, 1);
        expect(mixedResult.ocrPageCount, 1);
        expect(mixedResult.blocks.any((b) => b.pageIndex == 0 && !b.isOcr), isTrue);
        expect(mixedResult.blocks.any((b) => b.pageIndex == 1 && b.isOcr), isTrue);
      },
    );
  });
}

Future<void> _tapBlock(WidgetTester tester, PdfEditableTextBlock block) async {
  final viewer = tester.widget<PdfViewer>(find.byType(PdfViewer));
  final controller = viewer.controller!;
  final pageLayout = controller.layout.pageLayouts[block.pageIndex];
  final docCenter = Offset(
    pageLayout.left + (block.x + block.width / 2) * pageLayout.width,
    pageLayout.top + (block.y + block.height / 2) * pageLayout.height,
  );
  final globalPoint = controller.documentToGlobal(docCenter);
  expect(globalPoint, isNotNull);
  await tester.tapAt(globalPoint!);
  await tester.pumpAndSettle();
}

Future<void> _tapPaletteSwatch(WidgetTester tester, Color color) async {
  final finder = find.byWidgetPredicate(
    (widget) =>
        widget is Container &&
        widget.decoration is BoxDecoration &&
        (widget.decoration as BoxDecoration).shape == BoxShape.circle &&
        (widget.decoration as BoxDecoration).color?.toARGB32() ==
            color.toARGB32(),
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

Uint8List _buildNativeMixedOrientationPdf() {
  const page1Stream =
      '0.12 0.28 0.56 rg 40 690 520 55 re f\n'
      '1 1 1 rg\n'
      'BT /F1 20 Tf 56 710 Td (Company Banner Heading) Tj ET\n'
      '0 0 0 rg\n'
      'BT /F2 13 Tf 56 620 Td (First body paragraph line one.) Tj ET\n'
      'BT /F2 13 Tf 56 602 Td (Second line of first paragraph.) Tj ET\n';
  const page2Stream =
      '0 0 0 rg\n'
      'BT /F1 16 Tf 72 520 Td (Landscape Section Text) Tj ET\n';

  final objects = <String>[
    '<< /Type /Catalog /Pages 2 0 R >>',
    '<< /Type /Pages /Kids [3 0 R 5 0 R] /Count 2 >>',
    '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] /Resources << /Font << /F1 7 0 R /F2 8 0 R >> >> /Contents 4 0 R >>',
    '<< /Length ${page1Stream.length} >>\nstream\n$page1Stream\nendstream',
    '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 792 612] /Resources << /Font << /F1 7 0 R /F2 8 0 R >> >> /Contents 6 0 R >>',
    '<< /Length ${page2Stream.length} >>\nstream\n$page2Stream\nendstream',
    '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>',
    '<< /Type /Font /Subtype /Type1 /BaseFont /Times-Roman >>',
  ];
  return _assemblePdfObjects(objects);
}

Uint8List _buildSingleImagePdf({
  required double widthPts,
  required double heightPts,
  required int imageWidth,
  required int imageHeight,
  required Uint8List rgbBytes,
}) {
  final compressed = zlib.encode(rgbBytes);
  final streamCmd = '$widthPts 0 0 $heightPts 0 0 cm /Im0 Do';
  final header = BytesBuilder(copy: false);
  final objects = <Uint8List>[
    ascii.encode('<< /Type /Catalog /Pages 2 0 R >>'),
    ascii.encode('<< /Type /Pages /Kids [3 0 R] /Count 1 >>'),
    ascii.encode(
      '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 $widthPts $heightPts] '
      '/Resources << /XObject << /Im0 5 0 R >> >> /Contents 4 0 R >>',
    ),
    ascii.encode(
      '<< /Length ${streamCmd.length} >>\nstream\n$streamCmd\nendstream',
    ),
    (BytesBuilder(copy: false)
          ..add(
            ascii.encode(
              '<< /Type /XObject /Subtype /Image /Width $imageWidth /Height $imageHeight '
              '/ColorSpace /DeviceRGB /BitsPerComponent 8 /Filter /FlateDecode '
              '/Length ${compressed.length} >>\nstream\n',
            ),
          )
          ..add(compressed)
          ..add(ascii.encode('\nendstream')))
        .takeBytes(),
  ];

  header
    ..add(ascii.encode('%PDF-1.4\n'))
    ..add(<int>[0x25, 0xE2, 0xE3, 0xCF, 0xD3, 0x0A]);
  final offsets = <int>[0];
  for (var i = 0; i < objects.length; i++) {
    offsets.add(header.length);
    header
      ..add(ascii.encode('${i + 1} 0 obj\n'))
      ..add(objects[i])
      ..add(ascii.encode('\nendobj\n'));
  }
  final xrefStart = header.length;
  final xref = StringBuffer('xref\n0 ${objects.length + 1}\n')
    ..write('0000000000 65535 f \n');
  for (final offset in offsets.skip(1)) {
    xref.write('${offset.toString().padLeft(10, '0')} 00000 n \n');
  }
  header
    ..add(ascii.encode(xref.toString()))
    ..add(
      ascii.encode(
        'trailer\n<< /Size ${objects.length + 1} /Root 1 0 R >>\n'
        'startxref\n$xrefStart\n%%EOF\n',
      ),
    );
  return header.takeBytes();
}

Uint8List _buildMixedDigitalAndScannedPdf({
  required int scannedWidth,
  required int scannedHeight,
  required Uint8List scannedRgb,
}) {
  const nativeStream =
      '0 0 0 rg\nBT /F1 16 Tf 64 700 Td (Digital Page One Heading) Tj ET\n';
  const scanCmd = '612 0 0 792 0 0 cm /Im0 Do';
  final compressed = zlib.encode(scannedRgb);

  final objects = <Uint8List>[
    ascii.encode('<< /Type /Catalog /Pages 2 0 R >>'),
    ascii.encode('<< /Type /Pages /Kids [3 0 R 5 0 R] /Count 2 >>'),
    ascii.encode(
      '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] '
      '/Resources << /Font << /F1 7 0 R >> >> /Contents 4 0 R >>',
    ),
    ascii.encode(
      '<< /Length ${nativeStream.length} >>\nstream\n$nativeStream\nendstream',
    ),
    ascii.encode(
      '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] '
      '/Resources << /XObject << /Im0 8 0 R >> >> /Contents 6 0 R >>',
    ),
    ascii.encode(
      '<< /Length ${scanCmd.length} >>\nstream\n$scanCmd\nendstream',
    ),
    ascii.encode('<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>'),
    (BytesBuilder(copy: false)
          ..add(
            ascii.encode(
              '<< /Type /XObject /Subtype /Image /Width $scannedWidth /Height $scannedHeight '
              '/ColorSpace /DeviceRGB /BitsPerComponent 8 /Filter /FlateDecode '
              '/Length ${compressed.length} >>\nstream\n',
            ),
          )
          ..add(compressed)
          ..add(ascii.encode('\nendstream')))
        .takeBytes(),
  ];

  final out = BytesBuilder(copy: false)
    ..add(ascii.encode('%PDF-1.4\n'))
    ..add(<int>[0x25, 0xE2, 0xE3, 0xCF, 0xD3, 0x0A]);
  final offsets = <int>[0];
  for (var i = 0; i < objects.length; i++) {
    offsets.add(out.length);
    out
      ..add(ascii.encode('${i + 1} 0 obj\n'))
      ..add(objects[i])
      ..add(ascii.encode('\nendobj\n'));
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

Uint8List _assemblePdfObjects(List<String> objects) {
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

Future<Uint8List> _renderGraphicOnlyRgb({
  required int width,
  required int height,
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawRect(
    Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
    Paint()..color = const Color(0xFFFFFFFF),
  );
  canvas.drawCircle(
    Offset(width / 2, height / 2),
    110,
    Paint()..color = const Color(0xFF3F51B5),
  );
  final picture = recorder.endRecording();
  final image = await picture.toImage(width, height);
  final rgba = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  image.dispose();
  return _rgbaToRgb(rgba!.buffer.asUint8List());
}

Future<Uint8List> _renderTextBannerRgb({
  required int width,
  required int height,
  required Color background,
  required Color textColor,
  required List<String> lines,
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawRect(
    Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
    Paint()..color = background,
  );
  for (var i = 0; i < lines.length; i++) {
    final builder = ui.ParagraphBuilder(
      ui.ParagraphStyle(fontSize: 42, fontWeight: FontWeight.w600),
    )
      ..pushStyle(ui.TextStyle(color: textColor))
      ..addText(lines[i]);
    final paragraph = builder.build()
      ..layout(ui.ParagraphConstraints(width: width - 120));
    canvas.drawParagraph(paragraph, Offset(60, 140.0 + i * 110));
  }
  final picture = recorder.endRecording();
  final image = await picture.toImage(width, height);
  final rgba = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  image.dispose();
  return _rgbaToRgb(rgba!.buffer.asUint8List());
}

Uint8List _rgbaToRgb(Uint8List rgba) {
  final pixelCount = rgba.length ~/ 4;
  final rgb = Uint8List(pixelCount * 3);
  for (var i = 0; i < pixelCount; i++) {
    rgb[i * 3] = rgba[i * 4];
    rgb[i * 3 + 1] = rgba[i * 4 + 1];
    rgb[i * 3 + 2] = rgba[i * 4 + 2];
  }
  return rgb;
}
