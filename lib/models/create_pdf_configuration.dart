import 'package:flutter/material.dart';

enum CreatePdfOrientation { portrait, landscape }

@immutable
class CreatePdfPaperSize {
  const CreatePdfPaperSize(this.name, this.widthMm, this.heightMm);

  final String name;
  final double widthMm;
  final double heightMm;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CreatePdfPaperSize &&
          name == other.name &&
          widthMm == other.widthMm &&
          heightMm == other.heightMm;

  @override
  int get hashCode => Object.hash(name, widthMm, heightMm);
}

@immutable
class CreatePdfPageColorOption {
  const CreatePdfPageColorOption(this.name, this.color);

  final String name;
  final Color color;
}

class CreatePdfPageDefaults {
  CreatePdfPageDefaults._();

  static const List<CreatePdfPaperSize> paperSizes = <CreatePdfPaperSize>[
    CreatePdfPaperSize('A5', 148, 210),
    CreatePdfPaperSize('A4', 210, 297),
    CreatePdfPaperSize('A3', 297, 420),
    CreatePdfPaperSize('B5', 176, 250),
    CreatePdfPaperSize('B4', 250, 353),
    CreatePdfPaperSize('Letter', 216, 279),
    CreatePdfPaperSize('Legal', 216, 356),
  ];

  static const List<CreatePdfPageColorOption> pageColors =
      <CreatePdfPageColorOption>[
        CreatePdfPageColorOption('White', Color(0xFFFFFFFF)),
        CreatePdfPageColorOption('Light grey', Color(0xFFEEEEED)),
        CreatePdfPageColorOption('Light blue', Color(0xFFE8F5FF)),
        CreatePdfPageColorOption('Light pink', Color(0xFFFFE5E6)),
        CreatePdfPageColorOption('Light yellow', Color(0xFFFFF8DC)),
        CreatePdfPageColorOption('Light mint', Color(0xFFD9F7E9)),
      ];

  static CreatePdfPaperSize paperSizeByNameOrDimensions(
    String name,
    double widthMm,
    double heightMm,
  ) {
    for (final size in paperSizes) {
      if (size.name == name) return size;
    }
    final shortEdge = widthMm < heightMm ? widthMm : heightMm;
    final longEdge = widthMm < heightMm ? heightMm : widthMm;
    for (final size in paperSizes) {
      if ((size.widthMm - shortEdge).abs() < 0.5 &&
          (size.heightMm - longEdge).abs() < 0.5) {
        return size;
      }
    }
    return paperSizes[1]; // A4
  }

  static int colorIndexFor(Color color) {
    for (var i = 0; i < pageColors.length; i++) {
      if (pageColors[i].color.toARGB32() == color.toARGB32()) {
        return i;
      }
    }
    return 0;
  }
}

@immutable
class CreatePdfPageSpec {
  const CreatePdfPageSpec({
    required this.template,
    required this.paperSize,
    required this.pageWidthMm,
    required this.pageHeightMm,
    required this.pageColor,
    required this.orientation,
  });

  factory CreatePdfPageSpec.fromSelection({
    required String template,
    required CreatePdfPaperSize size,
    required Color pageColor,
    required CreatePdfOrientation orientation,
  }) {
    final landscape = orientation == CreatePdfOrientation.landscape;
    return CreatePdfPageSpec(
      template: template,
      paperSize: size.name,
      pageWidthMm: landscape ? size.heightMm : size.widthMm,
      pageHeightMm: landscape ? size.widthMm : size.heightMm,
      pageColor: pageColor,
      orientation: orientation,
    );
  }

  final String template;
  final String paperSize;
  final double pageWidthMm;
  final double pageHeightMm;
  final Color pageColor;
  final CreatePdfOrientation orientation;
}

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

  CreatePdfPageSpec get pageSpec => CreatePdfPageSpec(
    template: template,
    paperSize: paperSize,
    pageWidthMm: pageWidthMm,
    pageHeightMm: pageHeightMm,
    pageColor: pageColor,
    orientation: orientation,
  );
}
