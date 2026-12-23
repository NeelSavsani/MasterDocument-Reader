import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:masterdocumentreader/l10n/l10n_extension.dart';
import 'package:masterdocumentreader/models/pdf_split_output.dart';
import 'package:masterdocumentreader/screens/image_tools/pdf_success_screen.dart';
import 'package:masterdocumentreader/services/document_scanner_service.dart';
import 'package:masterdocumentreader/services/pdf_split_service.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/theme/app_theme.dart';
import 'package:masterdocumentreader/services/ad_service.dart';
import 'package:masterdocumentreader/widgets/anchored_banner_ad.dart';

class PdfSplitOutputPreviewScreen extends StatefulWidget {
  const PdfSplitOutputPreviewScreen({
    super.key,
    required this.document,
    required this.outputs,
  });

  final SupportedDocument document;
  final List<PdfSplitOutput> outputs;

  @override
  State<PdfSplitOutputPreviewScreen> createState() =>
      _PdfSplitOutputPreviewScreenState();
}

class _PdfSplitOutputPreviewScreenState
    extends State<PdfSplitOutputPreviewScreen> {
  late List<PdfSplitOutput> _outputs;
  bool _splitting = false;
  int _completed = 0;

  @override
  void initState() {
    super.initState();
    _outputs = List<PdfSplitOutput>.of(widget.outputs);
  }

  bool get _canSplit =>
      !_splitting && _outputs.isNotEmpty && _hasValidUniqueNames;

  bool get _hasValidUniqueNames {
    final names = <String>{};
    for (final output in _outputs) {
      final name = _baseName(output.fileName);
      if (name.isEmpty ||
          RegExp(r'[<>:"/\\|?*\x00-\x1F]').hasMatch(name) ||
          !names.add(name.toLowerCase())) {
        return false;
      }
    }
    return true;
  }

  String _baseName(String value) {
    var name = value.trim();
    while (name.toLowerCase().endsWith('.pdf')) {
      name = name.substring(0, name.length - 4).trimRight();
    }
    return name;
  }

  Future<void> _renameOutput(int index) async {
    if (_splitting) return;
    final controller = TextEditingController(text: _outputs[index].fileName);
    String? errorText;
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppTheme.cardOf(context),
          title: Text(
            context.l10n.fileName,
            style: TextStyle(color: AppTheme.textPrimaryOf(context)),
          ),
          content: TextField(
            controller: controller,
            autofocus: true,
            style: TextStyle(color: AppTheme.textPrimaryOf(context)),
            cursorColor: AppColors.selectedBlue,
            decoration: InputDecoration(
              suffixText: '.pdf',
              errorText: errorText,
            ),
            onChanged: (_) => setDialogState(() => errorText = null),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(context.l10n.cancel),
            ),
            FilledButton(
              onPressed: () {
                final candidate = _baseName(controller.text);
                if (candidate.isEmpty) {
                  errorText = context.l10n.enterFileName;
                } else if (RegExp(r'[<>:"/\\|?*\x00-\x1F]')
                    .hasMatch(candidate)) {
                  errorText = context.l10n.invalidFileNameCharacters;
                } else if (_outputs.asMap().entries.any(
                  (entry) =>
                      entry.key != index &&
                      _baseName(entry.value.fileName).toLowerCase() ==
                          candidate.toLowerCase(),
                )) {
                  errorText = context.l10n.outputFilenameAlreadyUsed;
                }
                setDialogState(() {});
                if (errorText == null) {
                  Navigator.of(dialogContext).pop(candidate);
                }
              },
              child: Text(context.l10n.save),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
    if (name == null || !mounted) return;
    setState(() => _outputs[index] = _outputs[index].copyWith(fileName: name));
  }

  Future<void> _split() async {
    if (!_canSplit) return;
    setState(() {
      _splitting = true;
      _completed = 0;
    });
    final generatedPaths = <String>[];
    try {
      for (final output in List<PdfSplitOutput>.of(_outputs)) {
        final path = await PdfSplitService.extractPages(
          sourcePath: widget.document.path,
          pageNumbers: output.pageNumbers,
          outputBaseName: _baseName(output.fileName),
        );
        generatedPaths.add(path);
        if (mounted) setState(() => _completed = generatedPaths.length);
      }
      if (!mounted || generatedPaths.isEmpty) return;
      final firstName = generatedPaths.first.split(Platform.pathSeparator).last;
      final notice = context.l10n.splitPdfsNotice(generatedPaths.length);
      await AdService.showInterstitial();
      if (!mounted) return;
      await Navigator.of(context).pushReplacement<void, void>(
        MaterialPageRoute<void>(
          builder: (_) => PdfSuccessScreen(
            filePath: generatedPaths.first,
            fileName: firstName,
            generatedPdfPaths: List<String>.unmodifiable(generatedPaths),
            conversionNotice: notice,
          ),
        ),
      );
    } on FileSystemException catch (error) {
      if (mounted) {
        _showMessage(
          _partialFailure(
            _localizedSplitError(error.message),
            generatedPaths.length,
          ),
        );
      }
    } on FormatException catch (error) {
      if (mounted) {
        _showMessage(
          _partialFailure(
            _localizedSplitError(error.message),
            generatedPaths.length,
          ),
        );
      }
    } on PlatformException catch (error) {
      if (mounted) {
        final message = error.code == 'FILE_EXISTS'
            ? context.l10n.splitFileAlreadyExists
            : context.l10n.couldNotSaveSplitPdfsDownloads;
        _showMessage(_partialFailure(message, generatedPaths.length));
      }
    } catch (error) {
      debugPrint('PDF splitting failed: $error');
      if (mounted) {
        _showMessage(
          _partialFailure(context.l10n.couldNotSplitPdf, generatedPaths.length),
        );
      }
    } finally {
      if (mounted) setState(() => _splitting = false);
    }
  }

  String _localizedSplitError(String message) {
    final l10n = context.l10n;
    return switch (message) {
      'The selected PDF is unavailable.' => l10n.selectedPdfUnavailable,
      'A selected page number is invalid.' => l10n.invalidSelectedPageNumber,
      'The extracted document is not a valid PDF.' => l10n.invalidExtractedPdf,
      _ => message,
    };
  }

  String _partialFailure(String message, int completed) => completed == 0
      ? message
      : context.l10n.splitPartialFailure(message, completed);

  void _showMessage(String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));

  String _pageLabel(List<int> pages) => pages.length == 1
      ? context.l10n.pageNumber(pages.single)
      : context.l10n.pageRangeLabel(pages.first, pages.last);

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
                    onPressed: _splitting
                        ? null
                        : () => Navigator.of(context).pop(),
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
            if (_outputs.isEmpty)
              Expanded(
                child: Center(
                  child: Text(
                    context.l10n.noOutputPdfsSelected,
                    style: const TextStyle(color: AppColors.mainGrey),
                  ),
                ),
              )
            else
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 20),
                  itemCount: _outputs.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final output = _outputs[index];
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.cardOf(context),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            tooltip: context.l10n.removeOutput,
                            onPressed: _splitting
                                ? null
                                : () =>
                                      setState(() => _outputs.removeAt(index)),
                            icon: const Icon(
                              Icons.close,
                              color: AppColors.mainGrey,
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
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        output.fileName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: AppTheme.textPrimaryOf(
                                            context,
                                          ),
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: context.l10n.editFilename,
                                      onPressed: _splitting
                                          ? null
                                          : () => _renameOutput(index),
                                      visualDensity: VisualDensity.compact,
                                      icon: const Icon(
                                        Icons.edit_outlined,
                                        size: 18,
                                        color: AppColors.selectedBlue,
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  '${_pageLabel(output.pageNumbers)} · ${context.l10n.pdfPageCountLabel(output.pageNumbers.length)}',
                                  style: const TextStyle(
                                    color: AppColors.mainGrey,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: BottomAdBar(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
          child: SizedBox(
            height: 54,
            child: FilledButton(
              onPressed: _canSplit ? _split : null,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.selectedBlue,
                disabledBackgroundColor: AppTheme.cardOf(context),
                foregroundColor: Colors.white,
                disabledForegroundColor: AppColors.mainGrey,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
              child: _splitting
                  ? Text(
                      context.l10n.creatingPdfProgress(
                        _completed,
                        _outputs.length,
                      ),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    )
                  : Text(
                      context.l10n.splitCount(_outputs.length),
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
}
