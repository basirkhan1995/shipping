import 'package:flutter/material.dart';
import 'package:shipping/Features/Date/shamsi_converter.dart';
import 'package:shipping/Features/Date/shamsi_date_picker.dart';
import 'gregorian_date_picker.dart';

class ZDateFieldEntitled extends StatefulWidget {
  final String title;
  final String? hint;
  final String? initialGregorianDate; // yyyy-MM-dd
  final bool isRequired;
  final bool isEnabled;
  final bool readOnly;
  final String errorMessage;
  final Color? infoColor;
  final double? vertical;
  final bool? compactMode;
  final IconData? icon;
  final ValueChanged<String> onDateChanged; // emits gregorian yyyy-MM-dd
  final TextStyle? gregorianTextStyle;
  final TextStyle? shamsiTextStyle;

  const ZDateFieldEntitled({
    super.key,
    required this.title,
    required this.onDateChanged,
    this.hint,
    this.initialGregorianDate,
    this.isRequired = false,
    this.isEnabled = true,
    this.readOnly = false,
    this.errorMessage = "",
    this.infoColor,
    this.vertical,
    this.compactMode,
    this.icon,
    this.gregorianTextStyle,
    this.shamsiTextStyle,
  });

  @override
  State<ZDateFieldEntitled> createState() => _ZDateFieldEntitledState();
}

class _ZDateFieldEntitledState extends State<ZDateFieldEntitled> {
  late String _gregorianDate;

  @override
  void initState() {
    super.initState();
    _gregorianDate =
        widget.initialGregorianDate ?? DateTime.now().toFormattedDate();
  }

  @override
  void didUpdateWidget(covariant ZDateFieldEntitled oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialGregorianDate != null &&
        widget.initialGregorianDate != oldWidget.initialGregorianDate) {
      _gregorianDate = widget.initialGregorianDate!;
    }
  }

  // ================= SEPARATE PICKER METHODS =================

  void _showGregorianDatePicker() {
    if (!widget.isEnabled || widget.readOnly) return;
    showDialog(
      context: context,
      builder: (_) => GregorianDatePicker(
        onDateSelected: (DateTime value) {
          _applyGregorian(value.toFormattedDate());
        },
      ),
    );
  }

  void _showShamsiDatePicker() {
    if (!widget.isEnabled || widget.readOnly) return;
    showDialog(
      context: context,
      builder: (_) => AfghanDatePicker(
        onDateSelected: (value) {
          _applyGregorian(value.toGregorianString());
        },
      ),
    );
  }

  void _applyGregorian(String gregorian) {
    setState(() => _gregorianDate = gregorian);
    widget.onDateChanged(_gregorianDate);
  }

  // ================= BUILD =================

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2.0, vertical: 0),
      child: Column(
        children: [
          // ----- Title row (same as ZTextFieldEntitled) -----
          Row(
            children: [
              if (widget.title.isNotEmpty)
                Row(
                  children: [
                    Text(
                      widget.title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontSize: 12,
                        color: color.outline,
                      ),
                    ),
                    widget.isRequired
                        ? Text(
                      " *",
                      style: TextStyle(color: Colors.red.shade900),
                    )
                        : const SizedBox(),
                  ],
                ),
            ],
          ),

          if (widget.title.isNotEmpty) const SizedBox(height: 4),

          // ----- Field -----
          Row(
            children: [
              Flexible(child: _buildDateField(context)),
            ],
          ),

          // ----- Error / info message -----
          if (widget.errorMessage.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4.0),
              child: Row(
                children: [
                  Text(
                    widget.errorMessage,
                    style: TextStyle(
                      color: widget.infoColor ?? color.primary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            )
          else
            const SizedBox(),
        ],
      ),
    );
  }

  /// A real bordered field matching ZTextFieldEntitled's InputDecoration,
  /// showing Gregorian | Shamsi | icon in one row.
  Widget _buildDateField(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    final borderColor = widget.errorMessage.isNotEmpty
        ? color.error
        : color.secondary.withValues(alpha: .3);

    return Opacity(
      opacity: widget.isEnabled ? 1.0 : 0.5,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: 8,
          vertical: widget.vertical ?? 10.0,
        ),
        decoration: BoxDecoration(
          color: color.surfaceContainer.withValues(alpha: .3),
          borderRadius: BorderRadius.circular(3),
          border: Border.all(color: borderColor, width: 1),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Optional leading icon
            if (widget.icon != null) ...[
              Icon(widget.icon, size: 18, color: color.outline),
              const SizedBox(width: 6),
            ],

            // ---- Gregorian date (tappable) ----
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _showGregorianDatePicker,
                child: Text(
                  _gregorianDate,
                  overflow: TextOverflow.ellipsis,
                  style: widget.gregorianTextStyle ??
                       TextStyle(fontSize: 13,color: color.primary,
                        fontWeight: FontWeight.bold),
                ),
              ),
            ),

            // ---- Divider ----
            Container(
              width: 1,
              height: 18,
              margin: const EdgeInsets.symmetric(horizontal: 8),
              color: color.outline.withValues(alpha: .3),
            ),

            // ---- Shamsi date (tappable) ----
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _showShamsiDatePicker,
                child: Text(
                  _gregorianDate.shamsiDateFormatted,
                  overflow: TextOverflow.ellipsis,
                  style: widget.shamsiTextStyle ??
                      TextStyle(
                        fontSize: 14,
                        color: color.primary,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
            ),

            // ---- Calendar icon (opens Gregorian) ----
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _showGregorianDatePicker,
              child: Padding(
                padding: const EdgeInsets.only(left: 6),
                child: Icon(
                  Icons.calendar_month_rounded,
                  size: 18,
                  color: color.secondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}