import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Shared labeled slider layout used by image text and document editor tools.
/// Keep this geometry in sync across editor controls.
class EditorValueSliderRow extends StatelessWidget {
  const EditorValueSliderRow({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.onChangeStart,
    super.key,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double>? onChanged;
  final ValueChanged<double>? onChangeStart;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(18, 0, 18, 0),
    child: Row(
      children: [
        SizedBox(
          width: 58,
          child: Text(
            label,
            style: TextStyle(color: AppTheme.textPrimaryOf(context)),
          ),
        ),
        Expanded(
          child: Slider(
            value: value.clamp(min, max).toDouble(),
            min: min,
            max: max,
            activeColor: AppColors.selectedBlue,
            onChangeStart: onChangeStart,
            onChanged: onChanged,
          ),
        ),
        SizedBox(
          width: 28,
          child: Text(
            '${value.round()}',
            textAlign: TextAlign.end,
            style: TextStyle(color: AppTheme.textMutedOf(context), fontSize: 12),
          ),
        ),
      ],
    ),
  );
}
