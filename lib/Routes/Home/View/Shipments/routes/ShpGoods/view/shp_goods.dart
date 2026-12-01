import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shipping/Routes/Home/View/Shipments/routes/ShpGoods/bloc/shp_goods_bloc.dart';
import 'package:shipping/Routes/Home/View/Shipments/routes/ShpGoods/model/shp_goods_model.dart';

import '../../../../../../../Features/Other/responsive_widget.dart';
import '../../../../../../../l10n/app_localizations.dart';

class ShpGoodsView extends StatelessWidget {
  const ShpGoodsView({super.key});

  @override
  Widget build(BuildContext context) {
    return const _ShpGoodsBody();
  }
}

class _ShpGoodsBody extends StatelessWidget {
  const _ShpGoodsBody();

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      mobile: _Mobile(),
      tablet: _Desktop(),
      desktop: _Desktop(),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// MOBILE
// ═══════════════════════════════════════════════════════════════════
class _Mobile extends StatelessWidget {
  const _Mobile();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6.0),
      child: BlocBuilder<ShpGoodsBloc, ShpGoodsState>(
        builder: (context, state) {
          if (state is ShpGoodsLoadingState || state is ShpGoodsInitial) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is ShpGoodsErrorState) {
            return _ErrorView(message: state.error);
          }
          if (state is ShpGoodsLoadedState) {
            if (state.goods.isEmpty) {
              return _EmptyView(
                title: AppLocalizations.of(context)!.items,
              );
            }
            return Column(
              children: [
                _SummaryStrip(goods: state.goods, compact: true),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    itemCount: state.goods.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    // Note: On mobile we let the card size itself naturally.
                    itemBuilder: (context, i) =>
                        _GoodsCard(good: state.goods[i], compact: true),
                  ),
                ),
              ],
            );
          }
          return const SizedBox();
        },
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// DESKTOP / TABLET
// ═══════════════════════════════════════════════════════════════════
class _Desktop extends StatelessWidget {
  const _Desktop();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ShpGoodsBloc, ShpGoodsState>(
      builder: (context, state) {
        if (state is ShpGoodsLoadingState || state is ShpGoodsInitial) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is ShpGoodsErrorState) {
          return _ErrorView(message: state.error);
        }
        if (state is ShpGoodsLoadedState) {
          if (state.goods.isEmpty) {
            return _EmptyView(
              title: AppLocalizations.of(context)!.items,
            );
          }
          return Column(
            children: [
              _SummaryStrip(goods: state.goods, compact: false),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 400,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    // FIX: Use mainAxisExtent instead of childAspectRatio.
                    // This guarantees the card is 295px tall, exactly enough
                    // to fit the content without overflowing.
                    mainAxisExtent: 295,
                  ),
                  itemCount: state.goods.length,
                  itemBuilder: (context, i) =>
                      _GoodsCard(good: state.goods[i], compact: false),
                ),
              ),
            ],
          );
        }
        return const SizedBox();
      },
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// SUMMARY STRIP (Top)
// ═══════════════════════════════════════════════════════════════════
class _SummaryStrip extends StatelessWidget {
  final List<GoodsModel> goods;
  final bool compact;

  const _SummaryStrip({required this.goods, required this.compact});

  static double _d(String v) => double.tryParse(v) ?? 0.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final totalQty = goods.fold<int>(0, (s, g) => s + g.itemQty);
    final totalCbm = goods.fold<double>(0, (s, g) => s + _d(g.totalCbm));
    final totalWeight = goods.fold<double>(0, (s, g) => s + _d(g.itemWeight));

    return Container(
      margin: EdgeInsets.fromLTRB(compact ? 12 : 16, compact ? 8 : 12, compact ? 12 : 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: scheme.primaryContainer.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.primary.withValues(alpha: 0.15)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildStat(context, 'Total Items', '${goods.length}', compact),
          _buildStat(context, 'Total Qty', '$totalQty', compact),
          _buildStat(context, 'Total CBM', totalCbm.toStringAsFixed(3), compact),
          _buildStat(context, 'Total Weight', '${totalWeight.toStringAsFixed(2)} kg', compact),
        ],
      ),
    );
  }

  Widget _buildStat(BuildContext context, String label, String value, bool compact) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: compact ? 10 : 11,
            color: scheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: compact ? 14 : 16,
            fontWeight: FontWeight.w700,
            color: scheme.onSurface,
          ),
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// CARD
// ═══════════════════════════════════════════════════════════════════
class _GoodsCard extends StatelessWidget {
  final GoodsModel good;
  final bool compact;
  const _GoodsCard({required this.good, required this.compact});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.5)),
        boxShadow: [
          BoxShadow(
            color: scheme.shadow.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min, // FIX: Don't force height on mobile
          children: [
            // Top Accent Line
            Container(
              height: 4,
              color: scheme.primary.withValues(alpha: 0.7),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header: Item Name + Category
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              good.itemName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: scheme.onSurface,
                              ),
                            ),
                            const SizedBox(height: 2),
                            // Give description a fixed height so it doesn't push the layout
                            SizedBox(
                              height: 16,
                              child: Text(
                                good.itemDescription.isNotEmpty ? good.itemDescription : ' ',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (good.itemCategory.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        _Chip(label: good.itemCategory, scheme: scheme),
                      ],
                    ],
                  ),

                  const SizedBox(height: 16), // Replaced Spacer with fixed gap

                  // Data Grid
                  Row(
                    children: [
                      Expanded(child: _kv(context, 'Qty', '${good.itemQty} ${good.itemUnit}')),
                      Expanded(child: _kv(context, 'Weight', '${good.itemWeight} kg')),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: _kv(context, 'CBM / unit', good.cbm)),
                      Expanded(child: _kv(context, 'Total CBM', good.totalCbm, highlight: true)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _kv(
                          context,
                          'Dimensions',
                          '${good.itemLength} × ${good.itemWidth} × ${good.itemHeight}',
                          icon: Icons.straighten,
                        ),
                      ),
                      Expanded(
                        child: _kv(
                          context,
                          'Godown',
                          good.godown,
                          icon: Icons.warehouse_outlined,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),
                  Divider(height: 1, color: scheme.outlineVariant.withValues(alpha: 0.4)),
                  const SizedBox(height: 10),

                  // Customer Info
                  Row(
                    children: [
                      Icon(Icons.person_outline, size: 16, color: scheme.primary),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          good.fullName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            color: scheme.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          good.customerCode,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _kv(BuildContext context, String k, String v, {bool highlight = false, IconData? icon}) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 12, color: scheme.onSurfaceVariant),
              const SizedBox(width: 4),
            ],
            Text(
              k,
              style: TextStyle(
                fontSize: 10,
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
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

class _Chip extends StatelessWidget {
  final String label;
  final ColorScheme scheme;
  const _Chip({required this.label, required this.scheme});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: scheme.secondaryContainer,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      label,
      style: TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w600,
        color: scheme.onSecondaryContainer,
      ),
    ),
  );
}

// ═══════════════════════════════════════════════════════════════════
// Empty / Error
// ═══════════════════════════════════════════════════════════════════
class _EmptyView extends StatelessWidget {
  final String title;
  const _EmptyView({required this.title});
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.inventory_2_outlined,
              size: 56,
              color: scheme.onSurfaceVariant.withValues(alpha: 0.5)),
          const SizedBox(height: 12),
          Text(title,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text('No items yet',
              style: TextStyle(
                  fontSize: 13, color: scheme.onSurfaceVariant)),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  const _ErrorView({required this.message});
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline,
                size: 56, color: scheme.error),
            const SizedBox(height: 12),
            Text('Something went wrong',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Text(message,
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 13, color: scheme.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }
}