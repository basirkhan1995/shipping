import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shipping/Routes/Home/View/Stakeholder/bloc/stakeholder_bloc.dart';
import 'package:shipping/Routes/Home/View/Stakeholder/model/stk_model.dart';
import '../../../../../../../../Features/Date/z_generic_date.dart';
import '../../../../../../../../Features/Date/z_range_picker.dart';
import '../../../../../../../Features/Date/shamsi_converter.dart';
import '../../../../../../../Features/Other/generic_textfield.dart';
import '../../../../../../../Features/Other/responsive_widget.dart';
import '../../../../../../../Features/Widgets/extensions.dart';
import '../../../../../../../Features/Widgets/no_data_widget.dart';
import '../../../../../../../Features/Widgets/utils.dart';
import '../../../../../../../Features/Widgets/zbutton.dart';
import '../../../../../../../Features/Widgets/zdragable_sheet.dart';
import '../../../../../../../Features/Widgets/ztextfield.dart';
import '../../../../../../../l10n/Bloc/localizations_bloc.dart';
import '../../../../../../../l10n/app_localizations.dart';
import '../../../../Settings/View/Company/Branches/features/branch_drop.dart';
import '../../../../Settings/View/Company/CompanyProfile/bloc/company_profile_bloc.dart';
import '../../../../Stock/Purchase/new_purchase.dart';
import '../../../../Stock/Sale/new_sale.dart';
import '../bloc/order_report_bloc.dart';


class OrderReportView extends StatelessWidget {
  final String? orderName;
  const OrderReportView({super.key,this.orderName});

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      mobile: _Mobile(orderName),
      tablet: _Tablet(orderName),
      desktop: _Desktop(orderName),
    );
  }
}

class _Mobile extends StatefulWidget {
  final String? orderName;
  const _Mobile(this.orderName);

  @override
  State<_Mobile> createState() => _MobileState();
}

class _MobileState extends State<_Mobile> {
  late String fromDate;
  late String toDate;
  int? branchId;
  int? customerId;
  final _personController = TextEditingController();
  final filterPersonController = TextEditingController();
  final orderId = TextEditingController();

  String? myLocale;
  String? baseCcy;

  @override
  void initState() {
    super.initState();
    baseCcy = _getBaseCurrency();
    fromDate = DateTime.now().toFormattedDate();
    toDate = DateTime.now().toFormattedDate();
    myLocale = context.read<LocalizationBloc>().state.languageCode;
    context.read<OrderReportBloc>().add(ResetOrderReportEvent());
  }

  @override
  void dispose() {
    _personController.dispose();
    filterPersonController.dispose();
    orderId.dispose();
    super.dispose();
  }

  bool get hasFilter {
    return branchId != null || customerId != null || _personController.text.isNotEmpty || orderId.text.isNotEmpty;
  }

  String? _getBaseCurrency() {
    try {
      final companyState = context.read<CompanyProfileBloc>().state;
      if (companyState is CompanyProfileLoadedState) {
        return companyState.company.comLocalCcy;
      }
      return "";
    } catch (e) {
      return "";
    }
  }

  String header(String? orderName) {
    final tr = AppLocalizations.of(context)!;
    if (orderName == null) return "";
    switch (orderName) {
      case "Purchase":
        return "${tr.purchase} ${tr.invoice}";
      case "Sale":
        return "${tr.sale} ${tr.invoice}";
      default:
        return "";
    }
  }

  void _clearFilters() {
    setState(() {
      customerId = null;
      branchId = null;
      orderId.clear();
      _personController.clear();
      filterPersonController.clear();
      fromDate = DateTime.now().toFormattedDate();
      toDate = DateTime.now().toFormattedDate();
    });
    context.read<OrderReportBloc>().add(ResetOrderReportEvent());
  }

  void _showFilterBottomSheet() {
    final tr = AppLocalizations.of(context)!;
    final color = Theme.of(context).colorScheme;

    ZDraggableSheet.show(
      context: context,
      title: tr.filters,
      estimatedContentHeight: 500,
      bodyBuilder: (context, scrollController) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return ListView(
              controller: scrollController,
              children: [
                const SizedBox(height: 8),

                /// 🔹 Party Selection
                GenericTextField<StakeholdersModel, StakeholderBloc, StakeholderState>(
                  key: const ValueKey('filter_person_field'),
                  controller: filterPersonController,
                  title: tr.party,
                  hintText: tr.party,
                  bloc: context.read<StakeholderBloc>(),
                  fetchAllFunction: (bloc) => bloc.add(GetStakeholdersEvent()),
                  searchFunction: (bloc, query) => bloc.add(GetStakeholdersEvent(search: query)),
                  showAllOption: true,
                  allOption: StakeholdersModel(
                    perId: null,
                    perName: tr.all,
                    perLastName: '',
                  ),
                  itemBuilder: (context, ind) {
                    if (ind.perId == null) {
                      return Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          tr.all,
                          style: TextStyle(
                            color: color.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      );
                    }
                    return Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        "${ind.perName ?? ''} ${ind.perLastName ?? ''}",
                      ),
                    );
                  },
                  itemToString: (individual) =>
                  "${individual.perName} ${individual.perLastName}",
                  stateToLoading: (state) =>
                  state is GetStakeholdersLoadingState,
                  stateToItems: (state) {
                    if (state is GetStakeholdersSuccessState) {
                      return state.stakeholders;
                    }
                    return [];
                  },
                  onSelected: (value) {
                    setSheetState(() {
                      customerId = value.perId;
                    });
                  },
                  showClearButton: true,
                ),

                const SizedBox(height: 16),

                /// 🔹 Branch Dropdown
                BranchDropdown(
                  showAllOption: true,
                  title: tr.branch,
                  onBranchSelected: (e) {
                    setSheetState(() {
                      branchId = e?.brcId;
                    });
                  },
                ),

                const SizedBox(height: 16),

                /// 🔹 Order ID
                ZTextFieldEntitled(
                  controller: orderId,
                  title: tr.orderId,
                  hint: "#123",
                  inputFormat: [
                    FilteringTextInputFormatter.digitsOnly
                  ],
                ),

                const SizedBox(height: 16),

                /// 🔹 Date Range
                Row(
                  children: [
                    Expanded(
                      child: ZDatePicker(
                        label: tr.fromDate,
                        value: fromDate,
                        onDateChanged: (v) {
                          setSheetState(() {
                            fromDate = v;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ZDatePicker(
                        label: tr.toDate,
                        value: toDate,
                        onDateChanged: (v) {
                          setSheetState(() {
                            toDate = v;
                          });
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                /// 🔹 Buttons
                Row(
                  children: [
                    if (hasFilter)
                      Expanded(
                        child: ZOutlineButton(
                          backgroundHover:
                          Theme.of(context).colorScheme.error,
                          onPressed: () {
                            setSheetState(() {
                              customerId = null;
                              branchId = null;
                              orderId.clear();
                              filterPersonController.clear();
                              fromDate =
                                  DateTime.now().toFormattedDate();
                              toDate =
                                  DateTime.now().toFormattedDate();
                            });

                            setState(() {
                              _personController.clear();
                            });
                          },
                          label: Text(tr.clear),
                        ),
                      ),

                    if (hasFilter)
                      const SizedBox(width: 8),

                    Expanded(
                      child: ZOutlineButton(
                        isActive: true,
                        onPressed: () {
                          Navigator.pop(context);

                          setState(() {
                            if (filterPersonController
                                .text
                                .isNotEmpty) {
                              _personController.text =
                                  filterPersonController.text;
                            }
                          });

                          context.read<OrderReportBloc>().add(
                            LoadOrderReportEvent(
                              fromDate: fromDate,
                              toDate: toDate,
                              branchId: branchId,
                              orderId:
                              int.tryParse(orderId.text),
                              customerId: customerId,
                              orderName: widget.orderName,
                            ),
                          );
                        },
                        label: Text(tr.apply),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final tr = AppLocalizations.of(context)!;
    final color = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: color.surface,
      appBar: AppBar(
        title: Text(header(widget.orderName)),
        titleSpacing: 0,
        actions: [
          if (hasFilter)
            IconButton(
              icon: const Icon(Icons.filter_alt_off),
              onPressed: _clearFilters,
            ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterBottomSheet,
          ),
        ],
      ),
      body: Column(
        children: [
          // Selected Filters Chips
          if (hasFilter)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    if (_personController.text.isNotEmpty)
                      _buildFilterChip(
                        label: _personController.text,
                        color: color.primary,
                        onRemove: () {
                          setState(() {
                            customerId = null;
                            _personController.clear();
                          });
                          if (!hasFilter) {
                            context.read<OrderReportBloc>().add(ResetOrderReportEvent());
                          }
                        },
                      ),
                    if (branchId != null)
                      _buildFilterChip(
                        label: "${tr.branch}: $branchId",
                        color: color.secondary,
                        onRemove: () {
                          setState(() {
                            branchId = null;
                          });
                          if (!hasFilter) {
                            context.read<OrderReportBloc>().add(ResetOrderReportEvent());
                          }
                        },
                      ),
                    if (orderId.text.isNotEmpty)
                      _buildFilterChip(
                        label: "${tr.orderId}: ${orderId.text}",
                        color: color.tertiary,
                        onRemove: () {
                          setState(() {
                            orderId.clear();
                          });
                          if (!hasFilter) {
                            context.read<OrderReportBloc>().add(ResetOrderReportEvent());
                          }
                        },
                      ),
                  ],
                ),
              ),
            ),
          Expanded(
            child: BlocBuilder<OrderReportBloc, OrderReportState>(
              builder: (context, state) {
                if (state is OrderReportInitial) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.receipt_outlined,
                          size: 64,
                          color: color.outline,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          header(widget.orderName),
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Filter and review orders by branch, date, order ID, or party.",
                          textAlign: TextAlign.center,
                          style: TextStyle(color: color.outline),
                        ),
                        const SizedBox(height: 24),
                        ZOutlineButton(
                          isActive: true,
                          onPressed: _showFilterBottomSheet,
                          icon: Icons.filter_list,
                          label: Text(tr.apply),
                        ),
                      ],
                    ),
                  );
                }
                if (state is OrderReportLoadingState) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state is OrderReportErrorState) {
                  return NoDataWidget(
                    title: tr.accessDenied,
                    message: state.error,
                    enableAction: false,
                  );
                }
                if (state is OrderReportLoadedSate) {
                  if (state.orders.isEmpty) {
                    return NoDataWidget(
                      title: tr.noData,
                      message: tr.noDataFound,
                      enableAction: false,
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: state.orders.length,
                    itemBuilder: (context, index) {
                      final ord = state.orders[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: InkWell(
                          onTap: () {},
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Header Row
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: color.primary.withValues(alpha: .1),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        "#${ord.ordId}",
                                        style: TextStyle(
                                          color: color.primary,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      ord.timing.toFormattedDate(),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: color.outline,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),

                                // Party Name
                                Text(
                                  ord.fullName ?? "",
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 4),

                                // Reference (if not Estimate)
                                if (widget.orderName != "Estimate" && ord.ordTrnRef != null)
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.receipt,
                                        size: 14,
                                        color: color.outline,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        ord.ordTrnRef!,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: color.outline,
                                        ),
                                      ),
                                    ],
                                  ),
                                const SizedBox(height: 4),

                                // Branch
                                Row(
                                  children: [
                                    Icon(
                                      Icons.business,
                                      size: 14,
                                      color: color.outline,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      ord.ordBranchName ?? "",
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: color.outline,
                                      ),
                                    ),
                                  ],
                                ),
                                const Divider(height: 16),

                                // Total Amount
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      tr.totalTitle,
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: color.outline,
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: color.primary.withValues(alpha: .1),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        "${ord.totalBill.toAmount()} $baseCcy",
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: color.primary,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                }
                return const SizedBox();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required Color color,
    required VoidCallback onRemove,
  }) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: .3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: color,
            ),
          ),
          const SizedBox(width: 4),
          InkWell(
            onTap: onRemove,
            child: Icon(
              Icons.close,
              size: 14,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _Tablet extends StatefulWidget {
  final String? orderName;
  const _Tablet(this.orderName);

  @override
  State<_Tablet> createState() => _TabletState();
}

class _TabletState extends State<_Tablet> {
  late String fromDate;
  late String toDate;
  int? branchId;
  int? customerId;
  final _personController = TextEditingController();
  final orderId = TextEditingController();

  String? myLocale;
  String? baseCcy;
  bool _showFilters = true;

  @override
  void initState() {
    super.initState();
    baseCcy = _getBaseCurrency();
    fromDate = DateTime.now().toFormattedDate();
    toDate = DateTime.now().toFormattedDate();
    myLocale = context.read<LocalizationBloc>().state.languageCode;
    context.read<OrderReportBloc>().add(ResetOrderReportEvent());
  }

  @override
  void dispose() {
    _personController.dispose();
    orderId.dispose();
    super.dispose();
  }

  bool get hasFilter {
    return branchId != null || customerId != null || _personController.text.isNotEmpty || orderId.text.isNotEmpty;
  }

  String? _getBaseCurrency() {
    try {
      final companyState = context.read<CompanyProfileBloc>().state;
      if (companyState is CompanyProfileLoadedState) {
        return companyState.company.comLocalCcy;
      }
      return "";
    } catch (e) {
      return "";
    }
  }

  String header(String? orderName) {
    final tr = AppLocalizations.of(context)!;
    if (orderName == null) return "";
    switch (orderName) {
      case "Purchase":
        return "${tr.purchase} ${tr.invoice}";
      case "Sale":
        return "${tr.sale} ${tr.invoice}";
      default:
        return "";
    }
  }

  void _clearFilters() {
    setState(() {
      customerId = null;
      branchId = null;
      orderId.clear();
      _personController.clear();
      fromDate = DateTime.now().toFormattedDate();
      toDate = DateTime.now().toFormattedDate();
    });
    context.read<OrderReportBloc>().add(ResetOrderReportEvent());
  }

  @override
  Widget build(BuildContext context) {
    final tr = AppLocalizations.of(context)!;
    final color = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: color.surface,
      appBar: AppBar(
        title: Text(header(widget.orderName)),
        titleSpacing: 0,
        actionsPadding: EdgeInsets.all(15),
        actions: [
          IconButton(
            icon: Icon(_showFilters ? Icons.filter_alt_off : Icons.filter_alt),
            onPressed: () {
              setState(() {
                _showFilters = !_showFilters;
              });
            },
          ),
          if (hasFilter)
            IconButton(
              icon: const Icon(Icons.clear_all),
              onPressed: _clearFilters,
            ),
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: () {
              context.read<OrderReportBloc>().add(LoadOrderReportEvent(
                fromDate: fromDate,
                toDate: toDate,
                branchId: branchId,
                orderId: int.tryParse(orderId.text),
                customerId: customerId,
                orderName: widget.orderName,
              ));
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Collapsible Filters
          if (_showFilters)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: color.surface,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: .05),
                    blurRadius: 4,
                  ),
                ],
              ),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  // Party
                  SizedBox(
                    width: 300,
                    child: GenericTextField<StakeholdersModel, StakeholderBloc, StakeholderState>(
                      key: const ValueKey('tablet_person_field'),
                      controller: _personController,
                      title: tr.party,
                      hintText: tr.party,
                      bloc: context.read<StakeholderBloc>(),
                      fetchAllFunction: (bloc) => bloc.add(GetStakeholdersEvent()),
                      searchFunction: (bloc, query) => bloc.add(GetStakeholdersEvent(search: query)),
                      showAllOption: true,
                      allOption: StakeholdersModel(
                        perId: null,
                        perName: tr.all,
                        perLastName: '',
                      ),
                      itemBuilder: (context, ind) {
                        if (ind.perId == null) {
                          return Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              tr.all,
                              style: TextStyle(
                                color: color.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          );
                        }
                        return Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text("${ind.perName ?? ''} ${ind.perLastName ?? ''}"),
                        );
                      },
                      itemToString: (individual) => "${individual.perName} ${individual.perLastName}",
                      stateToLoading: (state) => state is GetStakeholderByIdLoadingState,
                      stateToItems: (state) {
                        if (state is GetStakeholdersSuccessState) return state.stakeholders;
                        return [];
                      },
                      onSelected: (value) {
                        setState(() {
                          customerId = value.perId;
                        });
                      },
                      showClearButton: true,
                    ),
                  ),
                  // Branch
                  SizedBox(
                    width: 200,
                    child: BranchDropdown(
                      showAllOption: true,
                      title: tr.branch,
                      onBranchSelected: (e) {
                        setState(() {
                          branchId = e?.brcId;
                        });
                      },
                    ),
                  ),
                  // Order ID
                  SizedBox(
                    width: 150,
                    child: ZTextFieldEntitled(
                      controller: orderId,
                      title: tr.orderId,
                      hint: "#",
                      inputFormat: [FilteringTextInputFormatter.digitsOnly],
                    ),
                  ),
                  // From Date
                  SizedBox(
                    width: 150,
                    child: ZDatePicker(
                      label: tr.fromDate,
                      value: fromDate,
                      onDateChanged: (v) {
                        setState(() {
                          fromDate = v;
                        });
                      },
                    ),
                  ),
                  // To Date
                  SizedBox(
                    width: 150,
                    child: ZDatePicker(
                      label: tr.toDate,
                      value: toDate,
                      onDateChanged: (v) {
                        setState(() {
                          toDate = v;
                        });
                      },
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: BlocBuilder<OrderReportBloc, OrderReportState>(
              builder: (context, state) {
                if (state is OrderReportInitial) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.receipt_outlined,
                          size: 80,
                          color: color.outline,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          header(widget.orderName),
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Filter and review orders by branch, date, order ID, or party.",
                          textAlign: TextAlign.center,
                          style: TextStyle(color: color.outline),
                        ),
                      ],
                    ),
                  );
                }
                if (state is OrderReportLoadingState) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state is OrderReportErrorState) {
                  return NoDataWidget(
                    title: tr.accessDenied,
                    message: state.error,
                    enableAction: false,
                  );
                }
                if (state is OrderReportLoadedSate) {
                  if (state.orders.isEmpty) {
                    return NoDataWidget(
                      title: tr.noData,
                      message: tr.noDataFound,
                      enableAction: false,
                    );
                  }

                  // Grid view for tablet
                  return GridView.builder(
                    padding: const EdgeInsets.all(12),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 1.8,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: state.orders.length,
                    itemBuilder: (context, index) {
                      final ord = state.orders[index];
                      return Card(
                        child: InkWell(
                          onTap: () {
                          },
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Header
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      "#${ord.ordId}",
                                      style: TextStyle(
                                        color: color.primary,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: color.primary.withValues(alpha: .1),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        ord.timing.toFormattedDate(),
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: color.primary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),

                                // Party Name
                                Text(
                                  ord.fullName ?? "",
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),

                                // Reference (if not Estimate)
                                if (widget.orderName != "Estimate" && ord.ordTrnRef != null)
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.receipt,
                                        size: 12,
                                        color: color.outline,
                                      ),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Text(
                                          ord.ordTrnRef!,
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: color.outline,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                const SizedBox(height: 4),

                                // Branch
                                Row(
                                  children: [
                                    Icon(
                                      Icons.business,
                                      size: 12,
                                      color: color.outline,
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        ord.ordBranchName ?? "",
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: color.outline,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                                const Spacer(),

                                // Total Amount
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      tr.totalTitle,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: color.outline,
                                      ),
                                    ),
                                    Text(
                                      "${ord.totalBill.toAmount()} $baseCcy",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: color.primary,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                }
                return const SizedBox();
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Desktop extends StatefulWidget {
  final String? orderName;
  const _Desktop(this.orderName);

  @override
  State<_Desktop> createState() => _DesktopState();
}

class _DesktopState extends State<_Desktop> {
  late String fromDate;
  late String toDate;
  int? branchId;
  int? customerId;
  final _personController = TextEditingController();
  final orderId = TextEditingController();

  String? myLocale;
  String? baseCcy;
  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, now.day);
    final lastMonthStart = DateTime(now.year, now.month, 1);

    fromDate = lastMonthStart.toFormattedDate();
    toDate = startOfMonth.toFormattedDate();

    baseCcy = _getBaseCurrency();

    myLocale = context.read<LocalizationBloc>().state.languageCode;
    context.read<OrderReportBloc>().add(ResetOrderReportEvent());
  }

  bool get hasFilter {
    return branchId !=null || customerId !=null || _personController.text.isNotEmpty;
  }
  String? _getBaseCurrency() {
    try {
      final companyState = context.read<CompanyProfileBloc>().state;
      if (companyState is CompanyProfileLoadedState) {
        return companyState.company.comLocalCcy;
      }
      return "";
    } catch (e) {
      return "";
    }
  }
  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final tr = AppLocalizations.of(context)!;
    String header(String? orderName) {
      if (orderName == null) return "";
      switch (orderName) {
        case "Purchase":
          return tr.purchase;
        case "Sale":
          return tr.sale;
        default:
          return "";
      }
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(header(widget.orderName??"")),
        titleSpacing: 0,
        actionsPadding: EdgeInsets.symmetric(horizontal: 15),
        actions: [
          if(hasFilter)...[
            ZOutlineButton(
              onPressed: () {
                setState(() {
                  customerId = null;
                  branchId = null;
                  orderId.clear();
                  _personController.clear();
                  fromDate = DateTime.now().toFormattedDate();
                  toDate = DateTime.now().toFormattedDate();
                });
                context.read<OrderReportBloc>().add(ResetOrderReportEvent());
              },
              backgroundHover: Theme.of(context).colorScheme.error,
              isActive: true,
              icon: Icons.filter_alt_off_outlined,
              label: Text(tr.clearFilters),
            ),
            SizedBox(width: 8),
          ],
          ZOutlineButton(
            onPressed: () {
              if(widget.orderName !=null){
                context.read<OrderReportBloc>().add(LoadOrderReportEvent(
                    fromDate: fromDate,
                    toDate: toDate,
                    branchId: branchId,
                    orderId: int.tryParse(orderId.text),
                    customerId: customerId,
                    orderName: widget.orderName
                ));
              }
            },
            isActive: true,
            icon: Icons.filter_alt_outlined,
            label: Text(tr.apply),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15.0),
            child: Row(
              spacing: 8,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  flex: 3,
                  child: GenericTextField<StakeholdersModel, StakeholderBloc, StakeholderState>(
                    key: const ValueKey('person_field'),
                    controller: _personController,
                    title: tr.party,
                    hintText: tr.party,
                    bloc: context.read<StakeholderBloc>(),
                    fetchAllFunction: (bloc) => bloc.add(GetStakeholdersEvent()),
                    searchFunction: (bloc, query) => bloc.add(GetStakeholdersEvent(search: query)),
                    showAllOption: true,
                    allOption: StakeholdersModel(
                      perId: null,
                      perName: tr.all,
                      perLastName: '',
                    ),
                    itemBuilder: (context, ind) {
                      if (ind.perId == null) {
                        return Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(
                            tr.all,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        );
                      }
                      return Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text("${ind.perName ?? ''} ${ind.perLastName ?? ''}"),
                      );
                    },
                    itemToString: (individual) => "${individual.perName} ${individual.perLastName}",
                    stateToLoading: (state) => state is GetStakeholderByIdLoadingState,
                    stateToItems: (state) {
                      if (state is GetStakeholdersSuccessState) return state.stakeholders;
                      return [];
                    },
                    onSelected: (value) {
                      setState(() {
                        customerId = value.perId;
                      });
                    },
                    showClearButton: true,
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: BranchDropdown(
                      showAllOption: true,
                      title: tr.branch,
                      onBranchSelected: (e){
                        setState(() {
                          branchId = e?.brcId;
                        });
                      }),
                ),
                Expanded(
                  child: ZTextFieldEntitled(
                      controller: orderId,
                      title: tr.orderId,
                      hint: "#",
                      inputFormat: [FilteringTextInputFormatter.digitsOnly],
                  ),
                ),
                Expanded(
                  child: ZRangeDatePicker(
                    label: tr.selectDate,
                    initialStartDate: DateTime.tryParse(fromDate),
                    initialEndDate: DateTime.tryParse(toDate),
                    startValue: fromDate,
                    endValue: toDate,
                    onStartDateChanged: (startDate) {
                      setState(() {
                        fromDate = startDate;
                      });
                    },
                    onEndDateChanged: (endDate) {
                      setState(() {
                        toDate = endDate;
                      });
                      if(widget.orderName !=null){
                        context.read<OrderReportBloc>().add(LoadOrderReportEvent(
                            fromDate: fromDate,
                            toDate: toDate,
                            branchId: branchId,
                            orderId: int.tryParse(orderId.text),
                            customerId: customerId,
                            orderName: widget.orderName
                        ));
                      }
                    },
                    disablePastDate: false,
                    minYear: 2000,
                    maxYear: 2100,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 15),
          _buildTableHeader(color, textTheme),
          Expanded(
            child: BlocBuilder<OrderReportBloc, OrderReportState>(
              builder: (context, state) {
                if(state is OrderReportInitial){
                  return NoDataWidget(
                    title: header(widget.orderName),
                    message: "Filter and review orders by branch, date, order ID, or party.",
                    enableAction: false,
                  );
                }
                if(state is OrderReportLoadingState){
                  return Center(child: CircularProgressIndicator());
                }
                if(state is OrderReportErrorState){
                  return NoDataWidget(
                    title: tr.accessDenied,
                    message: state.error,
                    enableAction: false,
                  );
                }if(state is OrderReportLoadedSate){
                  if(state.orders.isEmpty){
                    return NoDataWidget(
                      title: tr.noData,
                      message: tr.noDataFound,
                      enableAction: false,
                    );
                  }
                  return ListView.builder(
                      itemCount: state.orders.length,
                      itemBuilder: (context,index){
                       final ord = state.orders[index];
                    return InkWell(
                      onTap: (){
                        Utils.goto(
                            context,
                            ord.ordName == "Sale"? NewSaleView(orderId: ord.ordId) : ord.ordName == "Purchase"? NewPurchaseOrderView(orderId: ord.ordId) : SizedBox()
                        );
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 15,vertical: 8),
                        margin: EdgeInsets.symmetric(horizontal: 15),
                        decoration: BoxDecoration(
                          color: index.isEven? Theme.of(context).colorScheme.primary.withValues(alpha: .05) : Colors.transparent
                        ),
                        child: Row(
                          children: [
                            SizedBox(
                                width: 50,
                                child: Text(ord.ordId.toString(),style: Theme.of(context).textTheme.titleSmall)),
                            SizedBox(
                                width: 100,
                                child: Text(ord.timing.toFormattedDate())),
                            if(widget.orderName != "Estimate")
                            SizedBox(
                                width: 180,
                                child: Text(ord.ordTrnRef ??"")),
                            SizedBox(
                              width: 180,
                                child: Text(ord.fullName??"")),
                            Expanded(
                                child: Text(ord.narration??"")),
                            SizedBox(
                                width: 150,
                                child: Text(ord.ordBranchName ??"")),
                            SizedBox(
                                width: 150,
                                child: Text("${ord.totalBill.toAmount()} $baseCcy",style: Theme.of(context).textTheme.titleMedium,textAlign: TextAlign.end,)),
                          ],
                        ),
                      ),
                    );
                  });
                }
                return const SizedBox();
              },
            ),
          ),
        ],
      ),
    );
  }

  // ── TABLE HEADER — same design as ExpenseReportView ───────────
  Widget _buildTableHeader(ColorScheme color, TextTheme textTheme) {
    final titleStyle = textTheme.titleSmall?.copyWith(
      letterSpacing: 1,
      fontSize: 13,
      fontWeight: FontWeight.bold,
    );
    final tr = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 6),
      margin: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: color.primary, width: 1.3),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 50,
            child: Text("#", style: titleStyle),
          ),
          SizedBox(
            width: 100,
            child: Text(tr.date.toUpperCase(), style: titleStyle),
          ),
          if (widget.orderName != "Estimate")
            SizedBox(
              width: 200,
              child: Text(tr.reference.toUpperCase(), style: titleStyle),
            ),
          SizedBox(
            width: 180,
            child: Text(tr.party.toUpperCase(), style: titleStyle),
          ),
          Expanded(
            child: Text(tr.narration.toUpperCase(), style: titleStyle),
          ),
          SizedBox(
            width: 150,
            child: Text(tr.branch.toUpperCase(), style: titleStyle),
          ),
          SizedBox(
            width: 150,
            child: Text(
              tr.totalTitle.toUpperCase(),
              textAlign: TextAlign.end,
              style: titleStyle,
            ),
          ),
        ],
      ),
    );
  }
}
