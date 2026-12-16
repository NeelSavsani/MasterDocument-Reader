import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:masterdocumentreader/models/pdf_editable_text_block.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';

/// Dark-themed bottom sheet Format Controller for editing text formatting.
class PdfTextFormatSheet extends StatelessWidget {
  const PdfTextFormatSheet({
    super.key,
    required this.selectedBlockListenable,
    required this.onUpdateBlock,
    required this.onBeginContinuousEdit,
    required this.onPickCustomColor,
    this.onKeyboardTap,
  });

  final ValueListenable<PdfEditableTextBlock?> selectedBlockListenable;
  final void Function(
    PdfEditableTextBlock Function(PdfEditableTextBlock current) updater, {
    bool recordUndo,
  })
  onUpdateBlock;
  final VoidCallback onBeginContinuousEdit;
  final Future<Color?> Function(Color initialColor) onPickCustomColor;
  final VoidCallback? onKeyboardTap;

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.62;
    return ValueListenableBuilder<PdfEditableTextBlock?>(
      valueListenable: selectedBlockListenable,
      builder: (context, block, _) {
        if (block == null) return const SizedBox.shrink();
        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: SafeArea(
            top: false,
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(context),
                    const SizedBox(height: 12),
                    _buildColorPalette(context, block),
                    const SizedBox(height: 14),
                    _buildFontSizeSlider(block),
                    const SizedBox(height: 12),
                    _buildFontFamilyDropdown(block),
                    const SizedBox(height: 14),
                    _buildStyleButtons(block),
                    const SizedBox(height: 12),
                    _buildAlignmentButtons(block),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) => Row(
    children: [
      IconButton(
        tooltip: 'Edit text',
        onPressed: onKeyboardTap == null
            ? null
            : () {
                Navigator.of(context).pop();
                onKeyboardTap!();
              },
        icon: const Icon(Icons.keyboard_outlined, color: Colors.white),
      ),
      const SizedBox(width: 4),
      const Expanded(
        child: Text(
          'Format',
          style: TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      IconButton(
        tooltip: 'Close format panel',
        onPressed: () => Navigator.of(context).pop(),
        icon: const Icon(Icons.close, color: Colors.white),
      ),
    ],
  );

  Widget _buildColorPalette(
    BuildContext context,
    PdfEditableTextBlock block,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        'Color',
        style: TextStyle(
          color: Colors.white70,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
      const SizedBox(height: 8),
      SizedBox(
        height: 40,
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: [
            for (final swatch in PdfTextEditPalette.swatches)
              GestureDetector(
                onTap: () =>
                    onUpdateBlock((b) => b.copyWith(color: swatch)),
                child: Container(
                  width: 30,
                  height: 30,
                  margin: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: swatch,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: block.color.toARGB32() == swatch.toARGB32()
                          ? AppColors.selectedBlue
                          : Colors.white38,
                      width: block.color.toARGB32() == swatch.toARGB32()
                          ? 2.8
                          : 1.4,
                    ),
                  ),
                ),
              ),
            IconButton(
              tooltip: 'Custom color',
              onPressed: () async {
                final picked = await onPickCustomColor(block.color);
                if (picked != null) {
                  onUpdateBlock((b) => b.copyWith(color: picked));
                }
              },
              icon: Icon(Icons.colorize, color: block.color, size: 22),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _buildFontSizeSlider(PdfEditableTextBlock block) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Font size',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            '${block.fontSize.toStringAsFixed(0)} pt',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
      Slider(
        value: block.fontSize.clamp(6.0, 96.0),
        min: 6,
        max: 96,
        activeColor: AppColors.selectedBlue,
        inactiveColor: Colors.white24,
        onChangeStart: (_) => onBeginContinuousEdit(),
        onChanged: (value) => onUpdateBlock(
          (b) => b.copyWith(fontSize: double.parse(value.toStringAsFixed(1))),
          recordUndo: false,
        ),
      ),
    ],
  );

  Widget _buildFontFamilyDropdown(PdfEditableTextBlock block) {
    final activeFamily = PdfEditableFonts.all.contains(block.fontFamily)
        ? block.fontFamily
        : PdfEditableFonts.roboto;
    return Row(
      children: [
        const Text(
          'Font',
          style: TextStyle(
            color: Colors.white70,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: AppColors.mainBackground,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white12),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: activeFamily,
                isExpanded: true,
                dropdownColor: AppColors.cardBackground,
                style: const TextStyle(color: Colors.white, fontSize: 14),
                items: [
                  for (final family in PdfEditableFonts.all)
                    DropdownMenuItem<String>(
                      value: family,
                      child: Text(
                        PdfEditableFonts.displayName(family),
                        style: TextStyle(fontFamily: family),
                      ),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    onUpdateBlock((b) => b.copyWith(fontFamily: value));
                  }
                },
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStyleButtons(PdfEditableTextBlock block) => Row(
    children: [
      Expanded(
        child: _FormatToggleTile(
          icon: Icons.format_bold,
          tooltip: 'Bold',
          active: block.bold,
          onTap: () => onUpdateBlock((b) => b.copyWith(bold: !b.bold)),
        ),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: _FormatToggleTile(
          icon: Icons.format_italic,
          tooltip: 'Italic',
          active: block.italic,
          onTap: () => onUpdateBlock((b) => b.copyWith(italic: !b.italic)),
        ),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: _FormatToggleTile(
          icon: Icons.format_underline,
          tooltip: 'Underline',
          active: block.underline,
          onTap: () =>
              onUpdateBlock((b) => b.copyWith(underline: !b.underline)),
        ),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: _FormatToggleTile(
          icon: Icons.format_strikethrough,
          tooltip: 'Strikethrough',
          active: block.strikethrough,
          onTap: () =>
              onUpdateBlock((b) => b.copyWith(strikethrough: !b.strikethrough)),
        ),
      ),
    ],
  );

  Widget _buildAlignmentButtons(PdfEditableTextBlock block) => Row(
    children: [
      Expanded(
        child: _FormatToggleTile(
          icon: Icons.format_align_left,
          tooltip: 'Align left',
          active: block.alignment == TextAlign.left,
          onTap: () =>
              onUpdateBlock((b) => b.copyWith(alignment: TextAlign.left)),
        ),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: _FormatToggleTile(
          icon: Icons.format_align_center,
          tooltip: 'Align center',
          active: block.alignment == TextAlign.center,
          onTap: () =>
              onUpdateBlock((b) => b.copyWith(alignment: TextAlign.center)),
        ),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: _FormatToggleTile(
          icon: Icons.format_align_right,
          tooltip: 'Align right',
          active: block.alignment == TextAlign.right,
          onTap: () =>
              onUpdateBlock((b) => b.copyWith(alignment: TextAlign.right)),
        ),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: _FormatToggleTile(
          icon: Icons.format_align_justify,
          tooltip: 'Justify',
          active: block.alignment == TextAlign.justify,
          onTap: () =>
              onUpdateBlock((b) => b.copyWith(alignment: TextAlign.justify)),
        ),
      ),
    ],
  );
}

class _FormatToggleTile extends StatelessWidget {
  const _FormatToggleTile({
    required this.icon,
    required this.tooltip,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 42,
        decoration: BoxDecoration(
          color: active
              ? AppColors.selectedBlue.withValues(alpha: 0.22)
              : AppColors.mainBackground,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: active ? AppColors.selectedBlue : Colors.white12,
          ),
        ),
        child: Icon(
          icon,
          size: 20,
          color: active ? AppColors.selectedBlue : Colors.white,
        ),
      ),
    ),
  );
}
