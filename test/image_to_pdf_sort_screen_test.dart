import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masterdocumentreader/screens/image_tools/image_to_pdf_sort_screen.dart';
import 'package:masterdocumentreader/services/image_filter_service.dart';
import 'package:masterdocumentreader/services/image_gallery_service.dart';

ProcessedGalleryImage _page(String id) => ProcessedGalleryImage(
  source: GalleryImage(id: id, path: '/missing/$id.png', name: '$id.png'),
  outputPath: '/missing/$id.png',
  filter: ImageFilterPreset.original,
);

void main() {
  testWidgets('removing a page updates the list returned on Back', (
    tester,
  ) async {
    ImagePdfSortResult? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () async {
                  result = await Navigator.of(context).push<ImagePdfSortResult>(
                    MaterialPageRoute<ImagePdfSortResult>(
                      builder: (_) => ImageToPdfSortScreen(
                        pages: <ProcessedGalleryImage>[
                          _page('one'),
                          _page('two'),
                        ],
                      ),
                    ),
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Long press to sort manually'), findsOneWidget);
    expect(find.byTooltip('Remove page'), findsNWidgets(2));

    await tester.tap(find.byTooltip('Remove page').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    expect(result, isNotNull);
    expect(result!.pages.map((page) => page.source.id), <String>['two']);
  });

  testWidgets('long press reorders pages across grid cells', (tester) async {
    ImagePdfSortResult? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () async {
                  result = await Navigator.of(context).push<ImagePdfSortResult>(
                    MaterialPageRoute<ImagePdfSortResult>(
                      builder: (_) => ImageToPdfSortScreen(
                        pages: <ProcessedGalleryImage>[
                          _page('one'),
                          _page('two'),
                        ],
                      ),
                    ),
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    final first = find.byKey(const ValueKey('one'));
    final second = find.byKey(const ValueKey('two'));
    final gesture = await tester.startGesture(tester.getCenter(first));
    await tester.pump(const Duration(milliseconds: 600));
    await gesture.moveTo(tester.getCenter(second));
    await tester.pump(const Duration(milliseconds: 300));
    await gesture.up();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    expect(result!.pages.map((page) => page.source.id), <String>['two', 'one']);
  });

  testWidgets(
    'filename dialog validates, clears, and cancels without changing pages',
    (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ImageToPdfSortScreen(
          pages: <ProcessedGalleryImage>[_page('one')],
        ),
      ),
    );

    await tester.tap(find.text('Convert to PDF'));
    await tester.pumpAndSettle();
    expect(find.text('File Name'), findsOneWidget);
    expect(
      (tester.widget<TextField>(find.byType(TextField)).controller!.text),
      matches(RegExp(r'^MDR_\d{8}_\d{4}$')),
    );

    await tester.tap(find.byTooltip('Clear filename'));
    await tester.pump();
    await tester.enterText(find.byType(TextField), '   ');
    await tester.tap(find.text('Create'));
    await tester.pump();
    expect(find.text('Enter a file name.'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Long press to sort manually'), findsOneWidget);
    expect(find.byTooltip('Remove page'), findsOneWidget);
    },
  );
}
