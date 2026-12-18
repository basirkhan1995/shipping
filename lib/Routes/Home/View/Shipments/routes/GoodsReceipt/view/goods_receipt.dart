import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shipping/Features/Other/responsive_widget.dart';
import 'package:shipping/Features/Widgets/extensions.dart';
import 'package:shipping/Features/Widgets/no_data_widget.dart';
import 'package:shipping/Features/Widgets/search_field.dart';
import 'package:shipping/Features/Widgets/shimmer.dart';
import 'package:shipping/Features/Widgets/zbutton.dart';
import 'package:shipping/Routes/Home/View/Shipments/routes/GoodsReceipt/model/goods_rece_model.dart';
import 'package:shipping/Routes/Home/View/Shipments/routes/GoodsReceipt/view/goods_receipt_form.dart';
import 'package:shipping/l10n/app_localizations.dart';
import '../bloc/goods_receipt_bloc.dart';

class GoodsReceiptView extends StatelessWidget {
  const GoodsReceiptView({super.key});

  @override
  Widget build(BuildContext context) {
    return const ResponsiveLayout(
      mobile: _MobileView(),
      tablet: _DesktopView(),
      desktop: _DesktopView(),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Shared helpers
// ─────────────────────────────────────────────────────────────────────────────
void _openAddForm(BuildContext context) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => BlocProvider.value(
      value: context.read<GoodsReceiptBloc>(),
      child: const GoodsReceiptForm(),
    ),
  );
}

void _openEditForm(BuildContext context, int receivingNo) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => BlocProvider.value(
      value: context.read<GoodsReceiptBloc>(),
      child: GoodsReceiptForm(initialId: receivingNo),
    ),
  );
}

/// Filter one row against a free-text query.
bool _matches(GoodsReceivingModel r, String q) {
  if (q.isEmpty) return true;
  final t = q.toLowerCase();
  return r.receivingNo.toString().contains(t) ||
      r.fullName.toLowerCase().contains(t) ||
      r.customerCode.toLowerCase().contains(t) ||
      r.itrRemarks.toLowerCase().contains(t);
}

double _sumQty(List<GoodsReceivingModel> rows) =>
    rows.fold(0, (s, r) => s + (double.tryParse(r.totalQty) ?? 0));

double _sumCbm(List<GoodsReceivingModel> rows) =>
    rows.fold(0, (s, r) => s + (double.tryParse(r.totalCbm) ?? 0));

double _sumWeight(List<GoodsReceivingModel> rows) =>
    rows.fold(0, (s, r) => s + (double.tryParse(r.totalWeight) ?? 0));

// ─────────────────────────────────────────────────────────────────────────────
// MOBILE
// ─────────────────────────────────────────────────────────────────────────────
class _MobileView extends StatelessWidget {
  const _MobileView();

  @override
  Widget build(BuildContext context) {
    final tr = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: double.infinity,
            child: ZOutlineButton(
              icon: Icons.add,
              label: Text(tr.addItem),
              onPressed: () => _openAddForm(context),
            ),
          ),
          const SizedBox(height: 12),
          const Expanded(child: _MobileListBody()),
        ],
      ),
    );
  }
}

class _MobileListBody extends StatefulWidget {
  const _MobileListBody();

  @override
  State<_MobileListBody> createState() => _MobileListBodyState();
}

class _MobileListBodyState extends State<_MobileListBody> {
  List<GoodsReceivingModel>? _cache;
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _reload() =>
      context.read<GoodsReceiptBloc>().add(const LoadGoodsEvent());

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;

    return BlocConsumer<GoodsReceiptBloc, GoodsReceiptState>(
      listener: (context, state) {
        if (state is ShpGoodsReceivingLoadedState) {
          _cache = state.receiving;
        }
      },
      builder: (context, state) {
        if (state is GoodsReceiptInitial ||
            state is ShpGoodsReceivingLoadingState) {
          return Center(
            child: UniversalShimmer.dataList(
              itemCount: 6,
              numberOfColumns: 3,
            ),
          );
        }

        if (state is ShpGoodsErrorState && _cache == null) {
          return _GoodsErrorView(message: state.error, onRetry: _reload);
        }

        final source = (state is ShpGoodsReceivingLoadedState)
            ? state.receiving
            : _cache;

        if (source == null) return const SizedBox.shrink();
        if (source.isEmpty) {
          return const Center(
            child: NoDataWidget(
              title: 'No receipts',
              message: 'There are no goods receipts yet.',
              enableAction: false,
            ),
          );
        }

        final filtered =
        source.where((r) => _matches(r, _query)).toList(growable: false);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Search bar ─────────────────────────────────────
            ReusableSearchBar(
              controller: _searchCtrl,
              hintText: AppLocalizations.of(context)!.search,
              onChanged: (q) => setState(() => _query = q.trim()),
              onChangedImmediate: (q) =>
                  setState(() => _query = q.trim()),
            ),
            const SizedBox(height: 8),

            // ── List ───────────────────────────────────────────
            Expanded(
              child: filtered.isEmpty
                  ? const Center(
                child: NoDataWidget(
                  title: 'No matches',
                  message: 'No receipts match your search.',
                  enableAction: false,
                ),
              )
                  : ListView.separated(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: filtered.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  final r = filtered[i];
                  return InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => _openEditForm(context, r.receivingNo),
                    child: _ReceiptCard(receipt: r),
                  );
                },
              ),
            ),

            const SizedBox(height: 8),
            _TotalsBar(
              qty: _sumQty(filtered),
              cbm: _sumCbm(filtered),
              weight: _sumWeight(filtered),
              count: filtered.length,
              color: color,
            ),
          ],
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// DESKTOP / TABLET
// ─────────────────────────────────────────────────────────────────────────────
class _DesktopView extends StatefulWidget {
  const _DesktopView();

  @override
  State<_DesktopView> createState() => _DesktopViewState();
}

class _DesktopViewState extends State<_DesktopView> {
  List<GoodsReceivingModel>? _cache;
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<GoodsReceiptBloc>().add(const LoadGoodsEvent());
      }
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _reload() => context.read<GoodsReceiptBloc>().add(const LoadGoodsEvent());

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final color     = Theme.of(context).colorScheme;
    final tr        = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Header ─────────────────────────────────────────────
          Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr.goodsReceipt.toUpperCase(),
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                      ),
                    ),
                    Text(
                      tr.goodsReceiptHint.toUpperCase(),
                      style: textTheme.bodySmall?.copyWith(
                        color: color.outline,
                        fontSize: 11,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
              _GoodsPillButton(
                icon: Icons.refresh,
                label: tr.refresh,
                onPressed: _reload,
              ),
              const SizedBox(width: 8),
              _GoodsPillButton(
                icon: Icons.add,
                label: tr.addItem,
                status: true,
                onPressed: () => _openAddForm(context),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // ── Search bar ─────────────────────────────────────────
          ReusableSearchBar(
            height: 41,
            controller: _searchCtrl,
            hintText: tr.search,
            onChanged: (q) => setState(() => _query = q.trim()),
            onChangedImmediate: (q) => setState(() => _query = q.trim()),
          ),
          const SizedBox(height: 10),

          // ── Table header ───────────────────────────────────────
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: _buildTableHeader(color, textTheme),
          ),
          const SizedBox(height: 6),

          // ── Body (list + totals) ───────────────────────────────
          Expanded(child: _buildBody(color)),
        ],
      ),
    );
  }

  Widget _buildTableHeader(ColorScheme color, TextTheme textTheme) {
    final tr = AppLocalizations.of(context)!;
    final style = textTheme.titleSmall?.copyWith(
      letterSpacing: 0.8,
      fontSize: 12,
      fontWeight: FontWeight.bold,
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: color.primary, width: 1.3)),
      ),
      child: Row(
        children: [
          SizedBox(
              width: 100,
              child: Text(tr.receiptNo.toUpperCase(), style: style)),
          SizedBox(
              width: 200,
              child: Text(tr.customer.toUpperCase(), style: style)),
          SizedBox(
              width: 150,
              child:
              Text(tr.referralCode.toUpperCase(), style: style)),
          Expanded(child: Text(tr.remark.toUpperCase(), style: style)),
          SizedBox(
            width: 100,
            child: Text(tr.qty.toUpperCase(),
                style: style, textAlign: TextAlign.end),
          ),
          SizedBox(
            width: 120,
            child: Text(tr.cbm.toUpperCase(),
                style: style, textAlign: TextAlign.end),
          ),
          SizedBox(
            width: 130,
            child: Text(tr.weight.toUpperCase(),
                style: style, textAlign: TextAlign.end),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(ColorScheme color) {
    return BlocConsumer<GoodsReceiptBloc, GoodsReceiptState>(
      listener: (context, state) {
        if (state is ShpGoodsReceivingLoadedState) {
          _cache = state.receiving;
        }
      },
      builder: (context, state) {
        if (state is GoodsReceiptInitial ||
            state is ShpGoodsReceivingLoadingState) {
          return Center(
            child: UniversalShimmer.dataList(
              itemCount: 8,
              numberOfColumns: 7,
            ),
          );
        }

        if (state is ShpGoodsErrorState && _cache == null) {
          return _GoodsErrorView(message: state.error, onRetry: _reload);
        }

        final source = (state is ShpGoodsReceivingLoadedState)
            ? state.receiving
            : _cache;

        if (source == null) return const SizedBox.shrink();

        if (source.isEmpty) {
          return const Center(
            child: NoDataWidget(
              title: 'No receipts',
              message: 'There are no goods receipts yet.',
              enableAction: false,
            ),
          );
        }

        final filtered =
        source.where((r) => _matches(r, _query)).toList(growable: false);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: filtered.isEmpty
                  ? const Center(
                child: NoDataWidget(
                  title: 'No matches',
                  message: 'No receipts match your search.',
                  enableAction: false,
                ),
              )
                  : _buildList(filtered, color),
            ),
            const SizedBox(height: 8),
            _TotalsBar(
              qty: _sumQty(filtered),
              cbm: _sumCbm(filtered),
              weight: _sumWeight(filtered),
              count: filtered.length,
              color: color,
            ),
          ],
        );
      },
    );
  }

  Widget _buildList(List<GoodsReceivingModel> receivings, ColorScheme color) {
    final hover = color.primary.withValues(alpha: .07);
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: receivings.length,
      separatorBuilder: (_, _) => Divider(
        height: 1,
        color: color.outlineVariant.withValues(alpha: .2),
      ),
      itemBuilder: (context, index) {
        final r = receivings[index];
        return Material(
          color: index.isOdd
              ? color.outline.withValues(alpha: .045)
              : Colors.transparent,
          child: InkWell(
            hoverColor: hover,
            highlightColor: hover,
            onTap: () => _openEditForm(context, r.receivingNo),
            child: _ReceiptRow(receipt: r),
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// TOTALS BAR (shared desktop + mobile)
// ─────────────────────────────────────────────────────────────────────────────
class _TotalsBar extends StatelessWidget {
  final double qty;
  final double cbm;
  final double weight;
  final int count;
  final ColorScheme color;

  const _TotalsBar({
    required this.qty,
    required this.cbm,
    required this.weight,
    required this.count,
    required this.color,
  });

  String _fmt(double v, {int decimals = 2}) {
    // Trim trailing zeros for readability: 8.120 → 8.12, 8.000 → 8
    final s = v.toStringAsFixed(decimals);
    if (!s.contains('.')) return s;
    return s
        .replaceAll(RegExp(r'0+$'), '')
        .replaceAll(RegExp(r'\.$'), '');
  }

  @override
  Widget build(BuildContext context) {
    final tr = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color.primary.withValues(alpha: .06),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.primary.withValues(alpha: .2)),
      ),
      child: Row(
        children: [
          _cell('RECEIPTS', '$count', color),
          _divider(color),
          _cell(tr.totalQty.toUpperCase(), _fmt(qty, decimals: 0), color),
          _divider(color),
          _cell(tr.totalCbm.toUpperCase(), _fmt(cbm, decimals: 3), color,
              highlight: true),
          _divider(color),
          _cell(tr.totalWeight.toUpperCase(), '${_fmt(weight)} kg', color,
              highlight: true),
        ],
      ),
    );
  }

  Widget _cell(String label, String value, ColorScheme color,
      {bool highlight = false}) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.4,
              color: color.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: highlight ? color.primary : color.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider(ColorScheme color) {
    return Container(
      width: 1,
      height: 30,
      margin: const EdgeInsets.symmetric(horizontal: 12),
      color: color.outlineVariant.withValues(alpha: .5),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ROW
// ─────────────────────────────────────────────────────────────────────────────
class _ReceiptRow extends StatelessWidget {
  final GoodsReceivingModel receipt;
  const _ReceiptRow({required this.receipt});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    final text  = Theme.of(context).textTheme;

    Widget cell(
        String v, {
          double? width,
          TextAlign align = TextAlign.start,
          FontWeight? weight,
          Color? textColor,
        }) {
      final child = Text(
        v.isEmpty ? '—' : v,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: align,
        style: text.bodySmall?.copyWith(
          fontSize: 13,
          fontWeight: weight,
          color: textColor ?? color.onSurface,
        ),
      );
      return width == null
          ? Expanded(child: child)
          : SizedBox(width: width, child: child);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      child: Row(
        children: [
          cell('#${receipt.receivingNo}', width: 100, weight: FontWeight.w700),
          SizedBox(
            width: 200,
            child: Text(
              receipt.fullName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.bodySmall?.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: color.onSurface,
              ),
            ),
          ),
          cell(receipt.customerCode, width: 150),
          Expanded(
            child: Text(
              receipt.itrRemarks.isEmpty ? '—' : receipt.itrRemarks,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.bodySmall?.copyWith(
                fontSize: 13,
                color: color.onSurfaceVariant,
              ),
            ),
          ),
          cell(receipt.totalQty, width: 100, align: TextAlign.end, weight: FontWeight.bold),
          cell(receipt.totalCbm, width: 120, align: TextAlign.end, weight: FontWeight.w700, textColor: color.primary),
          cell('${receipt.totalWeight.toAmount(decimal: 2)} kg', width: 130, align: TextAlign.end, weight: FontWeight.w700),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// MOBILE CARD
// ─────────────────────────────────────────────────────────────────────────────
class _ReceiptCard extends StatelessWidget {
  final GoodsReceivingModel receipt;
  const _ReceiptCard({required this.receipt});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: .5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(height: 5, color: scheme.primary.withValues(alpha: .7)),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Receipt #${receipt.receivingNo}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: scheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        receipt.customerCode,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: scheme.onSecondaryContainer,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(Icons.person_outline,
                        size: 14, color: scheme.primary),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        receipt.fullName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                if (receipt.itrRemarks.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    receipt.itrRemarks,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _kv(context, 'Total Qty', receipt.totalQty),
                    ),
                    Expanded(
                      child: _kv(context, 'Total CBM', receipt.totalCbm,
                          highlight: true),
                    ),
                    Expanded(
                      child: _kv(context, 'Weight',
                          '${receipt.totalWeight} kg'),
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

  Widget _kv(BuildContext context, String k, String v,
      {bool highlight = false}) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          k,
          style: TextStyle(
            fontSize: 10,
            color: scheme.onSurfaceVariant,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          v,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 13,
            fontWeight: highlight ? FontWeight.w700 : FontWeight.w600,
            color: highlight ? scheme.primary : scheme.onSurface,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// HEADER PILL BUTTON
// ─────────────────────────────────────────────────────────────────────────────
class _GoodsPillButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool status;

  const _GoodsPillButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.status = false,
  });

  @override
  Widget build(BuildContext context) {
    return ZOutlineButton(
      icon: icon,
      isActive: status,
      onPressed: onPressed,
      label: Text(label),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ERROR VIEW
// ─────────────────────────────────────────────────────────────────────────────
class _GoodsErrorView extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  const _GoodsErrorView({required this.message, this.onRetry});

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
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              ZOutlineButton(
                label: const Text('Try again'),
                icon: Icons.refresh,
                onPressed: onRetry!,
              ),
            ],
          ],
        ),
      ),
    );
  }
}