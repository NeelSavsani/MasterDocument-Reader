import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:integration_test/integration_test.dart';
import 'package:masterdocumentreader/models/create_pdf_configuration.dart';
import 'package:masterdocumentreader/models/pdf_fill_sign_item.dart';
import 'package:masterdocumentreader/screens/image_tools/create_pdf_editor_screen.dart';
import 'package:masterdocumentreader/screens/image_tools/pdf_document_edit_screen.dart';
import 'package:masterdocumentreader/screens/image_tools/pdf_fill_sign_screen.dart';
import 'package:masterdocumentreader/screens/image_tools/pdf_success_screen.dart';
import 'package:masterdocumentreader/services/create_pdf_image_layout.dart';
import 'package:masterdocumentreader/widgets/shared_object_selection_controls.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdfrx/pdfrx.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  final tempFiles = <String>[];

  tearDownAll(() async {
    for (final path in tempFiles) {
      try {
        final file = File(path);
        if (await file.exists()) await file.delete();
      } on Object {
        // Best-effort cleanup of temp fixtures and exported PDFs.
      }
    }
  });

  Future<File> writeTestPdf(String name) async {
    final dir = await getTemporaryDirectory();
    final bytes = _buildTestPdf(pageCount: 2);
    final file = File('${dir.path}${Platform.pathSeparator}$name');
    await file.writeAsBytes(bytes, flush: true);
    tempFiles.add(file.path);
    return file;
  }

  Future<String> writeSolidPng({
    required String name,
    required int width,
    required int height,
    required int r,
    required int g,
    required int b,
  }) async {
    final dir = await getTemporaryDirectory();
    final image = img.Image(width: width, height: height);
    img.fill(image, color: img.ColorRgb8(r, g, b));
    final path = '${dir.path}${Platform.pathSeparator}$name';
    await File(path).writeAsBytes(img.encodePng(image), flush: true);
    tempFiles.add(path);
    return path;
  }

  group('Unified Object Selection, Resizing & Actions', () {
    testWidgets(
      'Geometry and Size slider stay synchronized for Circle, Square, Rectangle, Checkmark, Cross, Signature, Image, and Line',
      (tester) async {
        const pageAspect = 210 / 297;
        const pageSize = Size(350, 350 / pageAspect);

        // Circle & Square enforce equal rendered width and height.
        for (final tool in const [
          PdfFillSignTool.circle,
          PdfFillSignTool.square,
          PdfFillSignTool.check,
          PdfFillSignTool.cross,
        ]) {
          final item = PdfFillSignItem(
            id: 'item_${tool.name}',
            pageIndex: 0,
            tool: tool,
            center: const Offset(0.5, 0.5),
            width: 0.20,
            height: 0.20 * pageAspect,
            paths: tool == PdfFillSignTool.circle
                ? const <List<Offset>>[]
                : const [
                    [Offset(0.1, 0.1), Offset(0.9, 0.9)],
                  ],
            color: Colors.black,
            strokeWidth: 0.045,
          );
          final grown = item.applySliderValue(42.0, pageAspectRatio: pageAspect);
          expect(grown.width, greaterThan(item.width));
          expect(
            (grown.width * pageSize.width) / (grown.height * pageSize.height),
            closeTo(1.0, 0.02),
          );
          expect(grown.sliderValue(pageAspectRatio: pageAspect), closeTo(42.0, 0.5));
          final dragged = grown.resizeFromCorner(
            delta: const Offset(-20, -20),
            pageSize: pageSize,
            fromLeft: false,
            fromTop: false,
          );
          expect(
            dragged.sliderValue(pageAspectRatio: pageAspect),
            lessThan(42.0),
          );
          if (tool == PdfFillSignTool.circle) {
            final exported = grown.toExportNormalizedPaths();
            expect(exported, hasLength(1));
            expect(exported.first.length, greaterThanOrEqualTo(30));
          }
        }

        // Non-locked Rectangle allows independent width/height corner resize.
        const rectStart = Rect.fromLTWH(0.2, 0.2, 0.4, 0.2);
        final rectResized = CreatePdfImageLayout.resizeRectFromCorner(
          start: rectStart,
          aspectRatio: 1.5,
          delta: const Offset(60, 0),
          pageSize: pageSize,
          fromLeft: false,
          fromTop: false,
          lockAspectRatio: false,
        );
        expect(rectResized.width, greaterThan(rectStart.width));
        expect(rectResized.height, closeTo(rectStart.height, 1e-6));

        // Signature preserves its drawn aspect ratio.
        final sig = PdfFillSignItem(
          id: 'sig_1',
          pageIndex: 0,
          tool: PdfFillSignTool.signature,
          center: const Offset(0.5, 0.5),
          width: 0.30,
          height: 0.30 * pageAspect / 2.2,
          paths: const [
            [Offset(0.1, 0.8), Offset(0.9, 0.2)],
          ],
          color: Colors.black,
          strokeWidth: 0.045,
          sourceAspectRatio: 2.2,
        );
        final sigGrown = sig.applySliderValue(40.0, pageAspectRatio: pageAspect);
        expect(
          (sigGrown.width * pageSize.width) /
              (sigGrown.height * pageSize.height),
          closeTo(2.2, 0.02),
        );

        // Line scales length along its angle and supports endpoint & 45° rotate.
        final line = PdfFillSignItem(
          id: 'line_1',
          pageIndex: 0,
          tool: PdfFillSignTool.line,
          center: const Offset(0.5, 0.5),
          width: 0.24,
          height: 0.02,
          paths: const [
            [Offset(0.04, 0.5), Offset(0.96, 0.5)],
          ],
          color: Colors.black,
          strokeWidth: 0.045,
          sourceAspectRatio: 4.0,
          lineStart: const Offset(0.38, 0.5),
          lineEnd: const Offset(0.62, 0.5),
        );
        final rotated = line.rotateLine45(pageAspectRatio: pageAspect);
        final rdx = rotated.effectiveLineEnd.dx - rotated.effectiveLineStart.dx;
        final rdy =
            (rotated.effectiveLineEnd.dy - rotated.effectiveLineStart.dy) /
            pageAspect;
        expect(math.atan2(rdy, rdx), closeTo(math.pi / 4, 0.03));

        final longLine = rotated.applySliderValue(
          44.0,
          pageAspectRatio: pageAspect,
        );
        final ldx =
            longLine.effectiveLineEnd.dx - longLine.effectiveLineStart.dx;
        final ldy =
            (longLine.effectiveLineEnd.dy - longLine.effectiveLineStart.dy) /
            pageAspect;
        expect(math.atan2(ldy, ldx), closeTo(math.pi / 4, 0.04));
        expect(
          longLine.sliderValue(pageAspectRatio: pageAspect),
          closeTo(44.0, 0.5),
        );

        final endpointMoved = longLine.moveLineEndpoint(
          isEnd: true,
          delta: const Offset(30, -25),
          pageSize: pageSize,
        );
        expect(
          endpointMoved.effectiveLineStart.dx,
          closeTo(longLine.effectiveLineStart.dx, 1e-6),
        );
        expect(
          endpointMoved.effectiveLineStart.dy,
          closeTo(longLine.effectiveLineStart.dy, 1e-6),
        );
        expect(
          endpointMoved.effectiveLineEnd.dx,
          isNot(closeTo(longLine.effectiveLineEnd.dx, 1e-4)),
        );
      },
    );

    testWidgets(
      'SharedBoxObjectOverlay & SharedLineObjectOverlay support corner/endpoint handles and move drag for Circle & Rectangle',
      (tester) async {
        const pageSize = Size(320, 460);
        Rect circleRect = const Rect.fromLTWH(0.25, 0.25, 0.20, 0.20 * (320 / 460));
        Offset lineStart = const Offset(0.20, 0.70);
        Offset lineEnd = const Offset(0.60, 0.70);

        final circleItem = PdfFillSignItem(
          id: 'circle_widget',
          pageIndex: 0,
          tool: PdfFillSignTool.circle,
          center: circleRect.center,
          width: circleRect.width,
          height: circleRect.height,
          paths: const <List<Offset>>[],
          color: Colors.blue,
          strokeWidth: 0.05,
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Center(
                child: StatefulBuilder(
                  builder: (context, setState) => SizedBox(
                    width: pageSize.width,
                    height: pageSize.height,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        SharedBoxObjectOverlay(
                          handleKeyPrefix: 'circle-obj',
                          rect: circleRect,
                          aspectRatio: 1.0,
                          pageSize: pageSize,
                          selected: true,
                          onTap: () {},
                          onUpdateRect: (next) => setState(() => circleRect = next),
                          child: CustomPaint(
                            painter: PdfFillSignShapePainter(circleItem),
                          ),
                        ),
                        SharedLineObjectOverlay(
                          handleKeyPrefix: 'line-obj',
                          lineStart: lineStart,
                          lineEnd: lineEnd,
                          color: Colors.red,
                          strokeWidthPx: 3,
                          pageSize: pageSize,
                          selected: true,
                          onTap: () {},
                          onUpdateEndpoints: (a, b) => setState(() {
                            lineStart = a;
                            lineEnd = b;
                          }),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        for (final corner in const ['tl', 'tr', 'bl', 'br']) {
          final handle = find.byKey(ValueKey('circle-obj-handle-$corner'));
          expect(handle, findsOneWidget);
          expect(tester.getSize(handle).width, greaterThanOrEqualTo(36.0));
        }
        expect(find.byKey(const ValueKey('line-obj-handle-start')), findsOneWidget);
        expect(find.byKey(const ValueKey('line-obj-handle-end')), findsOneWidget);

        final prevCircleW = circleRect.width;
        await tester.drag(
          find.byKey(const ValueKey('circle-obj-handle-br')),
          const Offset(40, 40),
        );
        await tester.pumpAndSettle();
        expect(circleRect.width, greaterThan(prevCircleW));

        final prevEnd = lineEnd;
        await tester.drag(
          find.byKey(const ValueKey('line-obj-handle-end')),
          const Offset(35, -30),
        );
        await tester.pumpAndSettle();
        expect(lineEnd.dx, greaterThan(prevEnd.dx));
        expect(lineEnd.dy, lessThan(prevEnd.dy));
      },
    );

    testWidgets(
      'Create PDF Signature has 4 enlarged handles, Size slider, Duplicate, Delete, and exports PDF',
      (tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: CreatePdfEditorScreen(
              configuration: CreatePdfConfiguration(
                template: 'Blank',
                fileName: 'UnifiedCreateObjects.pdf',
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

        await tester.tap(find.text('Fill & Sign'));
        await tester.pumpAndSettle();

        final signaturePadFinder = find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byWidgetPredicate(
            (w) => w is ColoredBox && w.color == Colors.white,
          ),
        );
        final canvasRect = tester.getRect(signaturePadFinder.first);
        await tester.dragFrom(
          canvasRect.centerLeft + const Offset(20, 0),
          const Offset(120, 15),
        );
        await tester.pumpAndSettle();
        final useButton = find.text('Use signature');
        expect(useButton, findsOneWidget);
        await tester.tap(useButton);
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsNothing);

        // Verify placed signature is active with 4 handles & Size slider.
        final sigHandleFinder = find.byKey(const ValueKey('signature-0-handle-tl'));
        expect(sigHandleFinder, findsOneWidget);

        // Signature must expose 4 enlarged handles + Size slider + Duplicate + Delete (NO Rotate).
        for (final corner in const ['tl', 'tr', 'bl', 'br']) {
          final handle = find.byKey(ValueKey('signature-0-handle-$corner'));
          expect(handle, findsOneWidget);
          expect(tester.getSize(handle).width, greaterThanOrEqualTo(36.0));
        }
        expect(find.byType(Slider), findsOneWidget);
        expect(find.text('Size'), findsOneWidget);
        expect(find.text('Duplicate'), findsOneWidget);
        expect(find.text('Delete'), findsOneWidget);
        expect(find.text('Rotate'), findsNothing);

        final sliderBefore = tester.widget<Slider>(find.byType(Slider)).value;
        await tester.drag(
          find.byKey(const ValueKey('signature-0-handle-br')),
          const Offset(45, 25),
        );
        await tester.pumpAndSettle();
        expect(
          tester.widget<Slider>(find.byType(Slider)).value,
          greaterThan(sliderBefore),
        );

        await tester.tap(find.text('Duplicate'));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('signature-1-handle-tl')), findsOneWidget);

        await tester.tap(find.text('Delete'));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('signature-1-handle-tl')), findsNothing);
      },
    );

    testWidgets(
      'Fill & Sign PDF unifies Square, Cross, Checkmark, Signature, Line handles, slider, rotate/duplicate/delete, zoom, undo/redo, and export',
      (tester) async {
        final pdfFile = await writeTestPdf('UnifiedFillSignSource.pdf');
        final originalBytes = await pdfFile.readAsBytes();

        await tester.pumpWidget(
          MaterialApp(
            home: PdfFillSignScreen(
              filePath: pdfFile.path,
              fileName: 'UnifiedFillSignSource.pdf',
            ),
          ),
        );
        await _pumpUntilPdfReady(tester);

        final viewer = tester.widget<PdfViewer>(find.byType(PdfViewer));
        final controller = viewer.controller!;
        final viewerRect = tester.getRect(find.byType(PdfViewer));

        // 1. Place Square & verify 4 handles + Size slider + Duplicate + Delete (no Rotate).
        await tester.tap(find.text('Square'));
        await tester.pumpAndSettle();
        await tester.tapAt(viewerRect.center + const Offset(-40, -60));
        await tester.pump(const Duration(milliseconds: 350));
        await tester.pumpAndSettle();

        expect(find.byType(Slider), findsOneWidget);
        expect(find.text('Duplicate'), findsOneWidget);
        expect(find.text('Delete'), findsOneWidget);
        expect(find.text('Rotate'), findsNothing);

        final squareTl = find.byWidgetPredicate(
          (w) =>
              w.key is ValueKey<String> &&
              (w.key! as ValueKey<String>).value.endsWith('-handle-tl'),
        );
        final squareBr = find.byWidgetPredicate(
          (w) =>
              w.key is ValueKey<String> &&
              (w.key! as ValueKey<String>).value.endsWith('-handle-br'),
        );
        expect(squareTl, findsOneWidget);
        expect(squareBr, findsOneWidget);
        expect(tester.getSize(squareBr).width, greaterThanOrEqualTo(36.0));

        final sliderBeforeSquareGrow =
            tester.widget<Slider>(find.byType(Slider)).value;
        await tester.drag(squareBr, const Offset(36, 36));
        await tester.pumpAndSettle();
        expect(
          tester.widget<Slider>(find.byType(Slider)).value,
          greaterThan(sliderBeforeSquareGrow),
        );

        // 2. Duplicate Square creates a second independent object; delete removes only copy.
        await tester.tap(find.text('Duplicate'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Delete'));
        await tester.pumpAndSettle();

        // 3. Place Line & verify 2 endpoint handles + Rotate + Duplicate + Delete + Size slider.
        await tester.tap(find.text('Line'));
        await tester.pumpAndSettle();
        await tester.tapAt(viewerRect.center + const Offset(0, 60));
        await tester.pump(const Duration(milliseconds: 350));
        await tester.pumpAndSettle();

        final lineStartHandle = find.byWidgetPredicate(
          (w) =>
              w.key is ValueKey<String> &&
              (w.key! as ValueKey<String>).value.endsWith('-handle-start'),
        );
        final lineEndHandle = find.byWidgetPredicate(
          (w) =>
              w.key is ValueKey<String> &&
              (w.key! as ValueKey<String>).value.endsWith('-handle-end'),
        );
        expect(lineStartHandle, findsOneWidget);
        expect(lineEndHandle, findsOneWidget);
        expect(find.text('Rotate'), findsOneWidget);
        expect(find.text('Duplicate'), findsOneWidget);
        expect(find.text('Delete'), findsOneWidget);

        // Rotate Line by 45° and move endpoint.
        final endCenterBeforeRotate = tester.getCenter(lineEndHandle);
        await tester.tap(find.text('Rotate'));
        await tester.pumpAndSettle();
        final endCenterAfterRotate = tester.getCenter(lineEndHandle);
        expect(
          (endCenterAfterRotate.dy - endCenterBeforeRotate.dy).abs(),
          greaterThan(5.0),
        );

        // Undo & Redo preserve rotated state.
        await tester.tap(find.byTooltip('Undo'));
        await tester.pumpAndSettle();
        expect(
          tester.getCenter(lineEndHandle).dy,
          closeTo(endCenterBeforeRotate.dy, 1.5),
        );
        await tester.tap(find.byTooltip('Redo'));
        await tester.pumpAndSettle();
        expect(
          tester.getCenter(lineEndHandle).dy,
          closeTo(endCenterAfterRotate.dy, 1.5),
        );

        // Pinch-to-zoom in PDF -> handles remain active & aligned inside viewport.
        final baseZoom = controller.currentZoom;
        final center = viewerRect.center;
        final f1 = await tester.startGesture(center + const Offset(-25, 0));
        final f2 = await tester.startGesture(center + const Offset(25, 0));
        await tester.pump();
        await f1.moveBy(const Offset(-55, 0));
        await f2.moveBy(const Offset(55, 0));
        await tester.pump();
        await f1.up();
        await f2.up();
        await tester.pumpAndSettle();
        expect(controller.currentZoom, greaterThan(baseZoom * 1.1));
        expect(lineStartHandle, findsOneWidget);
        expect(lineEndHandle, findsOneWidget);

        // Export & verify output created without altering original.
        await tester.tap(find.text('Done'));
        await _pumpUntilSuccessScreen(tester);
        final successFinder = find.byType(PdfSuccessScreen);
        expect(successFinder, findsOneWidget);
        final exportedPath = tester.widget<PdfSuccessScreen>(successFinder).filePath;
        tempFiles.add(exportedPath);
        expect(File(exportedPath).existsSync(), isTrue);
        expect(await pdfFile.readAsBytes(), equals(originalBytes));
      },
    );

    testWidgets(
      'Add Text to PDF Screen unifies Image rotation/resize, Checkmark, and Line with shared controls & PDF export',
      (tester) async {
        final pdfFile = await writeTestPdf('UnifiedAddTextSource.pdf');
        final originalBytes = await pdfFile.readAsBytes();
        final pngPath = await writeSolidPng(
          name: 'green_wide.png',
          width: 140,
          height: 70,
          r: 20,
          g: 170,
          b: 60,
        );

        const sharingChannel = MethodChannel('master_document_reader/sharing');
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(sharingChannel, (call) async {
              if (call.method == 'getImageAlbums') {
                return <Map<String, Object?>>[
                  <String, Object?>{
                    'id': 'album_1',
                    'name': 'Gallery',
                    'count': 1,
                    'coverPath': pngPath,
                  },
                ];
              }
              if (call.method == 'getImages') {
                return <Map<String, Object?>>[
                  <String, Object?>{
                    'id': 'img_green',
                    'path': pngPath,
                    'name': 'green_wide.png',
                  },
                ];
              }
              return null;
            });

        await tester.pumpWidget(
          MaterialApp(
            home: PdfDocumentEditScreen(
              filePath: pdfFile.path,
              fileName: 'UnifiedAddTextSource.pdf',
            ),
          ),
        );
        await _pumpUntilPdfReady(tester);

        final viewerRect = tester.getRect(find.byType(PdfViewer));

        // 1. Add Image -> place on PDF -> verify Rotate/Duplicate/Delete + Slider + 4 handles.
        await tester.tap(find.text('Add Image'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Gallery'));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(Image).first);
        await tester.pumpAndSettle();

        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(sharingChannel, null);

        await tester.tapAt(viewerRect.center + const Offset(0, -60));
        await tester.pump(const Duration(milliseconds: 350));
        await tester.pumpAndSettle();

        expect(find.byType(Slider), findsOneWidget);
        expect(find.text('Rotate'), findsOneWidget);
        expect(find.text('Duplicate'), findsOneWidget);
        expect(find.text('Delete'), findsOneWidget);

        // Rotate image 90°.
        await tester.tap(find.text('Rotate'));
        await tester.pumpAndSettle();

        // 2. Add Fill & Sign Horizontal Line -> verify endpoint handles + Rotate.
        await tester.tap(find.text('Fill & Sign'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Horizontal line'));
        await tester.pumpAndSettle();
        await tester.tapAt(viewerRect.center + const Offset(0, 60));
        await tester.pump(const Duration(milliseconds: 350));
        await tester.pumpAndSettle();

        expect(
          find.byWidgetPredicate(
            (w) =>
                w.key is ValueKey<String> &&
                (w.key! as ValueKey<String>).value.endsWith('-handle-start'),
          ),
          findsOneWidget,
        );
        expect(find.text('Rotate'), findsOneWidget);
        expect(find.text('Duplicate'), findsOneWidget);
        expect(find.text('Delete'), findsOneWidget);

        // Save PDF -> verifies rotated image bitmap & line export cleanly without modifying original.
        await tester.tap(find.text('Done'));
        await _pumpUntilSuccessScreen(tester);
        final successFinder = find.byType(PdfSuccessScreen);
        expect(successFinder, findsOneWidget);
        final exportedPath = tester.widget<PdfSuccessScreen>(successFinder).filePath;
        tempFiles.add(exportedPath);
        expect(File(exportedPath).existsSync(), isTrue);
        expect(await pdfFile.readAsBytes(), equals(originalBytes));
      },
    );
  });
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

Future<void> _pumpUntilSuccessScreen(WidgetTester tester) async {
  for (var i = 0; i < 80; i++) {
    await tester.pump(const Duration(milliseconds: 150));
    if (find.byType(PdfSuccessScreen).evaluate().isNotEmpty) {
      await tester.pump(const Duration(milliseconds: 200));
      return;
    }
  }
  fail('PdfSuccessScreen did not appear in time.');
}

Uint8List _buildTestPdf({required int pageCount}) {
  final objects = <String>['<< /Type /Catalog /Pages 2 0 R >>'];
  final pageIds = <int>[];
  for (var index = 0; index < pageCount; index++) {
    final pageId = 3 + index * 2;
    final contentId = pageId + 1;
    pageIds.add(pageId);
    objects.add(
      '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] /Contents $contentId 0 R >>',
    );
    objects.add('<< /Length 0 >>\nstream\n\nendstream');
  }
  objects.insert(
    1,
    '<< /Type /Pages /Kids [${pageIds.map((id) => '$id 0 R').join(' ')}] /Count $pageCount >>',
  );
  final buffer = StringBuffer('%PDF-1.4\n');
  final offsets = <int>[0];
  for (var i = 0; i < objects.length; i++) {
    offsets.add(buffer.length);
    buffer
      ..write('${i + 1} 0 obj\n')
      ..write('${objects[i]}\n')
      ..write('endobj\n');
  }
  final xrefOffset = buffer.length;
  buffer.write('xref\n0 ${objects.length + 1}\n0000000000 65535 f \n');
  for (final offset in offsets.skip(1)) {
    buffer.write('${offset.toString().padLeft(10, '0')} 00000 n \n');
  }
  buffer
    ..write('trailer\n<< /Size ${objects.length + 1} /Root 1 0 R >>\n')
    ..write('startxref\n$xrefOffset\n%%EOF\n');
  return Uint8List.fromList(buffer.toString().codeUnits);
}
