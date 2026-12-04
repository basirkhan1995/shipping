import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shipping/Features/Date/shamsi_converter.dart';
import 'package:shipping/Features/Widgets/extensions.dart';
import 'package:shipping/Features/Widgets/no_data_widget.dart';
import 'package:shipping/Features/Widgets/shimmer.dart';
import 'package:shipping/Features/Widgets/search_field.dart';
import 'package:shipping/Features/Widgets/toast.dart';
import 'package:shipping/Features/Widgets/zbutton.dart';
import 'package:shipping/l10n/app_localizations.dart';
import 'package:shipping/Routes/Home/View/Stock/Orders/features/status_method.dart';
import '../../../../../../Features/Date/z_range_picker.dart';
import 'bloc/expense_report_bloc.dart';
import 'exp_report_model.dart';

class ExpenseReportView extends StatelessWidget {
  const ExpenseReportView({super.key});

  @override
  Widget build(BuildContext context) {
    return const _DesktopView();
  }
}

class _DesktopView extends StatefulWidget {
  const _DesktopView();

  @override
  State<_DesktopView> createState() => _DesktopViewState();
}

class _DesktopViewState extends State<_DesktopView> {
  final _searchCtrl = TextEditingController();

  late String _from;
  late String _to;
  late final String _defaultFrom;
  late final String _defaultTo;

  /// Tracks which rows were copied within the last 2 seconds, so the
  /// icon can flip to a checkmark momentarily — same as transactions.
  final Map<String, bool> _copiedRefs = {};

  @override
  void initState() {
    super.initState();

    final now = DateTime.now();
    final today = _iso(now);
    _defaultFrom = today;
    _defaultTo = today;
    _from = today;
    _to = today;

    WidgetsBinding.instance.addPostFrameCallback((_) => _reload());
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  String _iso(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
          '${d.month.toString().padLeft(2, '0')}-'
          '${d.day.toString().padLeft(2, '0')}';

  bool get _hasActiveFilters {
    if (_from != _defaultFrom) return true;
    if (_to != _defaultTo) return true;
    if (_searchCtrl.text.trim().isNotEmpty) return true;
    return false;
  }

  void _reload() {
    final bloc = context.read<ExpenseReportBloc>();
    final search = _searchCtrl.text.trim();

    if (_hasActiveFilters || search.isNotEmpty) {
      bloc.add(FilterExpenseReport(
        dateFrom: _from == _defaultFrom ? null : _from,
        dateTo: _to == _defaultTo ? null : _to,
        currency: null,
        accountNumber: null,
      ));
    } else {
      bloc.add(const FetchExpenseReport());
    }
  }

  void _clearFilters() {
    setState(() {
      _from = _defaultFrom;
      _to = _defaultTo;
      _searchCtrl.clear();
    });
    context.read<ExpenseReportBloc>().add(const ClearExpenseReportFilters());
  }

  // ── Copy reference to clipboard ───────────────────────────────
  Future<void> _copyReference(String reference) async {
    if (reference.isEmpty) return;

    await Clipboard.setData(ClipboardData(text: reference));

    if (!mounted) return;
    setState(() => _copiedRefs[reference] = true);

    ToastManager.show(
      context: context,
      title: 'Copied',
      message: reference,
      type: ToastType.success,
    );

    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() => _copiedRefs.remove(reference));
    });
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final tr = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: color.surface,
      appBar: AppBar(
        elevation: 0,
        titleSpacing: 0,
        title: Text(
          tr.expenses,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        actionsPadding: EdgeInsets.all(8),
        actions: [
          if (_hasActiveFilters)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: _PillButton(
                icon: Icons.filter_alt_off_outlined,
                label: tr.clearFilters,
                onPressed: _clearFilters,
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: _PillButton(
              icon: Icons.refresh,
              label: tr.refresh,
              tooltip: 'Refresh (Ctrl+R)',
              onPressed: () {
                context
                    .read<ExpenseReportBloc>()
                    .add(const RefreshExpenseReport());
              },
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildFilterRow(color, textTheme),
            const SizedBox(height: 10),
            _buildSummaryStrip(color, textTheme),
            const SizedBox(height: 10),
            _buildTableHeader(color, textTheme),
            const SizedBox(height: 2),
            Expanded(child: _buildBody(color)),
          ],
        ),
      ),
    );
  }

  // ── FILTERS ────────────────────────────────────────────────────────
  Widget _buildFilterRow(ColorScheme color, TextTheme textTheme) {
    final tr = AppLocalizations.of(context)!;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          flex: 6,
          child: ReusableSearchBar(
            height: 41,
            controller: _searchCtrl,
            onChanged: (_) {
              setState(() {});
              _reload();
            },
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 3,
          child: ZRangeDatePicker(
            label: tr.dateFilter,
            startValue: _from,
            endValue: _to,
            onStartDateChanged: (v) {
              setState(() => _from = v);
              _reload();
            },
            onEndDateChanged: (v) {
              setState(() => _to = v);
              _reload();
            },
            gregorianTextStyle: const TextStyle(fontSize: 12),
          ),
        ),
      ],
    );
  }

  // ── SUMMARY STRIP ─────────────────────────────────────────────────
  Widget _buildSummaryStrip(ColorScheme color, TextTheme textTheme) {
    final tr = AppLocalizations.of(context)!;
    return BlocBuilder<ExpenseReportBloc, ExpenseReportState>(
      builder: (context, state) {
        if (state is! ExpenseReportLoaded) {
          return const SizedBox.shrink();
        }
        final summary = state.expenseReport.summary.isNotEmpty
            ? state.expenseReport.summary.first
            : null;
        if (summary == null) return const SizedBox.shrink();

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: color.primaryContainer.withValues(alpha: .45),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: color.primary.withValues(alpha: .25),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    tr.totalExpense.toUpperCase(),
                    style: textTheme.labelSmall?.copyWith(
                      color: color.onPrimaryContainer,
                      fontWeight: FontWeight.w600,
                      letterSpacing: .8,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${_formatAmount(summary.totalAmount)} ${summary.currency}',
                    style: textTheme.titleLarge?.copyWith(
                      color: color.onPrimaryContainer,
                      fontWeight: FontWeight.bold,
                      letterSpacing: .3,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 24),
              _summaryStat(
                color,
                textTheme,
                icon: Icons.receipt_long_rounded,
                label: tr.transactions,
                value: '${summary.transactionCount}',
              ),
              _summaryStat(
                color,
                textTheme,
                icon: Icons.equalizer_rounded,
                label: tr.average,
                value: _formatAmount(summary.avgAmount),
              ),
              _summaryStat(
                color,
                textTheme,
                icon: Icons.arrow_downward_rounded,
                label: tr.min,
                value: _formatAmount(summary.minAmount),
              ),
              _summaryStat(
                color,
                textTheme,
                icon: Icons.arrow_upward_rounded,
                label: tr.max,
                value: _formatAmount(summary.maxAmount),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _summaryStat(
      ColorScheme color,
      TextTheme textTheme, {
        required IconData icon,
        required String label,
        required String value,
      }) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Row(
          children: [
            Icon(icon,
                size: 16,
                color: color.onPrimaryContainer.withValues(alpha: .6)),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label.toUpperCase(),
                    style: textTheme.labelSmall?.copyWith(
                      fontSize: 9,
                      letterSpacing: .6,
                      fontWeight: FontWeight.w600,
                      color: color.onPrimaryContainer.withValues(alpha: .7),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    value,
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: color.onPrimaryContainer,
                      fontSize: 13,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── TABLE HEADER ──────────────────────────────────────────────────
  Widget _buildTableHeader(ColorScheme color, TextTheme textTheme) {
    final titleStyle = textTheme.titleSmall?.copyWith(
      letterSpacing: 1,
      fontSize: 13,
      fontWeight: FontWeight.bold,
    );
    final tr = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: color.primary, width: 1.3),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 150,
            child: Text(tr.date.toUpperCase(), style: titleStyle),
          ),
          SizedBox(
            width: 200,
            child: Text(tr.reference.toUpperCase(), style: titleStyle),
          ),
          SizedBox(
            width: 150,
            child: Text(tr.type.toUpperCase(), style: titleStyle),
          ),
          SizedBox(
            width: 140,
            child: Text(tr.maker.toUpperCase(), style: titleStyle),
          ),
          Expanded(
            child: Text(tr.narration.toUpperCase(), style: titleStyle),
          ),
          SizedBox(
            width: 180,
            child: Text(
              tr.amount.toUpperCase(),
              textAlign: TextAlign.end,
              style: titleStyle,
            ),
          ),
          SizedBox(
            width: 140,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 13),
              child: Text(tr.status.toUpperCase(), style: titleStyle),
            ),
          ),
        ],
      ),
    );
  }

  // ── BODY ──────────────────────────────────────────────────────────
  Widget _buildBody(ColorScheme color) {
    return BlocBuilder<ExpenseReportBloc, ExpenseReportState>(
      builder: (context, state) {
        if (state is ExpenseReportInitial ||
            state is ExpenseReportLoading) {
          return Center(
            child: UniversalShimmer.dataList(
              itemCount: 8,
              numberOfColumns: 6,
            ),
          );
        }
        if (state is ExpenseReportError) {
          return _buildError(state.message, color);
        }
        if (state is ExpenseReportLoaded) {
          final rows = state.expenseReport.data;
          if (rows.isEmpty) {
            return _buildEmpty(color, state);
          }
          return _buildList(rows, color);
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildList(List<ExpenseRecord> rows, ColorScheme color) {
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: rows.length,
      separatorBuilder: (_, _) => Divider(
        height: 1,
        color: color.outlineVariant.withValues(alpha: .2),
      ),
      itemBuilder: (_, i) {
        final row = rows[i];
        return _ExpenseRow(
          expense: row,
          isOdd: i.isOdd,
          isCopied: _copiedRefs[row.reference] ?? false,
          onCopy: () => _copyReference(row.reference),
        );
      },
    );
  }

  Widget _buildEmpty(ColorScheme color, ExpenseReportLoaded state) {
    final tr = AppLocalizations.of(context)!;
    return Center(
      child: NoDataWidget(
        title: tr.noData,
        message: tr.noExpenses,
        enableAction: false,
      ),
    );
  }

  Widget _buildError(String message, ColorScheme color) {
    final tr = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 44, color: color.error),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: color.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            ZOutlineButton(
              label: Text(tr.tryAgain),
              icon: Icons.refresh,
              onPressed: _reload,
            ),
          ],
        ),
      ),
    );
  }

  String _formatAmount(String amount) {
    try {
      return double.parse(amount).toStringAsFixed(2);
    } catch (_) {
      return amount;
    }
  }
}

// ── ROW ─────────────────────────────────────────────────────────────
class _ExpenseRow extends StatelessWidget {
  final ExpenseRecord expense;
  final bool isOdd;
  final bool isCopied;
  final VoidCallback? onCopy;

  const _ExpenseRow({
    required this.expense,
    required this.isOdd,
    this.isCopied = false,
    this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: () => _showDetails(context, expense),
      hoverColor: color.primary.withValues(alpha: .03),
      highlightColor: color.primary.withValues(alpha: .03),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isOdd ? color.outline.withValues(alpha: .06) : null,
        ),
        child: Row(
          children: [
            // DATE
            SizedBox(
              width: 150,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    expense.transactionDate?.shamsiDateString ?? '—',
                    style: textTheme.bodySmall?.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: color.onSurfaceVariant,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    expense.transactionDate?.toFormattedDateTime() ?? '—',
                    style: textTheme.bodySmall?.copyWith(
                      fontSize: 13,
                      color: color.onSurfaceVariant,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            // REFERENCE + COPY (same as transactions)
            SizedBox(
              width: 200,
              child: Row(
                children: [
                  _CopyRefButton(
                    isCopied: isCopied,
                    onPressed: onCopy,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      expense.reference,
                      style: textTheme.bodySmall?.copyWith(
                        fontFamily: 'monospace',
                        fontWeight: FontWeight.w700,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),

            // TYPE (category)
            SizedBox(
              width: 150,
              child: Text(
                expense.expenseCategory,
                style: textTheme.bodySmall,
                overflow: TextOverflow.ellipsis,
              ),
            ),

            // MAKER
            SizedBox(
              width: 140,
              child: Text(
                expense.maker,
                style: textTheme.bodySmall,
                overflow: TextOverflow.ellipsis,
              ),
            ),

            // NARRATION
            Expanded(
              child: Text(
                expense.narration.isEmpty ? '—' : expense.narration,
                style: textTheme.bodySmall?.copyWith(
                  color: color.onSurfaceVariant,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),

            // AMOUNT + CURRENCY
            SizedBox(
              width: 180,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Flexible(
                    child: Text(
                      expense.expenseAmount.toAmount(),
                      textAlign: TextAlign.end,
                      style: textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    expense.currency,
                    style: textTheme.labelSmall?.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: color.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),

            // STATUS (reuses your StatusDotIndicator)
            SizedBox(
              width: 140,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 13),
                child: StatusDotIndicator(
                  status: expense.status,
                  showText: true,
                  size: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDetails(BuildContext context, ExpenseRecord expense) {
    final isAuthorized = expense.status == 'Authorized';
    final color = Theme.of(context).colorScheme;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: color.surface,
            borderRadius:
            const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: color.outlineVariant,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      expense.narration,
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: isAuthorized
                          ? color.primary.withValues(alpha: .12)
                          : color.tertiary.withValues(alpha: .12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      expense.status,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isAuthorized
                            ? color.primary
                            : color.tertiary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _detailRow(color, 'Amount',
                  '${expense.expenseAmount.toAmount()} ${expense.currency}'),
              _detailRow(
                  color, 'USD Equivalent', '\$${expense.usdEquivalent}'),
              _detailRow(color, 'Reference', expense.reference),
              _detailRow(color, 'Date',
                  expense.transactionDate?.toString() ?? 'N/A'),
              _detailRow(color, 'Account',
                  '${expense.accountName} (${expense.accountNumber})'),
              _detailRow(color, 'Category', expense.expenseCategory),
              _detailRow(color, 'Branch', expense.branch),
              _detailRow(color, 'Maker', expense.maker),
              SizedBox(height: MediaQuery.of(context).padding.bottom),
            ],
          ),
        );
      },
    );
  }

  Widget _detailRow(ColorScheme color, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                color: color.onSurfaceVariant,
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── COPY REFERENCE BUTTON (same as transactions) ──────────────────
class _CopyRefButton extends StatelessWidget {
  final bool isCopied;
  final VoidCallback? onPressed;

  const _CopyRefButton({required this.isCopied, this.onPressed});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;

    return Tooltip(
      message: isCopied ? 'Copied' : 'Copy reference',
      waitDuration: const Duration(milliseconds: 400),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(4),
          hoverColor: color.primary.withValues(alpha: .05),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 100),
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: isCopied
                  ? color.primary.withAlpha(25)
                  : Colors.transparent,
              border: Border.all(
                color: isCopied
                    ? color.primary
                    : color.outline.withValues(alpha: .3),
                width: 1,
              ),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: Icon(
                  isCopied ? Icons.check : Icons.content_copy,
                  key: ValueKey<bool>(isCopied),
                  size: 13,
                  color: isCopied
                      ? color.primary
                      : color.outline.withValues(alpha: .6),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── SHARED PILL BUTTON ─────────────────────────────────────────────
class _PillButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final String? tooltip;
  final VoidCallback onPressed;

  const _PillButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.tooltip,
  });

  @override
  State<_PillButton> createState() => _PillButtonState();
}

class _PillButtonState extends State<_PillButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final button = InkWell(
      onTap: widget.onPressed,
      onHover: (v) => setState(() => _hover = v),
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        height: 34,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: _hover
              ? color.primary.withValues(alpha: .08)
              : color.surfaceContainerLow,
          borderRadius: BorderRadius.circular(20),
          border:
          Border.all(color: color.outlineVariant.withValues(alpha: .3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(widget.icon, size: 16, color: color.primary),
            const SizedBox(width: 6),
            Text(
              widget.label,
              style: textTheme.labelMedium?.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color.onSurface,
              ),
            ),
          ],
        ),
      ),
    );

    if (widget.tooltip == null) return button;
    return Tooltip(message: widget.tooltip!, child: button);
  }
}