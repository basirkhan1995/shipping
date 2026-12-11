import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shipping/Routes/Home/View/Shipments/routes/StorageGoods/storage_goods.dart';
import 'package:shipping/Routes/Home/View/Shipments/routes/Shipping/shipping.dart';
import 'package:shipping/Routes/Home/View/Shipments/routes/GoodsReceipt/view/goods_receipt.dart';
import '../../../../Features/Other/responsive_widget.dart';
import '../../../../Features/Widgets/tab_bar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../Auth/bloc/auth_bloc.dart';
import '../../../Auth/model/user_model.dart';
import 'bloc/shptab_bloc.dart';


class ShippingTabView extends StatelessWidget {
  const ShippingTabView({super.key});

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
    final state = context.watch<AuthBloc>().state;

    if (state is! AuthenticatedState) {
      return const SizedBox();
    }
    final login = state.loginData;

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.only(top: 6.0),
        child: BlocBuilder<ShpTabBloc, ShpTabState>(
          builder: (context, tabState) {
            final tabs = _buildTabs(context, login);

            // Nothing the user can access → show a friendly empty state
            // instead of crashing on `.first` of an empty list.
            if (tabs.isEmpty) {
              return _NoAccessView(
                title: AppLocalizations.of(context)!.hr,
              );
            }

            final availableValues = tabs.map((t) => t.value).toList();
            final selected = availableValues.contains(tabState.tabs)
                ? tabState.tabs
                : availableValues.first;

            return ZTabContainer<ShpTabName>(
              tabs: tabs,
              selectedValue: selected,
              onChanged: (val) =>
                  context.read<ShpTabBloc>().add(ShpOnchangeEvent(val)),
              style: ZTabStyle.rounded,
              tabBarPadding: const EdgeInsets.symmetric(horizontal: 8),
              borderRadius: 0,
              selectedColor: Theme.of(context).colorScheme.primary,
              unselectedTextColor: Theme.of(context).colorScheme.secondary,
              selectedTextColor: Theme.of(context).colorScheme.surface,
              tabContainerColor: Theme.of(context).colorScheme.surface,
            );
          },
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// DESKTOP
// ═══════════════════════════════════════════════════════════════════
class _Desktop extends StatelessWidget {
  const _Desktop();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuthBloc>().state;

    if (state is! AuthenticatedState) {
      return const SizedBox();
    }
    final login = state.loginData;

    return Scaffold(
      body: BlocBuilder<ShpTabBloc, ShpTabState>(
        builder: (context, tabState) {
          final tabs = _buildTabs(context, login);

          // Nothing the user can access → show a friendly empty state.
          if (tabs.isEmpty) {
            return _NoAccessView(
              title: AppLocalizations.of(context)!.hr,
            );
          }

          final availableValues = tabs.map((t) => t.value).toList();
          final selected = availableValues.contains(tabState.tabs)
              ? tabState.tabs
              : availableValues.first;

          return ZTabContainer<ShpTabName>(
            title: null,
            description: null,
            tabs: tabs,
            selectedValue: selected,
            onChanged: (val) => context.read<ShpTabBloc>().add(ShpOnchangeEvent(val)),
            style: ZTabStyle.underline,
            tabBarPadding: const EdgeInsets.symmetric(horizontal: 8),
            borderRadius: 0,
            selectedColor: Theme.of(context).colorScheme.primary,
            unselectedTextColor: Theme.of(context).colorScheme.secondary.withValues(alpha: .8),
            selectedTextColor: Theme.of(context).colorScheme.surface,
            tabContainerColor: Theme.of(context).colorScheme.surface,
          );
        },
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// Shared — tab list builder (identical for mobile and desktop)
// ═══════════════════════════════════════════════════════════════════
List<ZTabItem<ShpTabName>> _buildTabs(
    BuildContext context,
    LoginData login,
    ) {
  return <ZTabItem<ShpTabName>>[
    if (login.hasPermission(36) ?? false)
      ZTabItem(
        value: ShpTabName.shipping,
        label: AppLocalizations.of(context)!.shipments,
        screen: const ShipmentsView(),
      ),
    if (login.hasPermission(37) ?? false)
      ZTabItem(
        value: ShpTabName.goodsReceipt,
        label: AppLocalizations.of(context)!.goodsReceipt,
        screen: const GoodsReceiptView(),
      ),

    if (login.hasPermission(37) ?? false)
      ZTabItem(
        value: ShpTabName.items,
        label: AppLocalizations.of(context)!.goods,
        screen: const StorageItemsReportView(),
      ),
  ];
}

// ═══════════════════════════════════════════════════════════════════
// Friendly "no access" routes
// ═══════════════════════════════════════════════════════════════════
class _NoAccessView extends StatelessWidget {
  final String title;
  const _NoAccessView({required this.title});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tr = AppLocalizations.of(context)!;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.lock_outline,
              size: 56,
              color: scheme.onSurfaceVariant.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              tr.noPermissionMessage,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}