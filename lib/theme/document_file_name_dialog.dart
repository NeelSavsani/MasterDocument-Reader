import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:masterdocumentreader/l10n/l10n_extension.dart';
import 'app_colors.dart';
import 'app_theme.dart';

class DocumentFileNameDialog extends StatefulWidget {
  const DocumentFileNameDialog({
    super.key,
    required this.initialName,
    required this.extension,
    required this.onCreate,
    this.onError,
  });

  final String initialName;
  final String extension;
  final Future<String> Function(String baseName) onCreate;
  final String Function(Object error)? onError;

  @override
  State<DocumentFileNameDialog> createState() => _DocumentFileNameDialogState();
}

class _DocumentFileNameDialogState extends State<DocumentFileNameDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialName,
  );
  String? _error;
  bool _creating = false;

  String _baseName(String value) {
    var name = value.trim();
    while (name.toLowerCase().endsWith(widget.extension.toLowerCase())) {
      name = name.substring(0, name.length - widget.extension.length).trim();
    }
    return name;
  }

  String? _validateName() {
    final name = _baseName(_controller.text);
    if (name.isEmpty || name == '.' || name == '..') {
      return 'Enter a file name.';
    }
    if (RegExp(r'[<>:"/\\|?*\x00-\x1F]').hasMatch(name) ||
        name.endsWith('.') ||
        name.endsWith(' ')) {
      return 'Use a valid file name without \\ / : * ? " < > | characters.';
    }
    return null;
  }

  Future<void> _create() async {
    if (_creating) return;
    final validationMessage = _validateName();
    if (validationMessage != null) {
      setState(() => _error = validationMessage);
      return;
    }
    setState(() {
      _creating = true;
      _error = null;
    });
    try {
      final result = await widget.onCreate(_baseName(_controller.text));
      if (mounted) Navigator.of(context).pop(result);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _creating = false;
        _error = widget.onError?.call(error) ?? _defaultError(error);
      });
    }
  }

  String _defaultError(Object error) {
    if (error is PlatformException && error.code == 'FILE_EXISTS') {
      return 'A file with this name already exists. Choose another name.';
    }
    if (error is FileSystemException &&
        (error.osError?.errorCode == 17 ||
            error.message.toLowerCase().contains('exists'))) {
      return 'A file with this name already exists. Choose another name.';
    }
    return 'Could not create the file. Please try again.';
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textPrimary = AppTheme.textPrimaryOf(context);
    return AlertDialog(
      backgroundColor: AppTheme.cardOf(context),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(l10n.fileName, style: TextStyle(color: textPrimary)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _controller,
            enabled: !_creating,
            autofocus: true,
            style: TextStyle(color: textPrimary),
            textInputAction: TextInputAction.done,
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
            onSubmitted: (_) => _create(),
            decoration: InputDecoration(
              hintText: l10n.enterFileName,
              hintStyle: const TextStyle(color: AppColors.mainGrey),
              filled: true,
              fillColor: AppTheme.backgroundOf(context),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.selectedBlue),
              ),
              suffixIcon: ValueListenableBuilder<TextEditingValue>(
                valueListenable: _controller,
                builder: (_, value, _) => value.text.isEmpty
                    ? const SizedBox.shrink()
                    : IconButton(
                        tooltip: l10n.clearFilename,
                        onPressed: _creating
                            ? null
                            : () {
                                _controller.clear();
                                setState(() => _error = null);
                              },
                        icon: const Icon(Icons.close, color: AppColors.mainGrey),
                      ),
              ),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(
              _error!,
              style: const TextStyle(color: AppColors.pdfHeader, fontSize: 12),
            ),
          ],
        ],
      ),
      actions: [
        OutlinedButton(
          onPressed: _creating ? null : () => Navigator.of(context).pop(),
          style: OutlinedButton.styleFrom(
            foregroundColor: textPrimary,
            side: const BorderSide(color: AppColors.mainGrey),
          ),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _creating ? null : _create,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.selectedBlue,
            foregroundColor: AppColors.textWhite,
          ),
          child: _creating
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.textWhite,
                  ),
                )
              : Text(l10n.create),
        ),
      ],
    );
  }
}
