import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shipping/Features/Widgets/toast.dart';
import 'package:shipping/Features/Widgets/utils.dart';
import 'package:shipping/l10n/app_localizations.dart';
import '../../../../../Features/PrintSettings/print_preview.dart';
import '../../../../../Features/PrintSettings/report_model.dart';
import '../../../../../Features/Widgets/extensions.dart';
import '../../../../../Features/Widgets/search_field.dart';
import '../../Finance/View/Currencies/features/currency_drop.dart';
import '../../Finance/View/Currencies/model/ccy_model.dart';
import 'PDF/ap_ar_pdf.dart';
import 'bloc/ar_ap_report_bloc.dart';
import 'bloc/ar_ap_report_event.dart';
import 'bloc/ar_ap_report_state.dart';
import 'model/ar_ap_model.dart';

class ArApReportPage extends StatelessWidget {
  /// ''  = All (receivables + payables)
  /// 'ar' = Receivables only
  /// 'ap' = Payables only
  final String initialType;

  const ArApReportPage({super.key, this.initialType = ''});

  @override
  Widget build(BuildContext context) {
    return _ArApReportView(initialType: initialType);
  }
}

class _ArApReportView extends StatefulWidget {
  final String initialType;

  const _ArApReportView({required this.initialType});

  @override
  State<_ArApReportView> createState() => _ArApReportViewState();
}

class _ArApReportViewState extends State<_ArApReportView> {
  final _nameCtrl = TextEditingController();
  String _ccy = '';

  @override
  void initState() {
    super.initState();

    if (widget.initialType.isNotEmpty) {
      context.read<ArApReportBloc>().add(
        FilterArApReport(type: widget.initialType),
      );
    } else {
      context.read<ArApReportBloc>().add(const LoadArApReport());
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  bool get _hasActiveFilters {
    if (_nameCtrl.text.trim().isNotEmpty) return true;
    if (_ccy.isNotEmpty) return true;
    return false;
  }

  void _reload() {
    context.read<ArApReportBloc>().add(const LoadArApReport());
  }

  void _clearFilters() {
    setState(() {
      _nameCtrl.clear();
      _ccy = '';
    });
    context.read<ArApReportBloc>().add(
      FilterArApReport(
        name: '',
        ccy: '',
        type: widget.initialType,
        includeZero: true,
      ),
    );
  }

  void onPDF() {
    final locale = AppLocalizations.of(context)!;
    final state = context.read<ArApReportBloc>().state;

    ArApReportModel? report;
    if (state is ArApReportLoaded) {
      report = state.data;
    }

    if (report == null ||
        (report.receivables.isEmpty && report.payables.isEmpty)) {
      ToastManager.show(
        context: context,
        message: locale.noDataFound,
        type: ToastType.error,
      );
      return;
    }

    // Effective type — page's locked type wins, else whatever the bloc holds.
    final t = widget.initialType.isNotEmpty
        ? widget.initialType
        : (state is ArApReportLoaded ? state.filters.type : '');

    final company = ReportModel();

    showDialog(
      context: context,
      builder: (_) => PrintPreviewDialog<ArApReportModel>(
        data: report!,
        company: company,

        // ── Live preview ────────────────────────────────────────
        buildPreview: ({
          required data,
          required language,
          required orientation,
          required pageFormat,
        }) {
          // '' → combined (both sections); 'ar' → receivables; 'ap' → payables
          if (t == 'ar') {
            return ArApPdfServices().generateArReport(
              report: company,
              data: data,
              language: language,
              orientation: orientation,
              pageFormat: pageFormat,
            );
          }
          if (t == 'ap') {
            return ArApPdfServices().generateApReport(
              report: company,
              data: data,
              language: language,
              orientation: orientation,
              pageFormat: pageFormat,
            );
          }
          return ArApPdfServices().generateCombinedReport(
            report: company,
            data: data,
            language: language,
            orientation: orientation,
            pageFormat: pageFormat,
          );
        },

        // ── Print ───────────────────────────────────────────────
        onPrint: ({
          required data,
          required language,
          required orientation,
          required pageFormat,
          required selectedPrinter,
          required copies,
          required pages,
        }) {
          return ArApPdfServices().printDocument(
            company: company,
            data: data,
            language: language,
            orientation: orientation,
            pageFormat: pageFormat,
            selectedPrinter: selectedPrinter,
            copies: copies,
            pages: pages,
            type: t,               // ⬅️ pass the effective type, not isAR
          );
        },

        // ── Save ────────────────────────────────────────────────
        onSave: ({
          required data,
          required language,
          required orientation,
          required pageFormat,
        }) {
          return ArApPdfServices().createDocument(
            company: company,
            data: data,
            language: language,
            orientation: orientation,
            pageFormat: pageFormat,
            type: t,                 // ⬅️ pass the effective type, not isAR
          );
        },
      ),
    );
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
          widget.initialType == 'ar'
              ? tr.receivables.toUpperCase()
              : widget.initialType == 'ap'
              ? tr.payables.toUpperCase()
              : 'Receivables & Payables',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        actionsPadding: const EdgeInsets.all(8),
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
              onPressed: _reload,
            ),
          ),
          IconButton(
            tooltip: 'Export to Excel',
            icon: const Icon(Icons.grid_on_outlined),
            onPressed: () {},
          ),
          IconButton(
            tooltip: 'Export to PDF',
            icon: const Icon(Icons.picture_as_pdf_outlined),
            onPressed: () => onPDF()
          ),
        ],
      ),
      body: BlocConsumer<ArApReportBloc, ArApReportState>(
        listener: (context, state) {
          if (state is ArApReportError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        builder: (context, state) {
          final filters = switch (state) {
            ArApReportLoaded s => s.filters,
            ArApReportLoading s => s.filters,
            ArApReportError s => s.filters,
            _ => ArApFilters(
              name: '',
              ccy: '',
              type: widget.initialType,
              includeZero: true,
            ),
          };

          final lockedType = widget.initialType;

          return Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildFilterRow(filters, lockedType, color, textTheme),
                const SizedBox(height: 10),
                _buildSummaryStrip(state, color, textTheme),
                const SizedBox(height: 10),
                _buildTableHeader(color, textTheme),
                const SizedBox(height: 2),
                Expanded(child: _buildBody(state, lockedType, color)),
              ],
            ),
          );
        },
      ),
    );
  }

  // ── FILTERS ────────────────────────────────────────────────────────
  Widget _buildFilterRow(
      ArApFilters filters,
      String lockedType,
      ColorScheme color,
      TextTheme textTheme,
      ) {
    final tr = AppLocalizations.of(context)!;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          flex: 6,
          child: ReusableSearchBar(
            height: 41,
            controller: _nameCtrl,
            hintText: tr.searchAccounts,
            onChanged: (v) {
              setState(() {});
              context.read<ArApReportBloc>().add(
                FilterArApReport(
                  name: v,
                  ccy: filters.ccy,
                  type: lockedType,
                  includeZero: filters.includeZero,
                ),
              );
            },
            onSubmitted: (v) {
              context.read<ArApReportBloc>().add(
                FilterArApReport(
                  name: v,
                  ccy: filters.ccy,
                  type: lockedType,
                  includeZero: filters.includeZero,
                ),
              );
            },
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 3,
          child: SizedBox(
            height: 41,
            child: CurrencyDropdown(
              allowAll: true,
              height: 41,
              initiallySelectedSingle: filters.ccy.isEmpty
                  ? null
                  : CurrenciesModel(ccyCode: filters.ccy),
              onSingleChanged: (ccy) {
                setState(() => _ccy = ccy?.ccyCode ?? '');
                context.read<ArApReportBloc>().add(
                  FilterArApReport(
                    name: filters.name,
                    ccy: ccy?.ccyCode ?? '',
                    type: lockedType,
                    includeZero: filters.includeZero,
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  // ── SUMMARY STRIP (per-currency totals, per side) ─────────────────
  Widget _buildSummaryStrip(
      ArApReportState state,
      ColorScheme color,
      TextTheme textTheme,
      ) {
    if (state is! ArApReportLoaded) return const SizedBox.shrink();

    final t = widget.initialType.isNotEmpty
        ? widget.initialType
        : state.filters.type;
    final showAr = t == '' || t == 'ar';
    final showAp = t == '' || t == 'ap';

    final arTotals = state.totals.receivables;
    final apTotals = state.totals.payables;

    final arCount = state.receivables.length;
    final apCount = state.payables.length;

    final hasAny =
        (showAr && arTotals.isNotEmpty) || (showAp && apTotals.isNotEmpty);
    if (!hasAny) return const SizedBox.shrink();
    final tr = AppLocalizations.of(context)!;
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showAr)
            Expanded(
              child: _summarySide(
                color,
                textTheme,
                icon: Icons.arrow_downward_rounded,
                title: tr.totalReceivables.toUpperCase(),
                count: arCount,
                totals: arTotals,
              ),
            ),
          if (showAr && showAp)
            Container(
              width: 1,
              margin: const EdgeInsets.symmetric(horizontal: 16),
              color: color.primary.withValues(alpha: .2),
            ),
          if (showAp)
            Expanded(
              child: _summarySide(
                color,
                textTheme,
                icon: Icons.arrow_upward_rounded,
                title: tr.totalPayables.toUpperCase(),
                count: apCount,
                totals: apTotals,
              ),
            ),
        ],
      ),
    );
  }

  Widget _summarySide(
      ColorScheme color,
      TextTheme textTheme, {
        required IconData icon,
        required String title,
        required int count,
        required Map<String, double> totals,
      }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Title row: icon + label + account count
        Row(
          children: [
            Icon(icon,
                size: 16,
                color: color.onPrimaryContainer.withValues(alpha: .7)),
            const SizedBox(width: 6),
            Text(
              title.toUpperCase(),
              style: textTheme.labelSmall?.copyWith(
                fontSize: 10,
                letterSpacing: .6,
                fontWeight: FontWeight.w700,
                color: color.onPrimaryContainer.withValues(alpha: .8),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              '($count)',
              style: textTheme.labelSmall?.copyWith(
                fontSize: 10,
                color: color.onPrimaryContainer.withValues(alpha: .6),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        // Per-currency totals
        if (totals.isEmpty)
          Text(
            'No balances',
            style: textTheme.bodySmall?.copyWith(
              fontSize: 12,
              color: color.onPrimaryContainer.withValues(alpha: .6),
            ),
          )
        else
          Wrap(
            spacing: 16,
            runSpacing: 6,
            children: totals.entries.map((e) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    e.key,
                    style: textTheme.labelSmall?.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color:
                      color.onPrimaryContainer.withValues(alpha: .7),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    e.value.toStringAsFixed(2),
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: color.onPrimaryContainer,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
      ],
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
            width: 260,
            child: Text(tr.accountName.toUpperCase(), style: titleStyle),
          ),
          SizedBox(
            width: 180,
            child: Text(tr.accountNumber.toUpperCase(), style: titleStyle),
          ),
          SizedBox(
            width: 180,
            child: Text(tr.accountOwner.toUpperCase(), style: titleStyle),
          ),
          SizedBox(
            width: 100,
            child: Text(tr.currency.toUpperCase(), style: titleStyle),
          ),
          Expanded(
            child: Text(
              tr.balance.toUpperCase(),
              textAlign: TextAlign.end,
              style: titleStyle,
            ),
          ),
        ],
      ),
    );
  }

  // ── BODY ──────────────────────────────────────────────────────────
  Widget _buildBody(
      ArApReportState state,
      String lockedType,
      ColorScheme color,
      ) {
    return switch (state) {
      ArApReportInitial() || ArApReportLoading() =>
      const Center(child: CircularProgressIndicator()),
      ArApReportError s => _ErrorView(
        message: s.message,
        onRetry: () => context.read<ArApReportBloc>().add(const LoadArApReport()),
      ),
      ArApReportLoaded s => _LoadedView(
        state: s,
        lockedType: lockedType,
      ),
      _ => const SizedBox.shrink(),
    };
  }
}

// ═════════════════════════════════════════════════════════════════
// Loaded content
// ═════════════════════════════════════════════════════════════════
class _LoadedView extends StatelessWidget {
  final ArApReportLoaded state;
  final String lockedType;

  const _LoadedView({required this.state, required this.lockedType});

  @override
  Widget build(BuildContext context) {
    final t = lockedType.isNotEmpty ? lockedType : state.filters.type;
    final showAr = t == '' || t == 'ar';
    final showAp = t == '' || t == 'ap';

    final children = <Widget>[];

    if (showAr) {
      children.add(Expanded(
        child: _AccountColumn(

          rows: state.receivables,
        ),
      ));
    }

    if (showAp) {
      if (children.isNotEmpty) children.add(const SizedBox(width: 12));
      children.add(Expanded(
        child: _AccountColumn(
          rows: state.payables,
        ),
      ));
    }

    if (children.isEmpty) {
      return const Center(child: Text('Nothing to show for this filter.'));
    }

    return Row(children: children);
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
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
            _PillButton(
              icon: Icons.refresh,
              label: 'Retry',
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════
// One column of accounts (reused for AR and AP) — bottom totals removed
// ═════════════════════════════════════════════════════════════════
class _AccountColumn extends StatelessWidget {
  final List<ArApAccount> rows;

  const _AccountColumn({
    required this.rows,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [

        // ── Rows ────────────────────────────────────────────
        Expanded(
          child: rows.isEmpty
              ? const Center(child: Text('No accounts'))
              : ListView.separated(
            itemCount: rows.length,
            separatorBuilder: (_, _) => Divider(
              height: 1,
              color: scheme.outlineVariant.withValues(alpha: .2),
            ),
            itemBuilder: (_, i) => _AccountRow(
              account: rows[i],
              isOdd: i.isOdd,
            ),
          ),
        ),
      ],
    );
  }
}

class _AccountRow extends StatelessWidget {
  final ArApAccount account;
  final bool isOdd;

  const _AccountRow({required this.account, required this.isOdd});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: () {},
      hoverColor: scheme.primary.withValues(alpha: .03),
      highlightColor: scheme.primary.withValues(alpha: .03),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: isOdd ? scheme.outline.withValues(alpha: .06) : null,
        ),
        child: Row(
          children: [
            // Account full name
            SizedBox(
              width: 260,
              child: Text(
                account.fullName,
                style: textTheme.bodySmall?.copyWith(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            // Account number
            SizedBox(
              width: 180,
              child: Text(
                account.accNumber.toString(),
                style: textTheme.bodySmall?.copyWith(
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            // Account name
            SizedBox(
              width: 180,
              child: Text(
                account.accName,
                style: textTheme.bodySmall,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            // Currency
            SizedBox(
              width: 100,
              child: Text(
                account.accCurrency,
                style: textTheme.labelSmall?.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurfaceVariant,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            // Balance
            Expanded(
              child: Text(
                "${account.absBalance.toAmount()} ${Utils.ccy(type: account.accCurrency, locale: AppLocalizations.of(context)!)}",
                textAlign: TextAlign.end,
                style: textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 13.5,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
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