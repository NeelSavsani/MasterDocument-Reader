import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:office_viewer/office_viewer.dart';
import 'package:path_provider/path_provider.dart';

import 'image_filter_service.dart';
import 'image_gallery_service.dart';
import 'image_pdf_generation_service.dart';

/// Converts supported Word files using the same local Office renderer as the
/// in-app viewer. The current renderer exposes pages as rendered tiles, not a
/// semantic PDF export, so resulting PDF pages are flattened page images.
class WordToPdfConversionService {
  WordToPdfConversionService._();

  static Future<String> createTemporaryPdf(String sourcePath) async {
    final source = File(sourcePath);
    if (!await source.exists()) {
      throw const FileSystemException('The selected Word document is missing.');
    }

    final controller = OfficeDocumentController(
      viewOptions: const OfficeViewOptions(scrollbarsEnabled: false),
    );
    final renderedPaths = <String>[];
    try {
      await controller.load(DocumentSource.file(sourcePath));
      final handle = controller.handle;
      if (handle == null) {
        throw const FormatException('This Word document could not be opened.');
      }

      // DOCX pagination is progressive; wait for the engine to publish every
      // page before starting conversion so no pages are silently omitted.
      final paginationDeadline = DateTime.now().add(const Duration(minutes: 3));
      while (!handle.partsFinal) {
        if (DateTime.now().isAfter(paginationDeadline)) {
          throw TimeoutException('The document took too long to paginate.');
        }
        await Future<void>.delayed(const Duration(milliseconds: 40));
      }
      final parts = List<PartInfo>.of(handle.parts);
      if (parts.isEmpty) {
        throw const FormatException('The Word document contains no pages.');
      }

      final tempDirectory = await getTemporaryDirectory();
      for (final part in parts) {
        if (part.kind != PartKind.page ||
            part.size.width <= 0 ||
            part.size.height <= 0) {
          throw const FormatException('The document contains an invalid page.');
        }

        // Keep pages sharp while bounding peak memory for very large paper
        // sizes. Rendering uses the Office engine, not a screenshot of UI.
        final scale = math
            .min(2.0, math.min(1800 / part.size.width, 2400 / part.size.height))
            .clamp(0.5, 2.0)
            .toDouble();
        final tile = await handle.renderTile(
          TileRequest(
            partIndex: part.index,
            region: ui.Offset.zero & part.size,
            scale: scale,
            partRevision: part.revision,
          ),
        );

        ui.Image? image;
        try {
          switch (tile) {
            case ImageTile():
              image = tile.image;
            case PixelTile():
              image = await tile.toImage();
          }
          final renderedImage = image;
          final png = await renderedImage.toByteData(
            format: ui.ImageByteFormat.png,
          );
          if (png == null) {
            throw const FormatException('Could not encode a rendered page.');
          }
          final path =
              '${tempDirectory.path}${Platform.pathSeparator}'
              'mdr_word_page_${DateTime.now().microsecondsSinceEpoch}_'
              '${part.index}.png';
          await File(path).writeAsBytes(
            png.buffer.asUint8List(png.offsetInBytes, png.lengthInBytes),
            flush: true,
          );
          renderedPaths.add(path);
        } finally {
          if (tile is ImageTile) {
            tile.dispose();
          } else {
            image?.dispose();
            tile.dispose();
          }
        }
      }

      final pages = [
        for (var i = 0; i < renderedPaths.length; i++)
          ProcessedGalleryImage(
            source: GalleryImage(
              id: 'word-page-$i',
              path: renderedPaths[i],
              name: 'Page ${i + 1}',
            ),
            outputPath: renderedPaths[i],
            filter: ImageFilterPreset.original,
          ),
      ];
      return await ImagePdfGenerationService.createPdf(
        pages,
        fileName: 'word_conversion_${DateTime.now().microsecondsSinceEpoch}',
        saveToDownloads: false,
      );
    } on Object catch (error) {
      if (error is FormatException || error is FileSystemException) rethrow;
      throw StateError('Could not convert this Word document: $error');
    } finally {
      controller.dispose();
      for (final path in renderedPaths) {
        try {
          await File(path).delete();
        } on FileSystemException {
          // Temporary page cleanup is best effort.
        }
      }
    }
  }
}
