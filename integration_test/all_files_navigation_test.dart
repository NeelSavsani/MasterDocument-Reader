import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:masterdocumentreader/screens/all_files_screen.dart';
import 'package:masterdocumentreader/screens/search_screen.dart';
import 'package:masterdocumentreader/screens/viewers/txt_viewer_screen.dart';
import 'package:masterdocumentreader/services/document_scanner_service.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/theme/file_category_tabs.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late List<SupportedDocument> seededDocs;
  late String sampleTxtPath;

  setUpAll(() async {
    final dir = await getTemporaryDirectory();
    sampleTxtPath = p.join(dir.path, 'AlphaNote.txt');
    await File(sampleTxtPath).writeAsString('Sample plain text file', flush: true);

    final now = DateTime.now();
    seededDocs = <SupportedDocument>[
      for (var i = 0; i < 16; i++)
        SupportedDocument(
          path: p.join(dir.path, 'Sample_Doc_$i.pdf'),
          name: 'Sample_Doc_${i.toString().padLeft(2, '0')}.pdf',
          category: 'pdf',
          sizeBytes: 2048 + i * 128,
          modified: now.subtract(Duration(minutes: i)),
        ),
      SupportedDocument(
        path: p.join(dir.path, 'Contract.docx'),
        name: 'Contract.docx',
        category: 'word',
        sizeBytes: 4096,
        modified: now.subtract(const Duration(minutes: 20)),
      ),
      SupportedDocument(
        path: p.join(dir.path, 'Budget.xlsx'),
        name: 'Budget.xlsx',
        category: 'excel',
        sizeBytes: 8192,
        modified: now.subtract(const Duration(minutes: 30)),
      ),
      SupportedDocument(
        path: p.join(dir.path, 'Deck.pptx'),
        name: 'Deck.pptx',
        category: 'ppt',
        sizeBytes: 12288,
        modified: now.subtract(const Duration(minutes: 40)),
      ),
      SupportedDocument(
        path: sampleTxtPath,
        name: 'AlphaNote.txt',
        category: 'txt',
        sizeBytes: 22,
        modified: now.subtract(const Duration(minutes: 50)),
      ),
    ];
  });

  group('AllFilesScreen Swipe Navigation & Unified Card Background', () {
    testWidgets(
      'Horizontal swipe transitions, boundary clamps, tab sync, and AppColors.cardBackground across all 6 categories',
      (tester) async {
        final previous = DocumentScannerService.documentsNotifier.value;
        try {
          await tester.pumpWidget(
            MaterialApp(
              theme: ThemeData.dark(),
              home: const AllFilesScreen(),
            ),
          );
          await tester.pumpAndSettle();

          DocumentScannerService.documentsNotifier.value = seededDocs;
          await tester.pumpAndSettle();

          void expectActiveCategory({
            required String expectedTitle,
            required String expectedTabLabel,
            required String expectedKey,
            String? expectedVisibleFile,
          }) {
            expect(find.text(expectedTitle), findsOneWidget);
            expect(
              tester.widget<FileCategoryTabs>(find.byType(FileCategoryTabs)).selectedCategory,
              expectedKey,
            );
            // Active tab indicator is white & 40px wide while label is white.
            final tabLabel = tester.widget<Text>(find.text(expectedTabLabel));
            expect(tabLabel.style?.color, Colors.white);

            // Unified cardBackground header + status bar (no colorful type header).
            final region = tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
              find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
            );
            expect(region.value.statusBarColor, AppColors.cardBackground);

            final coloredHeader = find.byWidgetPredicate(
              (w) =>
                  w is Container &&
                  w.color == AppColors.cardBackground &&
                  tester
                      .widgetList<Text>(
                        find.descendant(
                          of: find.byWidget(w),
                          matching: find.text(expectedTitle),
                        ),
                      )
                      .isNotEmpty,
            );
            expect(coloredHeader, findsOneWidget);

            for (final forbidden in const [
              AppColors.allFilesHeader,
              AppColors.pdfHeader,
              AppColors.wordHeader,
              AppColors.excelHeader,
              AppColors.pptHeader,
              AppColors.txtHeader,
            ]) {
              expect(
                find.byWidgetPredicate(
                  (w) => w is Container && w.color == forbidden,
                ),
                findsNothing,
              );
            }

            if (expectedVisibleFile != null) {
              expect(find.text(expectedVisibleFile), findsOneWidget);
            }
          }

          Future<void> swipeLeft() async {
            final pv = find.byType(PageView);
            await tester.fling(pv, const Offset(-320, 0), 1000);
            await tester.pumpAndSettle();
          }

          Future<void> swipeRight() async {
            final pv = find.byType(PageView);
            await tester.fling(pv, const Offset(320, 0), 1000);
            await tester.pumpAndSettle();
          }

          // Starts at All Files. Swiping right on boundary stays on All Files.
          expectActiveCategory(
            expectedTitle: 'All Files',
            expectedTabLabel: 'All',
            expectedKey: 'all',
            expectedVisibleFile: 'Sample_Doc_00.pdf',
          );
          await swipeRight();
          expectActiveCategory(
            expectedTitle: 'All Files',
            expectedTabLabel: 'All',
            expectedKey: 'all',
          );

          // 1. All Files -> swipe left -> PDF
          await swipeLeft();
          expectActiveCategory(
            expectedTitle: 'PDF Files',
            expectedTabLabel: 'PDF',
            expectedKey: 'pdf',
            expectedVisibleFile: 'Sample_Doc_00.pdf',
          );

          // 2. PDF -> swipe right -> All Files
          await swipeRight();
          expectActiveCategory(
            expectedTitle: 'All Files',
            expectedTabLabel: 'All',
            expectedKey: 'all',
          );

          // 3. All -> PDF -> swipe left -> Word
          await swipeLeft();
          await swipeLeft();
          expectActiveCategory(
            expectedTitle: 'Word Files',
            expectedTabLabel: 'Word',
            expectedKey: 'word',
            expectedVisibleFile: 'Contract.docx',
          );

          // 4. Word -> swipe right -> PDF
          await swipeRight();
          expectActiveCategory(
            expectedTitle: 'PDF Files',
            expectedTabLabel: 'PDF',
            expectedKey: 'pdf',
          );

          // 5. PDF -> Word -> swipe left -> Excel
          await swipeLeft();
          await swipeLeft();
          expectActiveCategory(
            expectedTitle: 'Excel Files',
            expectedTabLabel: 'Excel',
            expectedKey: 'excel',
            expectedVisibleFile: 'Budget.xlsx',
          );

          // 6. Excel -> swipe left -> PPT
          await swipeLeft();
          expectActiveCategory(
            expectedTitle: 'PPT Files',
            expectedTabLabel: 'PPT',
            expectedKey: 'ppt',
            expectedVisibleFile: 'Deck.pptx',
          );

          // 7. PPT -> swipe left -> TXT (and boundary swipe left stays at TXT)
          await swipeLeft();
          expectActiveCategory(
            expectedTitle: 'TXT Files',
            expectedTabLabel: 'TXT',
            expectedKey: 'txt',
            expectedVisibleFile: 'AlphaNote.txt',
          );
          await swipeLeft();
          expectActiveCategory(
            expectedTitle: 'TXT Files',
            expectedTabLabel: 'TXT',
            expectedKey: 'txt',
          );

          // 8. TXT -> swipe right -> PPT
          await swipeRight();
          expectActiveCategory(
            expectedTitle: 'PPT Files',
            expectedTabLabel: 'PPT',
            expectedKey: 'ppt',
          );

          // 9. Tapping each category tab syncs page & header.
          for (final (title, label, key, expectedFile) in const [
            ('All Files', 'All', 'all', 'Sample_Doc_00.pdf'),
            ('PDF Files', 'PDF', 'pdf', 'Sample_Doc_00.pdf'),
            ('Word Files', 'Word', 'word', 'Contract.docx'),
            ('Excel Files', 'Excel', 'excel', 'Budget.xlsx'),
            ('PPT Files', 'PPT', 'ppt', 'Deck.pptx'),
            ('TXT Files', 'TXT', 'txt', 'AlphaNote.txt'),
          ]) {
            final tabFinder = find.descendant(
              of: find.byType(FileCategoryTabs),
              matching: find.text(label),
            );
            await tester.ensureVisible(tabFinder);
            await tester.tap(tabFinder);
            await tester.pumpAndSettle();
            expectActiveCategory(
              expectedTitle: title,
              expectedTabLabel: label,
              expectedKey: key,
              expectedVisibleFile: expectedFile,
            );
          }

          // 11. Vertical scrolling & Sort on All Files.
          await tester.ensureVisible(find.text('All'));
          await tester.tap(find.text('All'));
          await tester.pumpAndSettle();
          await tester.drag(
            find.byKey(const PageStorageKey<String>('category_scroll_all')),
            const Offset(0, -450),
          );
          await tester.pumpAndSettle();
          expect(find.text('Sample_Doc_15.pdf'), findsOneWidget);

          // 12. Sort files works.
          await tester.tap(find.byTooltip('Sort files'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Name'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Apply Filter'));
          await tester.pumpAndSettle();

          // 13. Search screen preserves active category key.
          await tester.tap(find.text('PDF'));
          await tester.pumpAndSettle();
          await tester.tap(find.byTooltip('Search'));
          await tester.pumpAndSettle();
          expect(find.byType(SearchScreen), findsOneWidget);
          expect(
            tester.widget<SearchScreen>(find.byType(SearchScreen)).initialCategoryKey,
            'pdf',
          );
          Navigator.of(tester.element(find.byType(SearchScreen))).pop();
          await tester.pumpAndSettle();

          // 14. Opening a file (TXT) still works.
          await tester.ensureVisible(find.text('TXT'));
          await tester.tap(find.text('TXT'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('AlphaNote.txt'));
          await tester.pumpAndSettle();
          expect(find.byType(TxtViewerScreen), findsOneWidget);
        } finally {
          DocumentScannerService.documentsNotifier.value = previous;
        }
      },
    );
  });
}
