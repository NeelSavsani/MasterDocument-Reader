import 'dart:io';

import 'package:flutter/services.dart';

class PdfSuccessService {
  PdfSuccessService._();

  static const MethodChannel _channel = MethodChannel(
    'master_document_reader/sharing',
  );

  static Future<String> rename(String path, String newFileName) async {
    final result = await _channel.invokeMethod<String>('renamePdf', {
      'path': path,
      'fileName': newFileName,
    });
    if (result == null || result.isEmpty) {
      throw const FileSystemException(
        'Android did not return the renamed PDF path.',
      );
    }
    return result;
  }

  static Future<void> openLocation(
    String path, {
    String mimeType = 'application/pdf',
  }) => _channel.invokeMethod<void>('openPdfLocation', <String, String>{
    'path': path,
    'mimeType': mimeType,
  });
}
