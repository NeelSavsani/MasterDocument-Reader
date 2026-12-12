import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:archive/archive.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdfrx/pdfrx.dart';

class PdfToWordConversionService {
  PdfToWordConversionService._();

  static const mimeType =
      'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
  static const _channel = MethodChannel('master_document_reader/sharing');

  /// Extracts selectable text and runs local OCR over each page before making
  /// an editable DOCX. Rendered pages and recognized text stay on-device.
  static Future<PdfToWordConversionResult> createTemporaryDocx(
    String pdfPath,
  ) async {
    final temporaryDirectory = await getTemporaryDirectory();
    await pdfrxFlutterInitialize();
    final document = await PdfDocument.openFile(pdfPath);
    final pages = <String>[];
    final pagesWithWarnings = <int>{};
    final scripts = <String>[
      'latin',
      'chinese',
      'devanagari',
      'japanese',
      'korean',
    ];
    var ocrReady = false;
    var ocrInitializationFailed = false;
    try {
      if (document.pages.isEmpty) {
        throw const FormatException('The PDF does not contain any pages.');
      }

      try {
        await _channel.invokeMethod<void>('initializePdfOcr');
        ocrReady = true;
      } catch (_) {
        // Keep selectable-text conversion available if OCR setup fails.
        ocrInitializationFailed = true;
      }

      for (var index = 0; index < document.pages.length; index++) {
        final page = document.pages[index];
        final positionedLines = <_PositionedLine>[];
        var pageHasVisibleContent = false;

        try {
          final structuredText = await page.loadStructuredText(
            ensureLoaded: true,
          );
          positionedLines.addAll(
            _digitalLines(
              structuredText.fullText,
              structuredText.charRects,
              page.height,
            ),
          );
        } catch (_) {
          pagesWithWarnings.add(index + 1);
        }

        if (ocrReady) {
          final renderSize = _ocrRenderSize(page.width, page.height);
          ui.Image? renderedPage;
          File? renderedFile;
          try {
            renderedPage = await page.renderForDisplay(
              fullWidth: renderSize.width,
              fullHeight: renderSize.height,
              backgroundColor: 0xFFFFFFFF,
            );
            if (renderedPage == null) {
              throw const FormatException('Could not render this PDF page.');
            }
            final png = await renderedPage.toByteData(
              format: ui.ImageByteFormat.png,
            );
            if (png == null) {
              throw const FormatException(
                'Could not prepare this page for OCR.',
              );
            }
            renderedFile = File(
              '${temporaryDirectory.path}${Platform.pathSeparator}'
              'mdr_ocr_${DateTime.now().microsecondsSinceEpoch}_$index.png',
            );
            await renderedFile.writeAsBytes(
              png.buffer.asUint8List(png.offsetInBytes, png.lengthInBytes),
              flush: true,
            );

            final ocrLines = <_PositionedLine>[];
            var successfulScripts = 0;
            var failedScripts = 0;
            for (final script in scripts) {
              try {
                final response = await _channel
                    .invokeMapMethod<String, Object?>(
                      'recognizePdfPage',
                      <String, Object?>{
                        'imagePath': renderedFile.path,
                        'script': script,
                      },
                    );
                if (response == null) continue;
                successfulScripts++;
                final responseLines = response['lines'];
                if (responseLines is! List) continue;
                for (final item in responseLines) {
                  if (item is! Map) continue;
                  final value = (item['text'] as String? ?? '').trim();
                  if (value.isEmpty) continue;
                  final left = (item['left'] as num?)?.toDouble() ?? 0;
                  final top = (item['top'] as num?)?.toDouble() ?? 0;
                  ocrLines.add(
                    _PositionedLine(
                      text: value,
                      top: top * page.height / renderedPage.height,
                      left: left * page.width / renderedPage.width,
                    ),
                  );
                }
              } catch (_) {
                // Continue with the other local script models for this page.
                failedScripts++;
              }
            }
            if (successfulScripts == 0 || failedScripts > 0) {
              pagesWithWarnings.add(index + 1);
            }
            positionedLines.addAll(_uniqueOcrLines(ocrLines, positionedLines));
            if (positionedLines.isEmpty) {
              pageHasVisibleContent = await _hasVisiblePageContentSafely(page);
            }
          } catch (_) {
            pagesWithWarnings.add(index + 1);
            pageHasVisibleContent = await _hasVisiblePageContentSafely(page);
          } finally {
            renderedPage?.dispose();
            if (renderedFile != null) {
              try {
                if (await renderedFile.exists()) await renderedFile.delete();
              } on FileSystemException {
                // Best-effort cleanup of each temporary OCR image.
              }
            }
          }
        } else if (positionedLines.isEmpty) {
          pageHasVisibleContent = await _hasVisiblePageContentSafely(page);
        }

        final pageText = _joinPositionedLines(positionedLines);
        if (pageText.isEmpty && pageHasVisibleContent) {
          pagesWithWarnings.add(index + 1);
          pages.add(
            '[No readable text was recognized on source page ${index + 1}.]',
          );
        } else {
          pages.add(pageText);
        }
      }
    } finally {
      await document.dispose();
      try {
        await _channel.invokeMethod<void>('closePdfOcr');
      } on Object {
        // Ignore cleanup when native initialization did not complete.
      }
    }

    final extractedText = pages
        .where((page) => !page.startsWith('[No readable text'))
        .join()
        .trim();
    if (extractedText.isEmpty) {
      final failedPages = pagesWithWarnings.isEmpty
          ? ''
          : ' Affected pages: ${pagesWithWarnings.join(', ')}.';
      throw PdfToWordConversionException(
        'No readable text could be extracted from this PDF.$failedPages',
      );
    }

    final archive = _buildDocx(pages);
    if (archive.findFile('[Content_Types].xml') == null ||
        archive.findFile('word/document.xml') == null ||
        (archive.findFile('word/document.xml')?.size ?? 0) <= 200) {
      throw const PdfToWordConversionException(
        'The Word document could not be assembled.',
      );
    }
    final encoded = ZipEncoder().encode(archive);
    if (encoded.length < 4 ||
        encoded[0] != 0x50 ||
        encoded[1] != 0x4b ||
        encoded[2] != 0x03 ||
        encoded[3] != 0x04) {
      throw const PdfToWordConversionException(
        'The Word document could not be encoded.',
      );
    }

    final output = File(
      '${temporaryDirectory.path}${Platform.pathSeparator}'
      'mdr_${DateTime.now().microsecondsSinceEpoch}.docx',
    );
    try {
      await output.writeAsBytes(encoded, flush: true);
      return PdfToWordConversionResult(
        file: output,
        pagesWithWarnings: pagesWithWarnings.toList()..sort(),
        ocrInitializationFailed: ocrInitializationFailed,
      );
    } catch (_) {
      if (await output.exists()) await output.delete();
      rethrow;
    }
  }

  static Future<String> saveToDownloads(
    File temporaryDocx,
    String fileName,
  ) async {
    final path = await _channel.invokeMethod<String>(
      'saveDocumentToDownloads',
      <String, String>{
        'path': temporaryDocx.path,
        'fileName': fileName,
        'mimeType': mimeType,
      },
    );
    if (path == null || path.isEmpty) {
      throw const FileSystemException(
        'Android did not save the Word document.',
      );
    }
    return path;
  }

  static Future<String> rename(String path, String fileName) async {
    final renamedPath = await _channel.invokeMethod<String>(
      'renameDocument',
      <String, String>{
        'path': path,
        'fileName': fileName,
        'mimeType': mimeType,
      },
    );
    if (renamedPath == null || renamedPath.isEmpty) {
      throw const FileSystemException(
        'Android did not rename the Word document.',
      );
    }
    return renamedPath;
  }

  static Future<void> openLocation(String path) => _channel.invokeMethod<void>(
    'openDocumentLocation',
    <String, String>{'path': path, 'mimeType': mimeType},
  );

  static Future<bool> isValidDocx(String path) async {
    try {
      final archive = ZipDecoder().decodeBytes(
        await File(path).readAsBytes(),
        verify: true,
      );
      return archive.findFile('[Content_Types].xml') != null &&
          archive.findFile('_rels/.rels') != null &&
          archive.findFile('word/document.xml') != null &&
          archive.findFile('word/styles.xml') != null;
    } on Object {
      return false;
    }
  }

  static Archive _buildDocx(List<String> pages) {
    final archive = Archive();
    archive.addFile(
      ArchiveFile.string(
        '[Content_Types].xml',
        '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
<Default Extension="xml" ContentType="application/xml"/>
<Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>
<Override PartName="/word/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.styles+xml"/>
<Override PartName="/docProps/core.xml" ContentType="application/vnd.openxmlformats-package.core-properties+xml"/>
<Override PartName="/docProps/app.xml" ContentType="application/vnd.openxmlformats-officedocument.extended-properties+xml"/>
</Types>''',
      ),
    );
    archive.addFile(
      ArchiveFile.string(
        '_rels/.rels',
        '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/>
<Relationship Id="rId2" Type="http://schemas.openxmlformats.org/package/2006/relationships/metadata/core-properties" Target="docProps/core.xml"/>
<Relationship Id="rId3" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/extended-properties" Target="docProps/app.xml"/>
</Relationships>''',
      ),
    );
    archive.addFile(
      ArchiveFile.string(
        'word/_rels/document.xml.rels',
        '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>
</Relationships>''',
      ),
    );
    archive.addFile(ArchiveFile.string('word/styles.xml', _stylesXml));
    archive.addFile(
      ArchiveFile.string('docProps/core.xml', _corePropertiesXml),
    );
    archive.addFile(ArchiveFile.string('docProps/app.xml', _appPropertiesXml));
    archive.addFile(
      ArchiveFile.string('word/document.xml', _documentXml(pages)),
    );
    return archive;
  }

  static String _documentXml(List<String> pages) {
    final body = StringBuffer();
    for (var pageIndex = 0; pageIndex < pages.length; pageIndex++) {
      if (pageIndex > 0) {
        body.write('<w:p><w:r><w:br w:type="page"/></w:r></w:p>');
      }
      for (final rawLine in pages[pageIndex].split(RegExp(r'\r?\n'))) {
        final line = rawLine.trim();
        if (line.isEmpty) continue;
        final isHeading = _looksLikeHeading(line);
        final isListItem = RegExp(r'^(?:[•▪◦‣*-]|\d+[.)])\s+').hasMatch(line);
        final style = isHeading
            ? '<w:pPr><w:pStyle w:val="Heading1"/></w:pPr>'
            : isListItem
            ? '<w:pPr><w:pStyle w:val="ListParagraph"/></w:pPr>'
            : '';
        final runProperties = isHeading ? '<w:rPr><w:b/></w:rPr>' : '';
        body
          ..write('<w:p>$style<w:r>$runProperties<w:t xml:space="preserve">')
          ..write(_escapeXml(line))
          ..write('</w:t></w:r></w:p>');
      }
    }
    body.write(
      '<w:sectPr><w:pgSz w:w="12240" w:h="15840"/>'
      '<w:pgMar w:top="1440" w:right="1440" w:bottom="1440" '
      'w:left="1440" w:header="708" w:footer="708" w:gutter="0"/>'
      '</w:sectPr>',
    );
    return '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"><w:body>${body.toString()}</w:body></w:document>''';
  }

  static bool _looksLikeHeading(String line) {
    if (line.length > 90 || line.length < 3) return false;
    final letters = line.replaceAll(RegExp(r'[^A-Za-z]'), '');
    return letters.length > 2 && letters == letters.toUpperCase();
  }

  static String _escapeXml(String text) {
    final result = StringBuffer();
    for (final rune in text.runes) {
      // PDF text can contain control characters that XML 1.0 cannot represent.
      if (rune != 0x9 &&
          rune != 0xA &&
          rune != 0xD &&
          (rune < 0x20 ||
              rune > 0xD7FF && rune < 0xE000 ||
              rune > 0xFFFD && rune < 0x10000)) {
        continue;
      }
      switch (rune) {
        case 0x26:
          result.write('&amp;');
        case 0x3C:
          result.write('&lt;');
        case 0x3E:
          result.write('&gt;');
        case 0x22:
          result.write('&quot;');
        case 0x27:
          result.write('&apos;');
        default:
          result.writeCharCode(rune);
      }
    }
    return result.toString();
  }

  static ui.Size _ocrRenderSize(double pageWidth, double pageHeight) {
    const preferredScale = 2.5; // 180 DPI for PDF pages measured in points.
    const maxDimension = 2800.0;
    final scale = math.min(
      preferredScale,
      maxDimension / math.max(pageWidth, pageHeight),
    );
    return ui.Size(
      math.max(1, (pageWidth * scale).round()).toDouble(),
      math.max(1, (pageHeight * scale).round()).toDouble(),
    );
  }

  static List<_PositionedLine> _digitalLines(
    String text,
    List<PdfRect> charRects,
    double pageHeight,
  ) {
    final lines = <_PositionedLine>[];
    for (final match in RegExp(r'[^\r\n]+').allMatches(text)) {
      final line = match.group(0)?.trim() ?? '';
      if (line.isEmpty) continue;
      var leftTotal = 0.0;
      var topTotal = 0.0;
      var rectCount = 0;
      final end = math.min(match.end, charRects.length);
      for (var charIndex = match.start; charIndex < end; charIndex++) {
        final rect = charRects[charIndex];
        if (rect.isEmpty) continue;
        leftTotal += rect.left;
        topTotal += pageHeight - rect.center.y;
        rectCount++;
      }
      final fallbackTop = lines.isEmpty ? 0.0 : lines.last.top + 14;
      lines.add(
        _PositionedLine(
          text: line,
          top: rectCount == 0 ? fallbackTop : topTotal / rectCount,
          left: rectCount == 0 ? 0 : leftTotal / rectCount,
        ),
      );
    }
    return lines;
  }

  static List<_PositionedLine> _uniqueOcrLines(
    List<_PositionedLine> ocrLines,
    List<_PositionedLine> existingLines,
  ) {
    final accepted = <_PositionedLine>[];
    final known = existingLines
        .map((line) => _normalizeForMatch(line.text))
        .where((line) => line.isNotEmpty)
        .toList();
    final existingWords = existingLines
        .expand((line) => line.text.toLowerCase().split(RegExp(r'\s+')))
        .where((word) => word.isNotEmpty)
        .toSet();
    for (final line in ocrLines) {
      final normalized = _normalizeForMatch(line.text);
      if (normalized.length < 2) continue;
      final duplicate = known.any((existing) {
        if (existing == normalized) return true;
        if (existing.length >= 8 && existing.contains(normalized)) return true;
        if (normalized.length >= 8 && normalized.contains(existing)) {
          return true;
        }
        final tokens = line.text.toLowerCase().split(RegExp(r'\s+'))
          ..removeWhere((word) => word.isEmpty);
        if (tokens.length < 3) return false;
        final covered = tokens.where(existingWords.contains).length;
        return covered / tokens.length >= 0.85;
      });
      if (duplicate) continue;
      known.add(normalized);
      accepted.add(line);
    }
    return accepted;
  }

  static String _normalizeForMatch(String value) => value
      .toLowerCase()
      .replaceAll(RegExp(r'[\s.,;:!?()\[\]{}"\u2018\u2019\u201c\u201d]'), '');

  static String _joinPositionedLines(List<_PositionedLine> lines) {
    lines.sort((a, b) {
      final verticalDifference = a.top - b.top;
      if (verticalDifference.abs() > 5) return verticalDifference.sign.toInt();
      return a.left.compareTo(b.left);
    });
    return lines
        .map((line) => line.text.trim())
        .where((text) => text.isNotEmpty)
        .join('\n');
  }

  static Future<bool> _hasVisiblePageContent(PdfPage page) async {
    final image = await page.render(
      fullWidth: 120,
      fullHeight: math.max(120.0, 120 * page.height / page.width),
      backgroundColor: 0xFFFFFFFF,
    );
    if (image == null) return false;
    try {
      final pixels = image.pixels;
      for (var offset = 0; offset + 3 < pixels.length; offset += 16) {
        final blue = pixels[offset];
        final green = pixels[offset + 1];
        final red = pixels[offset + 2];
        if (red < 242 || green < 242 || blue < 242) return true;
      }
      return false;
    } finally {
      image.dispose();
    }
  }

  static Future<bool> _hasVisiblePageContentSafely(PdfPage page) async {
    try {
      return await _hasVisiblePageContent(page);
    } on Object {
      // A broken render should not discard readable pages from the same PDF.
      return true;
    }
  }

  static const _stylesXml =
      '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:styles xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">
<w:style w:type="paragraph" w:default="1" w:styleId="Normal"><w:name w:val="Normal"/><w:qFormat/><w:pPr><w:spacing w:after="160" w:line="276" w:lineRule="auto"/></w:pPr><w:rPr><w:rFonts w:ascii="Calibri" w:hAnsi="Calibri"/><w:sz w:val="22"/></w:rPr></w:style>
<w:style w:type="paragraph" w:styleId="Heading1"><w:name w:val="heading 1"/><w:basedOn w:val="Normal"/><w:next w:val="Normal"/><w:qFormat/><w:pPr><w:keepNext/><w:spacing w:before="240" w:after="120"/></w:pPr><w:rPr><w:b/><w:sz w:val="30"/></w:rPr></w:style>
<w:style w:type="paragraph" w:styleId="ListParagraph"><w:name w:val="List Paragraph"/><w:basedOn w:val="Normal"/><w:pPr><w:ind w:left="360"/></w:pPr></w:style>
</w:styles>''';

  static const _corePropertiesXml =
      '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<cp:coreProperties xmlns:cp="http://schemas.openxmlformats.org/package/2006/metadata/core-properties" xmlns:dc="http://purl.org/dc/elements/1.1/" xmlns:dcterms="http://purl.org/dc/terms/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"><dc:creator>Master Document Reader</dc:creator><dc:title>Converted PDF</dc:title></cp:coreProperties>''';

  static const _appPropertiesXml =
      '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Properties xmlns="http://schemas.openxmlformats.org/officeDocument/2006/extended-properties" xmlns:vt="http://schemas.openxmlformats.org/officeDocument/2006/docPropsVTypes"><Application>Master Document Reader</Application></Properties>''';
}

class PdfToWordConversionResult {
  const PdfToWordConversionResult({
    required this.file,
    required this.pagesWithWarnings,
    required this.ocrInitializationFailed,
  });

  final File file;
  final List<int> pagesWithWarnings;
  final bool ocrInitializationFailed;

  String? get warningMessage {
    final messages = <String>[];
    if (ocrInitializationFailed) {
      messages.add(
        'On-device OCR could not start, so text inside images may be missing.',
      );
    }
    if (pagesWithWarnings.isNotEmpty) {
      messages.add(
        'Some text could not be recognized on page'
        '${pagesWithWarnings.length == 1 ? '' : 's'} '
        '${pagesWithWarnings.join(', ')}.',
      );
    }
    return messages.isEmpty ? null : messages.join(' ');
  }
}

class _PositionedLine {
  const _PositionedLine({
    required this.text,
    required this.top,
    required this.left,
  });

  final String text;
  final double top;
  final double left;
}

class PdfToWordConversionException implements Exception {
  const PdfToWordConversionException(this.message);

  final String message;

  @override
  String toString() => message;
}
