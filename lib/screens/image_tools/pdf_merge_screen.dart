import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:masterdocumentreader/l10n/l10n_extension.dart';
import 'package:masterdocumentreader/screens/image_tools/pdf_merge_selection_screen.dart';
import 'package:masterdocumentreader/screens/image_tools/pdf_success_screen.dart';
import 'package:masterdocumentreader/services/document_scanner_service.dart';
import 'package:masterdocumentreader/services/pdf_merge_service.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/theme/app_theme.dart';
import 'package:masterdocumentreader/widgets/discard_changes_guard.dart';
import 'package:masterdocumentreader/services/ad_service.dart';
import 'package:masterdocumentreader/widgets/anchored_banner_ad.dart';

class PdfMergeScreen extends StatefulWidget {
  const PdfMergeScreen({super.key, required this.documents});

  final List<SupportedDocument> documents;

  @override
  State<PdfMergeScreen> createState() => _PdfMergeScreenState();
}

class _PdfMergeScreenState extends State<PdfMergeScreen> {
  late List<SupportedDocument> _documents;
  final Map<String, int?> _pageCounts = <String, int?>{};
  bool _loadingPageCounts = true;
  bool _merging = false;

  bool get _hasDocumentOrderChanges =>
      _documents.length != widget.documents.length ||
      _documents.asMap().entries.any(
        (entry) => entry.value.path != widget.documents[entry.key].path,
      );

  @override
  void initState() {
    super.initState();
    _documents = List<SupportedDocument>.of(widget.documents);
    unawaited(_loadPageCounts());
  }

  Future<void> _loadPageCounts() async {
    if (mounted) setState(() => _loadingPageCounts = true);
    for (final document in List<SupportedDocument>.of(_documents)) {
      if (_pageCounts.containsKey(document.path)) continue;
      int? count;
      try {
        count = await PdfMergeService.pageCount(document.path);
        if (count <= 0) count = null;
      } catch (error) {
        debugPrint('Could not read PDF pages for ${document.name}: $error');
      }
      if (!mounted) return;
      setState(() => _pageCounts[document.path] = count);
    }
    if (mounted) setState(() => _loadingPageCounts = false);
  }

  Future<void> _addPdfs() async {
    final result = await Navigator.of(context).push<List<SupportedDocument>>(
      MaterialPageRoute<List<SupportedDocument>>(
        builder: (_) => PdfMergeSelectionScreen(
          initialSelection: List<SupportedDocument>.of(_documents),
        ),
      ),
    );
    if (!mounted || result == null) return;
    final unique = <String, SupportedDocument>{};
    for (final document in result) {
      unique.putIfAbsent(document.path, () => document);
    }
    setState(() => _documents = unique.values.toList());
    await _loadPageCounts();
  }

  void _removePdf(int index) {
    final removed = _documents.removeAt(index);
    setState(() => _pageCounts.remove(removed.path));
  }

  void _reorderPdfs(int oldIndex, int newIndex) {
    if (oldIndex == newIndex) return;
    setState(() {
      final document = _documents.removeAt(oldIndex);
      _documents.insert(newIndex, document);
    });
  }

  bool get _canMerge =>
      !_merging &&
      !_loadingPageCounts &&
      _documents.length >= 2 &&
      _documents.every((document) => (_pageCounts[document.path] ?? 0) > 0);

  String _mergedBaseName() {
    final now = DateTime.now();
    String two(int value) => value.toString().padLeft(2, '0');
    return 'Merged_${now.year}${two(now.month)}${two(now.day)}_${two(now.hour)}${two(now.minute)}${two(now.second)}';
  }

  Future<void> _merge() async {
    if (!_canMerge) return;
    setState(() => _merging = true);
    try {
      final outputPath = await PdfMergeService.merge(
        List<SupportedDocument>.of(_documents),
        outputBaseName: _mergedBaseName(),
      );
      if (!mounted) return;
      final fileName = outputPath.split(Platform.pathSeparator).last;
      final notice = context.l10n.mergedPdfsNotice(_documents.length);
      await AdService.showInterstitial();
      if (!mounted) return;
      await Navigator.of(context).pushReplacement<void, void>(
        MaterialPageRoute<void>(
          builder: (_) => PdfSuccessScreen(
            filePath: outputPath,
            fileName: fileName,
            documentType: PdfSuccessDocumentType.pdf,
            conversionNotice: notice,
          ),
        ),
      );
    } on FileSystemException catch (error) {
      if (mounted) _showMessage(_localizedMergeError(error.message));
    } on FormatException catch (error) {
      if (mounted) _showMessage(_localizedMergeError(error.message));
    } on ArgumentError catch (error) {
      if (mounted) {
        _showMessage(
          error.message == null
              ? context.l10n.selectValidPdfs
              : _localizedMergeError(error.message.toString()),
        );
      }
    } on PlatformException catch (error) {
      if (mounted) {
        _showMessage(
          error.code == 'FILE_EXISTS'
              ? context.l10n.mergeFileAlreadyExists
              : context.l10n.couldNotSaveMergedPdfDownloads,
        );
      }
    } catch (error) {
      debugPrint('PDF merge failed: $error');
      if (mounted) {
        _showMessage(context.l10n.couldNotReadPdfsForMerge);
      }
    } finally {
      if (mounted) setState(() => _merging = false);
    }
  }

  String _localizedMergeError(String message) {
    final l10n = context.l10n;
    return switch (message) {
      'Select at least two PDF files to merge.' =>
        l10n.selectAtLeastTwoPdfsToMerge,
      'A PDF has been selected more than once.' => l10n.pdfSelectedMoreThanOnce,
      'A selected PDF is unavailable.' => l10n.selectedPdfUnavailable,
      'The merged document is not a valid PDF.' => l10n.invalidMergedPdf,
      _ => _localizedUnreadableFile(message) ?? message,
    };
  }

  String? _localizedUnreadableFile(String message) {
    final match = RegExp(r'^"(.*)" has no readable pages\.$')
        .firstMatch(message);
    return match == null ? null : context.l10n.pdfNoReadablePages(match[1]!);
  }

  void _showMessage(String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));

  @override
  Widget build(BuildContext context) => DiscardChangesGuard(
    hasChanges: _hasDocumentOrderChanges,
    isBusy: _merging,
    child: AnnotatedRegion<SystemUiOverlayStyle>(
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
                      onPressed: _merging
                          ? null
                          : () => Navigator.of(context).maybePop(),
                      icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                      color: AppTheme.textPrimaryOf(context),
                    ),
                    Expanded(
                      child: Text(
                        context.l10n.toolMergePdf,
                        style: TextStyle(
                          color: AppTheme.textPrimaryOf(context),
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: _merging ? null : _addPdfs,
                      tooltip: context.l10n.addPdfs,
                      icon: Icon(
                        Icons.add,
                        color: AppTheme.textPrimaryOf(context),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(child: _buildPdfList()),
            ],
          ),
        ),
        bottomNavigationBar: BottomAdBar(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
            child: SizedBox(
              height: 54,
              child: FilledButton(
                onPressed: _canMerge ? _merge : null,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.selectedBlue,
                  disabledBackgroundColor: AppTheme.cardOf(context),
                  foregroundColor: Colors.white,
                  disabledForegroundColor: AppColors.mainGrey,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
                child: _merging
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        context.l10n.mergeCount(_documents.length),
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
    ),
  );

  Widget _buildPdfList() {
    if (_documents.isEmpty) {
      return Center(
        child: Text(
          context.l10n.addAtLeastTwoPdfs,
          style: const TextStyle(color: AppColors.mainGrey),
        ),
      );
    }
    return ReorderableListView.builder(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 16),
      itemCount: _documents.length,
      autoScrollerVelocityScalar: 100,
      onReorderItem: _reorderPdfs,
      buildDefaultDragHandles: false,
      itemBuilder: (context, index) {
        final document = _documents[index];
        final pageCount = _pageCounts[document.path];
        return Container(
          key: ValueKey<String>('merge-${document.path}'),
          margin: const EdgeInsets.symmetric(vertical: 3),
          decoration: BoxDecoration(
            color: AppTheme.cardOf(context),
            borderRadius: BorderRadius.circular(12),
          ),
          child: SizedBox(
            height: 78,
            child: Row(
              children: [
                IconButton(
                  tooltip: context.l10n.removeItem(document.name),
                  onPressed: _merging ? null : () => _removePdf(index),
                  icon: const Icon(
                    Icons.close,
                    color: AppColors.mainGrey,
                    size: 21,
                  ),
                ),
                Image.asset(
                  'assets/images/icons/pdf.png',
                  width: 30,
                  height: 40,
                  fit: BoxFit.contain,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        document.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppTheme.textPrimaryOf(context),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${_pageCounts.containsKey(document.path) ? (pageCount == null ? context.l10n.unreadablePdf : context.l10n.pdfPageCountLabel(pageCount)) : context.l10n.readingPdfPages} · ${_formatBytes(document.sizeBytes)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color:
                              pageCount == null &&
                                  _pageCounts.containsKey(document.path)
                              ? AppColors.pdfHeader
                              : AppColors.mainGrey,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                ReorderableDragStartListener(
                  index: index,
                  enabled: !_merging,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14),
                    child: Icon(Icons.drag_handle, color: AppColors.mainGrey),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

String _formatBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  final kb = bytes / 1024;
  if (kb < 1024) return '${kb.toStringAsFixed(1)} KB';
  return '${(kb / 1024).toStringAsFixed(1)} MB';
}
