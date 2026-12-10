import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shipping/Features/Widgets/zbutton.dart';
import '../../l10n/app_localizations.dart';

class ZFormDialog extends StatefulWidget {
  final VoidCallback? onAction;
  final Widget? actionLabel;
  final String title;
  final Color? backgroundColor;
  final IconData? icon;
  final Widget? child;
  final bool isButtonEnabled;
  final bool isActionTrue;
  final double? width;
  final double? height;
  final Widget? expandedAction;
  final AlignmentGeometry? alignment;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Widget? expandedHeader;

  /// Extra widgets rendered in the header row, LEFT of the close icon.
  final Widget? headerLeading;

  final String? errorMessage;
  final bool isLoading;

  const ZFormDialog({
    super.key,
    required this.onAction,
    this.backgroundColor,
    this.actionLabel,
    this.child,
    this.alignment,
    this.isButtonEnabled = true,
    this.expandedAction,
    this.isActionTrue = true,
    this.errorMessage,
    this.width,
    this.height,
    this.icon,
    required this.title,
    this.margin,
    this.expandedHeader,
    this.headerLeading,
    this.padding,
    this.isLoading = false,
  });

  @override
  State<ZFormDialog> createState() => _ZFormDialogState();
}

class _ZFormDialogState extends State<ZFormDialog> {
  @override
  Widget build(BuildContext context) {
    final busy = widget.isLoading;
    final canPress = widget.isButtonEnabled && !busy;
    final hasError = widget.errorMessage != null && widget.errorMessage!.isNotEmpty;

    return StatefulBuilder(
      builder: (context, setState) {
        return Padding(
          padding: widget.padding ?? const EdgeInsets.all(5.0),
          child: AlertDialog(
            alignment: widget.alignment ?? AlignmentGeometry.center,
            contentPadding: EdgeInsets.zero,
            insetPadding: EdgeInsets.zero,
            titlePadding: EdgeInsets.zero,
            actionsPadding: EdgeInsets.zero,
            content: Shortcuts(
              shortcuts: {
                LogicalKeySet(LogicalKeyboardKey.f4): const ActivateIntent(),
              },
              child: Actions(
                actions: {
                  ActivateIntent: CallbackAction<ActivateIntent>(
                    onInvoke: (intent) {
                      if (canPress && widget.onAction != null) {
                        widget.onAction!();
                      }
                      return null;
                    },
                  ),
                },
                child: Focus(
                  autofocus: false,
                  child: Container(
                    margin: EdgeInsets.zero,
                    padding: const EdgeInsets.all(5),
                    width: widget.width ?? MediaQuery.sizeOf(context).width * .4,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Theme.of(context).colorScheme.primary,
                        width: 1,
                      ),
                      color: widget.backgroundColor ??
                          Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(6),
                      boxShadow: [
                        BoxShadow(
                          blurRadius: 5,
                          color: Theme.of(context).colorScheme.primary,
                          spreadRadius: 0,
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        buildHeader(context, canPress),
                        Flexible(
                          child: Container(
                            padding: widget.padding ??
                                const EdgeInsets.symmetric(
                                    horizontal: 5, vertical: 5),
                            child: widget.child,
                          ),
                        ),
                        if (widget.isActionTrue && !hasError)
                          buildAction(context, canPress),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget buildAction(BuildContext context, bool canPress) {
    final tr = AppLocalizations.of(context)!;
    final busy = widget.isLoading;

    return Padding(
      padding: widget.padding ??
          const EdgeInsets.symmetric(horizontal: 5, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            spacing: 8,
            children: [
              ZOutlineButton(
                label: Text(tr.cancel),
                backgroundHover: Theme.of(context).colorScheme.error,
                onPressed: busy ? null : () => Navigator.of(context).pop(),
                height: 35,
                width: 100,
              ),
              ZOutlineButton(
                disable: !canPress,
                isActive: true,
                height: 35,
                width: 100,
                label: busy
                    ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : (widget.actionLabel ?? Text(tr.save)),
                onPressed: canPress ? widget.onAction : null,
              ),
            ],
          ),
          Row(children: [widget.expandedAction ?? const Text("")]),
        ],
      ),
    );
  }

  Widget buildHeader(BuildContext context, bool canPress) {
    final scheme = Theme.of(context).colorScheme;
    final hasError =
        widget.errorMessage != null && widget.errorMessage!.isNotEmpty;

    // In error mode: swap icon + title, use error color.
    final titleText = hasError ? widget.errorMessage! : widget.title.toUpperCase();
    final titleColor = hasError ? scheme.error : scheme.secondary;
    final leadingIcon = hasError ? Icons.error_outline_rounded : widget.icon;
    final leadingIconColor = hasError ? scheme.error : scheme.secondary;

    return Container(
      margin: EdgeInsets.zero,
      padding: EdgeInsets.zero,
      height: 50,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // ── left: icon + title / error message ─────────────
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 5.0, vertical: 5),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        if (leadingIcon != null) ...[
                          Icon(leadingIcon, color: leadingIconColor, size: 22),
                          const SizedBox(width: 8),
                        ],
                        Expanded(
                          child: Text(
                            titleText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: hasError ? 14 : 16,
                              letterSpacing: 0.5,
                              color: titleColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // ── right: headerLeading (hidden on error) + close ─
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.headerLeading != null && !hasError)
                      Padding(
                        padding: const EdgeInsets.only(right: 4),
                        child: widget.headerLeading,
                      ),
                    InkWell(
                      onTap:
                      canPress ? () => Navigator.of(context).pop() : null,
                      child: Padding(
                        padding: const EdgeInsets.all(5.0),
                        child: widget.expandedHeader ??
                            const Icon(Icons.close, size: 23),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}