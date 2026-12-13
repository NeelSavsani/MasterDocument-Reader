import 'dart:async';
import 'dart:developer' as developer;
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:office_viewer/office_viewer.dart';

import 'image_pdf_generation_service.dart';

/// Converts pages/slides using the local renderer that also powers the Office
/// viewer. This engine provides rendered tiles, not semantic PDF export, so
/// output pages are flattened images.
class OfficeToPdfConversionService {
  OfficeToPdfConversionService._();

  static const _logTag = 'PPT_TO_PDF';

  static Future<String> createTemporaryPdf(
    String sourcePath, {
    required PartKind expectedPartKind,
  }) async {
    if (expectedPartKind != PartKind.page &&
        expectedPartKind != PartKind.slide) {
      throw ArgumentError.value(
        expectedPartKind,
        'expectedPartKind',
        'Only document pages and presentation slides can be exported.',
      );
    }

    final total = Stopwatch()..start();
    // Keep only currently in-flight pages here. Retaining every completed
    // Future would also retain its full-resolution RGBA result until export
    // finishes, which can consume several hundred MB for large decks.
    final pendingRenderFutures = <Future<PdfRawPage>>{};
    final source = File(sourcePath);
    if (!await source.exists()) {
      throw const FileSystemException(
        'The selected Office document is missing.',
      );
    }
    final sourceBytes = await source.length();
    developer.log('Source file size: $sourceBytes bytes', name: _logTag);

    final initializeWatch = Stopwatch()..start();
    final controller = OfficeDocumentController(
      viewOptions: const OfficeViewOptions(scrollbarsEnabled: false),
    );
    initializeWatch.stop();
    developer.log(
      'Rendering engine/controller initialization: '
      '${initializeWatch.elapsedMilliseconds} ms',
      name: _logTag,
    );

    try {
      // The Office engine API performs source reading, format detection,
      // parsing and renderer preparation as one load operation.
      final loading = Stopwatch()..start();
      await controller.load(DocumentSource.file(sourcePath));
      loading.stop();
      developer.log(
        'Presentation loading and parsing (combined by engine): '
        '${loading.elapsedMilliseconds} ms',
        name: _logTag,
      );

      final handle = controller.handle;
      if (handle == null) {
        throw const FormatException(
          'This Office document could not be opened.',
        );
      }

      // DOCX pagination is progressive. PPT/PPTX slides are published during
      // load. Wait for final parts so every page is included exactly once.
      final pagination = Stopwatch()..start();
      final paginationDeadline = DateTime.now().add(const Duration(minutes: 3));
      while (!handle.partsFinal) {
        if (DateTime.now().isAfter(paginationDeadline)) {
          throw TimeoutException('The document took too long to paginate.');
        }
        await Future<void>.delayed(const Duration(milliseconds: 40));
      }
      pagination.stop();
      developer.log(
        'Waiting for final slide/page list: ${pagination.elapsedMilliseconds} ms',
        name: _logTag,
      );

      final parts = List<PartInfo>.of(handle.parts);
      if (parts.isEmpty) {
        throw const FormatException(
          'The Office document contains no pages or slides.',
        );
      }
      for (final part in parts) {
        if (part.kind != expectedPartKind ||
            part.size.width <= 0 ||
            part.size.height <= 0) {
          throw const FormatException(
            'The presentation contains an invalid slide.',
          );
        }
      }
      developer.log('Slide count: ${parts.length}', name: _logTag);

      var totalRenderMs = 0;
      var totalPixelReadMs = 0;
      final renderConcurrency = math.min(
        2,
        math.max(1, handle.maxConcurrentRenders),
      );
      var nextSlideToRender = 0;
      final pendingRenders = <int, Future<PdfRawPage>>{};

      Future<PdfRawPage> renderSlide(int index) async {
        final part = parts[index];
        // Keep the renderer's existing 2x export resolution. Concurrency and
        // streaming buffers bound memory without lowering slide quality.
        const scale = 2.0;
        final renderWatch = Stopwatch()..start();
        final tile = await handle.renderTile(
          TileRequest(
            partIndex: part.index,
            region: ui.Offset.zero & part.size,
            scale: scale,
            partRevision: part.revision,
          ),
        );
        renderWatch.stop();
        totalRenderMs += renderWatch.elapsedMilliseconds;

        ui.Image? image;
        try {
          switch (tile) {
            case ImageTile():
              image = tile.image;
            case PixelTile():
              image = await tile.toImage();
          }
          final renderedImage = image;
          final pixelWatch = Stopwatch()..start();
          // Straight RGBA retains transparency without an intermediate PNG
          // encode/decode cycle or a temporary per-slide image file.
          final pixelData = await renderedImage.toByteData(
            format: ui.ImageByteFormat.rawStraightRgba,
          );
          pixelWatch.stop();
          if (pixelData == null) {
            throw const FormatException(
              'Could not read rendered slide pixels.',
            );
          }
          totalPixelReadMs += pixelWatch.elapsedMilliseconds;
          final pixels = Uint8List.view(
            pixelData.buffer,
            pixelData.offsetInBytes,
            pixelData.lengthInBytes,
          );
          developer.log(
            'Slide ${index + 1} render: ${renderWatch.elapsedMilliseconds} ms; '
            'pixel read: ${pixelWatch.elapsedMilliseconds} ms; '
            'resolution: ${renderedImage.width}x${renderedImage.height}',
            name: _logTag,
          );
          return (
            width: renderedImage.width,
            height: renderedImage.height,
            rgba: pixels,
          );
        } finally {
          if (tile is ImageTile) {
            tile.dispose();
          } else {
            image?.dispose();
            tile.dispose();
          }
        }
      }

      void scheduleRenders() {
        while (pendingRenders.length < renderConcurrency &&
            nextSlideToRender < parts.length) {
          final index = nextSlideToRender++;
          final renderFuture = renderSlide(index);
          pendingRenders[index] = renderFuture;
          pendingRenderFutures.add(renderFuture);
          // A later slide can fail while an earlier one is still rendering.
          // Attach a handler immediately to avoid an unhandled async error;
          // the ordered PDF callback still awaits and propagates that error.
          unawaited(
            renderFuture.then<void>(
              (_) {},
              onError: (Object error, StackTrace stackTrace) {},
            ),
          );
        }
      }

      Future<PdfRawPage> loadPageForPdf(int index) async {
        scheduleRenders();
        final renderFuture = pendingRenders.remove(index);
        if (renderFuture == null) {
          throw StateError(
            'Slide ${index + 1} was not scheduled for rendering.',
          );
        }
        try {
          return await renderFuture;
        } finally {
          pendingRenderFutures.remove(renderFuture);
          // Refill only when a render completes. At most two large raw slide
          // buffers are held at once, and the PDF callback preserves order.
          scheduleRenders();
        }
      }

      final pdfGeneration = Stopwatch()..start();
      final pdfPath = await ImagePdfGenerationService.createPdf(
        const [],
        fileName: 'office_conversion_${DateTime.now().microsecondsSinceEpoch}',
        saveToDownloads: false,
        preservePageAspectRatio: expectedPartKind == PartKind.slide,
        pageCount: parts.length,
        pageLoader: loadPageForPdf,
        profilingTag: expectedPartKind == PartKind.slide ? _logTag : null,
      );
      pdfGeneration.stop();
      final generatedPdfBytes = await File(pdfPath).length();
      final averageRenderMs = totalRenderMs / parts.length;
      developer.log(
        'Slide rendering total: $totalRenderMs ms; '
        'average: ${averageRenderMs.toStringAsFixed(1)} ms/slide',
        name: _logTag,
      );
      developer.log(
        'Rendered pixel extraction total: $totalPixelReadMs ms',
        name: _logTag,
      );
      developer.log(
        'PDF pipeline (slide callbacks, image processing, page creation): '
        '${pdfGeneration.elapsedMilliseconds} ms',
        name: _logTag,
      );
      developer.log(
        'Temporary PDF size: $generatedPdfBytes bytes',
        name: _logTag,
      );
      total.stop();
      developer.log(
        'Total conversion time (through temporary PDF creation): '
        '${total.elapsedMilliseconds} ms',
        name: _logTag,
      );
      return pdfPath;
    } on Object catch (error) {
      if (error is FormatException || error is FileSystemException) rethrow;
      throw StateError('Could not convert this Office document: $error');
    } finally {
      await Future.wait<void>(
        pendingRenderFutures.map(
          (render) => render.then<void>(
            (_) {},
            onError: (Object error, StackTrace stackTrace) {},
          ),
        ),
      );
      controller.dispose();
    }
  }
}
