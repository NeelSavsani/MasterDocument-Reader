import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:native_pdf_kit/native_pdf_kit.dart' as native_pdf;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'reordering and removing pages follows the requested original indices',
    () {
      final source = _pdfWithDistinctPageSizes();
      final original = Uint8List.fromList(source);

      final result = native_pdf.reorderPdfPages(source, <int>[2, 0]);

      expect(result.changed, isTrue);
      expect(result.pageCount, 2);
      expect(String.fromCharCodes(result.bytes.take(5)), '%PDF-');
      expect(source, equals(original));
      final kids = RegExp(r'/Kids\s*\[([^\]]+)\]')
          .firstMatch(latin1.decode(result.bytes))!
          .group(1)!;
      final orderedPageObjectIds = RegExp(r'(\d+)\s+0\s+R')
          .allMatches(kids)
          .map((match) => int.parse(match.group(1)!))
          .toList();
      expect(orderedPageObjectIds, <int>[7, 3]);
    },
  );

  test(
    'empty or duplicate page orders are refused without changing source',
    () {
      final source = _pdfWithDistinctPageSizes();

      final empty = native_pdf.reorderPdfPages(source, const <int>[]);
      final duplicate = native_pdf.reorderPdfPages(source, const <int>[0, 0]);

      expect(empty.changed, isFalse);
      expect(empty.bytes, same(source));
      expect(duplicate.changed, isFalse);
      expect(duplicate.bytes, same(source));
    },
  );
}

Uint8List _pdfWithDistinctPageSizes() {
  const pageSizes = <(int, int)>[(612, 792), (400, 700), (300, 500)];
  final objects = <String>['<< /Type /Catalog /Pages 2 0 R >>'];
  final pageIds = <int>[];
  for (var index = 0; index < pageSizes.length; index++) {
    final pageId = 3 + index * 2;
    final contentId = pageId + 1;
    final (width, height) = pageSizes[index];
    pageIds.add(pageId);
    objects.add(
      '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 $width $height] '
      '/Resources << >> /Contents $contentId 0 R >>',
    );
    objects.add('<< /Length 0 >>\nstream\n\nendstream');
  }
  objects.insert(
    1,
    '<< /Type /Pages /Kids [${pageIds.map((id) => '$id 0 R').join(' ')}] '
    '/Count ${pageIds.length} >>',
  );

  final output = BytesBuilder(copy: false)
    ..add(ascii.encode('%PDF-1.4\n'))
    ..add(<int>[0x25, 0xE2, 0xE3, 0xCF, 0xD3, 0x0A]);
  final offsets = <int>[0];
  for (var index = 0; index < objects.length; index++) {
    offsets.add(output.length);
    output.add(ascii.encode('${index + 1} 0 obj\n${objects[index]}\nendobj\n'));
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
