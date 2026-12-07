import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shipping/Features/Widgets/extensions.dart';
import 'package:shipping/Features/Widgets/search_field.dart';
import 'package:shipping/Features/Widgets/section.dart';
import 'package:shipping/Features/Widgets/shimmer.dart';
import 'package:shipping/l10n/app_localizations.dart';
import 'package:shipping/Routes/Home/View/Shipments/routes/ShpGoods/bloc/shp_goods_bloc.dart';
import 'package:shipping/Routes/Home/View/Shipments/routes/StorageItems/model/storage_items_model.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Public entry points
// ─────────────────────────────────────────────────────────────────────────────
Future<void> showStorageItemsChecker(
    BuildContext context, {
      String? initialItemId,
    }) {
  return showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: .2),
    builder: (_) => StorageItemsChecker(initialItemId: initialItemId),
  );
}

// Convenience for shortcut handlers that only have a navigator key:
Future<void> showStorageItemsCheckerFromKey(
    GlobalKey<NavigatorState> navigatorKey, {
      String? initialItemId,
    }) {
  final ctx = navigatorKey.currentContext;
  if (ctx == null) return Future.value();
  return showStorageItemsChecker(ctx, initialItemId: initialItemId);
}

// ─────────────────────────────────────────────────────────────────────────────
// Panel widget
// ─────────────────────────────────────────────────────────────────────────────
class StorageItemsChecker extends StatefulWidget {
  final String? initialItemId;

  const StorageItemsChecker({super.key, this.initialItemId});

  @override
  State<StorageItemsChecker> createState() => _StorageItemsCheckerState();
}

class _StorageItemsCheckerState extends State<StorageItemsChecker> {
  final TextEditingController _search = TextEditingController();
  final ScrollController _scroll = ScrollController();
  final FocusNode _searchFocus = FocusNode();

  Timer? _debounce;

  int _highlightedIndex = -1;
  List<StorageItemsModel> _items = const [];
  StorageItemsModel? _highlighted;

  // Local loading flag so we can shimmer before the bloc's first emission.
  bool _isFetching = false;

  @override
  void initState() {
    super.initState();
    _search.addListener(_onQueryChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _searchFocus.requestFocus();

      // Kick off either the by-id load (if provided) or the full list.
      if (widget.initialItemId != null && widget.initialItemId!.isNotEmpty) {
        _loadById(widget.initialItemId!);
      } else {
        _loadAll();
      }
    });
  }

  @override
  void dispose() {
    _search.removeListener(_onQueryChanged);
    _search.dispose();
    _scroll.dispose();
    _searchFocus.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  // ── data loading ──────────────────────────────────────────────────
  void _loadAll() {
    if (!mounted) return;
    setState(() => _isFetching = true);
    context.read<ShpGoodsBloc>().add(
      LoadStorageItemsEvent(), // ← your existing "fetch all" event
    );
  }

  void _searchFor(String q) {
    if (!mounted) return;
    setState(() => _isFetching = true);
    context.read<ShpGoodsBloc>().add(
      LoadStorageItemsEvent(input: q), // ← your existing "search" event
    );
  }

  void _loadById(String input) {
    if (!mounted) return;
    setState(() => _isFetching = true);
    context.read<ShpGoodsBloc>().add(
      LoadStorageItemsEvent(input: input),
    );
  }

  void _onQueryChanged() {
    _debounce?.cancel();
    final q = _search.text.trim();
    if (q.isEmpty) {
      _loadAll();
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      _searchFor(q);
    });
  }

  void _select(StorageItemsModel s) {
    setState(() {
      _highlighted = s;
      _highlightedIndex = _items.indexOf(s);
    });
  }

  // ── keyboard ──────────────────────────────────────────────────────
  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;

    if (event.logicalKey == LogicalKeyboardKey.escape) {
      Navigator.of(context).maybePop();
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
      if (_items.isEmpty) return KeyEventResult.handled;
      final i = (_highlightedIndex + 1) % _items.length;
      setState(() {
        _highlightedIndex = i;
        _highlighted = _items[i];
      });
      _scrollIntoView(i);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
      if (_items.isEmpty) return KeyEventResult.handled;
      final i = (_highlightedIndex - 1 + _items.length) % _items.length;
      setState(() {
        _highlightedIndex = i;
        _highlighted = _items[i];
      });
      _scrollIntoView(i);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _scrollIntoView(int index) {
    if (!_scroll.hasClients) return;
    const approx = 60.0;
    final target =
    (index * approx).clamp(0.0, _scroll.position.maxScrollExtent);
    _scroll.animateTo(
      target,
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOut,
    );
  }

  // ── build ─────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final tr = AppLocalizations.of(context)!;
    final screen = MediaQuery.of(context).size;
    final panelW = (screen.width * 0.85).clamp(800.0, 1400.0);
    final panelH = (screen.height * 0.90).clamp(500.0, 900.0);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.zero,
      child: SizedBox(
        width: panelW,
        height: panelH,
        child: BlocListener<ShpGoodsBloc, ShpGoodsState>(
          listenWhen: (_, s) =>
          s is StorageItemsLoadedState || s is ShpGoodsErrorState,
          listener: (context, s) {
            if (!mounted) return;
            if (s is StorageItemsLoadedState) {
              setState(() {
                _isFetching = false;
                _items = s.items;
                if (_items.isNotEmpty &&
                    (_highlighted == null ||
                        !_items.contains(_highlighted))) {
                  _highlightedIndex = 0;
                  _highlighted = _items.first;
                } else if (_items.isEmpty) {
                  _highlightedIndex = -1;
                  _highlighted = null;
                }
              });
            } else if (s is ShpGoodsErrorState) {
              setState(() => _isFetching = false);
            }
          },
          child: BlocBuilder<ShpGoodsBloc, ShpGoodsState>(
            builder: (context, state) {
              final blocLoading = state is StorageItemsLoadingState;
              final loading = blocLoading || _isFetching;

              return Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  boxShadow: [
                    BoxShadow(
                      blurRadius: 5,
                      color: Theme.of(context).colorScheme.primary,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ── LEFT: search + list ─────────────────────
                    Expanded(
                      flex: 5,
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Focus(
                          autofocus: true,
                          onKeyEvent: _onKey,
                          child: Column(
                            children: [
                              _header(tr),
                              const SizedBox(height: 6),
                              _searchBar(),
                              const SizedBox(height: 6),
                              _columnTitles(tr),
                              Expanded(
                                child: loading && _items.isEmpty
                                    ? Center(
                                  child: UniversalShimmer.dataList(
                                    itemCount: 10,
                                    numberOfColumns: 6,
                                  ),
                                )
                                    : _items.isEmpty
                                    ? _empty(tr)
                                    : _list(tr),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // ── RIGHT: details ───────────────────────────
                    Container(
                      width: 400,
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .outline
                            .withValues(alpha: .03),
                        border: Border(
                          left: BorderSide(
                            color: Theme.of(context)
                                .colorScheme
                                .outline
                                .withValues(alpha: .15),
                          ),
                        ),
                      ),
                      child: _highlighted == null
                          ? Center(
                        child: Text(
                          tr.noDataFound,
                          style: TextStyle(
                            color:
                            Theme.of(context).colorScheme.outline,
                          ),
                        ),
                      )
                          : SingleChildScrollView(
                        padding: const EdgeInsets.all(10),
                        child: _details(tr, _highlighted!),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  // ── chrome ────────────────────────────────────────────────────────
  Widget _header(AppLocalizations tr) {
    return Row(
      children: [
        IconButton(
          padding: EdgeInsets.zero,
          visualDensity:
          const VisualDensity(horizontal: -3, vertical: -3),
          isSelected: true,
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        const SizedBox(width: 5),
        const Icon(Icons.inventory_2_rounded, size: 23),
        const SizedBox(width: 5),
        Text(
          tr.storageItems.toUpperCase(),
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            letterSpacing: .3,
          ),
        ),
      ],
    );
  }

  Widget _searchBar() {
    return ReusableSearchBar(
      controller: _search,
      focusNode: _searchFocus,
      autofocus: true,
      onSubmitted: (_) {
        if (_items.isNotEmpty) {
          setState(() {
            if (_highlightedIndex < 0) _highlightedIndex = 0;
            _highlighted = _items[_highlightedIndex];
          });
        }
      },
      onChanged: (_) {},
    );
  }

  Widget _columnTitles(AppLocalizations tr) {
    final style = TextStyle(
      fontSize: 13,
      color: Theme.of(context).colorScheme.outline,
      fontWeight: FontWeight.w700,
    );
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
      ),
      child: Row(
        children: [
          Expanded(child: Text(tr.itemDescription, style: style)),
          SizedBox(width: 130, child: Text(tr.customer, style: style)),
          SizedBox(width: 110, child: Text(tr.storage, style: style)),
          SizedBox(
            width: 60,
            child: Text(tr.qty,
                textAlign: TextAlign.center, style: style),
          ),
          SizedBox(
            width: 60,
            child: Text(tr.unit,
                textAlign: TextAlign.center, style: style),
          ),
          SizedBox(
            width: 80,
            child: Text(tr.weight,
                textAlign: TextAlign.end, style: style),
          ),
          SizedBox(
            width: 80,
            child: Text(tr.cbm,
                textAlign: TextAlign.end, style: style),
          ),
        ],
      ),
    );
  }

  Widget _empty(AppLocalizations tr) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _search.text.isEmpty
                ? Icons.inventory_2_outlined
                : Icons.search_off,
            size: 56,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: 12),
          Text(
            _search.text.isEmpty ? tr.storageItems : tr.noDataFound,
            style: TextStyle(
              color: Theme.of(context).colorScheme.outline,
            ),
          ),
        ],
      ),
    );
  }

  Widget _list(AppLocalizations tr) {
    return ListView.builder(
      controller: _scroll,
      padding: const EdgeInsets.symmetric(vertical: 4),
      itemCount: _items.length,
      itemBuilder: (context, index) {
        final s = _items[index];
        final sel = index == _highlightedIndex;
        final qty = s.itemQty ?? 0;
        final qtyColor = qty <= 0
            ? Colors.red
            : qty < 10
            ? Colors.orange
            : Colors.green;

        return InkWell(
          onTap: () => _select(s),
          onHover: (h) {
            if (h) _select(s);
          },
          child: Container(
            padding:
            const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
            decoration: BoxDecoration(
              color: sel
                  ? Theme.of(context)
                  .colorScheme
                  .primary
                  .withValues(alpha: .08)
                  : Colors.transparent,
              border: Border(
                bottom: BorderSide(
                  color: Theme.of(context)
                      .colorScheme
                      .outline
                      .withValues(alpha: .15),
                  width: .5,
                ),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    s.itemName ?? '',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(
                  width: 130,
                  child: Text(
                    s.fullName ?? '-',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(
                  width: 110,
                  child: Text(
                    s.stgName ?? '-',
                    style: const TextStyle(fontSize: 13),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(
                  width: 60,
                  child: Text(
                    '$qty',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: qtyColor,
                    ),
                  ),
                ),
                SizedBox(
                  width: 60,
                  child: Text(
                    s.itemUnit ?? '-',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
                SizedBox(
                  width: 80,
                  child: Text(
                    s.totalWeight ?? '0',
                    textAlign: TextAlign.end,
                    style:
                    const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                SizedBox(
                  width: 80,
                  child: Text(
                    s.totalCbm ?? '0',
                    textAlign: TextAlign.end,
                    style:
                    const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ── details ───────────────────────────────────────────────────────
  Widget _details(AppLocalizations tr, StorageItemsModel s) {
    final totals = _computeTotals(_items);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          s.itemName ?? '',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        _card(tr.receiptDetails, [
          _row(Icons.tag, tr.receiptNo, '${s.receivingNo ?? '-'}'),
          _row(Icons.tag, tr.itemId, '${s.itemId ?? '-'}'),
          _row(Icons.qr_code_2, tr.referralCode, s.customerCode ?? '-'),
          _row(Icons.person_outline, tr.customer, s.fullName ?? '-'),
          _row(Icons.warehouse_outlined, tr.storage, s.stgName ?? '-',
              isLast: true),
        ]),
        const SizedBox(height: 8),
        _card(tr.specification, [
          _row(Icons.inventory_2_outlined, tr.qty,
              '${s.itemQty ?? 0} ${s.itemUnit ?? ''}'),
          _row(Icons.scale_outlined, tr.unitWeight, s.itemWeight ?? '0',
              unit: 'KG'),
          _row(Icons.line_weight, tr.totalWeight, s.totalWeight ?? '0',
              unit: 'KG'),
          _row(Icons.view_in_ar_outlined, tr.unitCbm, s.unitCbm ?? '0',
              unit: 'CBM'),
          _row(Icons.compress, tr.totalCbm, s.totalCbm ?? '0',
              unit: 'CBM', isLast: true),
        ]),
        const SizedBox(height: 8),
        _totalsCard(tr, totals),
      ],
    );
  }

  Widget _totalsCard(AppLocalizations tr, Map<String, double> totals) {
    final count = totals['count']!.toInt();
    final qty = totals['qty']!;
    final weight = totals['weight']!;
    final cbm = totals['cbm']!;
    final avg = totals['avg']!;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Theme.of(context).colorScheme.primary,
        ),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context)
                .colorScheme
                .primary
                .withValues(alpha: .9),
            blurRadius: 1,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(5.0),
            child: Row(
              children: [
                Icon(Icons.functions,
                    size: 23,
                    color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 6),
                Text(
                  '${tr.totals} ($count ${tr.noItems})',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 5),
          _row(Icons.inventory_2_outlined, tr.totalQty,
              qty.toAmountInt()),
          _row(Icons.line_weight, tr.totalWeight, weight.toAmount(),
              unit: 'KG'),
          _row(Icons.compress, tr.totalCbm,
              cbm.toAmount(decimal: 3), unit: 'CBM'),
          _row(Icons.balance, tr.weightAvg, avg.toAmount(),
              unit: 'KG', isLast: true),
        ],
      ),
    );
  }

  Map<String, double> _computeTotals(List<StorageItemsModel> items) {
    double totalQty = 0;
    double totalWeight = 0;
    double totalCbm = 0;

    for (final s in items) {
      totalQty += (s.itemQty ?? 0);
      totalWeight += double.tryParse(s.totalWeight ?? '0') ?? 0;
      totalCbm += double.tryParse(s.totalCbm ?? '0') ?? 0;
    }

    final avgWeightPerCbm = totalCbm > 0 ? totalWeight / totalCbm : 0.0;

    return {
      'count': items.length.toDouble(),
      'qty': totalQty,
      'weight': totalWeight,
      'cbm': totalCbm,
      'avg': avgWeightPerCbm,
    };
  }

  Widget _card(String title, List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Theme.of(context)
              .colorScheme
              .outline
              .withValues(alpha: .2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(title: title),
          const SizedBox(height: 6),
          ...children,
        ],
      ),
    );
  }

  Widget _row(
      IconData icon,
      String label,
      String value, {
        bool isLast = false,
        String? unit,
      }) {
    final c = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : Border(
          bottom: BorderSide(
            color: c.surfaceContainer,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: c.primary.withValues(alpha: .8)),
          const SizedBox(width: 10),
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: TextStyle(fontSize: 12, color: c.outline),
            ),
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (unit != null && unit.isNotEmpty) ...[
                  Text(
                    unit,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: c.outline,
                    ),
                  ),
                  const SizedBox(width: 3),
                ],
                Flexible(
                  child: Text(
                    value,
                    textAlign: TextAlign.end,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}