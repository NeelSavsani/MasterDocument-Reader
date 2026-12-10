import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:masterdocumentreader/screens/image_tools/image_edit_screen.dart';
import 'package:masterdocumentreader/services/image_gallery_service.dart';

void main() {
  testWidgets('filtered neighboring page never falls back to its source file', (
    tester,
  ) async {
    final directory = await Directory.systemTemp.createTemp('image-filter-');
    addTearDown(() => directory.delete(recursive: true));
    final source = img.Image(width: 32, height: 20, numChannels: 4);
    img.fill(source, color: img.ColorRgb8(240, 80, 20));
    final encoded = img.encodePng(source);
    final firstPath = '${directory.path}${Platform.pathSeparator}first.png';
    final secondPath = '${directory.path}${Platform.pathSeparator}second.png';
    await File(firstPath).writeAsBytes(encoded);
    await File(secondPath).writeAsBytes(encoded);

    await tester.pumpWidget(
      MaterialApp(
        home: ImageEditScreen(
          images: <GalleryImage>[
            GalleryImage(id: 'first', path: firstPath, name: 'first.png'),
            GalleryImage(id: 'second', path: secondPath, name: 'second.png'),
          ],
          albumName: 'Test',
          onImageRemoved: (_) {},
          onImageAdded: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.chevron_right));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Auto'));
    await tester.pump();

    // Wait for the asynchronously generated filtered preview to be cached.
    for (var i = 0; i < 30 && _memoryPreviewCount(tester) == 0; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(_memoryPreviewCount(tester), greaterThan(0));

    await tester.tap(find.byIcon(Icons.chevron_left));
    await tester.pumpAndSettle();
    final pageView = find.byType(PageView);
    final gesture = await tester.startGesture(tester.getCenter(pageView));
    await gesture.moveBy(const Offset(-100, 0));
    await tester.pump(const Duration(milliseconds: 100));

    // The adjacent second page must already use its filtered in-memory preview,
    // never the original FileImage during the transition.
    expect(_memoryPreviewCount(tester), greaterThan(0));
    expect(_fileImagePaths(tester), isNot(contains(secondPath)));
    await gesture.up();
    await tester.pumpAndSettle();
  });
}

int _memoryPreviewCount(WidgetTester tester) => tester
    .widgetList<Image>(find.byType(Image))
    .where((image) => image.image is MemoryImage)
    .length;

List<String> _fileImagePaths(WidgetTester tester) => tester
    .widgetList<Image>(find.byType(Image))
    .where((image) => image.image is FileImage)
    .map((image) => (image.image as FileImage).file.path)
    .toList();
