import 'dart:collection';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:masterdocumentreader/services/image_pdf_generation_service.dart';
import 'package:native_pdf_kit/native_pdf_kit.dart' as native_pdf;
import 'package:path_provider/path_provider.dart';
import 'package:pdfrx/pdfrx.dart' as pdfrx;

/// An open PDF and a small LRU cache of rendered page thumbnails for the
/// shared image-to-PDF sorting UI.
class PdfPageSortSource {
  PdfPageSortSource._({
    required this.path,
    required this.fileName,
    required pdfrx.PdfDocument document,
  }) : _document = document;

  static const _maxCachedThumbnails = 24;
  static const _thumbnailWidth = 260;

  final String path;
  final String fileName;
  final pdfrx.PdfDocument _document;
  final LinkedHashMap<int, Uint8List> _thumbnails =
      LinkedHashMap<int, Uint8List>();
  final Map<int, Future<Uint8List?>> _pending = {};
  bool _disposed = false;

  int get pageCount => _document.pages.length;

  static Future<PdfPageSortSource> open({
    required String path,
    required String fileName,
  }) async {
    await pdfrx.pdfrxFlutterInitialize();
    final document = await pdfrx.PdfDocument.openFile(
      path,
      useProgressiveLoading: false,
    );
    if (document.pages.isEmpty) {
      await document.dispose();
      throw const FormatException('The selected PDF contains no pages.');
    }
    return PdfPageSortSource._(
      path: path,
      fileName: fileName,
      document: document,
    );
  }

  Future<Uint8List?> thumbnail(int pageIndex) {
    if (_disposed || pageIndex < 0 || pageIndex >= pageCount) {
      return Future<Uint8List?>.value(null);
    }
    final cached = _thumbnails.remove(pageIndex);
    if (cached != null) {
      _thumbnails[pageIndex] = cached;
      return Future<Uint8List?>.value(cached);
    }
    return _pending.putIfAbsent(pageIndex, () => _renderThumbnail(pageIndex));
  }

  Future<Uint8List?> _renderThumbnail(int pageIndex) async {
    ui.Image? image;
    try {
      final page = _document.pages[pageIndex];
      image = await page.renderForDisplay(
        fullWidth: _thumbnailWidth.toDouble(),
        fullHeight: _thumbnailWidth * page.height / page.width,
        backgroundColor: 0xFFFFFFFF,
      );
      if (image == null || _disposed) return null;
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      if (data == null || _disposed) return null;
      final bytes = Uint8List.fromList(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      );
      _thumbnails[pageIndex] = bytes;
      while (_thumbnails.length > _maxCachedThumbnails) {
        _thumbnails.remove(_thumbnails.keys.first);
      }
      return bytes;
    } catch (error) {
      debugPrint('Could not render PDF page $pageIndex thumbnail: $error');
      return null;
    } finally {
      image?.dispose();
      _pending.remove(pageIndex);
    }
  }

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _thumbnails.clear();
    _pending.clear();
    await _document.dispose();
  }
}

class PdfPageManagementService {
  PdfPageManagementService._();

  static Future<String> reorderAndSave({
    required String sourcePath,
    required String outputName,
    required List<int> pageOrder,
  }) async {
    if (pageOrder.isEmpty) {
      throw const FormatException('Keep at least one page in the PDF.');
    }
    final sourceFile = File(sourcePath);
    if (!await sourceFile.exists()) {
      throw FileSystemException('The selected PDF is unavailable.', sourcePath);
    }
    final originalBytes = await sourceFile.readAsBytes();
    final baseName = _validatedBaseName(outputName);
    final originalPageSizes = await _readPageSizes(sourcePath);
    if (pageOrder.any(
          (index) => index < 0 || index >= originalPageSizes.length,
        ) ||
        pageOrder.toSet().length != pageOrder.length) {
      throw const FormatException('The selected page order is invalid.');
    }

    final edited = await compute(_reorderPdfInBackground, <String, Object>{
      'bytes': originalBytes,
      'pageOrder': pageOrder,
    });
    final outputBytes = edited['bytes']! as Uint8List;
    final outputPageCount = edited['pageCount']! as int;
    final changed = edited['changed']! as bool;
    if (!changed ||
        outputPageCount != pageOrder.length ||
        outputBytes.isEmpty) {
      throw const FormatException(
        'This PDF could not be safely reordered. The original was not changed.',
      );
    }

    final tempDirectory = await getTemporaryDirectory();
    final temporary = File(
      '${tempDirectory.path}${Platform.pathSeparator}'
      '${baseName}_${DateTime.now().microsecondsSinceEpoch}.pdf',
    );
    try {
      await temporary.writeAsBytes(outputBytes, flush: true);
      final outputPageSizes = await _readPageSizes(temporary.path);
      if (outputPageSizes.length != pageOrder.length ||
          !_pageSizesMatchOrder(
            originalPageSizes,
            outputPageSizes,
            pageOrder,
          )) {
        throw const FormatException(
          'The reordered PDF failed page validation. The original was not changed.',
        );
      }

      String? savedPath;
      for (var suffix = 1; suffix <= 100; suffix++) {
        final candidate = suffix == 1 ? baseName : '${baseName}_$suffix';
        try {
          savedPath = await ImagePdfGenerationService.publishTemporaryPdf(
            temporary.path,
            '$candidate.pdf',
          );
          break;
        } on PlatformException catch (error) {
          if (error.code != 'FILE_EXISTS' || suffix == 100) rethrow;
        }
      }
      if (savedPath == null) {
        throw StateError('Could not choose a unique output filename.');
      }
      final savedFile = File(savedPath);
      if (!await savedFile.exists() || await savedFile.length() == 0) {
        throw FileSystemException(
          'The output PDF could not be verified.',
          savedPath,
        );
      }
      return savedPath;
    } finally {
      if (await temporary.exists()) {
        try {
          await temporary.delete();
        } on FileSystemException {
          // Preserve the original operation result if cleanup alone fails.
        }
      }
    }
  }

  static Future<List<({double width, double height})>> _readPageSizes(
    String path,
  ) async {
    await pdfrx.pdfrxFlutterInitialize();
    final document = await pdfrx.PdfDocument.openFile(
      path,
      useProgressiveLoading: false,
    );
    try {
      if (document.pages.isEmpty) {
        throw const FormatException('The PDF contains no pages.');
      }
      return document.pages
          .map((page) => (width: page.width, height: page.height))
          .toList(growable: false);
    } finally {
      await document.dispose();
    }
  }

  static bool _pageSizesMatchOrder(
    List<({double width, double height})> original,
    List<({double width, double height})> output,
    List<int> order,
  ) {
    for (var index = 0; index < order.length; index++) {
      final expected = original[order[index]];
      if ((expected.width - output[index].width).abs() > .1 ||
          (expected.height - output[index].height).abs() > .1) {
        return false;
      }
    }
    return true;
  }

  static String _validatedBaseName(String value) {
    final name = value.trim().replaceFirst(
      RegExp(r'(?:\.pdf)+$', caseSensitive: false),
      '',
    );
    if (name.isEmpty ||
        name == '.' ||
        name == '..' ||
        RegExp(r'[<>:"/\\|?*\x00-\x1F]').hasMatch(name)) {
      throw const FormatException('Enter a valid PDF filename.');
    }
    return name;
  }
}

Map<String, Object> _reorderPdfInBackground(Map<String, Object> input) {
  final result = native_pdf.reorderPdfPages(
    input['bytes']! as Uint8List,
    input['pageOrder']! as List<int>,
  );
  return <String, Object>{
    'bytes': result.bytes,
    'changed': result.changed,
    'pageCount': result.pageCount,
  };
}
