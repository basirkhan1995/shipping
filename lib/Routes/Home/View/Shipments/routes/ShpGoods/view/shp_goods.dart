import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shipping/Features/Other/responsive_widget.dart';
import 'package:shipping/Features/Widgets/no_data_widget.dart';
import 'package:shipping/Features/Widgets/shimmer.dart';
import 'package:shipping/Features/Widgets/zbutton.dart';
import 'package:shipping/Routes/Home/View/Shipments/routes/ShpGoods/model/goods_rece_model.dart';
import 'package:shipping/Routes/Home/View/Shipments/routes/ShpGoods/view/shp_goods_form.dart';
import 'package:shipping/l10n/app_localizations.dart';
import '../bloc/shp_goods_bloc.dart';

class ShpGoodsView extends StatelessWidget {
  const ShpGoodsView({super.key});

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
      value: context.read<ShpGoodsBloc>(),
      child: const ShpGoodsForm(),
    ),
  );
}

/// Opens the form in edit mode: pre-fills the ID and triggers fetch.
void _openEditForm(BuildContext context, int receivingNo) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => BlocProvider.value(
      value: context.read<ShpGoodsBloc>(),
      child: ShpGoodsForm(initialId: receivingNo),
    ),
  );
}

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

/// Stateful so we can cache the last list and keep showing it while the
/// bloc is busy with a form-only operation (row tap → fetch-by-id).
class _MobileListBody extends StatefulWidget {
  const _MobileListBody();

  @override
  State<_MobileListBody> createState() => _MobileListBodyState();
}

class _MobileListBodyState extends State<_MobileListBody> {
  List<GoodsReceivingModel>? _cache;

  void _reload() =>
      context.read<ShpGoodsBloc>().add(const LoadGoodsEvent());

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ShpGoodsBloc, ShpGoodsState>(
      listener: (context, state) {
        if (state is ShpGoodsReceivingsLoadedState) {
          _cache = state.receivings;
        }
      },
      builder: (context, state) {
        // List-only loading: shimmer
        if (state is ShpGoodsInitial ||
            state is ShpGoodsReceivingsLoadingState) {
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

        // Prefer live list; otherwise fall back to the cached one.
        final list = (state is ShpGoodsReceivingsLoadedState)
            ? state.receivings
            : _cache;

        if (list == null) {
          // No cache yet and no list state — nothing sensible to show.
          return const SizedBox.shrink();
        }

        if (list.isEmpty) {
          return const Center(
            child: NoDataWidget(
              title: 'No receipts',
              message: 'There are no goods receipts yet.',
              enableAction: false,
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: list.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, i) {
            final r = list[i];
            return InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => _openEditForm(context, r.receivingNo),
              child: _ReceiptCard(receipt: r),
            );
          },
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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ShpGoodsBloc>().add(const LoadGoodsEvent());
      }
    });
  }

  void _reload() => context.read<ShpGoodsBloc>().add(const LoadGoodsEvent());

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
          Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr.items.toUpperCase(),
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                      ),
                    ),
                    Text(
                      'GOODS RECEIPTS REGISTERED IN STORAGE',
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
                onPressed: () => _openAddForm(context),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _buildTableHeader(color, textTheme),
          const SizedBox(height: 6),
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
          SizedBox(width: 100, child: Text(tr.receiptNo.toUpperCase(), style: style)),
          SizedBox(width: 200, child: Text(tr.customer.toUpperCase(), style: style)),
          SizedBox(width: 150, child: Text(tr.referralCode.toUpperCase(), style: style)),
          Expanded(child: Text(tr.remark.toUpperCase(), style: style)),
          SizedBox(
            width: 100,
            child: Text(tr.totalQty.toUpperCase(), style: style, textAlign: TextAlign.center),
          ),
          SizedBox(
            width: 120,
            child: Text(tr.totalCbm.toUpperCase(), style: style, textAlign: TextAlign.center),
          ),
          SizedBox(
            width: 130,
            child: Text(tr.totalWeight.toUpperCase(), style: style, textAlign: TextAlign.center),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(ColorScheme color) {
    return BlocConsumer<ShpGoodsBloc, ShpGoodsState>(
      listener: (context, state) {
        if (state is ShpGoodsReceivingsLoadedState) {
          _cache = state.receivings;
        }
      },
      builder: (context, state) {

        if (state is ShpGoodsInitial ||
            state is ShpGoodsReceivingsLoadingState) {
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

        final list = (state is ShpGoodsReceivingsLoadedState)
            ? state.receivings
            : _cache;

        if (list == null) {
          return const SizedBox.shrink();
        }

        if (list.isEmpty) {
          return const Center(
            child: NoDataWidget(
              title: 'No receipts',
              message: 'There are no goods receipts yet.',
              enableAction: false,
            ),
          );
        }

        return _buildList(list, color);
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
// ROW — no trailing 3-dot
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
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
          cell(receipt.totalQty,
              width: 100, align: TextAlign.center, weight: FontWeight.bold),
          cell(receipt.totalCbm,
              width: 120, align: TextAlign.center, weight: FontWeight.w700,
              textColor: color.primary),
          cell('${receipt.totalWeight} kg',
              width: 130, align: TextAlign.center, weight: FontWeight.w700),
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
class _GoodsPillButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  const _GoodsPillButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  State<_GoodsPillButton> createState() => _GoodsPillButtonState();
}

class _GoodsPillButtonState extends State<_GoodsPillButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final color     = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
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
          border: Border.all(
            color: color.outlineVariant.withValues(alpha: .3),
          ),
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
              ),
            ),
          ],
        ),
      ),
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