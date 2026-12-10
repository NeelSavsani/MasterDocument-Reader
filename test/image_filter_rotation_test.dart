import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:masterdocumentreader/services/image_filter_service.dart';

void main() {
  test(
    'full-resolution processing applies all quarter-turn rotations',
    () async {
      final source = img.Image(width: 3, height: 2, numChannels: 4);
      img.fill(source, color: img.ColorRgb8(220, 90, 30));
      final encoded = Uint8List.fromList(img.encodePng(source));

      for (var turns = 0; turns < 4; turns++) {
        final processed = await ImageFilterService.processEncodedBytes(
          encoded,
          ImageFilterPreset.original,
          rotationTurns: turns,
        );
        final decoded = img.decodeImage(processed)!;
        expect(decoded.width, turns.isOdd ? 2 : 3);
        expect(decoded.height, turns.isOdd ? 3 : 2);
      }
    },
  );

  test('filtering runs on the rotated image dimensions', () async {
    final source = img.Image(width: 3, height: 2, numChannels: 4);
    img.fill(source, color: img.ColorRgb8(220, 90, 30));
    final encoded = Uint8List.fromList(img.encodePng(source));

    final processed = await ImageFilterService.processEncodedBytes(
      encoded,
      ImageFilterPreset.blackWhite,
      rotationTurns: 1,
    );
    final decoded = img.decodeImage(processed)!;
    expect(decoded.width, 2);
    expect(decoded.height, 3);
  });
}
