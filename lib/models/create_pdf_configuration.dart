import 'package:flutter/material.dart';

enum CreatePdfOrientation { portrait, landscape }

@immutable
class CreatePdfConfiguration {
  const CreatePdfConfiguration({
    required this.template,
    required this.fileName,
    required this.paperSize,
    required this.pageWidthMm,
    required this.pageHeightMm,
    required this.pageColor,
    required this.orientation,
    required this.pageCount,
  });

  final String template;
  final String fileName;
  final String paperSize;
  final double pageWidthMm;
  final double pageHeightMm;
  final Color pageColor;
  final CreatePdfOrientation orientation;
  final int pageCount;
}
