import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:masterdocumentreader/screens/image_tools/create_pdf_editor_screen.dart';
import 'package:masterdocumentreader/screens/image_tools/create_pdf_screen.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('CreatePdfScreen Page Color & File Name Layout', () {
    testWidgets(
      'Page Color strictly allows one selection at a time across all swatches',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData.dark(),
            home: const CreatePdfScreen(),
          ),
        );
        await tester.pumpAndSettle();

        const expectedTooltips = <String>[
          'White',
          'Light grey',
          'Light blue',
          'Light pink',
          'Light yellow',
          'Light mint',
        ];

        // Default is White: exactly one checkmark and one blue border.
        expect(find.byIcon(Icons.check), findsOneWidget);
        expect(_countSelectedColorBorders(tester), 1);

        // Select each color in sequence and verify exclusivity every time.
        for (final tooltip in expectedTooltips.skip(1).followedBy(['White'])) {
          final swatchTooltip = find.byTooltip(tooltip);
          expect(swatchTooltip, findsOneWidget);
          await tester.ensureVisible(swatchTooltip);
          await tester.tap(swatchTooltip);
          await tester.pumpAndSettle();

          expect(find.byIcon(Icons.check), findsOneWidget);
          expect(_countSelectedColorBorders(tester), 1);
          expect(
            find.descendant(
              of: swatchTooltip,
              matching: find.byIcon(Icons.check),
            ),
            findsOneWidget,
          );
        }

        // Explicitly select Light pink and create PDF -> verify color passes through.
        await tester.tap(find.byTooltip('Light pink'));
        await tester.pumpAndSettle();
        expect(find.byIcon(Icons.check), findsOneWidget);

        await tester.tap(find.text('Create'));
        await tester.pumpAndSettle();

        expect(find.byType(CreatePdfEditorScreen), findsOneWidget);
        final editor = tester.widget<CreatePdfEditorScreen>(
          find.byType(CreatePdfEditorScreen),
        );
        expect(editor.configuration.pageColor, const Color(0xFFFFE5E6));
      },
    );

    testWidgets(
      'File Name value is right-aligned with Page Size for short and long names',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData.dark(),
            home: const CreatePdfScreen(),
          ),
        );
        await tester.pumpAndSettle();

        Future<void> verifyAlignmentForCurrentName(String expectedName) async {
          final fileNameLabelRect = tester.getRect(find.text('File Name'));
          final fileNameValueFinder = find.text(expectedName);
          expect(fileNameValueFinder, findsOneWidget);
          final fileNameValueWidget = tester.widget<Text>(fileNameValueFinder);
          expect(fileNameValueWidget.textAlign, TextAlign.right);
          expect(fileNameValueWidget.overflow, TextOverflow.ellipsis);
          expect(fileNameValueWidget.maxLines, 1);

          final fileNameValueRect = tester.getRect(fileNameValueFinder);
          final pageSizeLabelRect = tester.getRect(find.text('Page Size'));
          final pageSizeValueRect = tester.getRect(
            find.textContaining('A4 ('),
          );

          // Consistent right-edge alignment with Page Size and no overlap.
          expect(fileNameValueRect.right, closeTo(pageSizeValueRect.right, 0.5));
          expect(fileNameValueRect.left, greaterThan(fileNameLabelRect.right));
          expect(pageSizeValueRect.left, greaterThan(pageSizeLabelRect.right));

          final chevrons = find.byIcon(Icons.chevron_right);
          expect(chevrons, findsNWidgets(2));
          final firstChevronRect = tester.getRect(chevrons.at(0));
          expect(fileNameValueRect.right, lessThan(firstChevronRect.left));
        }

        // Verify default generated filename alignment.
        final defaultNameText = tester.widget<Text>(
          find.textContaining('MDR_'),
        );
        await verifyAlignmentForCurrentName(defaultNameText.data!);

        // Change to a very short filename.
        await tester.tap(find.text('File Name'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), 'Note');
        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();
        await verifyAlignmentForCurrentName('Note.pdf');

        // Change to a very long filename and confirm safe ellipsis + alignment.
        const longInput =
            'Very_Long_Document_File_Name_For_Alignment_And_Ellipsis_Check';
        await tester.tap(find.text('File Name'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), longInput);
        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();
        await verifyAlignmentForCurrentName('$longInput.pdf');
      },
    );
  });
}

int _countSelectedColorBorders(WidgetTester tester) => tester
    .widgetList<Container>(find.byType(Container))
    .where((container) {
      final decoration = container.decoration;
      if (decoration is! BoxDecoration) return false;
      final border = decoration.border;
      if (border is! Border) return false;
      return border.top.color.toARGB32() == AppColors.selectedBlue.toARGB32() &&
          border.top.width == 2;
    })
    .length;
