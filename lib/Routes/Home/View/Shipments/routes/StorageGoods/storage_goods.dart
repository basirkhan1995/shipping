import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shipping/Features/Widgets/extensions.dart';
import 'package:shipping/Features/Widgets/no_data_widget.dart';
import 'package:shipping/Features/Widgets/shimmer.dart';
import 'package:shipping/Features/Widgets/search_field.dart';
import 'package:shipping/Features/Widgets/zbutton.dart';
import 'package:shipping/l10n/app_localizations.dart';
import '../GoodsReceipt/bloc/goods_receipt_bloc.dart';
import '../GoodsReceipt/view/goods_receipt_form.dart';
import 'model/storage_items_model.dart';
import 'bloc/storage_items_bloc.dart';
import 'bloc/storage_items_event.dart';
import 'bloc/storage_items_state.dart';

class StorageItemsView extends StatelessWidget {
  const StorageItemsView({super.key});

  @override
  Widget build(BuildContext context) => const _DesktopView();
}

class _DesktopView extends StatefulWidget {
  const _DesktopView();

  @override
  State<_DesktopView> createState() => _DesktopViewState();
}

class _W {
  static const receipt = 75.0;
  static const referral = 150.0;
  static const customer = 180.0;
  static const storage = 110.0;
  static const qty = 60.0;
  static const unit = 60.0;
  static const totalWeight = 120.0;
  static const totalCbm = 120.0;
}

class _DesktopViewState extends State<_DesktopView> {
  final _searchCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  late String _from;
  late String _to;
  late final String _defaultFrom;
  late final String _defaultTo;

  int _highlightedIndex = 0;

  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final today = _iso(now);
    _defaultFrom = today;
    _defaultTo = today;
    _from = today;
    _to = today;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<StorageItemsBloc>().add(const FetchStorageItemsEvent());
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    _scrollCtrl.dispose();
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

  void _reload({String? queryOverride, bool immediate = false}) {
    _debounce?.cancel();

    void fire() {
      if (!mounted) return;
      final bloc = context.read<StorageItemsBloc>();
      final q = (queryOverride ?? _searchCtrl.text).trim();

      if (q.isEmpty) {
        bloc.add(FetchStorageItemsEvent(
          input: null,
          dateFrom: _from == _defaultFrom ? null : _from,
          dateTo: _to == _defaultTo ? null : _to,
        ));
      } else {
        bloc.add(FetchStorageItemsEvent(input: q));
      }
    }

    if (immediate) {
      fire();
    } else {
      _debounce = Timer(const Duration(milliseconds: 400), fire);
    }
  }

  void _clearFilters() {
    setState(() {
      _from = _defaultFrom;
      _to = _defaultTo;
      _searchCtrl.clear();
      _highlightedIndex = 0;
    });
    _reload(immediate: true);
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final tr = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: color.surface,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2.0,vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr.goods.toUpperCase(),
                          style: const TextStyle(
                              fontSize: 20,
                              letterSpacing: 0.5,
                              fontWeight: FontWeight.w600),
                        ),
                        Text(
                          tr.goodsHint.toUpperCase(),
                          style: const TextStyle(
                              fontSize: 11,
                              letterSpacing: 0.5),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      if (_hasActiveFilters)...[
                        _PillButton(
                          icon: Icons.filter_alt_off_outlined,
                          label: tr.clearFilters,
                          status: true,
                          onPressed: _clearFilters,
                        ),
                        SizedBox(width: 5),
                      ],
                      _PillButton(
                        icon: Icons.refresh,
                        label: tr.refresh,
                        onPressed: () => context
                            .read<StorageItemsBloc>()
                            .add(const RefreshStorageItemsEvent()),
                      ),
                    ],
                  )
                ],
              ),
            ),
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
      ],
    );
  }

  // ── SUMMARY STRIP ─────────────────────────────────────────────────
  Widget _buildSummaryStrip(ColorScheme color, TextTheme textTheme) {
    final tr = AppLocalizations.of(context)!;
    return BlocBuilder<StorageItemsBloc, StorageItemsState>(
      buildWhen: (prev, next) =>
      next is StorageItemsLoaded ||
          (prev is StorageItemsLoaded && next is! StorageItemsLoaded),
      builder: (context, state) {
        final items = switch (state) {
          StorageItemsLoaded(:final items) => items,
          StorageItemsLoading(:final previous) => previous,
          _ => const <StorageItemsModel>[],
        };
        if (items.isEmpty) return const SizedBox.shrink();

        final totals = _computeTotals(items);
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: color.primaryContainer.withValues(alpha: .45),
            borderRadius: BorderRadius.circular(5),
            border: Border.all(
              color: color.primary.withValues(alpha: .25),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              _summaryStat(color, textTheme,
                  label: tr.totalQty,
                  value: totals['qty']!.toAmountInt()),
              _summaryStat(color, textTheme,
                  label: tr.noItems,
                  value: '${totals['count']!.toInt()}'),
              _summaryStat(color, textTheme,
                  label: tr.totalWeight,
                  value: totals['weight']!.toAmount()),
              _summaryStat(color, textTheme,
                  label: tr.totalCbm,
                  value: totals['cbm']!.toAmount(decimal: 3)),
              _summaryStat(color, textTheme,
                  label: tr.weightAvg,
                  value: totals['avg']!.toAmount()),
            ],
          ),
        );
      },
    );
  }

  Widget _summaryStat(
      ColorScheme color,
      TextTheme textTheme, {
        required String label,
        required String value,
      }) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label.toUpperCase(),
              style: textTheme.labelSmall?.copyWith(
                color: color.onPrimaryContainer,
                fontWeight: FontWeight.w600,
                letterSpacing: .8,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: textTheme.titleLarge?.copyWith(
                color: color.onPrimaryContainer,
                fontWeight: FontWeight.bold,
                letterSpacing: .3,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  // ── TABLE HEADER ──────────────────────────────────────────────────
  Widget _buildTableHeader(ColorScheme color, TextTheme textTheme) {
    final style = textTheme.titleSmall?.copyWith(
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
            width: _W.receipt,
            child: Text(tr.receipt.toUpperCase(), style: style),
          ),
          Expanded(
            child: Text(tr.itemDescription.toUpperCase(), style: style),
          ),
          SizedBox(
            width: _W.referral,
            child: Text(tr.referralCode.toUpperCase(), style: style),
          ),
          SizedBox(
            width: _W.customer,
            child: Text(tr.customer.toUpperCase(), style: style),
          ),
          SizedBox(
            width: _W.storage,
            child: Text(tr.storage.toUpperCase(), style: style),
          ),
          SizedBox(
            width: _W.qty,
            child: Text(tr.qty.toUpperCase(),
                textAlign: TextAlign.center, style: style),
          ),
          SizedBox(
            width: _W.unit,
            child: Text(tr.unit.toUpperCase(),
                textAlign: TextAlign.center, style: style),
          ),
          SizedBox(
            width: _W.totalWeight,
            child: Text(tr.weight.toUpperCase(),
                textAlign: TextAlign.end, style: style),
          ),
          SizedBox(
            width: _W.totalCbm,
            child: Text(tr.cbm.toUpperCase(),
                textAlign: TextAlign.end, style: style),
          ),
        ],
      ),
    );
  }

  // ── BODY ──────────────────────────────────────────────────────────
  Widget _buildBody(ColorScheme color) {
    return BlocBuilder<StorageItemsBloc, StorageItemsState>(
      builder: (context, state) {
        return switch (state) {
          StorageItemsInitial() => const SizedBox.shrink(),
          StorageItemsLoading(:final previous) =>
          previous.isEmpty ? _shimmer() : _buildList(previous, color),
          StorageItemsError(:final message) => _buildError(message, color),
          StorageItemsLoaded(:final items) =>
          items.isEmpty ? _buildEmpty(color) : _buildList(items, color),
          StorageItemsState() => throw UnimplementedError(),
        };
      },
    );
  }

  Widget _shimmer() => Center(
    child: UniversalShimmer.dataList(
      itemCount: 8,
      numberOfColumns: 6,
    ),
  );

  Widget _buildList(List<StorageItemsModel> rows, ColorScheme color) {
    final maxIndex = rows.length - 1;
    final hi = _highlightedIndex.clamp(0, maxIndex < 0 ? 0 : maxIndex);

    return ListView.separated(
      controller: _scrollCtrl,
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: rows.length,
      separatorBuilder: (_, _) => Divider(
        height: 1,
        color: color.outlineVariant.withValues(alpha: .2),
      ),
      itemBuilder: (_, i) {
        final row = rows[i];
        return _StorageItemRow(
          item: row,
          isOdd: i.isOdd,
          isHighlighted: i == hi,
          onTap: () => setState(() => _highlightedIndex = i),
        );
      },
    );
  }

  Widget _buildEmpty(ColorScheme color) {
    final tr = AppLocalizations.of(context)!;
    return Center(
      child: NoDataWidget(
        title: tr.noData,
        message: tr.storageItems,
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
              onPressed: () => _reload(immediate: true),
            ),
          ],
        ),
      ),
    );
  }

  // ── helpers ────────────────────────────────────────────────────────
  Map<String, double> _computeTotals(List<StorageItemsModel> items) {
    double qty = 0, weight = 0, cbm = 0;
    for (final s in items) {
      qty += (s.itemQty ?? 0);
      weight += double.tryParse(s.totalWeight ?? '0') ?? 0;
      cbm += double.tryParse(s.totalCbm ?? '0') ?? 0;
    }
    return {
      'count': items.length.toDouble(),
      'qty': qty,
      'weight': weight,
      'cbm': cbm,
      'avg': cbm > 0 ? weight / cbm : 0.0,
    };
  }
}

// ── ROW ─────────────────────────────────────────────────────────────
class _StorageItemRow extends StatelessWidget {
  final StorageItemsModel item;
  final bool isOdd;
  final bool isHighlighted;
  final VoidCallback? onTap;

  const _StorageItemRow({
    required this.item,
    required this.isOdd,
    required this.isHighlighted,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    void openEditForm(BuildContext context, int receivingNo) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => BlocProvider.value(
          value: context.read<GoodsReceiptBloc>(),
          child: GoodsReceiptForm(initialId: receivingNo),
        ),
      );
    }
    return InkWell(
      onTap: () {
        onTap?.call();
        openEditForm(context,item.receivingNo!);
      },
      hoverColor: color.primary.withValues(alpha: .03),
      highlightColor: color.primary.withValues(alpha: .03),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: isOdd
              ? color.outline.withValues(alpha: .06)
              : null,
        ),
        child: Row(
          children: [
            // RECEIPT NO
            SizedBox(
              width: _W.receipt,
              child: Text(
                '${item.receivingNo ?? '-'}',
                style: textTheme.bodySmall?.copyWith(
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),

            // ITEM NAME
            Expanded(
              child: Text(
                _nameOf(item),
                style: textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 14
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),

            // REFERRAL CODE
            SizedBox(
              width: _W.referral,
              child: Text(
                item.customerCode ?? '—',
                style: textTheme.bodySmall?.copyWith(
                  fontFamily: 'monospace',
                  fontSize: 12,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),

            // CUSTOMER (fullName)
            SizedBox(
              width: _W.customer,
              child: Text(
                item.fullName ?? '—',
                style: textTheme.bodySmall?.copyWith(fontSize: 12),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),

            // STORAGE
            SizedBox(
              width: _W.storage,
              child: Text(
                item.stgName ?? '—',
                style: textTheme.bodySmall?.copyWith(
                  color: color.onSurfaceVariant,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),

            // QTY
            SizedBox(
              width: _W.qty,
              child: Text(
                '${item.itemQty ?? 0}',
                textAlign: TextAlign.center,
                style: textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: _qtyColor(item.itemQty),
                ),
              ),
            ),

            // UNIT
            SizedBox(
              width: _W.unit,
              child: Text(
                item.itemUnit ?? '—',
                textAlign: TextAlign.center,
                style: textTheme.bodySmall?.copyWith(fontSize: 12),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),

            // TOTAL WEIGHT
            SizedBox(
              width: _W.totalWeight,
              child: Text(
                item.totalWeight.toAmount(decimal: 2),
                textAlign: TextAlign.end,
                style: textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),

            // TOTAL CBM
            SizedBox(
              width: _W.totalCbm,
              child: Text(
                _fmt(item.totalCbm),
                textAlign: TextAlign.end,
                style: textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _nameOf(StorageItemsModel s) {
    final name = s.itemName ?? '';
    final desc = s.itemDescription ?? '';
    if (name.isEmpty) return desc.isEmpty ? '—' : desc;
    return name;
  }

  static String _fmt(String? v) {
    if (v == null || v.isEmpty) return '0';
    return v;
  }

  static Color _qtyColor(int? qty) {
    final q = qty ?? 0;
    if (q <= 0) return Colors.red;
    if (q < 10) return Colors.orange;
    return Colors.green;
  }
}

class _PillButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool status;

  const _PillButton({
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