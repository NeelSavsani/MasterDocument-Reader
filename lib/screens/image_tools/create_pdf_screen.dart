import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:masterdocumentreader/screens/image_tools/pdf_success_screen.dart';
import 'package:masterdocumentreader/services/image_pdf_generation_service.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';

class CreatePdfScreen extends StatefulWidget {
  const CreatePdfScreen({super.key});

  @override
  State<CreatePdfScreen> createState() => _CreatePdfScreenState();
}

class _CreatePdfScreenState extends State<CreatePdfScreen> {
  static const _templates = ['Blank', 'Line', 'Cornell', 'Notes'];
  static const _sizes = <_PaperSize>[
    _PaperSize('A5', 148, 210),
    _PaperSize('A4', 210, 297),
    _PaperSize('A3', 297, 420),
    _PaperSize('B5', 176, 250),
    _PaperSize('B4', 250, 353),
    _PaperSize('Letter', 216, 279),
    _PaperSize('Legal', 216, 356),
  ];
  static const _pageColors = <_PageColorOption>[
    _PageColorOption('White', Color(0xFFFFFFFF)),
    _PageColorOption('Light grey', Color(0xFFeeeeed)),
    _PageColorOption('Light blue', Color(0xFFe8f5ff)),
    _PageColorOption('Light pink', Color(0xFFe8f5ff)),
    _PageColorOption('Light yellow', Color(0xFFffe5e6)),
    _PageColorOption('Light mint', Color(0xFFd9f7e9)),
  ];

  final PageController _templateController = PageController(
    viewportFraction: .68,
  );
  final ValueNotifier<int> _selectedTemplateIndex = ValueNotifier<int>(0);
  late String _fileName;
  int _templateIndex = 0;
  _PaperSize _paperSize = _sizes[1];
  Color _pageColor = _pageColors.first.color;
  bool _landscape = false;
  int _pageCount = 1;
  bool _creating = false;

  @override
  void initState() {
    super.initState();
    _fileName = _defaultFileName();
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
    return 'OneRead_${now.year}${two(now.month)}${two(now.day)}_'
        '${two(now.hour)}${two(now.minute)}.pdf';
  }

  double get _pageWidthMm =>
      _landscape ? _paperSize.heightMm : _paperSize.widthMm;
  double get _pageHeightMm =>
      _landscape ? _paperSize.widthMm : _paperSize.heightMm;

  Future<void> _editFileName() async {
    final controller = TextEditingController(
      text: _fileName.replaceFirst(RegExp(r'\.pdf$', caseSensitive: false), ''),
    );
    String? error;
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppColors.cardBackground,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text('File Name', style: TextStyle(color: Colors.white)),
          content: TextField(
            controller: controller,
            autofocus: true,
            style: const TextStyle(color: Colors.white),
            inputFormatters: [
              FilteringTextInputFormatter.deny(
                RegExp(r'[<>:"/\\|?*\x00-\x1F]'),
              ),
            ],
            decoration: InputDecoration(
              hintText: 'Enter file name',
              errorText: error,
              filled: true,
              fillColor: AppColors.mainBackground,
              suffixIcon: IconButton(
                tooltip: 'Clear',
                onPressed: () => controller.clear(),
                icon: const Icon(Icons.close, color: AppColors.mainGrey),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'Cancel',
                style: TextStyle(color: Colors.white70),
              ),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.selectedBlue,
              ),
              onPressed: () {
                final name = controller.text.trim().replaceFirst(
                  RegExp(r'\.pdf$', caseSensitive: false),
                  '',
                );
                if (name.isEmpty) {
                  setDialogState(() => error = 'Enter a file name.');
                  return;
                }
                if (RegExp(r'[<>:"/\\|?*\x00-\x1F]').hasMatch(name)) {
                  setDialogState(
                    () => error = 'The file name contains invalid characters.',
                  );
                  return;
                }
                Navigator.pop(dialogContext, '$name.pdf');
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
    if (result != null && mounted) setState(() => _fileName = result);
  }

  Future<void> _choosePageSize() async {
    var selected = _paperSize;
    final result = await showModalBottomSheet<_PaperSize>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => Container(
          padding: EdgeInsets.fromLTRB(
            18,
            16,
            18,
            20 + MediaQuery.paddingOf(context).bottom,
          ),
          decoration: const BoxDecoration(
            color: AppColors.mainBackground,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SafeArea(
            top: false,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * .88,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Page size',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(sheetContext),
                          icon: const Icon(Icons.close, color: Colors.white70),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _sizes.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 4,
                            mainAxisExtent: 150,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 8,
                          ),
                      itemBuilder: (context, index) {
                        final size = _sizes[index];
                        final active = selected == size;
                        final ratio = size.widthMm / size.heightMm;
                        return Column(
                          children: [
                            Expanded(
                              child: InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () =>
                                    setSheetState(() => selected = size),
                                child: Container(
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: active
                                        ? AppColors.selectedBlue.withValues(
                                            alpha: .10,
                                          )
                                        : AppColors.cardBackground,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: active
                                          ? AppColors.selectedBlue
                                          : Colors.white.withValues(alpha: .07),
                                      width: active ? 2 : 1,
                                    ),
                                  ),
                                  child: Center(
                                    child: ConstrainedBox(
                                      constraints: const BoxConstraints(
                                        maxWidth: 68,
                                        maxHeight: 96,
                                      ),
                                      child: AspectRatio(
                                        aspectRatio: ratio,
                                        child: ColoredBox(
                                          color: Colors.white,
                                          child: Center(
                                            child: FittedBox(
                                              fit: BoxFit.scaleDown,
                                              child: Text(
                                                size.name,
                                                style: const TextStyle(
                                                  color:
                                                      AppColors.mainBackground,
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 5),
                            SizedBox(
                              height: 16,
                              width: double.infinity,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  '${size.widthMm} × ${size.heightMm} mm',
                                  maxLines: 1,
                                  style: const TextStyle(
                                    color: AppColors.mainGrey,
                                    fontSize: 10,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.selectedBlue,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: () => Navigator.pop(sheetContext, selected),
                        child: const Text(
                          'Apply',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    if (result != null && mounted) setState(() => _paperSize = result);
  }

  Future<void> _createPdf() async {
    if (_creating) return;
    final baseName = _fileName.trim().replaceFirst(
      RegExp(r'\.pdf$', caseSensitive: false),
      '',
    );
    if (baseName.isEmpty ||
        RegExp(r'[<>:"/\\|?*\x00-\x1F]').hasMatch(baseName)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid PDF filename.')),
      );
      return;
    }
    setState(() => _creating = true);
    try {
      final savedPath = await ImagePdfGenerationService.createConfiguredPdf(
        fileName: baseName,
        pageCount: _pageCount,
        pageWidthMm: _pageWidthMm,
        pageHeightMm: _pageHeightMm,
        backgroundRed: (_pageColor.r * 255).round(),
        backgroundGreen: (_pageColor.g * 255).round(),
        backgroundBlue: (_pageColor.b * 255).round(),
        template: _templates[_templateIndex],
      );
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) =>
              PdfSuccessScreen(filePath: savedPath, fileName: '$baseName.pdf'),
        ),
      );
    } on PlatformException catch (error) {
      if (mounted) {
        final message = error.code == 'FILE_EXISTS'
            ? 'A PDF with this name already exists in Downloads. Choose another name.'
            : 'Could not create the PDF. Please try again.';
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not create the PDF: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _creating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sizeLabel =
        '${_paperSize.name} ($_paperWidthLabel × $_paperHeightLabel mm)';
    return Scaffold(
      backgroundColor: AppColors.mainBackground,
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
                    _settingRow('File Name', _fileName, onTap: _editFileName),
                    _pageSizeSettingRow(sizeLabel),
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
                  onPressed: _creating ? null : _createPdf,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.selectedBlue,
                    disabledBackgroundColor: AppColors.selectedBlue.withValues(
                      alpha: .55,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _creating
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Create',
                          style: TextStyle(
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
          onPressed: () => Navigator.maybePop(context),
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
        const Text(
          'Create PDF',
          style: TextStyle(
            color: Colors.white,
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
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Flexible(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: const TextStyle(color: AppColors.mainGrey, fontSize: 13),
            ),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.chevron_right, color: AppColors.mainGrey, size: 20),
        ],
      ),
    ),
  );

  Widget _pageSizeSettingRow(String value) => InkWell(
    onTap: _choosePageSize,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      child: Row(
        children: [
          const Expanded(
            flex: 3,
            child: Text(
              'Page Size',
              style: TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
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


  Widget _pageColorRow() => Padding(
    padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Text(
          'Page Color',
          style: TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
        ),

        const Spacer(),

        Row(
          mainAxisSize: MainAxisSize.min,
          children: _pageColors.asMap().entries.map((entry) {
            final index = entry.key;
            final option = entry.value;
            final selected = option.color == _pageColor;

            return Padding(
              padding: EdgeInsets.only(
                left: index == 0 ? 0 : 18,
              ),
              child: Tooltip(
                message: option.name,
                child: InkWell(
                  onTap: () => setState(
                        () => _pageColor = option.color,
                  ),
                  borderRadius: BorderRadius.circular(7),
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: option.color,
                      borderRadius: BorderRadius.circular(7),
                      border: Border.all(
                        color: selected
                            ? AppColors.selectedBlue
                            : Colors.white24,
                        width: selected ? 2 : 1,
                      ),
                    ),
                    child: selected
                        ? Icon(
                      Icons.check,
                      size: 20,
                      color: option.color.computeLuminance() > 0.5
                          ? AppColors.mainBackground
                          : Colors.white,
                    )
                        : null,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    ),
  );

  Widget _orientationRow() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
    child: Row(
      children: [
        const Expanded(
          child: Text(
            'Orientation',
            style: TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        _orientationChoice('Portrait', Icons.crop_portrait, false),
        const SizedBox(width: 12),
        _orientationChoice('Landscape', Icons.crop_landscape, true),
      ],
    ),
  );

  Widget _orientationChoice(String label, IconData icon, bool landscape) {
    final selected = _landscape == landscape;
    return InkWell(
      onTap: () => setState(() => _landscape = landscape),
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Column(
          children: [
            Icon(
              icon,
              color: selected ? AppColors.selectedBlue : AppColors.mainGrey,
              size: 24,
            ),
            Text(
              label,
              style: TextStyle(
                color: selected ? AppColors.selectedBlue : AppColors.mainGrey,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pageCountRow() => Padding(
    padding: const EdgeInsets.fromLTRB(20, 0, 20, 15),
    child: Row(
      children: [
        const Expanded(
          child: Text(
            'Page Count',
            style: TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        IconButton(
          onPressed: _pageCount > 1 ? () => setState(() => _pageCount--) : null,
          icon: const Icon(Icons.remove_circle_outline),
          color: AppColors.selectedBlue,
          disabledColor: AppColors.mainGrey,
        ),
        Text(
          '$_pageCount',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        IconButton(
          onPressed: () => setState(() => _pageCount++),
          icon: const Icon(Icons.add_circle_outline),
          color: AppColors.selectedBlue,
        ),
      ],
    ),
  );
}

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
                        name,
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
            '${widthMm.toStringAsFixed(0)} × ${heightMm.toStringAsFixed(0)} mm',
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
    final linePaint = Paint()
      ..color = const Color(0xFFC9CDD1)
      ..strokeWidth = .8;
    if (name == 'Blank') return;
    final top = size.height * .11;
    final bottom = size.height * .9;
    final left = size.width * .12;
    final right = size.width * .9;
    for (var y = top; y < bottom; y += size.height * .075) {
      canvas.drawLine(Offset(left, y), Offset(right, y), linePaint);
    }
    if (name == 'Notes') {
      final marginPaint = Paint()
        ..color = const Color(0xFFE67C84)
        ..strokeWidth = 1;
      canvas.drawLine(
        Offset(size.width * .25, top),
        Offset(size.width * .25, bottom),
        marginPaint,
      );
    } else if (name == 'Cornell') {
      final dividerPaint = Paint()
        ..color = const Color(0xFF9CA1A6)
        ..strokeWidth = 1;
      canvas.drawLine(
        Offset(size.width * .38, top),
        Offset(size.width * .38, size.height * .72),
        dividerPaint,
      );
      canvas.drawLine(
        Offset(left, size.height * .76),
        Offset(right, size.height * .76),
        dividerPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TemplatePainter oldDelegate) =>
      name != oldDelegate.name || pageColor != oldDelegate.pageColor;
}

class _PaperSize {
  const _PaperSize(this.name, this.widthMm, this.heightMm);
  final String name;
  final double widthMm;
  final double heightMm;
}

class _PageColorOption {
  const _PageColorOption(this.name, this.color);
  final String name;
  final Color color;
}
