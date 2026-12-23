import 'dart:async';
import 'dart:collection';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:masterdocumentreader/l10n/l10n_extension.dart';
import 'package:masterdocumentreader/services/document_scanner_service.dart';
import 'package:masterdocumentreader/services/file_access_permission_service.dart';
import 'package:masterdocumentreader/services/pdf_page_management_service.dart';
import 'package:masterdocumentreader/screens/image_tools/image_to_pdf_sort_screen.dart';
import 'package:masterdocumentreader/screens/image_tools/pdf_annotate_screen.dart';
import 'package:masterdocumentreader/screens/image_tools/pdf_fill_sign_screen.dart';
import 'package:masterdocumentreader/screens/image_tools/pdf_document_edit_screen.dart';
import 'package:masterdocumentreader/screens/image_tools/pdf_success_screen.dart';
import 'package:masterdocumentreader/screens/image_tools/pdf_text_editor_screen.dart';
import 'package:masterdocumentreader/services/pdf_text_detection_service.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/theme/app_theme.dart';
import 'package:masterdocumentreader/widgets/discard_changes_guard.dart';
import 'package:masterdocumentreader/services/ad_service.dart';
import 'package:masterdocumentreader/widgets/anchored_banner_ad.dart';

class PdfMergeSelectionScreen extends StatefulWidget {
  const PdfMergeSelectionScreen({
    super.key,
    this.initialSelection = const [],
    this.singleSelection = false,
    this.managePagesMode = false,
    this.annotatePdfMode = false,
    this.fillSignPdfMode = false,
    this.documentEditPdfMode = false,
    this.editTextPdfMode = false,
    this.compressPdfMode = false,
  });

  final List<SupportedDocument> initialSelection;
  final bool singleSelection;
  final bool managePagesMode;
  final bool annotatePdfMode;
  final bool fillSignPdfMode;
  final bool documentEditPdfMode;
  final bool editTextPdfMode;
  final bool compressPdfMode;

  @override
  State<PdfMergeSelectionScreen> createState() =>
      _PdfMergeSelectionScreenState();
}

class _PdfMergeSelectionScreenState extends State<PdfMergeSelectionScreen> {
  final TextEditingController _searchController = TextEditingController();
  final LinkedHashSet<String> _selectedPaths = LinkedHashSet<String>();
  final LinkedHashSet<String> _newSelectionOrder = LinkedHashSet<String>();
  List<SupportedDocument> _documents = const [];
  bool _loading = true;
  bool _hasAccess = false;
  bool _searchOpen = false;
  bool _requestingAccess = false;
  bool _openingManagePages = false;
  bool _returningSelection = false;

  String _operationTitle(BuildContext context) {
    if (widget.annotatePdfMode) return context.l10n.toolAnnotatePdf;
    if (widget.fillSignPdfMode) return context.l10n.toolFillSignPdf;
    if (widget.documentEditPdfMode) return context.l10n.addText;
    if (widget.editTextPdfMode) return context.l10n.editText;
    if (widget.managePagesMode) return context.l10n.toolManagePages;
    if (widget.compressPdfMode) return context.l10n.toolCompressPdf;
    return widget.singleSelection
        ? context.l10n.toolSplitPdf
        : context.l10n.toolMergePdf;
  }

  bool get _hasSelectionChanges {
    final initial = widget.initialSelection
        .where((document) => document.category == 'pdf')
        .map((document) => document.path)
        .toSet();
    return initial.length != _selectedPaths.length ||
        !initial.containsAll(_selectedPaths);
  }

  @override
  void initState() {
    super.initState();
    for (final document in widget.initialSelection) {
      if (document.category == 'pdf') _selectedPaths.add(document.path);
    }
    DocumentScannerService.documentsNotifier.addListener(
      _onIndexedDocumentsChanged,
    );
    unawaited(_loadDocuments());
  }

  @override
  void dispose() {
    DocumentScannerService.documentsNotifier.removeListener(
      _onIndexedDocumentsChanged,
    );
    _searchController.dispose();
    super.dispose();
  }

  void _onIndexedDocumentsChanged() {
    final documents = DocumentScannerService.documentsNotifier.value;
    if (!mounted || documents == null) return;
    final pdfs =
        documents.where((document) => document.category == 'pdf').toList()
          ..sort((a, b) => b.modified.compareTo(a.modified));
    setState(() {
      _hasAccess = true;
      _documents = pdfs;
      _loading = false;
    });
  }

  Future<void> _loadDocuments({bool forceRefresh = false}) async {
    setState(() => _loading = true);
    var access = false;
    List<SupportedDocument> pdfs = const [];
    try {
      access = await FileAccessPermissionService.hasFileAccess();
      if (access) {
        final documents = await DocumentScannerService.findSupportedDocuments(
          forceRefresh: forceRefresh,
        );
        pdfs =
            documents.where((document) => document.category == 'pdf').toList()
              ..sort((a, b) => b.modified.compareTo(a.modified));
      }
    } catch (error) {
      debugPrint('Could not load PDFs for merging: $error');
    }
    if (!mounted) return;
    setState(() {
      _hasAccess = access;
      _documents = pdfs;
      _loading = false;
    });
  }

  List<SupportedDocument> get _visibleDocuments {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return _documents;
    return _documents
        .where((document) => document.name.toLowerCase().contains(query))
        .toList();
  }

  void _toggleSelection(SupportedDocument document) {
    setState(() {
      if (!_selectedPaths.add(document.path)) {
        _selectedPaths.remove(document.path);
        _newSelectionOrder.remove(document.path);
      } else if (!widget.initialSelection.any(
        (item) => item.path == document.path,
      )) {
        _newSelectionOrder.add(document.path);
      }
    });
  }

  void _selectDocument(SupportedDocument document) {
    if (widget.singleSelection) {
      if (widget.managePagesMode) {
        unawaited(_openManagePages(document));
        return;
      }
      if (widget.annotatePdfMode) {
        unawaited(_openAnnotatePdf(document));
        return;
      }
      if (widget.fillSignPdfMode) {
        unawaited(_openFillSignPdf(document));
        return;
      }
      if (widget.documentEditPdfMode) {
        unawaited(_openDocumentEditPdf(document));
        return;
      }
      if (widget.editTextPdfMode) {
        unawaited(_openEditTextPdf(document));
        return;
      }
      setState(() => _returningSelection = true);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).pop(document);
      });
    } else {
      _toggleSelection(document);
    }
  }

  Future<void> _openManagePages(SupportedDocument document) async {
    if (_openingManagePages) return;
    setState(() => _openingManagePages = true);
    PdfPageSortSource? source;
    try {
      source = await PdfPageSortSource.open(
        path: document.path,
        fileName: document.name,
      );
      if (!mounted) {
        await source.dispose();
        return;
      }
      final result = await Navigator.of(context).push<ImagePdfSortResult>(
        MaterialPageRoute<ImagePdfSortResult>(
          builder: (_) => ImageToPdfSortScreen(pdfSource: source),
        ),
      );
      if (!mounted || result?.pdfPath == null) return;
      final notice = context.l10n.pdfPagesUpdatedNotice;
      await AdService.showInterstitial();
      if (!mounted) return;
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => PdfSuccessScreen(
            filePath: result!.pdfPath!,
            fileName: result.pdfPath!.split(Platform.pathSeparator).last,
            conversionNotice: notice,
          ),
        ),
      );
    } catch (error) {
      debugPrint('Could not manage PDF pages: $error');
      if (mounted) {
        _showMessage(
          error is FormatException
              ? _localizedPdfError(error.message)
              : context.l10n.couldNotOpenManagePages,
        );
      }
    } finally {
      if (source != null) await source.dispose();
      if (mounted) setState(() => _openingManagePages = false);
    }
  }

  Future<void> _openAnnotatePdf(SupportedDocument document) async {
    if (_openingManagePages) return;
    setState(() => _openingManagePages = true);
    try {
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => PdfAnnotateScreen(
            filePath: document.path,
            fileName: document.name,
          ),
        ),
      );
    } catch (error) {
      debugPrint('Could not open PDF annotator: $error');
      if (mounted) _showMessage(context.l10n.couldNotOpenAnnotate);
    } finally {
      if (mounted) setState(() => _openingManagePages = false);
    }
  }

  Future<void> _openFillSignPdf(SupportedDocument document) async {
    if (_openingManagePages) return;
    setState(() => _openingManagePages = true);
    try {
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => PdfFillSignScreen(
            filePath: document.path,
            fileName: document.name,
          ),
        ),
      );
    } catch (error) {
      debugPrint('Could not open PDF Fill & Sign: $error');
      if (mounted) _showMessage(context.l10n.couldNotOpenFillSign);
    } finally {
      if (mounted) setState(() => _openingManagePages = false);
    }
  }

  Future<void> _openDocumentEditPdf(SupportedDocument document) async {
    if (_openingManagePages) return;
    setState(() => _openingManagePages = true);
    try {
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => PdfDocumentEditScreen(
            filePath: document.path,
            fileName: document.name,
          ),
        ),
      );
    } catch (error) {
      debugPrint('Could not open PDF editor: $error');
      if (mounted) _showMessage(context.l10n.couldNotOpenAddText);
    } finally {
      if (mounted) setState(() => _openingManagePages = false);
    }
  }

  Future<void> _openEditTextPdf(SupportedDocument document) async {
    if (_openingManagePages) return;
    setState(() => _openingManagePages = true);
    var loadingDialogOpen = true;
    unawaited(
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: AppTheme.cardOf(dialogContext),
          content: Row(
            children: [
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: AppColors.selectedBlue,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  dialogContext.l10n.scanningPdfForEditableText,
                  style: TextStyle(
                    color: AppTheme.textPrimaryOf(dialogContext),
                  ),
                ),
              ),
            ],
          ),
        ),
      ).whenComplete(() => loadingDialogOpen = false),
    );

    try {
      final result = await PdfTextDetectionService.detectEditableBlocks(
        document.path,
      );
      if (mounted && loadingDialogOpen) {
        Navigator.of(context).pop();
        loadingDialogOpen = false;
      }
      if (!mounted) return;

      if (!result.hasEditableText) {
        await showDialog<void>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            backgroundColor: AppTheme.cardOf(dialogContext),
            content: Text(
              context.l10n.noEditingTextFound,
              style: TextStyle(color: AppTheme.textPrimaryOf(dialogContext)),
            ),
            actions: [
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(context.l10n.ok),
              ),
            ],
          ),
        );
        return;
      }

      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => PdfTextEditorScreen(
            filePath: document.path,
            fileName: document.name,
            initialBlocks: result.blocks,
            pageCount: result.pageCount,
          ),
        ),
      );
    } catch (error) {
      debugPrint('Could not open Edit Text PDF: $error');
      if (mounted && loadingDialogOpen) {
        Navigator.of(context).pop();
        loadingDialogOpen = false;
      }
      if (mounted) {
        _showMessage(
          error is FormatException
              ? _localizedPdfError(error.message)
              : context.l10n.couldNotScanEditableText,
        );
      }
    } finally {
      if (mounted) setState(() => _openingManagePages = false);
    }
  }

  List<SupportedDocument> _selectionInOrder() {
    final byPath = {for (final document in _documents) document.path: document};
    for (final document in widget.initialSelection) {
      byPath.putIfAbsent(document.path, () => document);
    }
    final result = <SupportedDocument>[];
    final added = <String>{};
    for (final document in widget.initialSelection) {
      if (_selectedPaths.contains(document.path) && added.add(document.path)) {
        result.add(document);
      }
    }
    for (final path in _newSelectionOrder) {
      final document = byPath[path];
      if (_selectedPaths.contains(path) &&
          document != null &&
          added.add(path)) {
        result.add(document);
      }
    }
    // Covers any preselected path that became available only after indexing.
    for (final document in _documents) {
      if (_selectedPaths.contains(document.path) && added.add(document.path)) {
        result.add(document);
      }
    }
    return result;
  }

  Future<void> _requestAccess() async {
    setState(() => _requestingAccess = true);
    try {
      await FileAccessPermissionService.requestFileAccess();
      if (mounted) await _loadDocuments(forceRefresh: true);
    } catch (error) {
      debugPrint('Could not request file access: $error');
      if (mounted) _showMessage(context.l10n.couldNotAccessDeviceFiles);
    } finally {
      if (mounted) setState(() => _requestingAccess = false);
    }
  }

  String _localizedPdfError(String message) {
    final l10n = context.l10n;
    return switch (message) {
      'The selected PDF contains no pages.' ||
      'This PDF does not contain any pages.' => l10n.pdfHasNoPages,
      'This PDF could not be opened. It may be damaged or password-protected.' =>
        l10n.pdfCouldNotOpenForTextDetection,
      _ => message,
    };
  }

  void _showMessage(String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));

  @override
  Widget build(BuildContext context) => DiscardChangesGuard(
    hasChanges: _hasSelectionChanges,
    isBusy: _openingManagePages || _returningSelection,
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
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                      color: AppTheme.textPrimaryOf(context),
                    ),
                    Expanded(
                      child: _searchOpen
                          ? TextField(
                              controller: _searchController,
                              autofocus: true,
                              onChanged: (_) => setState(() {}),
                              style: TextStyle(
                                color: AppTheme.textPrimaryOf(context),
                              ),
                              cursorColor: AppColors.selectedBlue,
                              decoration: InputDecoration(
                                hintText: context.l10n.searchPdfs,
                                hintStyle: const TextStyle(
                                  color: AppColors.mainGrey,
                                ),
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                isDense: true,
                              ),
                            )
                          : Text(
                              _operationTitle(context),
                              style: TextStyle(
                                color: AppTheme.textPrimaryOf(context),
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                    IconButton(
                      tooltip: _searchOpen
                          ? context.l10n.closeSearch
                          : context.l10n.search,
                      onPressed: () => setState(() {
                        _searchOpen = !_searchOpen;
                        if (!_searchOpen) _searchController.clear();
                      }),
                      icon: Icon(
                        _searchOpen ? Icons.close : Icons.search,
                        color: AppTheme.textPrimaryOf(context),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(child: _buildList()),
            ],
          ),
        ),
        bottomNavigationBar: BottomAdBar(
          child: widget.singleSelection
              ? null
              : Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                  child: SizedBox(
                    height: 52,
                    child: FilledButton(
                      onPressed: _selectionInOrder().length < 2
                          ? null
                          : () {
                              setState(() => _returningSelection = true);
                              final selected = _selectionInOrder();
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                if (mounted) {
                                  Navigator.of(context).pop(selected);
                                }
                              });
                            },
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
                        _selectedPaths.isEmpty
                            ? context.l10n.continueAction
                            : context.l10n.continueWithCount(
                                _selectedPaths.length,
                              ),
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

  Widget _buildList() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.selectedBlue),
      );
    }
    if (!_hasAccess) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              context.l10n.storageAccessNeededToShowPdfs,
              style: const TextStyle(color: AppColors.mainGrey),
            ),
            TextButton(
              onPressed: _requestingAccess ? null : _requestAccess,
              child: Text(
                _requestingAccess
                    ? context.l10n.waitingForAccess
                    : context.l10n.allowStorageAccess,
              ),
            ),
          ],
        ),
      );
    }
    final documents = _visibleDocuments;
    if (documents.isEmpty) {
      return Center(
        child: Text(
          _searchController.text.isEmpty
              ? context.l10n.noPdfFilesFound
              : context.l10n.noMatchingPdfsFound,
          style: const TextStyle(color: AppColors.mainGrey),
        ),
      );
    }
    return RefreshIndicator(
      color: AppColors.selectedBlue,
      onRefresh: () => _loadDocuments(forceRefresh: true),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: documents.length,
        itemBuilder: (context, index) {
          final document = documents[index];
          final selected = _selectedPaths.contains(document.path);
          return InkWell(
            onTap: () => _selectDocument(document),
            child: SizedBox(
              height: 70,
              child: Row(
                children: [
                  const SizedBox(width: 14),
                  Image.asset(
                    'assets/images/icons/pdf.png',
                    width: 30,
                    height: 40,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(width: 14),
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
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${_formatDate(document.modified)} · ${_formatBytes(document.sizeBytes)}',
                          style: const TextStyle(
                            color: AppColors.mainGrey,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!widget.singleSelection) ...[
                    Checkbox(
                      value: selected,
                      activeColor: AppColors.selectedBlue,
                      onChanged: (_) => _toggleSelection(document),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

String _formatDate(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/'
    '${date.month.toString().padLeft(2, '0')}/'
    '${date.year.toString().padLeft(4, '0')}';

String _formatBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  final kb = bytes / 1024;
  if (kb < 1024) return '${kb.toStringAsFixed(1)} KB';
  return '${(kb / 1024).toStringAsFixed(1)} MB';
}
