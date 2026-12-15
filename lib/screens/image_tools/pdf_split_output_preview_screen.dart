import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:masterdocumentreader/models/pdf_split_output.dart';
import 'package:masterdocumentreader/screens/image_tools/pdf_success_screen.dart';
import 'package:masterdocumentreader/services/document_scanner_service.dart';
import 'package:masterdocumentreader/services/pdf_split_service.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';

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
          backgroundColor: AppColors.cardBackground,
          title: const Text('File name', style: TextStyle(color: Colors.white)),
          content: TextField(
            controller: controller,
            autofocus: true,
            style: const TextStyle(color: Colors.white),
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
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final candidate = _baseName(controller.text);
                if (candidate.isEmpty) {
                  errorText = 'Enter a filename.';
                } else if (RegExp(r'[<>:"/\\|?*\x00-\x1F]')
                    .hasMatch(candidate)) {
                  errorText = 'This filename contains invalid characters.';
                } else if (_outputs.asMap().entries.any(
                  (entry) =>
                      entry.key != index &&
                      _baseName(entry.value.fileName).toLowerCase() ==
                          candidate.toLowerCase(),
                )) {
                  errorText = 'Another output already uses this filename.';
                }
                setDialogState(() {});
                if (errorText == null) {
                  Navigator.of(dialogContext).pop(candidate);
                }
              },
              child: const Text('Save'),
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
      await Navigator.of(context).pushReplacement<void, void>(
        MaterialPageRoute<void>(
          builder: (_) => PdfSuccessScreen(
            filePath: generatedPaths.first,
            fileName: firstName,
            generatedPdfPaths: List<String>.unmodifiable(generatedPaths),
            conversionNotice:
                'Split into ${generatedPaths.length} PDFs. They are saved in Downloads.',
          ),
        ),
      );
    } on FileSystemException catch (error) {
      if (mounted) {
        _showMessage(_partialFailure(error.message, generatedPaths.length));
      }
    } on FormatException catch (error) {
      if (mounted) {
        _showMessage(_partialFailure(error.message, generatedPaths.length));
      }
    } on PlatformException catch (error) {
      final message = error.code == 'FILE_EXISTS'
          ? 'A file with that name already exists.'
          : 'Could not save the split PDFs to Downloads.';
      if (mounted) {
        _showMessage(_partialFailure(message, generatedPaths.length));
      }
    } catch (error) {
      debugPrint('PDF splitting failed: $error');
      if (mounted) {
        _showMessage(
          _partialFailure(
            'Could not split the PDF. It may be damaged or protected.',
            generatedPaths.length,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _splitting = false);
    }
  }

  String _partialFailure(String message, int completed) => completed == 0
      ? message
      : '$message $completed output ${completed == 1 ? 'PDF was' : 'PDFs were'} already saved in Downloads.';

  void _showMessage(String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));

  String _pageLabel(List<int> pages) => pages.length == 1
      ? 'Page: ${pages.single}'
      : 'Pages: ${pages.first}–${pages.last}';

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: const SystemUiOverlayStyle(
      statusBarColor: AppColors.mainBackground,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.mainBackground,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
    child: Scaffold(
      backgroundColor: AppColors.mainBackground,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 54,
              child: Row(
                children: [
                  IconButton(
                    onPressed: _splitting
                        ? null
                        : () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                    color: Colors.white,
                  ),
                  const Expanded(
                    child: Text(
                      'Split PDF',
                      style: TextStyle(
                        color: Colors.white,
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
              const Expanded(
                child: Center(
                  child: Text(
                    'No output PDFs selected',
                    style: TextStyle(color: AppColors.mainGrey),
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
                        color: AppColors.cardBackground,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            tooltip: 'Remove output',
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
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: 'Edit filename',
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
                                  '${_pageLabel(output.pageNumbers)} · ${output.pageNumbers.length} ${output.pageNumbers.length == 1 ? 'page' : 'pages'}',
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
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
          child: SizedBox(
            height: 54,
            child: FilledButton(
              onPressed: _canSplit ? _split : null,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.selectedBlue,
                disabledBackgroundColor: AppColors.cardBackground,
                foregroundColor: Colors.white,
                disabledForegroundColor: AppColors.mainGrey,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
              child: _splitting
                  ? Text(
                      'Creating $_completed/${_outputs.length}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    )
                  : Text(
                      'Split (${_outputs.length})',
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
