import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:masterdocumentreader/l10n/l10n_extension.dart';
import 'package:masterdocumentreader/screens/viewers/pdf_viewer_screen.dart';
import 'package:masterdocumentreader/screens/viewers/word_viewer_screen.dart';
import 'package:masterdocumentreader/services/document_scanner_service.dart';
import 'package:masterdocumentreader/services/file_actions_service.dart';
import 'package:masterdocumentreader/services/pdf_success_service.dart';
import 'package:masterdocumentreader/services/pdf_compression_service.dart';
import 'package:masterdocumentreader/services/pdf_to_word_conversion_service.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/theme/app_theme.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:masterdocumentreader/widgets/anchored_banner_ad.dart';

enum PdfSuccessDocumentType { pdf, word, images }

class PdfSuccessScreen extends StatefulWidget {
  const PdfSuccessScreen({
    super.key,
    required this.filePath,
    required this.fileName,
    this.documentType = PdfSuccessDocumentType.pdf,
    this.sourcePdfPath,
    this.conversionNotice,
    this.successTitle,
    this.generatedImagePaths = const [],
    this.generatedImageCount = 0,
    this.generatedPdfPaths = const [],
    this.compressionResult,
  });

  final String filePath;
  final String fileName;
  final PdfSuccessDocumentType documentType;
  final String? sourcePdfPath;
  final String? conversionNotice;
  final String? successTitle;
  final List<String> generatedImagePaths;
  final int generatedImageCount;
  final List<String> generatedPdfPaths;
  final PdfCompressionResult? compressionResult;

  @override
  State<PdfSuccessScreen> createState() => _PdfSuccessScreenState();
}

class _PdfSuccessScreenState extends State<PdfSuccessScreen> {
  late String _filePath;
  late String _fileName;
  late List<String> _generatedPdfPaths;
  Uint8List? _coverBytes;
  double _coverAspectRatio = 0.72;
  bool _loadingCover = true;
  bool _renaming = false;

  bool get _isWord => widget.documentType == PdfSuccessDocumentType.word;
  bool get _isImages => widget.documentType == PdfSuccessDocumentType.images;
  bool get _isCompressedPdf => widget.compressionResult != null;
  String get _extension => switch (widget.documentType) {
    PdfSuccessDocumentType.pdf => '.pdf',
    PdfSuccessDocumentType.word => '.docx',
    PdfSuccessDocumentType.images => '.jpg',
  };
  String get _fileTypeLabel => _isWord
      ? context.l10n.wordDocumentLabel
      : (_isImages ? context.l10n.imagesLabel : context.l10n.categoryPdf);

  @override
  void initState() {
    super.initState();
    _filePath = widget.filePath;
    // Display a filename whose extension matches the generated output type.
    // For image conversion, use the actual first output image name rather than
    // the source PDF's filename.
    final outputName = _isImages ? _basename(widget.filePath) : widget.fileName;
    _fileName = '${_filenameBase(outputName)}$_extension';
    _generatedPdfPaths = List<String>.of(widget.generatedPdfPaths);
    _loadCover();
  }

  String _basename(String path) => path.split(Platform.pathSeparator).last;

  Future<void> _loadCover() async {
    try {
      if (_isImages) {
        final bytes = await File(_filePath).readAsBytes();
        final codec = await ui.instantiateImageCodec(bytes);
        final frame = await codec.getNextFrame();
        try {
          if (mounted) {
            setState(() {
              _coverBytes = Uint8List.fromList(bytes);
              _coverAspectRatio = frame.image.width / frame.image.height;
            });
          }
        } finally {
          frame.image.dispose();
          codec.dispose();
        }
        return;
      }
      final previewPath = _isWord ? widget.sourcePdfPath : _filePath;
      if (previewPath == null || !await File(previewPath).exists()) {
        throw FileSystemException(
          context.l10n.generatedFileMissing(_fileTypeLabel),
        );
      }
      await pdfrxFlutterInitialize();
      final document = await PdfDocument.openFile(previewPath);
      try {
        if (document.pages.isEmpty) {
          throw FormatException(context.l10n.pdfHasNoPages);
        }
        final firstPage = document.pages.first;
        final aspectRatio = firstPage.width / firstPage.height;
        final image = await firstPage.renderForDisplay(
          fullWidth: 560,
          fullHeight: 560 * firstPage.height / firstPage.width,
          backgroundColor: 0xFFFFFFFF,
        );
        if (image == null) {
          throw FormatException(context.l10n.pdfPreviewRenderFailed);
        }
        try {
          final data = await image.toByteData(format: ui.ImageByteFormat.png);
          if (data == null) {
            throw FormatException(context.l10n.pdfPreviewEncodeFailed);
          }
          if (mounted) {
            setState(() {
              _coverBytes = Uint8List.fromList(
                data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
              );
              _coverAspectRatio = aspectRatio;
            });
          }
        } finally {
          image.dispose();
        }
      } finally {
        await document.dispose();
      }
    } catch (_) {
      // Keep the success screen usable even when a PDF preview cannot render.
    } finally {
      if (mounted) setState(() => _loadingCover = false);
    }
  }

  void _goToDashboard() {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  String _filenameBase(String value) => value.trim().replaceFirst(
    RegExp(r'(?:\.(?:pdf|docx|png|jpe?g))+$', caseSensitive: false),
    '',
  );

  String? _validateName(String value) {
    final name = _filenameBase(value);
    if (name.isEmpty || name == '.' || name == '..') {
      return context.l10n.enterFileName;
    }
    if (RegExp(r'[<>:"/\\|?*\x00-\x1F]').hasMatch(name) ||
        name.endsWith('.') ||
        name.endsWith(' ')) {
      return context.l10n.invalidFileNameCharacters;
    }
    return null;
  }

  Future<void> _rename() async {
    final controller = TextEditingController(text: _filenameBase(_fileName));
    String? validationMessage;
    final newName = await showDialog<String>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppTheme.cardOf(context),
          title: Text(context.l10n.renameType(_fileTypeLabel)),
          content: TextField(
            controller: controller,
            autofocus: true,
            style: TextStyle(color: AppTheme.textPrimaryOf(context)),
            decoration: InputDecoration(
              suffixText: _extension,
              errorText: validationMessage,
            ),
            onChanged: (_) => setDialogState(() => validationMessage = null),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(context.l10n.cancel),
            ),
            FilledButton(
              onPressed: () {
                validationMessage = _validateName(controller.text);
                setDialogState(() {});
                if (validationMessage == null) {
                  Navigator.pop(dialogContext, controller.text.trim());
                }
              },
              child: Text(context.l10n.save),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
    if (newName == null || !mounted) return;

    final sanitizedBaseName = _filenameBase(newName);
    final targetName = '$sanitizedBaseName$_extension';
    if (targetName == _fileName) return;

    setState(() => _renaming = true);
    try {
      final renamedPath = _isWord
          ? await PdfToWordConversionService.rename(_filePath, targetName)
          : await PdfSuccessService.rename(_filePath, targetName);
      if (!mounted) return;
      setState(() {
        final oldPath = _filePath;
        _filePath = renamedPath;
        _fileName = _basename(renamedPath);
        final matchingIndex = _generatedPdfPaths.indexOf(oldPath);
        if (matchingIndex >= 0) {
          _generatedPdfPaths[matchingIndex] = renamedPath;
        }
      });
      _showMessage(context.l10n.fileTypeRenamed(_fileTypeLabel));
    } on PlatformException catch (error) {
      if (!mounted) return;
      _showMessage(
        error.code == 'FILE_EXISTS'
            ? context.l10n.fileTypeAlreadyExists(_fileTypeLabel)
            : context.l10n.couldNotRenameFileType(_fileTypeLabel),
      );
    } on FileSystemException catch (error) {
      if (!mounted) return;
      final alreadyExists =
          error.osError?.errorCode == 17 ||
          error.message.toLowerCase().contains('exists');
      _showMessage(
        alreadyExists
            ? context.l10n.fileTypeAlreadyExists(_fileTypeLabel)
            : context.l10n.couldNotRenameFileType(_fileTypeLabel),
      );
    } on MissingPluginException {
      if (mounted) _showMessage(context.l10n.renameUnavailable);
    } finally {
      if (mounted) setState(() => _renaming = false);
    }
  }

  Future<SupportedDocument?> _document() async {
    try {
      final file = File(_filePath);
      final stat = await file.stat();
      if (stat.type != FileSystemEntityType.file) {
        throw FileSystemException(
          context.l10n.generatedFileMissing(_fileTypeLabel),
        );
      }
      return SupportedDocument(
        path: _filePath,
        name: _fileName,
        category: _isWord ? 'word' : 'pdf',
        sizeBytes: stat.size,
        modified: stat.modified,
      );
    } on FileSystemException catch (error) {
      _showMessage(
        error.message.isEmpty ? context.l10n.pdfUnavailable : error.message,
      );
      return null;
    }
  }

  Future<void> _share() async {
    if (_isImages) {
      await FileActionsService.shareFiles(
        context,
        widget.generatedImagePaths,
        fileNames: widget.generatedImagePaths
            .map(_basename)
            .toList(growable: false),
        mimeType: 'image/jpeg',
      );
      return;
    }
    if (_generatedPdfPaths.isNotEmpty) {
      await FileActionsService.shareFiles(
        context,
        _generatedPdfPaths,
        fileNames: _generatedPdfPaths.map(_basename).toList(growable: false),
        mimeType: 'application/pdf',
      );
      return;
    }
    final document = await _document();
    if (document != null && mounted) {
      await FileActionsService.share(context, document);
    }
  }

  Future<void> _viewLocally() async {
    try {
      if (_isWord) {
        await PdfToWordConversionService.openLocation(_filePath);
      } else if (_isImages) {
        await PdfSuccessService.openLocation(_filePath, mimeType: 'image/jpeg');
      } else {
        await PdfSuccessService.openLocation(_filePath);
      }
    } on PlatformException catch (error) {
      if (mounted)
        _showMessage(error.message ?? context.l10n.downloadsUnavailable);
    } on MissingPluginException {
      if (mounted) _showMessage(context.l10n.fileManagerUnavailable);
    }
  }

  Future<void> _openInternally() async {
    if (_isImages) return;
    final document = await _document();
    if (document == null || !mounted) return;
    try {
      if (_isWord) {
        await Navigator.of(context).push<void>(
          MaterialPageRoute<void>(
            builder: (_) => WordViewerScreen(document: document),
          ),
        );
      } else {
        await Navigator.of(context).push<void>(
          MaterialPageRoute<void>(
            builder: (_) =>
                PdfViewerScreen(filePath: _filePath, fileName: _fileName),
          ),
        );
      }
    } catch (_) {
      if (mounted) _showMessage(context.l10n.openFileInAppFailed);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _goToDashboard();
    },
    child: Scaffold(
      backgroundColor: AppTheme.backgroundOf(context),
      bottomNavigationBar: const BottomAdBar(),
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 54,
              child: Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  tooltip: context.l10n.backToDashboard,
                  onPressed: _goToDashboard,
                  icon: Icon(
                    Icons.arrow_back,
                    color: AppTheme.textPrimaryOf(context),
                  ),
                ),
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 10, 24, 26),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight - 36,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 16,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.cardOf(context),
                            border: Border.all(color: AppColors.selectedBlue),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.check_circle,
                                color: AppColors.selectedBlue,
                                size: 28,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  widget.successTitle ??
                                      (_isCompressedPdf
                                          ? context.l10n.compressedSuccessfully
                                          : _isImages
                                          ? context
                                                .l10n
                                                .imagesConvertedSuccessfully
                                          : context.l10n.convertedSuccessfully),
                                  style: TextStyle(
                                    color: AppTheme.textPrimaryOf(context),
                                    fontSize: 17,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 28),
                        if (_isImages) ...[
                          Text(
                            context.l10n.convertedImagePreview,
                            style: TextStyle(
                              color: AppColors.mainGrey,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 8),
                        ] else if (_isWord) ...[
                          Text(
                            context.l10n.sourcePdfPreview,
                            style: TextStyle(
                              color: AppColors.mainGrey,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                        ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: 230,
                            maxHeight: 300,
                          ),
                          child: AspectRatio(
                            aspectRatio: _coverAspectRatio,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: ColoredBox(
                                color: Colors.white,
                                child: _coverBytes != null
                                    ? Image.memory(
                                        _coverBytes!,
                                        fit: BoxFit.contain,
                                      )
                                    : _loadingCover
                                    ? const Center(
                                        child: CircularProgressIndicator(
                                          color: AppColors.selectedBlue,
                                        ),
                                      )
                                    : Center(
                                        child: Icon(
                                          _isWord
                                              ? Icons.description_outlined
                                              : (_isImages
                                                    ? Icons.image_outlined
                                                    : Icons.picture_as_pdf),
                                          color: _isWord
                                              ? AppColors.wordHeader
                                              : (_isImages
                                                    ? AppColors.selectedBlue
                                                    : AppColors.pdfHeader),
                                          size: 70,
                                        ),
                                      ),
                              ),
                            ),
                          ),
                        ),
                        if (_isCompressedPdf) ...[
                          const SizedBox(height: 18),
                          _buildCompressionSummary(widget.compressionResult!),
                        ],
                        if (_isImages) ...[
                          const SizedBox(height: 8),
                          Text(
                            context.l10n.imagesGenerated(
                              widget.generatedImageCount,
                            ),
                            style: const TextStyle(
                              color: AppColors.mainGrey,
                              fontSize: 13,
                            ),
                          ),
                        ] else if (_isWord) ...[
                          const SizedBox(height: 8),
                          Text(
                            context.l10n.wordConversionDisclaimer,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.mainGrey,
                              fontSize: 12,
                            ),
                          ),
                          if (widget.conversionNotice != null) ...[
                            const SizedBox(height: 6),
                            Text(
                              widget.conversionNotice!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: AppColors.bookmarkHeader,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ],
                        if (!_isWord && widget.conversionNotice != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            widget.conversionNotice!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.bookmarkHeader,
                              fontSize: 12,
                            ),
                          ),
                        ],
                        const SizedBox(height: 20),
                        Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Flexible(
                                child: Text(
                                  _fileName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 2),
                              if (!_isImages)
                                IconButton(
                                  tooltip: context.l10n.renameFileType(
                                    _fileTypeLabel,
                                  ),
                                  visualDensity: VisualDensity.compact,
                                  constraints: const BoxConstraints.tightFor(
                                    width: 36,
                                    height: 48,
                                  ),
                                  padding: EdgeInsets.zero,
                                  onPressed: _renaming ? null : _rename,
                                  icon: _renaming
                                      ? const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Icon(
                                          Icons.edit_outlined,
                                          color: AppColors.selectedBlue,
                                          size: 20,
                                        ),
                                ),
                            ],
                          ),
                        ),
                        TextButton.icon(
                          onPressed: _viewLocally,
                          icon: const Icon(Icons.folder_open, size: 17),
                          label: Text(context.l10n.viewLocally),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.selectedBlue,
                          ),
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: FilledButton.icon(
                            onPressed: _share,
                            icon: const Icon(Icons.share),
                            label: Text(
                              context.l10n.share,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.selectedBlue,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(13),
                              ),
                            ),
                          ),
                        ),
                        if (!_isImages) ...[
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: OutlinedButton.icon(
                              onPressed: _openInternally,
                              icon: const Icon(Icons.picture_as_pdf_outlined),
                              label: Text(
                                context.l10n.open,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.selectedBlue,
                                side: const BorderSide(
                                  color: AppColors.selectedBlue,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(13),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _buildCompressionSummary(PdfCompressionResult result) {
    final saved = result.wasReduced
        ? context.l10n.savedBytes(_formatFileSize(result.savedBytes))
        : context.l10n.noSpaceSaved;
    final reduction = result.wasReduced
        ? context.l10n.reductionPercent(
            result.reductionPercentage.toStringAsFixed(1),
          )
        : (result.compressedSizeBytes > result.originalSizeBytes
              ? context.l10n.outputLargerThanOriginal
              : context.l10n.outputUnchanged);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardOf(context),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${context.l10n.compressionLabel} · ${switch (result.profile) {
              PdfCompressionProfile.small => context.l10n.smallSize,
              PdfCompressionProfile.medium => context.l10n.mediumSize,
              PdfCompressionProfile.large => context.l10n.largeSize,
            }}',
            style: TextStyle(
              color: AppTheme.textPrimaryOf(context),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          _compressionValueRow(
            context.l10n.originalPdfLabel,
            result.originalFileName,
          ),
          _compressionValueRow(
            context.l10n.originalSizeLabel,
            _formatFileSize(result.originalSizeBytes),
          ),
          _compressionValueRow(
            context.l10n.compressedSizeLabel,
            _formatFileSize(result.compressedSizeBytes),
          ),
          _compressionValueRow(context.l10n.spaceSavedLabel, saved),
          _compressionValueRow(context.l10n.reductionLabel, reduction),
        ],
      ),
    );
  }

  Widget _compressionValueRow(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(color: AppColors.mainGrey, fontSize: 12),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              color: AppTheme.textPrimaryOf(context),
              fontSize: 12,
            ),
          ),
        ),
      ],
    ),
  );

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    final kb = bytes / 1024;
    if (kb < 1024) return '${kb.toStringAsFixed(1)} KB';
    final mb = kb / 1024;
    if (mb < 1024) return '${mb.toStringAsFixed(2)} MB';
    return '${(mb / 1024).toStringAsFixed(2)} GB';
  }
}
