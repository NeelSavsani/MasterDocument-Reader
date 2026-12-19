import 'package:flutter/material.dart';
import 'package:masterdocumentreader/l10n/l10n_extension.dart';
import 'package:masterdocumentreader/theme/app_colors.dart';
import 'package:masterdocumentreader/theme/app_theme.dart';

Future<bool> showDiscardChangesDialog(BuildContext context) async {
  final discard = await showDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (dialogContext) => Dialog(
      backgroundColor: AppTheme.cardOf(dialogContext),
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                dialogContext.l10n.discardChangesTitle,
                style: TextStyle(
                  color: AppTheme.textPrimaryOf(dialogContext),
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                dialogContext.l10n.unsavedEditsMessage,
                style: TextStyle(
                  color: AppTheme.textMutedOf(dialogContext),
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 28),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(dialogContext).pop(false),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.textPrimaryOf(
                            dialogContext,
                          ),
                          side: const BorderSide(color: AppColors.mainGrey),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(dialogContext.l10n.keepEditing),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: FilledButton(
                        onPressed: () => Navigator.of(dialogContext).pop(true),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.selectedBlue,
                          foregroundColor: AppColors.textWhite,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(dialogContext.l10n.discard),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
  return discard ?? false;
}

/// Intercepts back navigation only while a tool has unsaved user changes.
class DiscardChangesGuard extends StatefulWidget {
  const DiscardChangesGuard({
    required this.hasChanges,
    required this.child,
    this.isBusy = false,
    super.key,
  });

  final bool hasChanges;
  final bool isBusy;
  final Widget child;

  @override
  State<DiscardChangesGuard> createState() => _DiscardChangesGuardState();
}

class _DiscardChangesGuardState extends State<DiscardChangesGuard> {
  bool _allowConfirmedPop = false;
  bool _showingDialog = false;

  Future<void> _handleBlockedPop() async {
    if (_showingDialog || !widget.hasChanges || widget.isBusy) return;
    _showingDialog = true;
    final discard = await showDiscardChangesDialog(context);
    _showingDialog = false;
    if (!discard || !mounted) return;

    setState(() => _allowConfirmedPop = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pop();
    });
  }

  @override
  Widget build(BuildContext context) => PopScope<Object?>(
    canPop: !widget.hasChanges || widget.isBusy || _allowConfirmedPop,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop && !_allowConfirmedPop) _handleBlockedPop();
    },
    child: widget.child,
  );
}
