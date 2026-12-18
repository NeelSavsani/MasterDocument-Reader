import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:masterdocumentreader/models/document_editor_objects.dart';
import 'package:masterdocumentreader/services/pdf_interaction_controller.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/theme/app_theme.dart';
import 'package:masterdocumentreader/widgets/common/app_color_picker.dart';
import 'package:masterdocumentreader/widgets/pdf_annotation_controls.dart';
import 'package:masterdocumentreader/widgets/shared_text_editor_controls.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Universal Color Picker', () {
    testWidgets(
      'Shows identical Choose color dialog across tools, supports wheel/brightness/cancel/use color, retains initial color, and adapts to Dark & Light Mode',
      (tester) async {
        final interaction = PdfInteractionController();

        for (final isDark in const [true, false]) {
          Color brushColor = Colors.black;
          bool eraseMode = false;
          DocumentEditorObject textObj = const DocumentEditorObject(
            id: 1,
            type: DocumentObjectType.text,
            x: 0.1,
            y: 0.1,
            width: 0.3,
            height: 0.1,
            text: 'Sample',
            color: Color(0xFF1E88E5),
          );
          final theme = isDark ? AppTheme.darkTheme : AppTheme.lightTheme;
          final expectedDialogBg =
              isDark ? AppColors.cardBackground : AppColors.dayCardBackground;

          await tester.pumpWidget(
            StatefulBuilder(
              builder: (context, setState) => MaterialApp(
                theme: theme,
                home: Scaffold(
                  body: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      PdfAnnotationControls(
                        color: brushColor,
                        brushSize: 4,
                        eraserSize: 20,
                        eraseMode: eraseMode,
                        interactionController: interaction,
                        onColorChanged: (c) => setState(() => brushColor = c),
                        onBrushSizeChanged: (_) {},
                        onEraserSizeChanged: (_) {},
                        onEraseModeChanged: (v) => setState(() => eraseMode = v),
                      ),
                      PdfTextFormatPanel(
                        object: textObj,
                        pageWidthPoints: 595,
                        pageHeightPoints: 842,
                        onChanged: (next) => setState(() => textObj = next),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          final pickerButtons = find.byType(AppColorPickerButton);
          expect(pickerButtons, findsNWidgets(2));

          // 1. Open from PdfAnnotationControls -> verify dialog UI + theme bg.
          await tester.tap(pickerButtons.first);
          await tester.pumpAndSettle();
          expect(find.text('Choose color'), findsOneWidget);
          expect(find.text('Brightness'), findsOneWidget);
          expect(find.text('Cancel'), findsOneWidget);
          expect(find.text('Use color'), findsOneWidget);
          final dialog = tester.widget<AlertDialog>(find.byType(AlertDialog));
          expect(dialog.backgroundColor, expectedDialogBg);

          // 2. Cancel preserves previous color.
          final previousBrush = brushColor;
          await tester.tap(find.text('Cancel'));
          await tester.pumpAndSettle();
          expect(brushColor, previousBrush);

          // 3. Reopen, pick from wheel & adjust Brightness, then Use color.
          await tester.tap(pickerButtons.first);
          await tester.pumpAndSettle();
          final wheelFinder = find.byWidgetPredicate(
            (w) => w is SizedBox && w.width == 220 && w.height == 220,
          );
          final wheelCenter = tester.getCenter(wheelFinder);
          await tester.tapAt(wheelCenter + const Offset(80, 0));
          await tester.pump();
          final sliderFinder = find.descendant(
            of: find.byType(AlertDialog),
            matching: find.byType(Slider),
          );
          await tester.drag(sliderFinder, const Offset(-40, 0));
          await tester.pump();
          await tester.tap(find.text('Use color'));
          await tester.pumpAndSettle();
          expect(brushColor, isNot(previousBrush));
          final chosenBrush = brushColor;

          // 4. Reopen preserves chosen color on brightness slider.
          await tester.tap(pickerButtons.first);
          await tester.pumpAndSettle();
          final reopenedSlider = tester.widget<Slider>(
            find.descendant(
              of: find.byType(AlertDialog),
              matching: find.byType(Slider),
            ),
          );
          expect(
            reopenedSlider.value,
            closeTo(HSVColor.fromColor(chosenBrush).value, 0.02),
          );
          await tester.tap(find.text('Cancel'));
          await tester.pumpAndSettle();

          // 5. Open from PdfTextFormatPanel -> identical dialog, confirm updates text color.
          await tester.tap(pickerButtons.last);
          await tester.pumpAndSettle();
          expect(find.text('Choose color'), findsOneWidget);
          final wheelCenter2 = tester.getCenter(wheelFinder);
          await tester.tapAt(wheelCenter2 + const Offset(0, 75));
          await tester.pump();
          await tester.tap(find.text('Use color'));
          await tester.pumpAndSettle();
          expect(textObj.color, isNot(const Color(0xFF1E88E5)));
        }

        interaction.dispose();
      },
    );
  });
}
