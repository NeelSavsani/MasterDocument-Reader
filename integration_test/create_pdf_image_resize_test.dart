import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:integration_test/integration_test.dart';
import 'package:masterdocumentreader/models/create_pdf_configuration.dart';
import 'package:masterdocumentreader/models/document_editor_objects.dart';
import 'package:masterdocumentreader/screens/image_tools/create_pdf_editor_screen.dart';
import 'package:masterdocumentreader/screens/image_tools/pdf_success_screen.dart';
import 'package:masterdocumentreader/services/create_pdf_image_layout.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdfrx/pdfrx.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  final List<String> tempFiles = <String>[];

  tearDownAll(() async {
    for (final path in tempFiles) {
      try {
        final file = File(path);
        if (await file.exists()) await file.delete();
      } on Object {
        // Best-effort cleanup of temp images and exported PDFs.
      }
    }
  });

  CreatePdfConfiguration makeConfig() => const CreatePdfConfiguration(
    template: 'Blank',
    fileName: 'ImageResizeTest.pdf',
    paperSize: 'A4',
    pageWidthMm: 210,
    pageHeightMm: 297,
    pageColor: Colors.white,
    orientation: CreatePdfOrientation.portrait,
    pageCount: 1,
  );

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
    await File(path).writeAsBytes(img.encodePng(image));
    tempFiles.add(path);
    return path;
  }

  group('Create PDF Image Resizing Handles & Synchronized Size Slider', () {
    testWidgets(
      'CreatePdfImageLayout preserves aspect ratio, center, 4-corner anchors, and [8, 48] slider sync',
      (tester) async {
        const pageAspect = 210 / 297;
        const pageSize = Size(360, 360 / pageAspect);
        const start = DocumentEditorObject(
          id: 1,
          type: DocumentObjectType.image,
          x: 0.25,
          y: 0.25,
          width: 0.40,
          height: 0.20,
          sourceAspectRatio: 2.0,
        );

        final initialSlider = CreatePdfImageLayout.sliderValueForImage(
          start,
          pageAspectRatio: pageAspect,
        );
        expect(initialSlider, inInclusiveRange(8.0, 48.0));

        // Slider increase grows both width & height proportionally and preserves center.
        final grown = CreatePdfImageLayout.applySliderValue(
          start,
          40.0,
          pageAspectRatio: pageAspect,
        );
        expect(grown.width, greaterThan(start.width));
        expect(grown.height, greaterThan(start.height));
        expect(
          (grown.width * pageSize.width) / (grown.height * pageSize.height),
          closeTo(2.0, 0.01),
        );
        expect(grown.x + grown.width / 2, closeTo(start.x + start.width / 2, 0.002));
        expect(grown.y + grown.height / 2, closeTo(start.y + start.height / 2, 0.002));

        // Inverse slider value round-trips cleanly.
        expect(
          CreatePdfImageLayout.sliderValueForImage(
            grown,
            pageAspectRatio: pageAspect,
          ),
          closeTo(40.0, 0.2),
        );

        // Slider decrease shrinks proportionally without distortion.
        final shrunk = CreatePdfImageLayout.applySliderValue(
          grown,
          12.0,
          pageAspectRatio: pageAspect,
        );
        expect(shrunk.width, lessThan(start.width));
        expect(
          (shrunk.width * pageSize.width) / (shrunk.height * pageSize.height),
          closeTo(2.0, 0.01),
        );

        // All 4 corner drags keep opposite corner anchored & aspect ratio intact.
        final brDrag = CreatePdfImageLayout.resizeFromCorner(
          start: start,
          delta: const Offset(40, 20),
          pageSize: pageSize,
          fromLeft: false,
          fromTop: false,
        );
        expect(brDrag.x, closeTo(start.x, 1e-6));
        expect(brDrag.y, closeTo(start.y, 1e-6));
        expect(brDrag.width, greaterThan(start.width));
        expect(
          (brDrag.width * pageSize.width) / (brDrag.height * pageSize.height),
          closeTo(2.0, 0.01),
        );

        final tlDrag = CreatePdfImageLayout.resizeFromCorner(
          start: start,
          delta: const Offset(-36, -18),
          pageSize: pageSize,
          fromLeft: true,
          fromTop: true,
        );
        expect(
          tlDrag.x + tlDrag.width,
          closeTo(start.x + start.width, 0.002),
        );
        expect(
          tlDrag.y + tlDrag.height,
          closeTo(start.y + start.height, 0.002),
        );
        expect(tlDrag.width, greaterThan(start.width));
        expect(
          (tlDrag.width * pageSize.width) / (tlDrag.height * pageSize.height),
          closeTo(2.0, 0.01),
        );
      },
    );

    testWidgets(
      'Larger corner handles, Font-Size-matched Image Size slider, two-way sync, multi-image selection, undo/redo, and PDF export',
      (tester) async {
        final redLandscapePath = await writeSolidPng(
          name: 'red_landscape.png',
          width: 160,
          height: 80,
          r: 220,
          g: 30,
          b: 30,
        );
        final bluePortraitPath = await writeSolidPng(
          name: 'blue_portrait.png',
          width: 90,
          height: 150,
          r: 30,
          g: 90,
          b: 220,
        );

        const sharingChannel = MethodChannel('master_document_reader/sharing');
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(sharingChannel, (call) async {
              if (call.method == 'getImageAlbums') {
                return <Map<String, Object?>>[
                  <String, Object?>{
                    'id': 'test_album',
                    'name': 'Test Photos',
                    'count': 2,
                    'coverPath': redLandscapePath,
                  },
                ];
              }
              if (call.method == 'getImages') {
                return <Map<String, Object?>>[
                  <String, Object?>{
                    'id': 'img1',
                    'path': redLandscapePath,
                    'name': 'red_landscape.png',
                  },
                  <String, Object?>{
                    'id': 'img2',
                    'path': bluePortraitPath,
                    'name': 'blue_portrait.png',
                  },
                ];
              }
              return null;
            });
        addTearDown(() {
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
              .setMockMethodCallHandler(sharingChannel, null);
        });

        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData.dark(),
            home: CreatePdfEditorScreen(configuration: makeConfig()),
          ),
        );
        await tester.pumpAndSettle();

        // Initially no image selected -> no Size slider visible.
        expect(find.byType(Slider), findsNothing);

        // Pick both images via Add Image flow.
        await tester.tap(find.text('Add Image'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Test Photos'));
        await tester.pumpAndSettle();

        final pickerGrid = find.byType(GridView);
        expect(pickerGrid, findsOneWidget);
        final pickerImages = find.descendant(
          of: pickerGrid,
          matching: find.byType(Image),
        );
        expect(pickerImages, findsNWidgets(2));
        await tester.tap(pickerImages.at(0));
        await tester.pumpAndSettle();
        await tester.tap(pickerImages.at(1));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Add selected images'));
        await tester.pumpAndSettle();

        // Restore real channel handler so PDF export uses native plugin cleanly.
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(sharingChannel, null);

        // Last added image (object 1: blue portrait) is initially selected.
        final imageWidgets = find.byType(Image);
        expect(imageWidgets, findsNWidgets(2));

        // 1. Verify Image Size slider appears & matches Font Size slider config & styling.
        final sliderFinder = find.byType(Slider);
        expect(sliderFinder, findsOneWidget);
        final initialSliderWidget = tester.widget<Slider>(sliderFinder);
        expect(initialSliderWidget.min, 8.0);
        expect(initialSliderWidget.max, 48.0);
        expect(initialSliderWidget.activeColor, AppColors.selectedBlue);
        expect(find.text('Size'), findsOneWidget);

        // Move image 1 slightly right & down so image 0 top-left remains clearly exposed.
        final img1RectBeforeMove = tester.getRect(imageWidgets.at(1));
        await tester.drag(imageWidgets.at(1), const Offset(85, 80));
        await tester.pumpAndSettle();
        expect(
          tester.getRect(imageWidgets.at(1)).left,
          greaterThan(img1RectBeforeMove.left + 30),
        );

        // 2. Verify all 4 enlarged corner handles & enlarged touch target exist on selected image (id 1).
        for (final corner in const ['tl', 'tr', 'bl', 'br']) {
          final handleFinder = find.byKey(ValueKey('image-handle-1-$corner'));
          expect(handleFinder, findsOneWidget);
          final hitSize = tester.getSize(handleFinder);
          expect(hitSize.width, greaterThanOrEqualTo(36.0));
          expect(hitSize.height, greaterThanOrEqualTo(36.0));
        }

        // Verify corner handle centers sit at the image's 4 corners cleanly.
        final img1Box = tester.getRect(imageWidgets.at(1));
        final tlHandleCenter = tester.getCenter(
          find.byKey(const ValueKey('image-handle-1-tl')),
        );
        final brHandleCenter = tester.getCenter(
          find.byKey(const ValueKey('image-handle-1-br')),
        );
        expect(tlHandleCenter.dx, closeTo(img1Box.left, 1.5));
        expect(tlHandleCenter.dy, closeTo(img1Box.top, 1.5));
        expect(brHandleCenter.dx, closeTo(img1Box.right, 1.5));
        expect(brHandleCenter.dy, closeTo(img1Box.bottom, 1.5));

        // 3. Adjust Image Size slider UP -> image grows proportionally, center stays stable, handles move.
        final sizeBeforeSlider = tester.getSize(imageWidgets.at(1));
        final aspectBefore = sizeBeforeSlider.width / sizeBeforeSlider.height;
        final sliderValBefore = tester.widget<Slider>(sliderFinder).value;
        final sliderRect = tester.getRect(sliderFinder);

        await tester.dragFrom(
          Offset(
            sliderRect.left + sliderRect.width * 0.25,
            sliderRect.center.dy,
          ),
          Offset(sliderRect.width * 0.55, 0),
        );
        await tester.pumpAndSettle();

        final sizeAfterGrow = tester.getSize(imageWidgets.at(1));
        final sliderValAfterGrow = tester.widget<Slider>(sliderFinder).value;
        expect(sliderValAfterGrow, greaterThan(sliderValBefore));
        expect(sizeAfterGrow.width, greaterThan(sizeBeforeSlider.width));
        expect(sizeAfterGrow.height, greaterThan(sizeBeforeSlider.height));
        expect(
          sizeAfterGrow.width / sizeAfterGrow.height,
          closeTo(aspectBefore, 0.02),
        );
        // Handles reflect new dimensions cleanly.
        expect(
          tester.getCenter(find.byKey(const ValueKey('image-handle-1-br'))).dx,
          closeTo(tester.getRect(imageWidgets.at(1)).right, 1.5),
        );

        // 4. Drag bottom-right corner handle INWARD to shrink -> Slider value drops in sync!
        final brCenterBeforeShrink = tester.getCenter(
          find.byKey(const ValueKey('image-handle-1-br')),
        );
        await tester.dragFrom(brCenterBeforeShrink, const Offset(-32, -48));
        await tester.pumpAndSettle();

        final sizeAfterCornerShrink = tester.getSize(imageWidgets.at(1));
        final sliderValAfterShrink = tester.widget<Slider>(sliderFinder).value;
        expect(sizeAfterCornerShrink.width, lessThan(sizeAfterGrow.width));
        expect(
          sizeAfterCornerShrink.width / sizeAfterCornerShrink.height,
          closeTo(aspectBefore, 0.02),
        );
        expect(sliderValAfterShrink, lessThan(sliderValAfterGrow));

        // 5. Drag top-left corner handle (at outer touch margin) INWARD then OUTWARD ->
        // opposite (bottom-right) corner stays anchored & Slider updates in sync!
        final tlCenterIn = tester.getCenter(
          find.byKey(const ValueKey('image-handle-1-tl')),
        );
        await tester.dragFrom(
          tlCenterIn - const Offset(8, 8),
          const Offset(24, 36),
        );
        await tester.pumpAndSettle();

        final sizeAfterTlShrink = tester.getSize(imageWidgets.at(1));
        final sliderValAfterTlShrink = tester.widget<Slider>(sliderFinder).value;
        expect(sizeAfterTlShrink.width, lessThan(sizeAfterCornerShrink.width));
        expect(sliderValAfterTlShrink, lessThan(sliderValAfterShrink));

        final tlCenterOut = tester.getCenter(
          find.byKey(const ValueKey('image-handle-1-tl')),
        );
        await tester.dragFrom(
          tlCenterOut - const Offset(8, 8),
          const Offset(-20, -30),
        );
        await tester.pumpAndSettle();

        final sizeAfterTlDrag = tester.getSize(imageWidgets.at(1));
        final sliderValAfterTlDrag = tester.widget<Slider>(sliderFinder).value;
        expect(sizeAfterTlDrag.width, greaterThan(sizeAfterTlShrink.width));
        expect(sliderValAfterTlDrag, greaterThan(sliderValAfterTlShrink));

        // 6. Shrink image 1 via slider and select image 0 -> Slider updates independently!
        await tester.dragFrom(
          tester.getCenter(sliderFinder),
          Offset(-sliderRect.width * 0.42, 0),
        );
        await tester.pumpAndSettle();
        await tester.drag(imageWidgets.at(1), const Offset(80, 90));
        await tester.pumpAndSettle();

        final img0ExposeTarget =
            tester.getRect(imageWidgets.at(0)).topLeft + const Offset(14, 14);
        await tester.tapAt(img0ExposeTarget);
        // Allow ancestor DoubleTapGestureRecognizer's 300ms disambiguation timer to settle.
        await tester.pump(const Duration(milliseconds: 350));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('image-handle-0-tl')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('image-handle-1-tl')),
          findsNothing,
        );
        final img0SliderInitial = tester.widget<Slider>(sliderFinder).value;
        final img0SizeInitial = tester.getSize(imageWidgets.at(0));

        // Shrink image 0 via Slider -> preserves its 2.0 landscape ratio without altering image 1.
        await tester.dragFrom(
          sliderRect.center,
          Offset(-sliderRect.width * 0.25, 0),
        );
        await tester.pumpAndSettle();
        final img0SizeShrunk = tester.getSize(imageWidgets.at(0));
        expect(img0SizeShrunk.width, lessThan(img0SizeInitial.width));
        expect(
          img0SizeShrunk.width / img0SizeShrunk.height,
          closeTo(2.0, 0.03),
        );
        expect(tester.widget<Slider>(sliderFinder).value, lessThan(img0SliderInitial));

        // Undo restores image 0 back to its prior size; Redo applies the shrink again.
        await tester.tap(find.byTooltip('Undo'));
        await tester.pumpAndSettle();
        expect(
          tester.getSize(imageWidgets.at(0)).width,
          closeTo(img0SizeInitial.width, 1.0),
        );

        await tester.tap(find.byTooltip('Redo'));
        await tester.pumpAndSettle();
        expect(
          tester.getSize(imageWidgets.at(0)).width,
          closeTo(img0SizeShrunk.width, 1.0),
        );

        // 7. Export PDF and verify both images render cleanly in the output PDF.
        await tester.tap(find.byTooltip('Create PDF'));
        await tester.pumpAndSettle(const Duration(seconds: 2));

        expect(find.byType(PdfSuccessScreen), findsOneWidget);
        final success = tester.widget<PdfSuccessScreen>(
          find.byType(PdfSuccessScreen),
        );
        tempFiles.add(success.filePath);

        await pdfrxFlutterInitialize();
        final doc = await PdfDocument.openFile(success.filePath);
        try {
          expect(doc.pages.length, 1);
          final page = doc.pages.first;
          final rendered = await page.renderForDisplay(
            fullWidth: 420,
            fullHeight: 420 * page.height / page.width,
            backgroundColor: 0xFFFFFFFF,
          );
          expect(rendered, isNotNull);
          try {
            final pixels = (await rendered!.toByteData(
              format: ui.ImageByteFormat.rawRgba,
            ))!
                .buffer
                .asUint8List();
            var hasRed = false;
            var hasBlue = false;
            var redMinX = rendered.width;
            var redMaxX = -1;
            var redMinY = rendered.height;
            var redMaxY = -1;
            for (var y = 0; y < rendered.height; y++) {
              for (var x = 0; x < rendered.width; x++) {
                final i = (y * rendered.width + x) * 4;
                final r = pixels[i];
                final g = pixels[i + 1];
                final b = pixels[i + 2];
                if (r > 180 && g < 80 && b < 80) {
                  hasRed = true;
                  if (x < redMinX) redMinX = x;
                  if (x > redMaxX) redMaxX = x;
                  if (y < redMinY) redMinY = y;
                  if (y > redMaxY) redMaxY = y;
                }
                if (b > 180 && r < 80 && g < 130) hasBlue = true;
              }
            }
            expect(hasRed, isTrue);
            expect(hasBlue, isTrue);
            // Exported red image preserves shrunk width (~< 50% page width) and 2:1 landscape ratio.
            final redSpanW = redMaxX - redMinX + 1;
            final redSpanH = redMaxY - redMinY + 1;
            expect(redSpanW, lessThan(rendered.width * 0.50));
            expect(redSpanW / redSpanH, closeTo(2.0, 0.25));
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
