import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:office_viewer/office_viewer.dart';

import 'package:masterdocumentreader/l10n/l10n_extension.dart';
import 'package:masterdocumentreader/screens/viewers/pdf_viewer_screen.dart'
    show showDocumentDetailsSheet;
import 'package:masterdocumentreader/services/ad_service.dart';
import 'package:masterdocumentreader/services/bookmark_service.dart';
import 'package:masterdocumentreader/services/document_scanner_service.dart';
import 'package:masterdocumentreader/services/image_pdf_generation_service.dart';
import 'package:masterdocumentreader/services/word_to_pdf_conversion_service.dart';
import 'package:masterdocumentreader/screens/image_tools/pdf_success_screen.dart';
import 'package:masterdocumentreader/theme/document_file_name_dialog.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/theme/app_theme.dart';

enum _WordLayout { continuousVertical, pageVertical, pageHorizontal }

class WordViewerScreen extends StatefulWidget {
  const WordViewerScreen({
    super.key,
    required this.document,
    this.showConvertToPdfAction = false,
  });

  final SupportedDocument document;
  final bool showConvertToPdfAction;

  @override
  State<WordViewerScreen> createState() => _WordViewerScreenState();
}

class _WordViewerScreenState extends State<WordViewerScreen> {
  static const _sharingChannel = MethodChannel(
    'master_document_reader/sharing',
  );
  static const _rtfExtensions = {'rtf'};

  late OfficeDocumentController _controller;
  final TextEditingController _rtfSearchController = TextEditingController();
  final ScrollController _rtfScrollController = ScrollController();
  final PageController _rtfPageController = PageController();
  _WordLayout _layout = _WordLayout.continuousVertical;
  bool _searchOpen = false;
  bool _chromeVisible = true;
  bool _bookmarked = false;
  bool _convertingToPdf = false;
  String? _rtfText;
  String? _error;

  bool get _isRtf => _rtfExtensions.contains(
    widget.document.name.split('.').last.toLowerCase(),
  );

  @override
  void initState() {
    super.initState();
    _loadBookmarkStatus();
    if (_isRtf) {
      _loadRtf();
    } else {
      _controller = _createController(_layout);
      unawaited(_controller.load(DocumentSource.file(widget.document.path)));
    }
  }

  OfficeDocumentController _createController(_WordLayout layout) =>
      OfficeDocumentController(
        viewOptions: OfficeViewOptions(
          scrollbarsEnabled: false,
          pagesScrollMode: switch (layout) {
            _WordLayout.continuousVertical =>
              OfficeScrollMode.continuousVertical,
            _WordLayout.pageVertical => OfficeScrollMode.pagedVertical,
            _WordLayout.pageHorizontal => OfficeScrollMode.pagedHorizontal,
          },
        ),
      );

  Future<void> _loadRtf() async {
    try {
      final contents = await File(widget.document.path).readAsString();
      final text = _rtfToPlainText(contents);
      if (mounted) setState(() => _rtfText = text);
    } on Object catch (error) {
      debugPrint('WORD_RTF_READ_FAILED: $error');
      if (mounted) {
        setState(() => _error = context.l10n.unableToReadRtfFile);
      }
    }
  }

  String _rtfToPlainText(String source) {
    final output = StringBuffer();
    var depth = 0;
    var skipDestination = false;
    var index = 0;
    while (index < source.length) {
      final char = source[index];
      if (char == '{') {
        depth++;
        if (index + 1 < source.length && source[index + 1] == '*') {
          skipDestination = true;
        }
        index++;
        continue;
      }
      if (char == '}') {
        depth--;
        if (depth <= 1) skipDestination = false;
        index++;
        continue;
      }
      if (char != '\\') {
        if (depth > 0 && !skipDestination && char != '\r' && char != '\n') {
          output.write(char);
        }
        index++;
        continue;
      }

      index++;
      if (index >= source.length) break;
      final next = source[index];
      if (next == '\\' || next == '{' || next == '}') {
        if (!skipDestination) output.write(next);
        index++;
        continue;
      }
      if (next == "'") {
        if (index + 2 < source.length) {
          final code = int.tryParse(
            source.substring(index + 1, index + 3),
            radix: 16,
          );
          if (code != null && !skipDestination) {
            output.write(String.fromCharCode(code));
          }
          index += 3;
        } else {
          index = source.length;
        }
        continue;
      }
      if (!RegExp(r'[a-zA-Z]').hasMatch(next)) {
        if (next == '~' && !skipDestination) output.write(' ');
        index++;
        continue;
      }
      final start = index;
      while (index < source.length &&
          RegExp(r'[a-zA-Z]').hasMatch(source[index])) {
        index++;
      }
      final word = source.substring(start, index).toLowerCase();
      final numberStart = index;
      if (index < source.length && source[index] == '-') index++;
      while (index < source.length && RegExp(r'\d').hasMatch(source[index])) {
        index++;
      }
      final number = int.tryParse(source.substring(numberStart, index));
      if (index < source.length && source[index] == ' ') index++;
      if (!skipDestination) {
        switch (word) {
          case 'par':
          case 'line':
            output.writeln();
            break;
          case 'tab':
            output.write('\t');
            break;
          case 'u':
            if (number != null) {
              output.write(String.fromCharCode(number & 0xffff));
            }
            break;
        }
      }
    }
    return output.toString().replaceAll(RegExp(r'\n{3,}'), '\n\n').trim();
  }

  Future<void> _loadBookmarkStatus() async {
    final documents = await BookmarkService.getBookmarks();
    if (!mounted) return;
    setState(
      () => _bookmarked = documents.any(
        (item) => item.path == widget.document.path,
      ),
    );
  }

  Future<void> _toggleBookmark() async {
    final next = !_bookmarked;
    final document = SupportedDocument(
      path: widget.document.path,
      name: widget.document.name,
      category: 'word',
      sizeBytes: widget.document.sizeBytes,
      modified: widget.document.modified,
    );
    await BookmarkService.setBookmarked(document, bookmarked: next);
    if (!mounted) return;
    setState(() => _bookmarked = next);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            next
                ? context.l10n.addedToBookmark
                : context.l10n.removedFromBookmark,
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.textPrimaryOf(context)),
          ),
          width: 200,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(milliseconds: 1800),
          backgroundColor: AppTheme.cardOf(context),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
      );
  }

  Future<void> _shareFile() async {
    try {
      await _sharingChannel.invokeMethod<void>('shareFile', {
        'path': widget.document.path,
        'fileName': widget.document.name,
      });
    } on PlatformException {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.unableToShareFile)));
      }
    } on MissingPluginException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.sharingNotAvailable)),
        );
      }
    }
  }

  Future<void> _changeLayout(_WordLayout next) async {
    if (next == _layout) return;
    if (_isRtf) {
      setState(() => _layout = next);
      return;
    }
    final currentPart = _controller.currentPartListenable.value;
    final previous = _controller;
    setState(() {
      _layout = next;
      _controller = _createController(next);
    });
    await _controller.load(DocumentSource.file(widget.document.path));
    if (!mounted) {
      previous.dispose();
      return;
    }
    final count = _controller.partsListenable.value.length;
    if (count > 0) {
      _controller.goToPart(currentPart.clamp(0, count - 1).toInt());
    }
    previous.dispose();
  }

  void _openSearch() {
    setState(() => _searchOpen = true);
    if (_isRtf) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) FocusScope.of(context).requestFocus(_rtfSearchFocus);
      });
    }
  }

  final FocusNode _rtfSearchFocus = FocusNode();

  Future<void> _showMoreMenu() async {
    var openPage = false;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      isScrollControlled: true,
      builder: (sheetContext) => _WordMoreSheet(
        document: widget.document,
        isBookmarked: _bookmarked,
        onInfo: () {
          Navigator.pop(sheetContext);
          Future<void>.delayed(Duration.zero, () {
            if (!mounted) return;
            showDocumentDetailsSheet(
              context,
              fileName: widget.document.name,
              filePath: widget.document.path,
              category: 'word',
            );
          });
        },
        onShare: () {
          Navigator.pop(sheetContext);
          _shareFile();
        },
        onBookmark: () {
          Navigator.pop(sheetContext);
          _toggleBookmark();
        },
        onGoToPage: () {
          openPage = true;
          Navigator.pop(sheetContext);
        },
        onPrint: () {
          Navigator.pop(sheetContext);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.l10n.printingNotAvailableWord)),
          );
        },
      ),
    );
    if (openPage && mounted) _showGoToPageDialog();
  }

  void _showGoToPageDialog() {
    final count = _isRtf
        ? _splitRtfPages(_rtfText ?? '').length
        : _controller.partsListenable.value.length;
    if (count == 0) return;
    showDialog<void>(
      context: context,
      builder: (context) => _GoToWordPageDialog(
        pageCount: count,
        onConfirm: (page) {
          Navigator.pop(context);
          if (_isRtf) {
            if (_layout == _WordLayout.continuousVertical) {
              _rtfScrollController.animateTo(
                (page - 1) * 540,
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOut,
              );
            } else {
              _rtfPageController.jumpToPage(page - 1);
            }
          } else {
            _controller.goToPart(page - 1);
          }
        },
      ),
    );
  }

  Future<void> _showViewOptions() async {
    final selected = await showModalBottomSheet<_WordLayout>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      builder: (context) => _WordViewOptionsSheet(selected: _layout),
    );
    if (selected != null) await _changeLayout(selected);
  }

  Future<void> _rotate() async {
    final landscape = MediaQuery.orientationOf(context) == Orientation.portrait;
    await SystemChrome.setPreferredOrientations(
      landscape
          ? const [
              DeviceOrientation.landscapeLeft,
              DeviceOrientation.landscapeRight,
            ]
          : const [DeviceOrientation.portraitUp],
    );
  }

  String get _suggestedPdfName => widget.document.name.replaceFirst(
    RegExp(r'\.(docx|doc)$', caseSensitive: false),
    '',
  );

  Future<void> _convertToPdf() async {
    if (_convertingToPdf || _isRtf) return;
    String? temporaryPdf;
    setState(() => _convertingToPdf = true);
    try {
      temporaryPdf = await WordToPdfConversionService.createTemporaryPdf(
        widget.document.path,
      );
    } catch (error) {
      debugPrint('WORD_TO_PDF_CONVERSION_FAILED: $error');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(_conversionErrorMessage(error))));
      }
    } finally {
      if (mounted) setState(() => _convertingToPdf = false);
    }
    if (!mounted || temporaryPdf == null) return;

    try {
      final savedPdf = await showDialog<String>(
        context: context,
        barrierDismissible: false,
        builder: (_) => DocumentFileNameDialog(
          initialName: _suggestedPdfName.isEmpty
              ? 'Converted_Document'
              : _suggestedPdfName,
          extension: '.pdf',
          onCreate: (baseName) => ImagePdfGenerationService.publishTemporaryPdf(
            temporaryPdf!,
            '$baseName.pdf',
          ),
          onError: (error) {
            if (error is PlatformException && error.code == 'FILE_EXISTS') {
              return context.l10n.pdfNameAlreadyExists;
            }
            return context.l10n.couldNotSaveConvertedPdf;
          },
        ),
      );
      if (savedPdf == null || !mounted) return;
      final notice = context.l10n.wordViewerPdfExportNotice;
      await AdService.showInterstitial();
      if (!mounted) return;
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => PdfSuccessScreen(
            filePath: savedPdf,
            fileName: savedPdf.split(Platform.pathSeparator).last,
            conversionNotice: notice,
          ),
        ),
      );
    } catch (error) {
      debugPrint('WORD_TO_PDF_SAVE_FAILED: $error');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.couldNotSaveConvertedPdf)),
        );
      }
    } finally {
      try {
        final temporary = File(temporaryPdf);
        if (await temporary.exists()) await temporary.delete();
      } on FileSystemException {
        // A published PDF remains available even if temporary cleanup fails.
      }
    }
  }

  String _conversionErrorMessage(Object error) {
    if (error is FileSystemException) {
      return context.l10n.couldNotReadWordDocument;
    }
    if (error is FormatException) {
      return context.l10n.couldNotConvertWordDocument;
    }
    if (error.toString().toLowerCase().contains('password')) {
      return context.l10n.passwordProtectedWordCannotConvert;
    }
    return context.l10n.couldNotConvertWordDocument;
  }

  void _toggleViewerChrome() {
    if (_searchOpen) return;
    setState(() => _chromeVisible = !_chromeVisible);
  }

  @override
  void dispose() {
    if (!_isRtf) _controller.dispose();
    _rtfSearchController.dispose();
    _rtfSearchFocus.dispose();
    _rtfScrollController.dispose();
    _rtfPageController.dispose();
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundOf(context),
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                if (_chromeVisible)
                  SizedBox(
                    height: 48,
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: Icon(
                            Icons.arrow_back_ios_new,
                            size: 18,
                            color: AppTheme.textPrimaryOf(context),
                          ),
                        ),
                        Expanded(
                          child: _searchOpen && !_isRtf
                              ? OfficeSearchBar(controller: _controller)
                              : _searchOpen
                              ? TextField(
                                  controller: _rtfSearchController,
                                  focusNode: _rtfSearchFocus,
                                  autofocus: true,
                                  onChanged: (_) => setState(() {}),
                                  style: TextStyle(
                                    color: AppTheme.textPrimaryOf(context),
                                  ),
                                  decoration: const InputDecoration(
                                    hintText: 'Search in document',
                                    border: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                    focusedBorder: InputBorder.none,
                                    hintStyle: TextStyle(
                                      color: AppColors.mainGrey,
                                    ),
                                  ),
                                )
                              : Text(
                                  widget.document.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: AppTheme.textPrimaryOf(context),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                        IconButton(
                          onPressed: _searchOpen
                              ? () {
                                  setState(() => _searchOpen = false);
                                  _rtfSearchController.clear();
                                  if (!_isRtf) _controller.search.clear();
                                }
                              : _openSearch,
                          icon: Icon(
                            _searchOpen ? Icons.close : Icons.search,
                            color: AppTheme.textPrimaryOf(context),
                          ),
                        ),
                        if (!_searchOpen)
                          IconButton(
                            onPressed: _showMoreMenu,
                            icon: Icon(
                              Icons.more_vert,
                              color: AppTheme.textPrimaryOf(context),
                            ),
                          ),
                      ],
                    ),
                  ),
                Expanded(
                  child: _error != null
                      ? Center(
                          child: Text(
                            _error!,
                            style: TextStyle(
                              color: AppTheme.textPrimaryOf(context),
                            ),
                          ),
                        )
                      : _isRtf
                      ? _buildRtfBody()
                      : Stack(
                          children: [
                            Positioned.fill(
                              child: OfficeDocumentView(
                                controller: _controller,
                                onFindRequested: _openSearch,
                                onTap: _toggleViewerChrome,
                              ),
                            ),
                            Positioned.fill(
                              child: _WordDocumentScrollbar(
                                controller: _controller,
                                horizontal:
                                    _layout == _WordLayout.pageHorizontal,
                              ),
                            ),
                          ],
                        ),
                ),
              ],
            ),
          ),
          if (_convertingToPdf)
            Positioned.fill(
              child: ColoredBox(
                color: Colors.black54,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: AppColors.cardBackground,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Center(
                          child: SizedBox(
                            width: 40,
                            height: 40,
                            child: CircularProgressIndicator(
                              strokeWidth: 3,
                              color: AppColors.selectedBlue,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        context.l10n.convertingToPdf,
                        style: TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: widget.showConvertToPdfAction && !_isRtf
          ? SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: SizedBox(
                  height: 52,
                  child: FilledButton(
                    onPressed: _convertingToPdf ? null : _convertToPdf,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.selectedBlue,
                      foregroundColor: Colors.white,
                    ),
                    child: Text(context.l10n.convertToPdf),
                  ),
                ),
              ),
            )
          : SafeArea(
              top: false,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                height: _chromeVisible ? 60 : 0,
                child: IgnorePointer(
                  ignoring: !_chromeVisible,
                  child: Container(
                    color: AppTheme.cardOf(context),
                    child: Row(
                      children: [
                        Expanded(
                          child: _WordActionButton(
                            icon: Icons.grid_view_rounded,
                            label: context.l10n.viewOptions,
                            onTap: _showViewOptions,
                          ),
                        ),
                        Expanded(
                          child: _WordActionButton(
                            icon: Icons.crop_rotate,
                            label: context.l10n.rotate,
                            onTap: _rotate,
                          ),
                        ),
                        Expanded(
                          child: _WordActionButton(
                            icon: Icons.share,
                            label: context.l10n.share,
                            onTap: _shareFile,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildRtfBody() {
    final text = _rtfText;
    if (text == null) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.selectedBlue),
      );
    }
    final query = _rtfSearchController.text.trim();
    final chunks = _splitRtfPages(text);
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: _toggleViewerChrome,
      child: _layout == _WordLayout.continuousVertical
          ? ListView.builder(
              controller: _rtfScrollController,
              padding: const EdgeInsets.symmetric(vertical: 12),
              itemCount: chunks.length,
              itemBuilder: (context, index) =>
                  _RtfPage(text: chunks[index], query: query),
            )
          : PageView.builder(
              controller: _rtfPageController,
              scrollDirection: _layout == _WordLayout.pageHorizontal
                  ? Axis.horizontal
                  : Axis.vertical,
              itemCount: chunks.length,
              itemBuilder: (context, index) =>
                  _RtfPage(text: chunks[index], query: query),
            ),
    );
  }
}

List<String> _splitRtfPages(String text) {
  final paragraphs = text.split(RegExp(r'\n\s*\n'));
  final pages = <String>[];
  var page = StringBuffer();
  var length = 0;
  for (final paragraph in paragraphs) {
    if (length > 2400 && page.isNotEmpty) {
      pages.add(page.toString());
      page = StringBuffer();
      length = 0;
    }
    page.writeln(paragraph);
    length += paragraph.length;
  }
  if (page.isNotEmpty) pages.add(page.toString());
  return pages.isEmpty ? [''] : pages;
}

class _RtfPage extends StatelessWidget {
  const _RtfPage({required this.text, required this.query});
  final String text;
  final String query;

  @override
  Widget build(BuildContext context) {
    final spans = <TextSpan>[];
    if (query.isEmpty) {
      spans.add(TextSpan(text: text));
    } else {
      final lower = text.toLowerCase();
      final needle = query.toLowerCase();
      var cursor = 0;
      var match = lower.indexOf(needle);
      while (match >= 0) {
        if (match > cursor) {
          spans.add(TextSpan(text: text.substring(cursor, match)));
        }
        spans.add(
          TextSpan(
            text: text.substring(match, match + needle.length),
            style: const TextStyle(
              backgroundColor: AppColors.selectedBlue,
              color: Colors.white,
            ),
          ),
        );
        cursor = match + needle.length;
        match = lower.indexOf(needle, cursor);
      }
      if (cursor < text.length) {
        spans.add(TextSpan(text: text.substring(cursor)));
      }
    }
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      padding: const EdgeInsets.all(22),
      constraints: const BoxConstraints(minHeight: 500),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 4)],
      ),
      child: SelectableText.rich(
        TextSpan(
          style: const TextStyle(
            color: Colors.black87,
            fontSize: 15,
            height: 1.55,
          ),
          children: spans,
        ),
      ),
    );
  }
}

class _WordActionButton extends StatelessWidget {
  const _WordActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: SizedBox.expand(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: AppTheme.textPrimaryOf(context), size: 21),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(
              color: AppTheme.textPrimaryOf(context),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ),
  );
}

/// Page-position scrollbar styled to match the custom thumb in the PDF reader.
class _WordDocumentScrollbar extends StatelessWidget {
  const _WordDocumentScrollbar({
    required this.controller,
    required this.horizontal,
  });

  final OfficeDocumentController controller;
  final bool horizontal;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<List<PartInfo>>(
    valueListenable: controller.partsListenable,
    builder: (context, parts, _) {
      if (parts.length < 2) return const SizedBox.shrink();
      return ValueListenableBuilder<int>(
        valueListenable: controller.currentPartListenable,
        builder: (context, currentPart, _) => LayoutBuilder(
          builder: (context, constraints) {
            const thumbLength = 30.0;
            final extent = horizontal
                ? constraints.maxWidth
                : constraints.maxHeight;
            final trackLength = (extent - thumbLength).clamp(0.0, extent);
            final fraction = currentPart / (parts.length - 1);
            final offset = trackLength * fraction.clamp(0.0, 1.0);
            return Stack(
              children: [
                if (horizontal)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: 24,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapDown: (details) => _jumpTo(
                        details.localPosition.dx,
                        extent,
                        thumbLength,
                        parts.length,
                      ),
                      onHorizontalDragStart: (details) => _jumpTo(
                        details.localPosition.dx,
                        extent,
                        thumbLength,
                        parts.length,
                      ),
                      onHorizontalDragUpdate: (details) => _jumpTo(
                        details.localPosition.dx,
                        extent,
                        thumbLength,
                        parts.length,
                      ),
                      child: Stack(
                        children: [
                          Positioned(
                            left: offset,
                            bottom: 2,
                            child: const _WordScrollThumb(horizontal: true),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  Positioned(
                    top: 0,
                    bottom: 0,
                    right: 0,
                    width: 24,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapDown: (details) => _jumpTo(
                        details.localPosition.dy,
                        extent,
                        thumbLength,
                        parts.length,
                      ),
                      onVerticalDragStart: (details) => _jumpTo(
                        details.localPosition.dy,
                        extent,
                        thumbLength,
                        parts.length,
                      ),
                      onVerticalDragUpdate: (details) => _jumpTo(
                        details.localPosition.dy,
                        extent,
                        thumbLength,
                        parts.length,
                      ),
                      child: Stack(
                        children: [
                          Positioned(
                            right: 2,
                            top: offset,
                            child: const _WordScrollThumb(),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      );
    },
  );

  void _jumpTo(double position, double extent, double thumbLength, int count) {
    final trackLength = extent - thumbLength;
    if (trackLength <= 0 || count < 2) return;
    final fraction = ((position - thumbLength / 2) / trackLength).clamp(
      0.0,
      1.0,
    );
    controller.goToPart((fraction * (count - 1)).round());
  }
}

class _WordScrollThumb extends StatelessWidget {
  const _WordScrollThumb({this.horizontal = false});

  final bool horizontal;

  @override
  Widget build(BuildContext context) => Container(
    width: horizontal ? 30 : 18,
    height: horizontal ? 18 : 30,
    decoration: BoxDecoration(
      color: AppTheme.cardOf(context),
      borderRadius: BorderRadius.circular(3),
      border: Border.all(color: AppTheme.dividerOf(context), width: 1),
    ),
    child: horizontal
        ? const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _WordScrollThumbLine(),
              SizedBox(width: 2),
              _WordScrollThumbLine(),
              SizedBox(width: 2),
              _WordScrollThumbLine(),
            ],
          )
        : const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _WordScrollThumbLine(),
              SizedBox(height: 2),
              _WordScrollThumbLine(),
              SizedBox(height: 2),
              _WordScrollThumbLine(),
            ],
          ),
  );
}

class _WordScrollThumbLine extends StatelessWidget {
  const _WordScrollThumbLine();

  @override
  Widget build(BuildContext context) => Container(
    width: 10,
    height: 2,
    decoration: BoxDecoration(
      color: AppColors.selectedBlue,
      borderRadius: BorderRadius.circular(1),
    ),
  );
}

class _WordMoreSheet extends StatelessWidget {
  const _WordMoreSheet({
    required this.document,
    required this.isBookmarked,
    required this.onInfo,
    required this.onShare,
    required this.onBookmark,
    required this.onGoToPage,
    required this.onPrint,
  });
  final SupportedDocument document;
  final bool isBookmarked;
  final VoidCallback onInfo;
  final VoidCallback onShare;
  final VoidCallback onBookmark;
  final VoidCallback onGoToPage;
  final VoidCallback onPrint;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Container(
      padding: const EdgeInsets.fromLTRB(20, 10, 14, 18),
      decoration: BoxDecoration(
        color: AppTheme.backgroundOf(context),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 20,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.mainGrey,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 16),
          ListTile(
            contentPadding: EdgeInsets.zero,
            onTap: onInfo,
            leading: Image.asset(
              'assets/images/icons/word.png',
              width: 28,
              height: 40,
              errorBuilder: (_, _, _) => const Icon(
                Icons.description,
                color: AppColors.selectedBlue,
                size: 30,
              ),
            ),
            title: Text(
              document.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppTheme.textPrimaryOf(context),
                fontSize: 14,
              ),
            ),
            subtitle: Text(
              document.path,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppColors.mainGrey, fontSize: 11),
            ),
            trailing: const Icon(
              Icons.chevron_right,
              color: AppColors.mainGrey,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: AppTheme.cardOf(context),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _WordMenuAction(
                  icon: Icons.share,
                  label: context.l10n.share,
                  onTap: onShare,
                ),
                _WordMenuAction(
                  icon: Icons.pageview_outlined,
                  label: context.l10n.goToPage,
                  onTap: onGoToPage,
                ),
                _WordMenuAction(
                  icon: isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                  label: isBookmarked
                      ? context.l10n.removeBookmark
                      : context.l10n.categoryBookmark,
                  onTap: onBookmark,
                ),
                _WordMenuAction(
                  icon: Icons.print_outlined,
                  label: context.l10n.printAction,
                  onTap: onPrint,
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _WordMenuAction extends StatelessWidget {
  const _WordMenuAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: SizedBox(
      height: 43,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: AppTheme.textPrimaryOf(context),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Icon(icon, color: AppTheme.textPrimaryOf(context), size: 21),
          ],
        ),
      ),
    ),
  );
}

class _WordViewOptionsSheet extends StatelessWidget {
  const _WordViewOptionsSheet({required this.selected});
  final _WordLayout selected;
  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
      decoration: BoxDecoration(
        color: AppTheme.backgroundOf(context),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 20,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.mainGrey,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 14),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              context.l10n.viewOptions,
              style: TextStyle(
                color: AppTheme.textPrimaryOf(context),
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              context.l10n.readingLayoutAndAppearance,
              style: TextStyle(color: AppColors.mainGrey, fontSize: 12),
            ),
          ),
          const SizedBox(height: 12),
          for (final item in _WordLayout.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: InkWell(
                onTap: () => Navigator.pop(context, item),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  height: 54,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: AppTheme.cardOf(context),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          switch (item) {
                            _WordLayout.continuousVertical =>
                              context.l10n.continuousVertical,
                            _WordLayout.pageVertical =>
                              context.l10n.pageByPageVertical,
                            _WordLayout.pageHorizontal =>
                              context.l10n.pageByPageHorizontal,
                          },
                          style: TextStyle(
                            color: AppTheme.textPrimaryOf(context),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Icon(
                        selected == item
                            ? Icons.radio_button_checked
                            : Icons.radio_button_off,
                        color: selected == item
                            ? AppColors.selectedBlue
                            : AppColors.mainGrey,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

class _GoToWordPageDialog extends StatefulWidget {
  const _GoToWordPageDialog({required this.pageCount, required this.onConfirm});
  final int pageCount;
  final ValueChanged<int> onConfirm;
  @override
  State<_GoToWordPageDialog> createState() => _GoToWordPageDialogState();
}

class _GoToWordPageDialogState extends State<_GoToWordPageDialog> {
  final TextEditingController _pageController = TextEditingController();
  int? _page;
  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final valid = _page != null && _page! >= 1 && _page! <= widget.pageCount;
    return AlertDialog(
      backgroundColor: AppTheme.cardOf(context),
      title: Text(
        context.l10n.enterPageNumberToJump,
        style: TextStyle(color: AppTheme.textPrimaryOf(context), fontSize: 15),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.pageNumberRange(widget.pageCount),
            style: TextStyle(
              color: AppTheme.textPrimaryOf(context),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _pageController,
            keyboardType: TextInputType.number,
            style: TextStyle(color: AppTheme.textPrimaryOf(context)),
            onChanged: (value) => setState(() => _page = int.tryParse(value)),
            decoration: const InputDecoration(
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: AppColors.mainGrey),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: AppColors.selectedBlue),
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.l10n.cancel),
        ),
        TextButton(
          onPressed: valid ? () => widget.onConfirm(_page!) : null,
          child: Text(context.l10n.ok),
        ),
      ],
    );
  }
}
