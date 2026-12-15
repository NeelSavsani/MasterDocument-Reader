import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:masterdocumentreader/services/pdf_compression_service.dart';
import 'package:native_pdf_kit/native_pdf_kit.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('compression profiles use progressively gentler image settings', () {
    final small = PdfCompressionProfile.small.settings;
    final medium = PdfCompressionProfile.medium.settings;
    final large = PdfCompressionProfile.large.settings;

    expect(small.maxImageDimension, 1200);
    expect(small.jpegQuality, 45);
    expect(medium.maxImageDimension, 2000);
    expect(medium.jpegQuality, 70);
    expect(large.maxImageDimension, 3000);
    expect(large.jpegQuality, 92);
    expect(
      small.reduceImages && medium.reduceImages && large.reduceImages,
      isTrue,
    );
    expect(small.maxImageDimension, lessThan(medium.maxImageDimension));
    expect(medium.maxImageDimension, lessThan(large.maxImageDimension));
    expect(small.jpegQuality, lessThan(medium.jpegQuality));
    expect(medium.jpegQuality, lessThan(large.jpegQuality));
  });

  test('native optimizer keeps a valid PDF and page count', () {
    final source = _onePagePdfWithUnusedObject();
    final originalBytes = Uint8List.fromList(source);
    final report = NativePdfOptimizer.optimize(
      source,
      reduceImages: true,
      maxImageDimension: PdfCompressionProfile.medium.settings.maxImageDimension
          .toDouble(),
      jpegQuality: PdfCompressionProfile.medium.settings.jpegQuality,
    );

    expect(report.changed, isTrue);
    expect(report.pageCount, 1);
    expect(report.optimizedSize, lessThan(report.originalSize));
    expect(String.fromCharCodes(report.bytes.take(5)), '%PDF-');
    expect(source, equals(originalBytes));
  });

  test(
    'unsupported input is returned unchanged and not reported as optimized',
    () {
      final source = Uint8List.fromList(
        ascii.encode('%PDF-1.7\nnot a valid PDF'),
      );
      final report = NativePdfOptimizer.optimize(source);

      expect(report.changed, isFalse);
      expect(report.bytes, same(source));
      expect(report.pageCount, 0);
    },
  );

  test('compression result reports actual byte savings and reduction', () {
    const result = PdfCompressionResult(
      path: '/Downloads/report_compressed.pdf',
      fileName: 'report_compressed.pdf',
      originalFileName: 'report.pdf',
      profile: PdfCompressionProfile.medium,
      originalSizeBytes: 4000,
      compressedSizeBytes: 1000,
      pages: 1,
      imagesReduced: 1,
      streamsRecompressed: 2,
    );

    expect(result.savedBytes, 3000);
    expect(result.reductionPercentage, 75);
    expect(result.wasReduced, isTrue);
  });
}

Uint8List _onePagePdfWithUnusedObject() {
  const content = '';
  final unused = 'x' * 4096;
  final objects = <String>[
    '<< /Type /Catalog /Pages 2 0 R >>',
    '<< /Type /Pages /Kids [3 0 R] /Count 1 >>',
    '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] '
        '/Resources << >> /Contents 4 0 R >>',
    '<< /Length ${content.length} >>\nstream\n$content\nendstream',
    '<< /Length ${utf8.encode(unused).length} >>\nstream\n$unused\nendstream',
  ];
  final output = BytesBuilder(copy: false)
    ..add(ascii.encode('%PDF-1.4\n'))
    ..add([0x25, 0xE2, 0xE3, 0xCF, 0xD3, 0x0A]);
  final offsets = <int>[0];
  for (var i = 0; i < objects.length; i++) {
    offsets.add(output.length);
    output.add(ascii.encode('${i + 1} 0 obj\n${objects[i]}\nendobj\n'));
  }
  final xrefOffset = output.length;
  final xref = StringBuffer('xref\n0 ${objects.length + 1}\n')
    ..write('0000000000 65535 f \n');
  for (final offset in offsets.skip(1)) {
    xref.write('${offset.toString().padLeft(10, '0')} 00000 n \n');
  }
  output
    ..add(ascii.encode(xref.toString()))
    ..add(
      ascii.encode(
        'trailer\n<< /Size ${objects.length + 1} /Root 1 0 R >>\n'
        'startxref\n$xrefOffset\n%%EOF\n',
      ),
    );
  return output.takeBytes();
}
