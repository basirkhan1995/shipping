 import 'package:flutter/material.dart';
class ShpGoodsView extends StatelessWidget {
  const ShpGoodsView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }
}

// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:shipping/Features/Other/responsive_widget.dart';
// import 'package:shipping/Features/Widgets/search_field.dart';
// import 'package:shipping/Features/Widgets/no_data_widget.dart';
// import 'package:shipping/Features/Widgets/shimmer.dart';
// import 'package:shipping/Features/Widgets/zbutton.dart';
// import 'package:shipping/Routes/Home/View/Shipments/routes/ShpGoods/view/shp_goods_form.dart';
// import 'package:shipping/l10n/app_localizations.dart';
// import '../../../../../../../Features/Other/zdropdown.dart';
// import '../../../../../../Auth/bloc/auth_bloc.dart';
// import '../bloc/shp_goods_bloc.dart';
// import '../model/shp_goods_model.dart';
//
// class ShpGoodsView extends StatelessWidget {
//   const ShpGoodsView({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return const ResponsiveLayout(
//       mobile: _MobileView(),
//       tablet: _DesktopView(),
//       desktop: _DesktopView(),
//     );
//   }
// }
//
// // -----------------------------------------------------------------------------
// // MOBILE  —  NO Scaffold (lives inside ShippingTabView's Scaffold)
// // -----------------------------------------------------------------------------
//
// class _MobileView extends StatelessWidget {
//   const _MobileView();
//
//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//       child: BlocBuilder<ShpGoodsBloc, ShpGoodsState>(
//         builder: (context, state) {
//           if (state is ShpGoodsLoadingState || state is ShpGoodsInitial) {
//             return Center(
//               child: UniversalShimmer.dataList(
//                 itemCount: 6,
//                 numberOfColumns: 3,
//               ),
//             );
//           }
//           if (state is ShpGoodsErrorState) {
//             return _GoodsErrorView(message: state.error);
//           }
//           if (state is ShpGoodsLoadedState) {
//             if (state.goods.isEmpty) {
//               return Center(
//                 child: NoDataWidget(
//                   title: 'No items found',
//                   message: 'There are no goods matching your filters.',
//                   enableAction: false,
//                 ),
//               );
//             }
//             return ListView.separated(
//               padding: const EdgeInsets.symmetric(vertical: 8),
//               itemCount: state.goods.length,
//               separatorBuilder: (_, _) => const SizedBox(height: 10),
//               itemBuilder: (context, i) => _GoodsCard(
//                 good: state.goods[i],
//                 compact: true,
//               ),
//             );
//           }
//           return const SizedBox.shrink();
//         },
//       ),
//     );
//   }
// }
//
// // -----------------------------------------------------------------------------
// // DESKTOP / TABLET  —  NO Scaffold
// // -----------------------------------------------------------------------------
//
// class _DesktopView extends StatefulWidget {
//   const _DesktopView();
//
//   @override
//   State<_DesktopView> createState() => _DesktopViewState();
// }
//
// class _DesktopViewState extends State<_DesktopView> {
//   final TextEditingController _searchCtrl = TextEditingController();
//
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (mounted) _reload();
//     });
//   }
//
//   @override
//   void dispose() {
//     _searchCtrl.dispose();
//     super.dispose();
//   }
//
//   bool get _hasActiveFilters => _searchCtrl.text.trim().isNotEmpty;
//
//   void _reload() {
//   //  context.read<ShpGoodsBloc>().add(LoadGoodsEvent());
//   }
//
//   void _clearFilters() {
//     setState(() => _searchCtrl.clear());
//     _reload();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final color = Theme.of(context).colorScheme;
//     final textTheme = Theme.of(context).textTheme;
//     final authState = context.watch<AuthBloc>().state;
//
//     if (authState is! AuthenticatedState) {
//       return const SizedBox.shrink();
//     }
//
//     return Padding(
//       padding: const EdgeInsets.all(8),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.stretch,
//         children: [
//           _buildHeader(textTheme, color),
//           const SizedBox(height: 14),
//           _buildFilters(color, textTheme),
//           const SizedBox(height: 12),
//           _buildTableHeader(color, textTheme),
//           const SizedBox(height: 6),
//           // IMPORTANT: bound the list to the remaining height
//           Expanded(child: _buildBody(color)),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildHeader(TextTheme textTheme, ColorScheme color) {
//     final tr = AppLocalizations.of(context)!;
//     return Row(
//       children: [
//         Expanded(
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 tr.items.toUpperCase(),
//                 style: textTheme.titleLarge?.copyWith(
//                   fontWeight: FontWeight.w600,
//                   letterSpacing: 1,
//                 ),
//               ),
//               Text(
//                 'GOODS REGISTERED IN STORAGE',
//                 style: textTheme.bodySmall?.copyWith(
//                   color: color.outline,
//                   fontSize: 11,
//                   letterSpacing: 1,
//                 ),
//               ),
//             ],
//           ),
//         ),
//         if (_hasActiveFilters) ...[
//           _GoodsPillButton(
//             icon: Icons.filter_alt_off_outlined,
//             label: tr.clearFilters,
//             onPressed: _clearFilters,
//           ),
//           const SizedBox(width: 8),
//         ],
//         _GoodsPillButton(
//           icon: Icons.refresh,
//           label: tr.refresh,
//           onPressed: _reload,
//         ),
//         const SizedBox(width: 8),
//         _GoodsPillButton(
//           icon: Icons.add,
//           label: tr.addItem,
//           onPressed: () {
//             showDialog(
//               context: context,
//               barrierDismissible: false,
//               builder: (_) => BlocProvider.value(
//                 value: context.read<ShpGoodsBloc>(),
//                 child: const ShpGoodsForm(),
//               ),
//             );
//           },
//         ),
//       ],
//     );
//   }
//
//   Widget _buildFilters(ColorScheme color, TextTheme textTheme) {
//     return Row(
//       crossAxisAlignment: CrossAxisAlignment.end,
//       children: [
//         Expanded(
//           flex: 6,
//           child: ReusableSearchBar(
//             height: 41,
//             controller: _searchCtrl,
//             onChanged: (_) {
//               setState(() {});
//               _reload();
//             },
//           ),
//         ),
//         const SizedBox(width: 8),
//         Expanded(
//           flex: 3,
//           child: ZDropdown<String>(
//             title: AppLocalizations.of(context)!.filterByStatus,
//             items: const ['all', 'electronics', 'general'],
//             selectedItem: 'all',
//             initialValue: 'All',
//             itemLabel: (v) => v,
//             height: 40,
//             onItemSelected: (_) {},
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildTableHeader(ColorScheme color, TextTheme textTheme) {
//     final tr = AppLocalizations.of(context)!;
//     final style = textTheme.titleSmall?.copyWith(
//       letterSpacing: 0.8,
//       fontSize: 13,
//       fontWeight: FontWeight.bold,
//     );
//
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
//       decoration: BoxDecoration(
//         border: Border(
//           bottom: BorderSide(color: color.primary, width: 1.3),
//         ),
//       ),
//       child: Row(
//         children: [
//           SizedBox(
//             width: 180,
//             child: Text(tr.item.toUpperCase(), style: style),
//           ),
//           Expanded(
//             child: Text(tr.description.toUpperCase(), style: style),
//           ),
//           SizedBox(
//             width: 110,
//             child: Text(
//               tr.qty.toUpperCase(),
//               textAlign: TextAlign.center,
//               style: style,
//             ),
//           ),
//           SizedBox(
//             width: 100,
//             child: Text(
//               tr.weight.toUpperCase(),
//               textAlign: TextAlign.end,
//               style: style,
//             ),
//           ),
//           SizedBox(
//             width: 100,
//             child: Text(
//               tr.cbm.toUpperCase(),
//               textAlign: TextAlign.end,
//               style: style,
//             ),
//           ),
//           SizedBox(
//             width: 130,
//             child: Text(
//               tr.storage.toUpperCase(),
//               textAlign: TextAlign.end,
//               style: style,
//             ),
//           ),
//           const SizedBox(width: 40),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildBody(ColorScheme color) {
//     return BlocBuilder<ShpGoodsBloc, ShpGoodsState>(
//       builder: (context, state) {
//         if (state is ShpGoodsLoadingState || state is ShpGoodsInitial) {
//           return Center(
//             child: UniversalShimmer.dataList(
//               itemCount: 8,
//               numberOfColumns: 7,
//             ),
//           );
//         }
//         if (state is ShpGoodsErrorState) {
//           return _GoodsErrorView(message: state.error, onRetry: _reload);
//         }
//         if (state is ShpGoodsLoadedState) {
//           if (state.goods.isEmpty) {
//             return Center(
//               child: NoDataWidget(
//                 title: 'No items found',
//                 message: 'There are no goods matching your filters.',
//                 enableAction: false,
//               ),
//             );
//           }
//           return _buildList(state.goods, color);
//         }
//         return const SizedBox.shrink();
//       },
//     );
//   }
//
//   Widget _buildList(List<GoodsModel> goods, ColorScheme color) {
//     final hoverColor =
//     Theme.of(context).colorScheme.primary.withValues(alpha: .07);
//
//     return ListView.separated(
//       physics: const AlwaysScrollableScrollPhysics(),
//       itemCount: goods.length,
//       separatorBuilder: (_, _) => Divider(
//         height: 1,
//         color: color.outlineVariant.withValues(alpha: .2),
//       ),
//       itemBuilder: (context, index) {
//         final good = goods[index];
//         return Material(
//           color: index.isOdd
//               ? color.outline.withValues(alpha: .045)
//               : Colors.transparent,
//           child: InkWell(
//             hoverColor: hoverColor,
//             highlightColor: hoverColor,
//             splashColor: hoverColor,
//             onTap: () => _openDetails(good),
//             child: _GoodsRowWidget(
//               good: good,
//               onView: () => _openDetails(good),
//             ),
//           ),
//         );
//       },
//     );
//   }
//
//   void _openDetails(GoodsModel good) {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       showDragHandle: true,
//       backgroundColor: Theme.of(context).colorScheme.surface,
//       builder: (_) => _GoodsDetailsSheet(good: good),
//     );
//   }
// }
//
// // -----------------------------------------------------------------------------
// // GOODS ROW — MUST be height-bounded and use mainAxisSize.min on all Columns
// // -----------------------------------------------------------------------------
//
// class _GoodsRowWidget extends StatelessWidget {
//   final GoodsModel good;
//   final VoidCallback onView;
//
//   const _GoodsRowWidget({required this.good, required this.onView});
//
//   @override
//   Widget build(BuildContext context) {
//     final color = Theme.of(context).colorScheme;
//     final textTheme = Theme.of(context).textTheme;
//
//     Widget cell(
//         String value, {
//           double? width,
//           TextAlign align = TextAlign.start,
//           FontWeight? weight,
//           Color? textColor,
//         }) {
//       final child = Text(
//         value.isEmpty ? '—' : value,
//         maxLines: 1,
//         overflow: TextOverflow.ellipsis,
//         textAlign: align,
//         style: textTheme.bodySmall?.copyWith(
//           fontWeight: weight,
//           fontSize: 13,
//           color: textColor ?? color.onSurface,
//         ),
//       );
//
//       return width == null
//           ? Expanded(child: child)
//           : SizedBox(width: width, child: child);
//     }
//
//     // FIX 1: Wrap content in a bounded-height container so inner Columns
//     //        don't try to fill infinite height from the ListView.
//     // FIX 2: Every Column here has mainAxisSize: MainAxisSize.min.
//     // FIX 3: No Expanded inside a Column (which was the real crash).
//     return SizedBox(
//       height: 56,
//       child: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 10),
//         child: Row(
//           crossAxisAlignment: CrossAxisAlignment.center,
//           children: [
//             // ITEM NAME + CUSTOMER
//             SizedBox(
//               width: 180,
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     good.itemName,
//                     maxLines: 1,
//                     overflow: TextOverflow.ellipsis,
//                     style: textTheme.bodySmall?.copyWith(
//                       fontWeight: FontWeight.w600,
//                       fontSize: 13,
//                       color: color.onSurface,
//                     ),
//                   ),
//                   Text(
//                     good.fullName,
//                     maxLines: 1,
//                     overflow: TextOverflow.ellipsis,
//                     style: textTheme.bodySmall?.copyWith(
//                       fontSize: 11,
//                       color: color.onSurfaceVariant,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//
//             // DESCRIPTION + CATEGORY (plain Text — NOT an Expanded inside a Column)
//             Expanded(
//               child: Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 6),
//                 child: Row(
//                   children: [
//                     Flexible(
//                       child: Text(
//                         good.itemDescription.isEmpty
//                             ? '—'
//                             : good.itemDescription,
//                         maxLines: 1,
//                         overflow: TextOverflow.ellipsis,
//                         style: textTheme.bodySmall?.copyWith(
//                           fontSize: 13,
//                           color: color.onSurface,
//                         ),
//                       ),
//                     ),
//                     const SizedBox(width: 6),
//                     _Chip(label: good.itemCategory, scheme: color),
//                   ],
//                 ),
//               ),
//             ),
//
//             cell(
//               '${good.itemQty} ${good.itemUnit}',
//               width: 110,
//               align: TextAlign.center,
//               weight: FontWeight.bold,
//             ),
//             cell(
//               '${good.itemWeight} kg',
//               width: 100,
//               align: TextAlign.end,
//               weight: FontWeight.w700,
//             ),
//             cell(
//               good.totalCbm,
//               width: 100,
//               align: TextAlign.end,
//               weight: FontWeight.w700,
//               textColor: color.primary,
//             ),
//             cell(
//               good.godown,
//               width: 130,
//               align: TextAlign.end,
//             ),
//             SizedBox(
//               width: 40,
//               child: IconButton(
//                 tooltip: 'View',
//                 icon: Icon(
//                   Icons.more_vert,
//                   size: 18,
//                   color: color.onSurfaceVariant,
//                 ),
//                 onPressed: onView,
//                 padding: EdgeInsets.zero,
//                 constraints: const BoxConstraints(),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// // -----------------------------------------------------------------------------
// // MOBILE CARD — unchanged from before
// // -----------------------------------------------------------------------------
//
// class _GoodsCard extends StatelessWidget {
//   final GoodsModel good;
//   final bool compact;
//
//   const _GoodsCard({required this.good, required this.compact});
//
//   @override
//   Widget build(BuildContext context) {
//     final scheme = Theme.of(context).colorScheme;
//
//     return Container(
//       decoration: BoxDecoration(
//         color: scheme.surface,
//         borderRadius: BorderRadius.circular(10),
//         border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.5)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Container(height: 5, color: scheme.primary.withValues(alpha: 0.7)),
//           Padding(
//             padding: const EdgeInsets.all(16),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Row(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//                           Text(
//                             good.itemName,
//                             maxLines: 1,
//                             overflow: TextOverflow.ellipsis,
//                             style: TextStyle(
//                               fontSize: 16,
//                               fontWeight: FontWeight.w700,
//                               color: scheme.onSurface,
//                             ),
//                           ),
//                           const SizedBox(height: 2),
//                           Text(
//                             good.itemDescription.isNotEmpty
//                                 ? good.itemDescription
//                                 : ' ',
//                             maxLines: 1,
//                             overflow: TextOverflow.ellipsis,
//                             style: TextStyle(
//                               fontSize: 11,
//                               color: scheme.onSurfaceVariant,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                     if (good.itemCategory.isNotEmpty) ...[
//                       const SizedBox(width: 8),
//                       _Chip(label: good.itemCategory, scheme: scheme),
//                     ],
//                   ],
//                 ),
//                 const SizedBox(height: 16),
//                 Row(
//                   children: [
//                     Expanded(
//                       child: _kv(context, 'Qty',
//                           '${good.itemQty} ${good.itemUnit}'),
//                     ),
//                     Expanded(
//                       child: _kv(context, 'Weight', '${good.itemWeight} kg'),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 12),
//                 Row(
//                   children: [
//                     Expanded(child: _kv(context, 'CBM / unit', good.cbm)),
//                     Expanded(
//                       child: _kv(context, 'Total CBM', good.totalCbm,
//                           highlight: true),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 12),
//                 Row(
//                   children: [
//                     Expanded(
//                       child: _kv(
//                         context,
//                         'Dimensions',
//                         '${good.itemLength} × ${good.itemWidth} × ${good.itemHeight}',
//                         icon: Icons.straighten,
//                       ),
//                     ),
//                     Expanded(
//                       child: _kv(context, 'Godown', good.godown,
//                           icon: Icons.warehouse_outlined),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 12),
//                 Divider(
//                   height: 1,
//                   color: scheme.outlineVariant.withValues(alpha: 0.4),
//                 ),
//                 const SizedBox(height: 10),
//                 Row(
//                   children: [
//                     Icon(Icons.person_outline,
//                         size: 16, color: scheme.primary),
//                     const SizedBox(width: 6),
//                     Expanded(
//                       child: Text(
//                         good.fullName,
//                         maxLines: 1,
//                         overflow: TextOverflow.ellipsis,
//                         style: TextStyle(
//                           fontSize: 13,
//                           color: scheme.onSurface,
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                     ),
//                     Container(
//                       padding: const EdgeInsets.symmetric(
//                           horizontal: 6, vertical: 2),
//                       decoration: BoxDecoration(
//                         color: scheme.surfaceContainerHighest,
//                         borderRadius: BorderRadius.circular(4),
//                       ),
//                       child: Text(
//                         good.customerCode,
//                         style: TextStyle(
//                           fontSize: 10,
//                           fontWeight: FontWeight.w700,
//                           color: scheme.onSurfaceVariant,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _kv(
//       BuildContext context,
//       String k,
//       String v, {
//         bool highlight = false,
//         IconData? icon,
//       }) {
//     final scheme = Theme.of(context).colorScheme;
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         Row(
//           children: [
//             if (icon != null) ...[
//               Icon(icon, size: 12, color: scheme.onSurfaceVariant),
//               const SizedBox(width: 4),
//             ],
//             Text(
//               k,
//               style: TextStyle(
//                 fontSize: 10,
//                 color: scheme.onSurfaceVariant,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//           ],
//         ),
//         const SizedBox(height: 2),
//         Text(
//           v,
//           maxLines: 1,
//           overflow: TextOverflow.ellipsis,
//           style: TextStyle(
//             fontSize: 13,
//             fontWeight: highlight ? FontWeight.w700 : FontWeight.w600,
//             color: highlight ? scheme.primary : scheme.onSurface,
//           ),
//         ),
//       ],
//     );
//   }
// }
//
// class _Chip extends StatelessWidget {
//   final String label;
//   final ColorScheme scheme;
//   const _Chip({required this.label, required this.scheme});
//
//   @override
//   Widget build(BuildContext context) => Container(
//     padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
//     decoration: BoxDecoration(
//       color: scheme.secondaryContainer,
//       borderRadius: BorderRadius.circular(20),
//     ),
//     child: Text(
//       label,
//       style: TextStyle(
//         fontSize: 10,
//         fontWeight: FontWeight.w600,
//         color: scheme.onSecondaryContainer,
//       ),
//     ),
//   );
// }
//
// // -----------------------------------------------------------------------------
// // HEADER PILL BUTTON
// // -----------------------------------------------------------------------------
//
// class _GoodsPillButton extends StatefulWidget {
//   final IconData icon;
//   final String label;
//   final VoidCallback onPressed;
//
//   const _GoodsPillButton({
//     required this.icon,
//     required this.label,
//     required this.onPressed,
//   });
//
//   @override
//   State<_GoodsPillButton> createState() => _GoodsPillButtonState();
// }
//
// class _GoodsPillButtonState extends State<_GoodsPillButton> {
//   bool _hover = false;
//
//   @override
//   Widget build(BuildContext context) {
//     final color = Theme.of(context).colorScheme;
//     final textTheme = Theme.of(context).textTheme;
//
//     return InkWell(
//       onTap: widget.onPressed,
//       onHover: (value) => setState(() => _hover = value),
//       borderRadius: BorderRadius.circular(20),
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 120),
//         height: 34,
//         padding: const EdgeInsets.symmetric(horizontal: 12),
//         decoration: BoxDecoration(
//           color: _hover
//               ? color.primary.withValues(alpha: .08)
//               : color.surfaceContainerLow,
//           borderRadius: BorderRadius.circular(20),
//           border: Border.all(
//             color: color.outlineVariant.withValues(alpha: .3),
//           ),
//         ),
//         child: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Icon(widget.icon, size: 16, color: color.primary),
//             const SizedBox(width: 6),
//             Text(
//               widget.label,
//               style: textTheme.labelMedium?.copyWith(
//                 fontSize: 12,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// // -----------------------------------------------------------------------------
// // DETAILS SHEET
// // -----------------------------------------------------------------------------
//
// class _GoodsDetailsSheet extends StatelessWidget {
//   final GoodsModel good;
//   const _GoodsDetailsSheet({required this.good});
//
//   @override
//   Widget build(BuildContext context) {
//     final scheme = Theme.of(context).colorScheme;
//     final text = Theme.of(context).textTheme;
//
//     return DraggableScrollableSheet(
//       expand: false,
//       initialChildSize: 0.6,
//       minChildSize: 0.4,
//       maxChildSize: 0.9,
//       builder: (context, scrollController) {
//         return Padding(
//           padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
//           child: ListView(
//             controller: scrollController,
//             children: [
//               Text(
//                 good.itemName,
//                 style: text.titleLarge?.copyWith(
//                   fontWeight: FontWeight.w700,
//                 ),
//               ),
//               const SizedBox(height: 4),
//               Text(
//                 good.itemDescription,
//                 style: TextStyle(color: scheme.onSurfaceVariant),
//               ),
//               const SizedBox(height: 16),
//               _row('Customer', good.fullName),
//               _row('Customer Code', good.customerCode),
//               _row('Category', good.itemCategory),
//               _row('Qty', '${good.itemQty} ${good.itemUnit}'),
//               _row('Weight', '${good.itemWeight} kg'),
//               _row('CBM / unit', good.cbm),
//               _row('Total CBM', good.totalCbm),
//               _row(
//                 'Dimensions',
//                 '${good.itemLength} × ${good.itemWidth} × ${good.itemHeight}',
//               ),
//               _row('Godown', good.godown),
//             ],
//           ),
//         );
//       },
//     );
//   }
//
//   Widget _row(String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 6),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           SizedBox(
//             width: 130,
//             child: Text(
//               label,
//               style: TextStyle(
//                 color: Colors.grey.shade600,
//                 fontSize: 12,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ),
//           Expanded(
//             child: Text(
//               value.isEmpty ? '—' : value,
//               style: const TextStyle(fontSize: 13),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// // -----------------------------------------------------------------------------
// // ERROR VIEW
// // -----------------------------------------------------------------------------
//
// class _GoodsErrorView extends StatelessWidget {
//   final String message;
//   final VoidCallback? onRetry;
//
//   const _GoodsErrorView({required this.message, this.onRetry});
//
//   @override
//   Widget build(BuildContext context) {
//     final color = Theme.of(context).colorScheme;
//     return Center(
//       child: Padding(
//         padding: const EdgeInsets.all(24),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Icon(Icons.error_outline, size: 44, color: color.error),
//             const SizedBox(height: 12),
//             Text(
//               message,
//               textAlign: TextAlign.center,
//               style: TextStyle(color: color.onSurfaceVariant),
//             ),
//             if (onRetry != null) ...[
//               const SizedBox(height: 16),
//               ZOutlineButton(
//                 label: const Text('Try again'),
//                 icon: Icons.refresh,
//                 onPressed: onRetry!,
//               ),
//             ],
//           ],
//         ),
//       ),
//     );
//   }
// }