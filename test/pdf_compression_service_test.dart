import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_document/pdf_document.dart' as pdfopt;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'compression profiles return valid PDFs with every page retained',
    () async {
      final source = pdfopt.PdfBlankDocument.create(pageCount: 3);

    final presets = <String, pdfopt.PdfCompressionOptions>{
      'Small': pdfopt.PdfCompressionPreset.screen.options,
      'Medium': pdfopt.PdfCompressionPreset.ebook.options,
      'Large': const pdfopt.PdfCompressionOptions(),
    };

    for (final preset in presets.entries) {
      final document = pdfopt.PdfDocument.open(source);
      final compressed = pdfopt.PdfCompressor.optimize(
        document,
        options: preset.value,
      );
      expect(String.fromCharCodes(compressed.bytes.take(5)), '%PDF-');
      final result = pdfopt.PdfDocument.open(compressed.bytes);
      expect(result.pageCount, 3, reason: preset.key);
      }
    },
  );
}
