import 'package:office_viewer/office_viewer.dart';

import 'office_to_pdf_conversion_service.dart';

/// Word-specific entry point used by the existing Word viewer workflow.
class WordToPdfConversionService {
  WordToPdfConversionService._();

  static Future<String> createTemporaryPdf(String sourcePath) =>
      OfficeToPdfConversionService.createTemporaryPdf(
        sourcePath,
        expectedPartKind: PartKind.page,
      );
}
