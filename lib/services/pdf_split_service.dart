import 'package:masterdocumentreader/services/pdf_merge_service.dart';

/// Split operations use the same native PDFium page assembly path as merging.
/// This wrapper keeps split workflows separate at their call sites while
/// sharing page extraction and collision-safe Downloads publication.
class PdfSplitService {
  PdfSplitService._();

  static Future<int> pageCount(String path) => PdfMergeService.pageCount(path);

  static Future<String> extractPages({
    required String sourcePath,
    required List<int> pageNumbers,
    required String outputBaseName,
  }) => PdfMergeService.extractPages(
    sourcePath: sourcePath,
    pageNumbers: pageNumbers,
    outputBaseName: outputBaseName,
  );
}
