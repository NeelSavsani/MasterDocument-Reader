import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:masterdocumentreader/l10n/l10n_extension.dart';
import 'package:masterdocumentreader/models/create_pdf_configuration.dart';
import 'package:masterdocumentreader/screens/image_tools/create_pdf_editor_screen.dart';
import 'package:masterdocumentreader/services/page_template_geometry.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/theme/app_theme.dart';
import 'package:masterdocumentreader/widgets/create_pdf_page_setup.dart';
import 'package:masterdocumentreader/widgets/discard_changes_guard.dart';
import 'package:masterdocumentreader/widgets/anchored_banner_ad.dart';

class CreatePdfScreen extends StatefulWidget {
  const CreatePdfScreen({super.key});

  @override
  State<CreatePdfScreen> createState() => _CreatePdfScreenState();
}

class _CreatePdfScreenState extends State<CreatePdfScreen> {
  static const _templates = ['Blank', 'Line', 'Cornell', 'Notes'];

  final PageController _templateController = PageController(
    viewportFraction: .68,
  );
  final ValueNotifier<int> _selectedTemplateIndex = ValueNotifier<int>(0);
  late String _fileName;
  late String _initialFileName;
  int _templateIndex = 0;
  CreatePdfPaperSize _paperSize = CreatePdfPageDefaults.paperSizes[1];
  int _selectedPageColorIndex = 0;

  Color get _pageColor =>
      CreatePdfPageDefaults.pageColors[_selectedPageColorIndex].color;
  bool _landscape = false;
  int _pageCount = 1;
  bool _openingEditor = false;

  bool get _hasConfigurationChanges =>
      _templateIndex != 0 ||
      _paperSize.name != CreatePdfPageDefaults.paperSizes[1].name ||
      _selectedPageColorIndex != 0 ||
      _landscape ||
      _pageCount != 1 ||
      _fileName != _initialFileName;

  @override
  void initState() {
    super.initState();
    _fileName = _defaultFileName();
    _initialFileName = _fileName;
  }

  @override
  void dispose() {
    _templateController.dispose();
    _selectedTemplateIndex.dispose();
    super.dispose();
  }

  String _defaultFileName() {
    final now = DateTime.now();
    String two(int value) => value.toString().padLeft(2, '0');
    return 'MDR_${now.year}${two(now.month)}${two(now.day)}_'
        '${two(now.hour)}${two(now.minute)}.pdf';
  }

  double get _pageWidthMm =>
      _landscape ? _paperSize.heightMm : _paperSize.widthMm;
  double get _pageHeightMm =>
      _landscape ? _paperSize.widthMm : _paperSize.heightMm;

  Future<void> _editFileName() async {
    final result = await showDialog<String>(
      context: context,
      builder: (_) => _FileNameDialog(initialName: _fileName),
    );
    if (!mounted || result == null) return;
    setState(() => _fileName = result);
  }

  Future<void> _choosePageSize() async {
    final result = await showCreatePdfPageSizeSheet(
      context,
      initialSize: _paperSize,
    );
    if (result != null && mounted) setState(() => _paperSize = result);
  }

  Future<void> _openDocumentEditor() async {
    if (_openingEditor) return;
    final baseName = _fileName.trim().replaceFirst(
      RegExp(r'\.pdf$', caseSensitive: false),
      '',
    );
    if (baseName.isEmpty ||
        RegExp(r'[<>:"/\\|?*\x00-\x1F]').hasMatch(baseName)) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.validPdfFilename)));
      return;
    }
    setState(() => _openingEditor = true);
    try {
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => CreatePdfEditorScreen(
            configuration: CreatePdfConfiguration(
              template: _templates[_templateIndex],
              fileName: '$baseName.pdf',
              paperSize: _paperSize.name,
              pageWidthMm: _pageWidthMm,
              pageHeightMm: _pageHeightMm,
              pageColor: _pageColor,
              orientation: _landscape
                  ? CreatePdfOrientation.landscape
                  : CreatePdfOrientation.portrait,
              pageCount: _pageCount,
            ),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _openingEditor = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dimensions = context.l10n.pageDimensions(
      _paperWidthLabel,
      _paperHeightLabel,
    );
    final sizeLabel =
        '${_paperSizeLabel(context, _paperSize.name)} ($dimensions)';
    return DiscardChangesGuard(
      hasChanges: _hasConfigurationChanges,
      isBusy: _openingEditor,
      child: Scaffold(
        backgroundColor: AppTheme.backgroundOf(context),
        bottomNavigationBar: const BottomAdBar(),
        body: SafeArea(
          child: Column(
            children: [
              _header(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 300,
                        child: PageView.builder(
                          controller: _templateController,
                          itemCount: _templates.length,
                          reverse: false,
                          padEnds: true,
                          onPageChanged: (index) {
                            _templateIndex = index;
                            _selectedTemplateIndex.value = index;
                          },
                          itemBuilder: (context, index) => AnimatedBuilder(
                            animation: _templateController,
                            child: RepaintBoundary(
                              child: _TemplateCard(
                                key: ValueKey<String>(_templates[index]),
                                name: _templates[index],
                                widthMm: _pageWidthMm,
                                heightMm: _pageHeightMm,
                                pageColor: _pageColor,
                              ),
                            ),
                            builder: (context, child) {
                              final page = _templateController.hasClients
                                  ? (_templateController.page ??
                                        _templateIndex.toDouble())
                                  : _templateIndex.toDouble();
                              final distance = (page - index).abs().clamp(
                                0.0,
                                1.0,
                              );
                              return Transform.scale(
                                scale: 1 - distance * .12,
                                child: child,
                              );
                            },
                          ),
                        ),
                      ),
                      ValueListenableBuilder<int>(
                        valueListenable: _selectedTemplateIndex,
                        builder: (context, selectedIndex, _) => Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(
                            _templates.length,
                            (index) => AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              width: selectedIndex == index ? 18 : 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: selectedIndex == index
                                    ? AppColors.selectedBlue
                                    : AppColors.mainGrey,
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      _settingRow(
                        context.l10n.fileName,
                        _fileName,
                        onTap: _editFileName,
                      ),
                      _settingRow(
                        context.l10n.pageSize,
                        sizeLabel,
                        onTap: _choosePageSize,
                      ),
                      _pageColorRow(),
                      _orientationRow(),
                      _pageCountRow(),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
                child: SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: FilledButton(
                    onPressed: _openingEditor ? null : _openDocumentEditor,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.selectedBlue,
                      disabledBackgroundColor: AppColors.selectedBlue
                          .withValues(alpha: .55),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: _openingEditor
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            context.l10n.create,
                            style: const TextStyle(
                              fontSize: 17,
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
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
  }

  String get _paperWidthLabel =>
      (_landscape ? _paperSize.heightMm : _paperSize.widthMm).toString();
  String get _paperHeightLabel =>
      (_landscape ? _paperSize.widthMm : _paperSize.heightMm).toString();

  Widget _header() => SizedBox(
    height: 56,
    child: Row(
      children: [
        IconButton(
          tooltip: context.l10n.back,
          onPressed: () => Navigator.maybePop(context),
          icon: Icon(Icons.arrow_back, color: AppTheme.textPrimaryOf(context)),
        ),
        Text(
          context.l10n.createPdf,
          style: TextStyle(
            color: AppTheme.textPrimaryOf(context),
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );

  Widget _settingRow(
    String label,
    String value, {
    required VoidCallback onTap,
  }) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              label,
              style: TextStyle(
                color: AppTheme.textPrimaryOf(context),
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 5,
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
              style: const TextStyle(color: AppColors.mainGrey, fontSize: 13),
            ),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.chevron_right, color: AppColors.mainGrey, size: 20),
        ],
      ),
    ),
  );

  Widget _pageColorRow() => CreatePdfPageColorRow(
    selectedIndex: _selectedPageColorIndex,
    onSelected: (index) => setState(() => _selectedPageColorIndex = index),
  );

  Widget _orientationRow() => CreatePdfOrientationRow(
    landscape: _landscape,
    onChanged: (value) => setState(() => _landscape = value),
  );

  Widget _pageCountRow() => Padding(
    padding: const EdgeInsets.fromLTRB(20, 0, 20, 15),
    child: Row(
      children: [
        Expanded(
          child: Text(
            context.l10n.pageCount,
            style: TextStyle(
              color: AppTheme.textPrimaryOf(context),
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        IconButton(
          tooltip: context.l10n.decreasePageCount,
          onPressed: _pageCount > 1 ? () => setState(() => _pageCount--) : null,
          icon: const Icon(Icons.remove_circle_outline),
          color: AppColors.selectedBlue,
          disabledColor: AppColors.mainGrey,
        ),
        Text(
          '$_pageCount',
          style: TextStyle(
            color: AppTheme.textPrimaryOf(context),
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        IconButton(
          tooltip: context.l10n.increasePageCount,
          onPressed: () => setState(() => _pageCount++),
          icon: const Icon(Icons.add_circle_outline),
          color: AppColors.selectedBlue,
        ),
      ],
    ),
  );
}

class _FileNameDialog extends StatefulWidget {
  const _FileNameDialog({required this.initialName});

  final String initialName;

  @override
  State<_FileNameDialog> createState() => _FileNameDialogState();
}

class _FileNameDialogState extends State<_FileNameDialog> {
  static final _invalidFileNameCharacters = RegExp(r'[<>:"/\\|?*\x00-\x1F]');
  static final _pdfSuffix = RegExp(r'\.pdf$', caseSensitive: false);

  late final TextEditingController _controller;
  late final FocusNode _focusNode;
  String? _error;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: _withoutPdfSuffix(widget.initialName),
    );
    _focusNode = FocusNode();
    _controller.addListener(_clearErrorWhileEditing);
  }

  @override
  void dispose() {
    _controller.removeListener(_clearErrorWhileEditing);
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  static String _withoutPdfSuffix(String value) {
    var name = value.trim();
    while (_pdfSuffix.hasMatch(name)) {
      name = name.replaceFirst(_pdfSuffix, '');
    }
    return name;
  }

  void _clearErrorWhileEditing() {
    if (_error != null && mounted) setState(() => _error = null);
  }

  void _save() {
    if (_closing) return;
    final name = _withoutPdfSuffix(_controller.text);
    if (name.isEmpty) {
      setState(() => _error = context.l10n.enterFileName);
      return;
    }
    if (_invalidFileNameCharacters.hasMatch(name)) {
      setState(() => _error = context.l10n.invalidFileNameCharacters);
      return;
    }
    _closing = true;
    Navigator.of(context).pop('$name.pdf');
  }

  void _cancel() {
    if (_closing) return;
    _closing = true;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: AppTheme.cardOf(context),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    title: Text(
      context.l10n.fileName,
      style: TextStyle(color: AppTheme.textPrimaryOf(context)),
    ),
    content: TextField(
      controller: _controller,
      focusNode: _focusNode,
      autofocus: true,
      textInputAction: TextInputAction.done,
      onSubmitted: (_) => _save(),
      style: TextStyle(color: AppTheme.textPrimaryOf(context)),
      inputFormatters: [
        FilteringTextInputFormatter.deny(_invalidFileNameCharacters),
      ],
      decoration: InputDecoration(
        hintText: context.l10n.enterFileName,
        errorText: _error,
        filled: true,
        fillColor: AppTheme.backgroundOf(context),
        suffixIcon: IconButton(
          tooltip: context.l10n.clear,
          onPressed: _controller.clear,
          icon: const Icon(Icons.close, color: AppColors.mainGrey),
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    actions: [
      TextButton(
        onPressed: _closing ? null : _cancel,
        child: Text(
          context.l10n.cancel,
          style: TextStyle(color: AppTheme.textMutedOf(context)),
        ),
      ),
      FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.selectedBlue,
          foregroundColor: AppColors.textWhite,
        ),
        onPressed: _closing ? null : _save,
        child: Text(context.l10n.save),
      ),
    ],
  );
}

String _templateLabel(BuildContext context, String name) => switch (name) {
  'Blank' => context.l10n.templateBlank,
  'Line' => context.l10n.lineTool,
  'Cornell' => context.l10n.templateCornell,
  'Notes' => context.l10n.templateNotes,
  _ => name,
};

String _paperSizeLabel(BuildContext context, String name) => switch (name) {
  'Letter' => context.l10n.paperLetter,
  'Legal' => context.l10n.paperLegal,
  _ => name,
};

class _TemplateCard extends StatelessWidget {
  const _TemplateCard({
    super.key,
    required this.name,
    required this.widthMm,
    required this.heightMm,
    required this.pageColor,
  });
  final String name;
  final double widthMm;
  final double heightMm;
  final Color pageColor;

  @override
  Widget build(BuildContext context) {
    final ratio = widthMm / heightMm;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            child: Center(
              child: AspectRatio(
                aspectRatio: ratio,
                child: Container(
                  constraints: const BoxConstraints(maxHeight: 250),
                  decoration: BoxDecoration(
                    color: pageColor,
                    borderRadius: BorderRadius.circular(3),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black38,
                        blurRadius: 10,
                        offset: Offset(0, 5),
                      ),
                    ],
                  ),
                  child: CustomPaint(
                    painter: _TemplatePainter(name, pageColor),
                    child: Center(
                      child: Text(
                        _templateLabel(context, name),
                        style: TextStyle(
                          color: Colors.black.withValues(alpha: .68),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 7),
          Text(
            context.l10n.pageDimensions(
              widthMm.toStringAsFixed(0),
              heightMm.toStringAsFixed(0),
            ),
            style: const TextStyle(color: AppColors.mainGrey, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _TemplatePainter extends CustomPainter {
  const _TemplatePainter(this.name, this.pageColor);
  final String name;
  final Color pageColor;

  @override
  void paint(Canvas canvas, Size size) {
    for (final segment in PageTemplateGeometry.segmentsFor(name)) {
      final isMargin = segment.stroke == PageTemplateStroke.margin;
      final isDivider = segment.stroke == PageTemplateStroke.divider;
      final paint = Paint()
        ..color = isMargin
            ? const Color(0xFFE67C84)
            : isDivider
            ? const Color(0xFF9CA1A6)
            : const Color(0xFFC9CDD1)
        ..strokeWidth = isMargin || isDivider ? 1 : .8;
      canvas.drawLine(
        Offset(segment.x1 * size.width, segment.y1 * size.height),
        Offset(segment.x2 * size.width, segment.y2 * size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TemplatePainter oldDelegate) =>
      name != oldDelegate.name || pageColor != oldDelegate.pageColor;
}
