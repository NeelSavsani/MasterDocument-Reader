import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:masterdocumentreader/models/create_pdf_configuration.dart';
import 'package:masterdocumentreader/screens/image_tools/create_pdf_editor_screen.dart';
import 'package:masterdocumentreader/screens/image_tools/pdf_success_screen.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/widgets/create_pdf_page_setup.dart';
import 'package:masterdocumentreader/widgets/document_template_page.dart';
import 'package:masterdocumentreader/widgets/pdf_annotation_controls.dart';
import 'package:pdfrx/pdfrx.dart';

Finder _findBrushSwatch(Color color) => find.descendant(
  of: find.byType(PdfAnnotationControls),
  matching: find.byWidgetPredicate((widget) {
    if (widget is! Container || widget.decoration is! BoxDecoration) {
      return false;
    }
    return (widget.decoration as BoxDecoration).color == color;
  }),
);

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

  CreatePdfConfiguration makeConfig() => const CreatePdfConfiguration(
    template: 'Blank',
    fileName: 'AddPageTest.pdf',
    paperSize: 'A4',
    pageWidthMm: 210,
    pageHeightMm: 297,
    pageColor: Colors.white,
    orientation: CreatePdfOrientation.portrait,
    pageCount: 1,
  );

  group('Create PDF Bottom Toolbar Add Page', () {
    testWidgets(
      'Toolbar order is Add Page -> Add Text -> Add Image -> Annotate -> Fill & Sign without overflow on narrow screens',
      (tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData.dark(),
            home: CreatePdfEditorScreen(configuration: makeConfig()),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);

        const expectedLabels = <String>[
          'Add Page',
          'Add Text',
          'Add Image',
          'Annotate',
          'Fill & Sign',
        ];
        final xs = <double>[];
        for (final label in expectedLabels) {
          final finder = find.text(label);
          expect(finder, findsOneWidget);
          final rect = tester.getRect(finder);
          expect(rect.left, greaterThanOrEqualTo(0));
          expect(rect.right, lessThanOrEqualTo(320));
          xs.add(rect.center.dx);
        }

        for (var i = 0; i < xs.length - 1; i++) {
          expect(
            xs[i],
            lessThan(xs[i + 1]),
            reason:
                '${expectedLabels[i]} must appear strictly left of ${expectedLabels[i + 1]}',
          );
        }
      },
    );

    testWidgets(
      'Add Page configures size/color/orientation, inserts multiple pages without losing edits, supports editing/undo/redo/scroll, and exports multi-page PDF',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData.dark(),
            home: CreatePdfEditorScreen(configuration: makeConfig()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Page 1 of 1'), findsOneWidget);

        // 1. Add text and draw a stroke on Page 1.
        await tester.tap(find.text('Add Text'));
        await tester.pumpAndSettle();
        expect(find.text('Tap to edit'), findsOneWidget);

        // Switch to Annotate -> select brush color -> draw continuous stroke on page 0.
        await tester.tap(find.text('Annotate'));
        await tester.pumpAndSettle();
        await tester.tap(_findBrushSwatch(Colors.blue));
        await tester.pumpAndSettle();

        final page0Rect = tester.getRect(
          find.byKey(const ValueKey('page-canvas-0')),
        );
        await tester.dragFrom(
          page0Rect.center,
          const Offset(40, 20),
        );
        await tester.pumpAndSettle();

        // Tap Add Page -> verify Page Size + Color (single select) + Landscape.
        await tester.tap(find.text('Add Page'));
        await tester.pumpAndSettle();

        expect(find.text('Page size'), findsOneWidget);
        expect(find.text('Page Color'), findsOneWidget);
        expect(find.text('Orientation'), findsOneWidget);

        // Select Letter, verify single color selection (White -> Light blue -> Light mint), and Landscape.
        await tester.tap(find.text('Letter'));
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip('Light blue'));
        await tester.pumpAndSettle();
        expect(
          find.descendant(
            of: find.byType(CreatePdfPageColorRow),
            matching: find.byIcon(Icons.check),
          ),
          findsOneWidget,
        );

        await tester.tap(find.byTooltip('Light mint'));
        await tester.pumpAndSettle();
        expect(
          find.descendant(
            of: find.byType(CreatePdfPageColorRow),
            matching: find.byIcon(Icons.check),
          ),
          findsOneWidget,
        );

        await tester.tap(find.text('Landscape'));
        await tester.pumpAndSettle();

        // Confirm Add Page.
        await tester.tap(find.widgetWithText(FilledButton, 'Add Page'));
        await tester.pumpAndSettle();

        // Page count and active page update immediately; back in editor automatically.
        expect(find.byKey(const ValueKey('page-canvas-0')), findsOneWidget);
        expect(find.byKey(const ValueKey('page-canvas-1')), findsOneWidget);
        expect(find.text('Page 2 of 2'), findsOneWidget);
        // Existing text on Page 1 is still preserved.
        expect(
          find.descendant(
            of: find.byKey(const ValueKey('page-canvas-0')),
            matching: find.text('Tap to edit'),
          ),
          findsOneWidget,
        );

        // Verify Page 2 dimensions are Landscape (width > height) and color is Light mint.
        final page1Box = tester.getSize(
          find.byKey(const ValueKey('page-canvas-1')),
        );
        expect(page1Box.width, greaterThan(page1Box.height));
        final page1Template = tester.widget<DocumentTemplatePage>(
          find.descendant(
            of: find.byKey(const ValueKey('page-canvas-1')),
            matching: find.byType(DocumentTemplatePage),
          ),
        );
        expect(page1Template.pageColor, const Color(0xFFD9F7E9));

        // 3. Consecutively add a 3rd page (A5, Light pink, Portrait).
        await tester.tap(find.text('Add Page'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('A5'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Light pink'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Portrait'));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(FilledButton, 'Add Page'));
        await tester.pumpAndSettle();

        expect(find.byKey(const ValueKey('page-canvas-2')), findsOneWidget);
        expect(find.text('Page 3 of 3'), findsOneWidget);

        final page2Template = tester.widget<DocumentTemplatePage>(
          find.descendant(
            of: find.byKey(const ValueKey('page-canvas-2')),
            matching: find.byType(DocumentTemplatePage),
          ),
        );
        expect(page2Template.pageColor, const Color(0xFFFFE5E6));

        // 4. Test editing tools on newly added Page 3 (Add Text + Annotate + Fill & Sign).
        await tester.tap(find.text('Add Text'));
        await tester.pumpAndSettle();
        expect(find.text('Tap to edit'), findsNWidgets(2));
        expect(
          find.descendant(
            of: find.byKey(const ValueKey('page-canvas-2')),
            matching: find.text('Tap to edit'),
          ),
          findsOneWidget,
        );

        // Annotate on Page 3.
        await tester.tap(find.text('Annotate'));
        await tester.pumpAndSettle();
        await tester.tap(_findBrushSwatch(Colors.green));
        await tester.pumpAndSettle();
        final page2Rect = tester.getRect(
          find.byKey(const ValueKey('page-canvas-2')),
        );
        await tester.dragFrom(page2Rect.center, const Offset(30, 15));
        await tester.pumpAndSettle();

        // Check selected Green swatch shows checkmark inside annotation bar.
        expect(
          find.descendant(
            of: _findBrushSwatch(Colors.green),
            matching: find.byIcon(Icons.check),
          ),
          findsOneWidget,
        );

        // Verify Fill & Sign opens signature creation flow on Page 3 and places signature cleanly.
        await tester.tap(find.text('Fill & Sign'));
        await tester.pumpAndSettle();
        expect(find.text('Create signature'), findsOneWidget);
        final signatureDialog = find.byType(AlertDialog);
        final sigCenter = tester.getCenter(signatureDialog);
        await tester.dragFrom(
          sigCenter - const Offset(40, 0),
          const Offset(80, 12),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Use signature'));
        await tester.pumpAndSettle();

        // 5. Undo Signature, Stroke, Add Text, and Page 3 addition, then Redo Page 3 back.
        await tester.tap(find.byTooltip('Undo'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Undo'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Undo'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Undo'));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('page-canvas-2')), findsNothing);
        expect(find.text('Page 2 of 2'), findsOneWidget);

        await tester.tap(find.byTooltip('Redo'));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('page-canvas-2')), findsOneWidget);
        expect(find.text('Page 3 of 3'), findsOneWidget);

        // 6. Scroll back up using Hand/Finger navigation and verify Page 1 is reachable.
        final viewerRect = tester.getRect(find.byType(InteractiveViewer));
        await tester.dragFrom(viewerRect.center, const Offset(0, 600));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('page-canvas-0')), findsOneWidget);
        expect(
          find.descendant(
            of: find.byKey(const ValueKey('page-canvas-0')),
            matching: find.text('Tap to edit'),
          ),
          findsOneWidget,
        );

        // 7. Export PDF and verify 3 pages with distinct sizes via pdfrx.
        await tester.tap(find.byTooltip('Create PDF'));
        await tester.pumpAndSettle(const Duration(seconds: 2));

        expect(find.byType(PdfSuccessScreen), findsOneWidget);
        final success = tester.widget<PdfSuccessScreen>(
          find.byType(PdfSuccessScreen),
        );
        exportedPdfPaths.add(success.filePath);

        final doc = await PdfDocument.openFile(success.filePath);
        try {
          expect(doc.pages.length, 3);
          // Page 1: A4 Portrait (height > width)
          expect(doc.pages[0].height, greaterThan(doc.pages[0].width));
          // Page 2: Letter Landscape (width > height)
          expect(doc.pages[1].width, greaterThan(doc.pages[1].height));
          // Page 3: A5 Portrait (height > width, smaller than A4)
          expect(doc.pages[2].height, greaterThan(doc.pages[2].width));
          expect(doc.pages[2].width, lessThan(doc.pages[0].width));
        } finally {
          await doc.dispose();
        }
        expect(AppColors.selectedBlue, isNotNull);
      },
    );
  });
}
