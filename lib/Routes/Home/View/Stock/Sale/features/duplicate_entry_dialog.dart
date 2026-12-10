import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../../Features/Other/form_dialog.dart';

class DuplicateProductDialog extends StatefulWidget {
  const DuplicateProductDialog({
    super.key,
    required this.productName,
    required this.title,
    required this.message,
    required this.cancelLabel,
    required this.confirmLabel,
    required this.productDetailsLabel,
    required this.batchLabel,
    this.batch,
  });

  final String productName;
  final int? batch;
  final String title;
  final String message;
  final String cancelLabel;
  final String confirmLabel;
  final String productDetailsLabel;
  final String batchLabel;

  /// Shows the dialog. Returns `true` if the user chose "Add Again",
  /// `false` for cancel / escape / barrier dismissal.
  static Future<bool> show(
      BuildContext context, {
        required String productName,
        required String title,
        required String message,
        required String cancelLabel,
        required String confirmLabel,
        required String productDetailsLabel,
        required String batchLabel,
        int? batch,
      }) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => DuplicateProductDialog(
        productName: productName,
        batch: batch,
        title: title,
        message: message,
        cancelLabel: cancelLabel,
        confirmLabel: confirmLabel,
        productDetailsLabel: productDetailsLabel,
        batchLabel: batchLabel,
      ),
    );
    return result ?? false;
  }

  @override
  State<DuplicateProductDialog> createState() => _DuplicateProductDialogState();
}

class _DuplicateProductDialogState extends State<DuplicateProductDialog> {
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  void _cancel() => Navigator.of(context).pop(false);
  void _confirm() => Navigator.of(context).pop(true);

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    if (event.logicalKey == LogicalKeyboardKey.escape) {
      _cancel();
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.enter) {
      _confirm();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasBatch = widget.batch != null && widget.batch! > 0;

    return Focus(
      focusNode: _focusNode,
      autofocus: true,
      onKeyEvent: _onKey,
      child: ZFormDialog(
        title: widget.title,
        icon: Icons.warning_amber_rounded,
        width: 450,
        actionLabel: Text(widget.confirmLabel),
        onAction: _confirm,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer.withValues(alpha: .4),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: theme.colorScheme.primary.withValues(alpha: .2),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.productDetailsLabel.toUpperCase(),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    widget.productName,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (hasBatch) ...[
                    const SizedBox(height: 4),
                    Text(
                      '${widget.batchLabel}: ${widget.batch}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 18,
                  color: theme.colorScheme.error,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.message,
                    style: TextStyle(
                      fontSize: 13,
                      color: theme.colorScheme.error,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}