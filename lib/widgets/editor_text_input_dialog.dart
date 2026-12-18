import 'package:flutter/material.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/theme/app_theme.dart';

/// Shared text entry surface for image and document editing workflows.
class EditorTextInputDialog extends StatefulWidget {
  const EditorTextInputDialog({super.key, required this.initial});

  final String initial;

  @override
  State<EditorTextInputDialog> createState() => _EditorTextInputDialogState();
}

class _EditorTextInputDialogState extends State<EditorTextInputDialog> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initial);
    _focusNode = FocusNode();
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: AppTheme.cardOf(context),
    title: Text(
      widget.initial.isEmpty ||
              widget.initial == 'Tap to enter' ||
              widget.initial == 'Tap to edit'
          ? 'Add text'
          : 'Edit text',
      style: TextStyle(color: AppTheme.textPrimaryOf(context)),
    ),
    content: TextField(
      controller: _controller,
      autofocus: true,
      focusNode: _focusNode,
      maxLines: 4,
      minLines: 1,
      keyboardType: TextInputType.multiline,
      textInputAction: TextInputAction.newline,
      style: TextStyle(color: AppTheme.textPrimaryOf(context)),
      decoration: InputDecoration(
        hintText: 'Enter text',
        hintStyle: TextStyle(color: AppColors.mainGrey),
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: AppColors.mainGrey),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: AppColors.selectedBlue),
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () {
          final text = _controller.text.trim();
          if (text.isNotEmpty) Navigator.of(context).pop(text);
        },
        child: const Text('Apply'),
      ),
    ],
  );
}
