import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shipping/Features/Widgets/extensions.dart';
import 'package:shipping/Features/Widgets/search_field.dart';
import 'package:shipping/Features/Widgets/shimmer.dart';
import 'package:shipping/l10n/app_localizations.dart';
import '../../StorageGoods/bloc/storage_items_bloc.dart';
import '../../StorageGoods/bloc/storage_items_event.dart';
import '../../StorageGoods/bloc/storage_items_state.dart';
import '../../StorageGoods/model/storage_items_model.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Public entry points
// ─────────────────────────────────────────────────────────────────────────────
Future<void> showStorageItemsChecker(
    BuildContext context, {
      String? initialItemId,
      StorageItemsBloc? bloc,
    }) {
  return showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: .2),
    builder: (_) => bloc != null
        ? BlocProvider.value(
      value: bloc,
      child: StorageItemsChecker(initialItemId: initialItemId),
    )
        : StorageItemsChecker(initialItemId: initialItemId),
  );
}

Future<void> showStorageItemsCheckerFromKey(
    GlobalKey<NavigatorState> navigatorKey, {
      String? initialItemId,
      StorageItemsBloc? bloc,
    }) {
  final ctx = navigatorKey.currentContext;
  if (ctx == null) return Future.value();
  return showStorageItemsChecker(
    ctx,
    initialItemId: initialItemId,
    bloc: bloc,
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// Panel widget — uses StorageItemsBloc (same as StorageItemsField)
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
  final FocusNode _keyboardFocusNode = FocusNode(skipTraversal: true);

  Timer? _debounce;
  Timer? _loadingTimeout;

  int _highlightedIndex = -1;
  List<StorageItemsModel> _items = const [];
  StorageItemsModel? _highlighted;

  bool _isFetching = false;
  String _currentSearchQuery = '';

  StorageItemsBloc get _bloc => context.read<StorageItemsBloc>();

  @override
  void initState() {
    super.initState();
    _search.addListener(_onQueryChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _keyboardFocusNode.requestFocus();

      if (widget.initialItemId != null &&
          widget.initialItemId!.isNotEmpty) {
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
    _keyboardFocusNode.dispose();
    _debounce?.cancel();
    _loadingTimeout?.cancel();
    super.dispose();
  }

  // ── data loading (StorageItemsBloc + FetchStorageItemsEvent) ────────
  void _loadAll() {
    if (!mounted) return;
    _setFetching(true);
    _bloc.add(const FetchStorageItemsEvent());
  }

  void _searchFor(String q) {
    if (!mounted) return;
    _setFetching(true);
    _bloc.add(FetchStorageItemsEvent(input: q));
  }

  void _loadById(String input) {
    if (!mounted) return;
    _setFetching(true);
    _bloc.add(FetchStorageItemsEvent(input: input));
  }

  void _setFetching(bool v) {
    if (!mounted) return;
    _loadingTimeout?.cancel();
    if (v) {
      _loadingTimeout = Timer(const Duration(seconds: 10), () {
        if (mounted && _isFetching) {
          setState(() => _isFetching = false);
          _loadingTimeout = null;
        }
      });
    }
    setState(() => _isFetching = v);
  }

  void _onQueryChanged() {
    _debounce?.cancel();
    final q = _search.text.trim();
    _currentSearchQuery = q;

    if (q.isEmpty) {
      _loadAll();
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      if (q != _currentSearchQuery) return;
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
    if (event.logicalKey == LogicalKeyboardKey.enter) {
      if (_highlightedIndex >= 0 && _highlightedIndex < _items.length) {
        _select(_items[_highlightedIndex]);
      } else if (_items.isNotEmpty) {
        _select(_items.first);
      }
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _scrollIntoView(int index) {
    if (!_scroll.hasClients) return;
    const approx = 52.0;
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
    final panelH = (screen.height * 0.93).clamp(500.0, 900.0);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.zero,
      child: SizedBox(
        width: panelW,
        height: panelH,
        child: BlocListener<StorageItemsBloc, StorageItemsState>(
          listenWhen: (_, s) =>
          s is StorageItemsLoaded ||
              s is StorageItemsError,
          listener: (context, s) {
            if (!mounted) return;

            _loadingTimeout?.cancel();

            if (s is StorageItemsLoaded) {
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
                } else {
                  final i = _items.indexOf(_highlighted!);
                  if (i >= 0) _highlightedIndex = i;
                }
              });
            } else if (s is StorageItemsError) {
              setState(() => _isFetching = false);
            }
          },
          child: BlocBuilder<StorageItemsBloc, StorageItemsState>(
            builder: (context, state) {
              final blocLoading = state is StorageItemsLoading;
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── LEFT: search + list ──────────────────────
                    Flexible(
                      flex: 4,
                      child: Container(
                        margin: const EdgeInsets.all(8),
                        child: Focus(
                          focusNode: _keyboardFocusNode,
                          onKeyEvent: _onKey,
                          child: Column(
                            children: [
                              _header(tr),
                              _searchBar(),
                              _columnTitles(tr),
                              Expanded(
                                child: loading && _items.isEmpty
                                    ? Center(
                                  child: UniversalShimmer.dataList(
                                    itemCount: 11,
                                    numberOfColumns: 6,
                                  ),
                                )
                                    : _items.isEmpty
                                    ? _emptyState(tr)
                                    : _list(tr),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // ── RIGHT: details ───────────────────────────
                    if (_highlighted != null && !loading)
                      Container(
                        width: 350,
                        height: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: const BoxDecoration(
                          color: Colors.transparent,
                        ),
                        child: SingleChildScrollView(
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

  // ── chrome ─────────────────────────────────────────────────────────
  Widget _header(AppLocalizations tr) {
    return Padding(
      padding: const EdgeInsets.all(3.0),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.clear),
            padding: EdgeInsets.zero,
            visualDensity:
            const VisualDensity(horizontal: -3, vertical: -3),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          const SizedBox(width: 6),
          Text(
            tr.storageItems.toUpperCase(),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              letterSpacing: .3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _searchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: ReusableSearchBar(
        controller: _search,
        focusNode: _searchFocus,
        autofocus: false,
        onSubmitted: (_) {
          if (_items.isNotEmpty) {
            setState(() {
              if (_highlightedIndex < 0) _highlightedIndex = 0;
              _highlighted = _items[_highlightedIndex];
            });
          }
        },
        onChanged: (_) {},
      ),
    );
  }

  Widget _columnTitles(AppLocalizations tr) {
    final headerStyle = Theme.of(context).textTheme.titleSmall?.copyWith(
      fontSize: 12,
      fontWeight: FontWeight.w700,
      letterSpacing: .2,
      color: Theme.of(context).colorScheme.outline,
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      margin: const EdgeInsets.symmetric(horizontal: 1),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(tr.itemDescription, style: headerStyle),
          ),
          SizedBox(
            width: 150,
            child: Text(tr.customer, style: headerStyle),
          ),
          SizedBox(
            width: 120,
            child: Text(tr.storage, style: headerStyle),
          ),
          SizedBox(
            width: 60,
            child: Text(tr.qty,
                textAlign: TextAlign.center, style: headerStyle),
          ),
          SizedBox(
            width: 60,
            child: Text(tr.unit,
                textAlign: TextAlign.center, style: headerStyle),
          ),
          SizedBox(
            width: 80,
            child: Text(tr.weight,
                textAlign: TextAlign.end, style: headerStyle),
          ),
          SizedBox(
            width: 80,
            child: Text(tr.cbm,
                textAlign: TextAlign.end, style: headerStyle),
          ),
        ],
      ),
    );
  }

  Widget _emptyState(AppLocalizations tr) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _currentSearchQuery.isEmpty
                  ? Icons.inventory_2_outlined
                  : Icons.search_off_rounded,
              size: 68,
              color: Theme.of(context)
                  .colorScheme
                  .outline
                  .withValues(alpha: .5),
            ),
            const SizedBox(height: 12),
            Text(
              _currentSearchQuery.isEmpty
                  ? 'Search storage items'
                  : tr.noDataFound,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.outline,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _list(AppLocalizations tr) {
    return ListView.builder(
      controller: _scroll,
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: _items.length,
      itemBuilder: (_, i) {
        final item = _items[i];
        final isHi = i == _highlightedIndex;
        final isRtl = Directionality.of(context) == TextDirection.rtl;

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: isHi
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
                    .withValues(alpha: 0.2),
                width: 0.5,
              ),
              left: isHi && !isRtl
                  ? BorderSide(
                color: Theme.of(context).colorScheme.primary,
                width: 3,
              )
                  : BorderSide.none,
              right: isHi && isRtl
                  ? BorderSide(
                color: Theme.of(context).colorScheme.primary,
                width: 3,
              )
                  : BorderSide.none,
            ),
          ),
          child: InkWell(
            onTap: () => _select(item),
            onHover: (h) {
              if (h && mounted) {
                setState(() {
                  _highlightedIndex = i;
                  _highlighted = item;
                });
              }
            },
            child: _row(item),
          ),
        );
      },
    );
  }

  Widget _row(StorageItemsModel s) {
    return Row(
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
          width: 150,
          child: Text(
            s.fullName ?? '',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        SizedBox(
          width: 120,
          child: Text(
            s.stgName ?? '',
            style: const TextStyle(fontSize: 13),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        SizedBox(
          width: 60,
          child: Text(
            '${s.itemQty ?? 0}',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: _qtyColor(s.itemQty),
            ),
          ),
        ),
        SizedBox(
          width: 60,
          child: Text(
            s.itemUnit ?? '',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13),
          ),
        ),
        SizedBox(
          width: 80,
          child: Text(
            s.totalWeight.toAmount(decimal: 2),
            textAlign: TextAlign.end,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        SizedBox(
          width: 80,
          child: Text(
            s.totalCbm.toAmount(decimal: 3),
            textAlign: TextAlign.end,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  Color _qtyColor(int? qty) {
    final q = qty ?? 0;
    if (q <= 0) return Colors.red;
    if (q < 10) return Colors.orange;
    return Colors.green;
  }

  // ── details ────────────────────────────────────────────────────────
  Widget _details(AppLocalizations tr, StorageItemsModel s) {
    final totals = _computeTotals(_items);
    double totalWA = s.totalWeight.toDoubleAmount() / s.totalCbm.toDoubleAmount();
    double parsePrice(String? v) => double.tryParse((v ?? '').trim()) ?? 0;
    bool isCbm = (parsePrice(s.shiCBMPrice) > 0);
    bool isKg = (parsePrice(s.shiWeightPrice) > 0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        _card(tr.receiptDetails, [
          _detailRow(Icons.tag, tr.receiptNo, '${s.receivingNo ?? '-'}'),
          _detailRow(Icons.qr_code_2, tr.referralCode, s.customerCode ?? '-'),
          _detailRow(Icons.person_outline, tr.customer, s.fullName ?? '-'),
          _detailRow(Icons.warehouse_outlined, tr.storage, s.stgName ?? '-', isLast: true),
        ]),
        _card(tr.specification, [
          _detailRow(Icons.inventory_2_outlined, tr.qty, '${s.itemQty ?? 0} ${s.itemUnit ?? ''}'),
          _detailRow(Icons.inventory_2_outlined, tr.qtyPcs, '${s.itemQtyPerPiece ?? 0}'),
          _detailRow(Icons.scale_outlined, tr.unitWeight, s.itemWeight.toAmount(decimal: 2), unit: 'KG'),
          _detailRow(Icons.line_weight, tr.totalWeight, s.totalWeight.toAmount(decimal: 2), unit: 'KG'),
          _detailRow(Icons.line_weight, tr.weightAverage, totalWA.toAmount(decimal: 2), unit: 'KG'),
          _detailRow(Icons.view_in_ar_outlined, tr.unitCbm, s.unitCbm ?? '0', unit: 'CBM'),
          _detailRow(Icons.compress, tr.totalCbm, s.totalCbm ?? '0', unit: 'CBM', isLast: isCbm || isKg ? false : true),
          if (parsePrice(s.shiCBMPrice) > 0)
            _detailRow(Icons.currency_rupee_rounded, tr.rate, s.shiCBMPrice.toAmount(), isLast: isKg ? false : true, unit: 'CBM'),
          if (parsePrice(s.shiWeightPrice) > 0)
            _detailRow(Icons.currency_rupee_rounded, tr.rate, s.shiWeightPrice.toAmount(), isLast: isCbm ? false : true, unit: 'KG'),
        ]),
        _totalsCard(tr, totals),
      ],
    );
  }

  // ── totals ─────────────────────────────────────────────────────────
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
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
            color: Theme.of(context).colorScheme.primary, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context)
                .colorScheme
                .surfaceContainerHighest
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
                    size: 23, color: Theme.of(context).colorScheme.primary),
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
          _detailRow(Icons.inventory_2_outlined, tr.totalQty, qty.toAmountInt()),
          _detailRow(Icons.line_weight, tr.totalWeight, weight.toAmount(), unit: 'KG'),
          _detailRow(Icons.compress, tr.totalCbm, cbm.toAmount(decimal: 3), unit: 'CBM'),
          _detailRow(Icons.balance, tr.weightAvg, avg.toAmount(), isLast: true, unit: 'KG'),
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

  // ── card ───────────────────────────────────────────────────────────
  Widget _card(String title, List<Widget> children) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: .2),
        ),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.outline.withValues(alpha: .5),
            blurRadius: 0.1,
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 5),
            child: Row(
              spacing: 3,
              children: [
                Icon(Icons.storage_rounded,
                    size: 20, color: theme.colorScheme.primary),
                Text(title,
                    style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: theme.colorScheme.primary)),
              ],
            ),
          ),
          const SizedBox(height: 5),
          ...children,
        ],
      ),
    );
  }

  // ── detail row ─────────────────────────────────────────────────────
  Widget _detailRow(IconData icon, String label, String value,
      {bool isLast = false, String? unit}) {
    final c = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 1.5, horizontal: 4),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : Border(
          bottom: BorderSide(width: 1, color: c.surfaceContainerHighest),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 28,
            height: 28,
            child: Icon(icon, size: 18, color: c.primary),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 120,
            child: Text(label,
                style: TextStyle(fontSize: 13, color: c.outline)),
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (unit != null && unit.isNotEmpty) ...[
                  Text(
                    unit,
                    style: TextStyle(
                      fontSize: 13,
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
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w600),
                    overflow: TextOverflow.ellipsis,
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