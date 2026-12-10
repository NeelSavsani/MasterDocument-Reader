import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:masterdocumentreader/screens/image_tools/text_editor_screen.dart';

void main() {
  testWidgets('applying text closes the dialog and updates the image', (
    tester,
  ) async {
    final source = img.Image(width: 120, height: 120);
    img.fill(source, color: img.ColorRgb8(60, 70, 80));
    final bytes = Uint8List.fromList(img.encodePng(source));

    await tester.pumpWidget(
      MaterialApp(
        home: TextEditorScreen(
          imageBytes: bytes,
          imageSize: const Size(120, 120),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tap to enter'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Sample note');
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();

    expect(find.text('Sample note'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
