import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shipping/Features/Widgets/extensions.dart';
import 'package:shipping/Features/Widgets/no_data_widget.dart';
import 'package:shipping/Features/Widgets/shimmer.dart';
import 'package:shipping/Features/Widgets/search_field.dart';
import 'package:shipping/Features/Widgets/zbutton.dart';
import 'package:shipping/l10n/app_localizations.dart';
import '../../Shipments/routes/StorageItems/model/storage_items_model.dart';
import '../../Shipments/routes/StorageItems/bloc/storage_items_bloc.dart';
import '../../Shipments/routes/StorageItems/bloc/storage_items_event.dart';
import '../../Shipments/routes/StorageItems/bloc/storage_items_state.dart';

class StorageItemsReportView extends StatelessWidget {
  const StorageItemsReportView({super.key});

  @override
  Widget build(BuildContext context) => const _DesktopView();
}

class _DesktopView extends StatefulWidget {
  const _DesktopView();

  @override
  State<_DesktopView> createState() => _DesktopViewState();
}

// Column widths — one place, used by header and row.
class _W {
  static const receipt = 100.0;
  static const referral = 150.0;
  static const customer = 180.0; // fullName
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
      appBar: AppBar(
        elevation: 0,
        titleSpacing: 0,
        title: Text(
          tr.storageItems,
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
              onPressed: () => context
                  .read<StorageItemsBloc>()
                  .add(const RefreshStorageItemsEvent()),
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
                    tr.totalQty.toUpperCase(),
                    style: textTheme.labelSmall?.copyWith(
                      color: color.onPrimaryContainer,
                      fontWeight: FontWeight.w600,
                      letterSpacing: .8,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    totals['qty']!.toAmountInt(),
                    style: textTheme.titleLarge?.copyWith(
                      color: color.onPrimaryContainer,
                      fontWeight: FontWeight.bold,
                      letterSpacing: .3,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 24),
              _summaryStat(color, textTheme,
                  icon: Icons.inventory_2_outlined,
                  label: tr.noItems,
                  value: '${totals['count']!.toInt()}'),
              _summaryStat(color, textTheme,
                  icon: Icons.line_weight,
                  label: tr.totalWeight,
                  value: totals['weight']!.toAmount()),
              _summaryStat(color, textTheme,
                  icon: Icons.compress,
                  label: tr.totalCbm,
                  value: totals['cbm']!.toAmount(decimal: 3)),
              _summaryStat(color, textTheme,
                  icon: Icons.balance,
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
            child: Text(tr.receiptNo.toUpperCase(), style: style),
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
            child: Text(tr.totalWeight.toUpperCase(),
                textAlign: TextAlign.end, style: style),
          ),
          SizedBox(
            width: _W.totalCbm,
            child: Text(tr.totalCbm.toUpperCase(),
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

    return InkWell(
      onTap: () {
        onTap?.call();
        _showDetails(context, item);
      },
      hoverColor: color.primary.withValues(alpha: .03),
      highlightColor: color.primary.withValues(alpha: .03),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isHighlighted
              ? color.primary.withValues(alpha: .06)
              : isOdd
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
                _fmt(item.totalWeight),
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

  void _showDetails(BuildContext context, StorageItemsModel item) {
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
          child: SingleChildScrollView(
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.itemName ?? '',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          if ((item.itemDescription ?? '').isNotEmpty)
                            Text(
                              item.itemDescription!,
                              style: TextStyle(
                                fontSize: 12,
                                color: color.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _detailRow(color, 'Receipt No', '${item.receivingNo ?? '-'}'),
                _detailRow(color, 'Item ID', '${item.itemId ?? '-'}'),
                _detailRow(color, 'Referral Code', item.customerCode ?? '-'),
                _detailRow(color, 'Customer', item.fullName ?? '-'),
                _detailRow(color, 'Storage', item.stgName ?? '-'),
                _detailRow(color, 'Qty',
                    '${item.itemQty ?? 0} ${item.itemUnit ?? ''}'),
                _detailRow(color, 'Total Weight',
                    '${_fmt(item.totalWeight)} KG'),
                _detailRow(color, 'Total CBM', '${_fmt(item.totalCbm)} CBM'),
                SizedBox(height: MediaQuery.of(context).padding.bottom),
              ],
            ),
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
            width: 130,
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