import 'package:flutter/foundation.dart';

@immutable
class PdfSplitOutput {
  const PdfSplitOutput({required this.fileName, required this.pageNumbers});

  final String fileName;
  final List<int> pageNumbers;

  PdfSplitOutput copyWith({String? fileName}) => PdfSplitOutput(
    fileName: fileName ?? this.fileName,
    pageNumbers: pageNumbers,
  );
}
