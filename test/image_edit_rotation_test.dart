import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:masterdocumentreader/screens/image_tools/image_edit_screen.dart';
import 'package:masterdocumentreader/services/image_gallery_service.dart';

void main() {
  testWidgets('a rotated neighboring page stays rotated while swiping', (
    tester,
  ) async {
    final directory = await Directory.systemTemp.createTemp('image-rotation-');
    addTearDown(() => directory.delete(recursive: true));
    final encodedImage = img.encodePng(
      img.Image(width: 32, height: 20, numChannels: 4),
    );
    final firstPath = '${directory.path}${Platform.pathSeparator}first.png';
    final secondPath = '${directory.path}${Platform.pathSeparator}second.png';
    await File(firstPath).writeAsBytes(encodedImage);
    await File(secondPath).writeAsBytes(encodedImage);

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
    await tester.tap(find.byIcon(Icons.rotate_right));
    await tester.pump();

    await tester.drag(find.byType(PageView), const Offset(450, 0));
    await tester.pumpAndSettle();
    expect(_rotationOf(secondPath, tester), 1);

    final pageView = find.byType(PageView);
    final gesture = await tester.startGesture(tester.getCenter(pageView));
    await gesture.moveBy(const Offset(-100, 0));
    await tester.pump(const Duration(milliseconds: 100));
    expect(_rotationOf(secondPath, tester), 1);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(_rotationOf(secondPath, tester), 1);

    await tester.tap(find.byIcon(Icons.rotate_right));
    await tester.tap(find.byIcon(Icons.rotate_right));
    await tester.pump();
    expect(_rotationOf(firstPath, tester), 2);
    expect(_rotationOf(secondPath, tester), 1);

    await tester.drag(find.byType(PageView), const Offset(-450, 0));
    await tester.pumpAndSettle();
    expect(_rotationOf(firstPath, tester), 2);
    expect(_rotationOf(secondPath, tester), 1);

    await tester.drag(find.byType(PageView), const Offset(450, 0));
    await tester.pumpAndSettle();
    expect(_rotationOf(firstPath, tester), 2);
    expect(_rotationOf(secondPath, tester), 1);
  });
}

int? _rotationOf(String imagePath, WidgetTester tester) {
  for (final element in find.byType(RotatedBox).evaluate()) {
    final rotatedBox = element.widget as RotatedBox;
    final child = rotatedBox.child;
    if (child is Image && child.image is FileImage) {
      if ((child.image as FileImage).file.path == imagePath) {
        return rotatedBox.quarterTurns;
      }
    }
  }
  return null;
}
