import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:masterdocumentreader/l10n/l10n_extension.dart';
import 'package:masterdocumentreader/models/pdf_split_output.dart';
import 'package:masterdocumentreader/screens/image_tools/pdf_split_output_preview_screen.dart';
import 'package:masterdocumentreader/screens/image_tools/pdf_split_page_selection_screen.dart';
import 'package:masterdocumentreader/services/document_scanner_service.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/theme/app_theme.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:masterdocumentreader/widgets/anchored_banner_ad.dart';

enum _SplitMethod { custom, fixed }

class PdfSplitSettingsScreen extends StatefulWidget {
  const PdfSplitSettingsScreen({super.key, required this.document});

  final SupportedDocument document;

  @override
  State<PdfSplitSettingsScreen> createState() => _PdfSplitSettingsScreenState();
}

class _PdfSplitSettingsScreenState extends State<PdfSplitSettingsScreen> {
  _SplitMethod _method = _SplitMethod.custom;
  int _interval = 1;
  int _pageCount = 0;
  Uint8List? _cover;
  bool _loading = true;
  bool _loadFailed = false;

  @override
  void initState() {
    super.initState();
    unawaited(_loadPdfDetails());
  }

  Future<void> _loadPdfDetails() async {
    setState(() {
      _loading = true;
      _loadFailed = false;
    });
    PdfDocument? document;
    try {
      await pdfrxFlutterInitialize();
      document = await PdfDocument.openFile(
        widget.document.path,
        useProgressiveLoading: false,
      );
      if (document.pages.isEmpty) {
        throw const FormatException('This PDF has no pages.');
      }
      final pageCount = document.pages.length;
      final page = document.pages.first;
      final scale = 240 / math.max(page.width, page.height);
      final image = await page.renderForDisplay(
        fullWidth: math.max(1, (page.width * scale).round()).toDouble(),
        fullHeight: math.max(1, (page.height * scale).round()).toDouble(),
        backgroundColor: 0xFFFFFFFF,
      );
      Uint8List? cover;
      if (image != null) {
        try {
          final data = await image.toByteData(format: ui.ImageByteFormat.png);
          if (data != null) {
            cover = data.buffer.asUint8List(
              data.offsetInBytes,
              data.lengthInBytes,
            );
          }
        } finally {
          image.dispose();
        }
      }
      if (!mounted) return;
      setState(() {
        _pageCount = pageCount;
        _interval = _interval.clamp(1, pageCount).toInt();
        _cover = cover;
        _loading = false;
      });
    } catch (error) {
      if (mounted) {
        setState(() {
          _loadFailed = true;
          _loading = false;
        });
      }
      debugPrint('Could not prepare Split PDF screen: $error');
    } finally {
      if (document != null) await document.dispose();
    }
  }

  String get _baseName => widget.document.name.replaceFirst(
    RegExp(r'\.pdf$', caseSensitive: false),
    '',
  );

  List<List<int>> _pageGroups() {
    final outputCount = _interval.clamp(1, _pageCount).toInt();
    final basePages = _pageCount ~/ outputCount;
    final extraPages = _pageCount % outputCount;
    var nextPage = 1;

    return List<List<int>>.generate(outputCount, (index) {
      final pagesInThisPdf = basePages + (index < extraPages ? 1 : 0);
      final pages = List<int>.generate(
        pagesInThisPdf,
        (offset) => nextPage + offset,
      );
      nextPage += pagesInThisPdf;
      return pages;
    }, growable: false);
  }

  Future<void> _continue() async {
    if (_pageCount == 0) return;
    if (_method == _SplitMethod.custom) {
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => PdfSplitPageSelectionScreen(
            document: widget.document,
            pageCount: _pageCount,
          ),
        ),
      );
      return;
    }

    final groups = _pageGroups();
    final totalDigits = groups.length.toString().length;
    final outputSpecs = [
      for (var index = 0; index < groups.length; index++)
        PdfSplitOutput(
          fileName:
              '${_baseName}_${(index + 1).toString().padLeft(totalDigits, '0')}',
          pageNumbers: groups[index],
        ),
    ];
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => PdfSplitOutputPreviewScreen(
          document: widget.document,
          outputs: outputSpecs,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: AppTheme.overlayStyleOf(context),
    child: Scaffold(
      backgroundColor: AppTheme.backgroundOf(context),
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 54,
              child: Row(
                children: [
                  IconButton(
                    tooltip: context.l10n.back,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                    color: AppTheme.textPrimaryOf(context),
                  ),
                  Expanded(
                    child: Text(
                      context.l10n.toolSplitPdf,
                      style: TextStyle(
                        color: AppTheme.textPrimaryOf(context),
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
              ),
            ),
            if (_loading)
              const Expanded(
                child: Center(
                  child: CircularProgressIndicator(
                    color: AppColors.selectedBlue,
                  ),
                ),
              )
            else if (_loadFailed)
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          context.l10n.couldNotOpenPdfDamagedOrProtected,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppColors.mainGrey),
                        ),
                        TextButton(
                          onPressed: _loadPdfDetails,
                          child: Text(context.l10n.tryAgain),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else ...[
              _buildFileInfo(),
              const SizedBox(height: 18),
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Text(
                    context.l10n.splitMethod,
                    style: TextStyle(
                      color: AppTheme.textPrimaryOf(context),
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              _methodCard(
                method: _SplitMethod.custom,
                title: context.l10n.customRange,
                subtitle: context.l10n.customRangeSubtitle,
              ),
              _methodCard(
                method: _SplitMethod.fixed,
                title: context.l10n.fixedRange,
                subtitle: context.l10n.fixedRangeSubtitle,
              ),
              if (_method == _SplitMethod.fixed) _buildIntervalRow(),
              const Spacer(),
            ],
          ],
        ),
      ),
      bottomNavigationBar: BottomAdBar(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
          child: SizedBox(
            height: 54,
            child: FilledButton(
              onPressed: _loading || _loadFailed ? null : _continue,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.selectedBlue,
                disabledBackgroundColor: AppTheme.cardOf(context),
                foregroundColor: Colors.white,
                disabledForegroundColor: AppColors.mainGrey,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
              child: Text(
                _method == _SplitMethod.custom
                    ? context.l10n.selectPages
                    : context.l10n.continueAction,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _buildFileInfo() => Container(
    margin: const EdgeInsets.fromLTRB(16, 10, 16, 8),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: AppTheme.cardOf(context),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Container(
            width: 72,
            height: 96,
            color: Colors.white,
            alignment: Alignment.center,
            child: _cover == null
                ? const Icon(
                    Icons.picture_as_pdf,
                    color: AppColors.pdfHeader,
                    size: 30,
                  )
                : Image.memory(
                    _cover!,
                    fit: BoxFit.contain,
                    gaplessPlayback: true,
                  ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.document.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppTheme.textPrimaryOf(context),
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                context.l10n.pdfPageCountLabel(_pageCount),
                style: const TextStyle(color: AppColors.mainGrey, fontSize: 13),
              ),
              const SizedBox(height: 5),
              Text(
                _formatBytes(widget.document.sizeBytes),
                style: const TextStyle(color: AppColors.mainGrey, fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _methodCard({
    required _SplitMethod method,
    required String title,
    required String subtitle,
  }) {
    final selected = _method == method;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      child: InkWell(
        onTap: () => setState(() => _method = method),
        borderRadius: BorderRadius.circular(13),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            color: AppTheme.cardOf(context),
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: selected
                  ? AppColors.selectedBlue
                  : AppTheme.borderOf(context),
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: AppTheme.textPrimaryOf(context),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: AppColors.mainGrey,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                selected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                color: selected ? AppColors.selectedBlue : AppColors.mainGrey,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIntervalRow() => Container(
    margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: BoxDecoration(
      color: AppTheme.cardOf(context),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      children: [
        Expanded(
          child: Text(
            context.l10n.intervalSettings,
            style: TextStyle(
              color: AppTheme.textPrimaryOf(context),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        IconButton(
          tooltip: context.l10n.decreaseSplitCount,
          onPressed: _interval <= 1 ? null : () => setState(() => _interval--),
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.remove_circle_outline),
          color: AppColors.selectedBlue,
          disabledColor: AppColors.mainGrey,
        ),
        SizedBox(
          width: 30,
          child: Text(
            '$_interval',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppTheme.textPrimaryOf(context),
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        IconButton(
          tooltip: context.l10n.increaseSplitCount,
          onPressed: _interval >= _pageCount
              ? null
              : () => setState(() => _interval++),
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.add_circle_outline),
          color: AppColors.selectedBlue,
          disabledColor: AppColors.mainGrey,
        ),
      ],
    ),
  );
}

String _formatBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  final kb = bytes / 1024;
  if (kb < 1024) return '${kb.toStringAsFixed(1)} KB';
  return '${(kb / 1024).toStringAsFixed(1)} MB';
}
