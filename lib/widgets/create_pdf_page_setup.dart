import 'package:flutter/material.dart';
import 'package:masterdocumentreader/l10n/l10n_extension.dart';
import 'package:masterdocumentreader/models/create_pdf_configuration.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/theme/app_theme.dart';

/// Shared single-selection Page Color row used by Create PDF setup and Add Page.
class CreatePdfPageColorRow extends StatelessWidget {
  const CreatePdfPageColorRow({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
    this.padding = const EdgeInsets.fromLTRB(20, 12, 20, 14),
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final safeIndex = selectedIndex.clamp(
      0,
      CreatePdfPageDefaults.pageColors.length - 1,
    );
    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            context.l10n.pageColor,
            style: TextStyle(
              color: AppTheme.textPrimaryOf(context),
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: CreatePdfPageDefaults.pageColors
                      .asMap()
                      .entries
                      .map((entry) {
                        final index = entry.key;
                        final option = entry.value;
                        final selected = index == safeIndex;
                        return Padding(
                          padding: EdgeInsets.only(left: index == 0 ? 0 : 18),
                          child: Tooltip(
                            message: option.name,
                            child: InkWell(
                              onTap: () => onSelected(index),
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
                                        : AppTheme.outlineOf(context),
                                    width: selected ? 2 : 1,
                                  ),
                                ),
                                child: selected
                                    ? Icon(
                                        Icons.check,
                                        size: 20,
                                        color:
                                            option.color.computeLuminance() >
                                                0.5
                                            ? AppColors.mainBackground
                                            : Colors.white,
                                      )
                                    : null,
                              ),
                            ),
                          ),
                        );
                      })
                      .toList(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Shared Portrait/Landscape selector row used by Create PDF setup and Add Page.
class CreatePdfOrientationRow extends StatelessWidget {
  const CreatePdfOrientationRow({
    super.key,
    required this.landscape,
    required this.onChanged,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
  });

  final bool landscape;
  final ValueChanged<bool> onChanged;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Padding(
    padding: padding,
    child: Row(
      children: [
        Expanded(
          child: Text(
            context.l10n.orientation,
            style: TextStyle(
              color: AppTheme.textPrimaryOf(context),
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        _orientationChoice(
          label: context.l10n.portrait,
          icon: Icons.crop_portrait,
          selected: !landscape,
          onTap: () => onChanged(false),
        ),
        const SizedBox(width: 12),
        _orientationChoice(
          label: context.l10n.landscape,
          icon: Icons.crop_landscape,
          selected: landscape,
          onTap: () => onChanged(true),
        ),
      ],
    ),
  );

  Widget _orientationChoice({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) => InkWell(
    onTap: onTap,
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

/// Shared paper size grid selector matching Create PDF's Page size sheet.
class CreatePdfPageSizeGrid extends StatelessWidget {
  const CreatePdfPageSizeGrid({
    super.key,
    required this.selectedSize,
    required this.onSelected,
    this.pageColor = Colors.white,
  });

  final CreatePdfPaperSize selectedSize;
  final ValueChanged<CreatePdfPaperSize> onSelected;
  final Color pageColor;

  @override
  Widget build(BuildContext context) => GridView.builder(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    itemCount: CreatePdfPageDefaults.paperSizes.length,
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 4,
      mainAxisExtent: 150,
      crossAxisSpacing: 8,
      mainAxisSpacing: 8,
    ),
    itemBuilder: (context, index) {
      final size = CreatePdfPageDefaults.paperSizes[index];
      final active = selectedSize == size;
      final ratio = size.widthMm / size.heightMm;
      return Column(
        children: [
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => onSelected(size),
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: active
                      ? AppColors.selectedBlue.withValues(alpha: .10)
                      : AppTheme.cardOf(context),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: active
                        ? AppColors.selectedBlue
                        : AppTheme.borderOf(context),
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
                        color: pageColor,
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              size.name,
                              style: TextStyle(
                                color: pageColor.computeLuminance() > .45
                                    ? AppColors.mainBackground
                                    : Colors.white,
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
                style: const TextStyle(color: AppColors.mainGrey, fontSize: 10),
              ),
            ),
          ),
        ],
      );
    },
  );
}

/// Opens the existing Page Size selector bottom sheet used by Create PDF.
Future<CreatePdfPaperSize?> showCreatePdfPageSizeSheet(
  BuildContext context, {
  required CreatePdfPaperSize initialSize,
}) {
  var selected = initialSize;
  return showModalBottomSheet<CreatePdfPaperSize>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => StatefulBuilder(
      builder: (context, setSheetState) => _PageSetupBottomSheetShell(
        title: context.l10n.pageSize,
        confirmLabel: context.l10n.apply,
        onConfirm: () => Navigator.pop(sheetContext, selected),
        child: CreatePdfPageSizeGrid(
          selectedSize: selected,
          onSelected: (size) => setSheetState(() => selected = size),
        ),
      ),
    ),
  );
}

/// Opens the Add Page sheet reusing Create PDF's Page Size, Color, and Orientation controls.
Future<CreatePdfPageSpec?> showCreatePdfAddPageSheet(
  BuildContext context, {
  required CreatePdfPageSpec initialSpec,
}) {
  var selectedSize = CreatePdfPageDefaults.paperSizeByNameOrDimensions(
    initialSpec.paperSize,
    initialSpec.pageWidthMm,
    initialSpec.pageHeightMm,
  );
  var selectedColorIndex = CreatePdfPageDefaults.colorIndexFor(
    initialSpec.pageColor,
  );
  var landscape = initialSpec.orientation == CreatePdfOrientation.landscape;

  return showModalBottomSheet<CreatePdfPageSpec>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => StatefulBuilder(
      builder: (context, setSheetState) {
        final selectedColor =
            CreatePdfPageDefaults.pageColors[selectedColorIndex].color;
        return _PageSetupBottomSheetShell(
          title: context.l10n.pageSize,
          confirmLabel: context.l10n.addPage,
          onConfirm: () => Navigator.pop(
            sheetContext,
            CreatePdfPageSpec.fromSelection(
              template: initialSpec.template,
              size: selectedSize,
              pageColor: selectedColor,
              orientation: landscape
                  ? CreatePdfOrientation.landscape
                  : CreatePdfOrientation.portrait,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CreatePdfPageSizeGrid(
                selectedSize: selectedSize,
                pageColor: selectedColor,
                onSelected: (size) => setSheetState(() => selectedSize = size),
              ),
              const SizedBox(height: 8),
              CreatePdfPageColorRow(
                padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 10),
                selectedIndex: selectedColorIndex,
                onSelected: (index) =>
                    setSheetState(() => selectedColorIndex = index),
              ),
              CreatePdfOrientationRow(
                padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
                landscape: landscape,
                onChanged: (value) => setSheetState(() => landscape = value),
              ),
            ],
          ),
        );
      },
    ),
  );
}

class _PageSetupBottomSheetShell extends StatelessWidget {
  const _PageSetupBottomSheetShell({
    required this.title,
    required this.confirmLabel,
    required this.onConfirm,
    required this.child,
  });

  final String title;
  final String confirmLabel;
  final VoidCallback onConfirm;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.fromLTRB(
      18,
      16,
      18,
      20 + MediaQuery.paddingOf(context).bottom,
    ),
    decoration: BoxDecoration(
      color: AppTheme.backgroundOf(context),
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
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
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        color: AppTheme.textPrimaryOf(context),
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.close, color: AppTheme.textMutedOf(context)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              child,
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
                  onPressed: onConfirm,
                  child: Text(
                    confirmLabel,
                    style: const TextStyle(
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
  );
}
