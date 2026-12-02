import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shipping/Features/Other/responsive_widget.dart';
import 'package:shipping/Features/Widgets/zbutton.dart';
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

// -----------------------------------------------------------------------------
// MOBILE  — minimal: Add-Item button only
// -----------------------------------------------------------------------------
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
          // ── Add Item button (only active action for now) ────────────────
          SizedBox(
            width: double.infinity,
            child: ZOutlineButton(
              icon: Icons.add,
              label: Text(tr.addItem),
              onPressed: () => _openAddForm(context),
            ),
          ),

          // ── Everything else is intentionally disabled until view is
          //    confirmed. Uncomment when ready. ──────────────────────────

          // const SizedBox(height: 12),
          // Expanded(
          //   child: BlocBuilder<ShpGoodsBloc, ShpGoodsState>(
          //     builder: (context, state) {
          //       if (state is ShpGoodsLoadingState || state is ShpGoodsInitial) {
          //         return Center(
          //           child: UniversalShimmer.dataList(
          //             itemCount: 6,
          //             numberOfColumns: 3,
          //           ),
          //         );
          //       }
          //       if (state is ShpGoodsErrorState) {
          //         return _GoodsErrorView(message: state.error);
          //       }
          //       if (state is ShpGoodsLoadedState) {
          //         if (state.goods.isEmpty) {
          //           return Center(
          //             child: NoDataWidget(
          //               title: 'No items found',
          //               message: 'There are no goods matching your filters.',
          //               enableAction: false,
          //             ),
          //           );
          //         }
          //         return ListView.separated(
          //           padding: const EdgeInsets.symmetric(vertical: 8),
          //           itemCount: state.goods.length,
          //           separatorBuilder: (_, _) => const SizedBox(height: 10),
          //           itemBuilder: (context, i) => _GoodsCard(
          //             good: state.goods[i],
          //             compact: true,
          //           ),
          //         );
          //       }
          //       return const SizedBox.shrink();
          //     },
          //   ),
          // ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// DESKTOP / TABLET  — minimal: Add-Item button only
// -----------------------------------------------------------------------------
class _DesktopView extends StatefulWidget {
  const _DesktopView();

  @override
  State<_DesktopView> createState() => _DesktopViewState();
}

class _DesktopViewState extends State<_DesktopView> {
  // ── All previous state (filters, search, reload) disabled for now ──────
  // final TextEditingController _searchCtrl = TextEditingController();

  // @override
  // void initState() {
  //   super.initState();
  //   WidgetsBinding.instance.addPostFrameCallback((_) {
  //     if (mounted) _reload();
  //   });
  // }

  // @override
  // void dispose() {
  //   _searchCtrl.dispose();
  //   super.dispose();
  // }

  // bool get _hasActiveFilters => _searchCtrl.text.trim().isNotEmpty;

  // void _reload() {
  //   context.read<ShpGoodsBloc>().add(LoadGoodsEvent());
  // }

  // void _clearFilters() {
  //   setState(() => _searchCtrl.clear());
  //   _reload();
  // }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final color = Theme.of(context).colorScheme;
    final tr = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Header: title + Add Item only ───────────────────────────────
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
                      'GOODS REGISTERED IN STORAGE',
                      style: textTheme.bodySmall?.copyWith(
                        color: color.outline,
                        fontSize: 11,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),

              // Disabled until view is confirmed:
              // if (_hasActiveFilters) ...[
              //   _GoodsPillButton(
              //     icon: Icons.filter_alt_off_outlined,
              //     label: tr.clearFilters,
              //     onPressed: _clearFilters,
              //   ),
              //   const SizedBox(width: 8),
              // ],
              // _GoodsPillButton(
              //   icon: Icons.refresh,
              //   label: tr.refresh,
              //   onPressed: _reload,
              // ),
              // const SizedBox(width: 8),

              // ── The only active action ─────────────────────────────────
              _GoodsPillButton(
                icon: Icons.add,
                label: tr.addItem,
                onPressed: () => _openAddForm(context),
              ),
            ],
          ),

          // ── Filters / table / list all disabled for now ────────────────
          // const SizedBox(height: 14),
          // _buildFilters(color, textTheme),
          // const SizedBox(height: 12),
          // _buildTableHeader(color, textTheme),
          // const SizedBox(height: 6),
          // Expanded(child: _buildBody(color)),
        ],
      ),
    );
  }

// ── Disabled widgets kept for later (commented) ─────────────────────────
// Widget _buildFilters(ColorScheme color, TextTheme textTheme) { ... }
// Widget _buildTableHeader(ColorScheme color, TextTheme textTheme) { ... }
// Widget _buildBody(ColorScheme color) { ... }
// Widget _buildList(List<GoodsModel> goods, ColorScheme color) { ... }
// void _openDetails(GoodsModel good) { ... }
}

// -----------------------------------------------------------------------------
// SHARED — opens the add form in a dialog
// -----------------------------------------------------------------------------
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

// -----------------------------------------------------------------------------
// REUSABLE HEADER PILL BUTTON (kept — used by Add Item)
// -----------------------------------------------------------------------------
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
    final color = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: widget.onPressed,
      onHover: (value) => setState(() => _hover = value),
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
