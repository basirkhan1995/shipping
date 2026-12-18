import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shipping/Features/Date/shamsi_converter.dart';
import 'package:shipping/Features/Widgets/shimmer.dart';
import 'package:shipping/l10n/app_localizations.dart';

import '../../../../../../Features/Other/form_dialog.dart';
import '../../../../../../Features/Other/generic_textfield.dart';
import '../../../../../../Features/Widgets/extensions.dart';
import '../../../../../../Features/Widgets/zbutton.dart';
import '../../../../../../Features/Widgets/ztextfield.dart';
import '../../../Stakeholder/View/StkAccount/bloc/stk_accounts_bloc.dart';
import '../../../Stakeholder/View/StkAccount/bloc/stk_accounts_event.dart';
import '../../../Stakeholder/View/StkAccount/bloc/stk_accounts_state.dart';
import '../../../Stakeholder/model/stk_model.dart';
import 'bloc/shp_expense_bloc.dart';
import 'model/shp_exp_model.dart';

/// Shared column widths so the header and each row line up exactly.
class _ExpenseCols {
  static const double date = 100;
  static const double account = 200;
  static const double amount = 190;
  static const double status = 100;
  static const double menu = 36;
}

/// Opens the expense dialog. Returns true if the user clicked Done.
Future<bool?> showShpExpenseDialog(
    BuildContext context, {
      required int shpId,
      required String usrName,
    }) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => ShpExpenseForm(
      shpId: shpId,
      usrName: usrName,
    ),
  );
}

class ShpExpenseForm extends StatefulWidget {
  final int shpId;
  final String usrName;

  const ShpExpenseForm({
    super.key,
    required this.shpId,
    required this.usrName,
  });

  @override
  State<ShpExpenseForm> createState() => _ShpExpenseFormState();
}

class _ShpExpenseFormState extends State<ShpExpenseForm> {
  final _accountNo = TextEditingController();
  final _amount = TextEditingController();
  final _narration = TextEditingController();

  final _accountFocus = FocusNode();
  final _amountFocus = FocusNode();
  final _narrationFocus = FocusNode();

  StkAccountModel? _acc;
  ShippingExpensesModel? _editing; // null = Add mode
  String? _error;
  final bool _submitting = false;

  static const int _kCashCategory = 1;
  static const int _kExpenseCategory = 8;

  bool get _isEditing => _editing != null;

  @override
  void initState() {
    super.initState();
    context.read<ShpExpenseBloc>().add(
      ShpLoadExpensesEvent(shpId: widget.shpId),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _accountFocus.requestFocus();
    });
  }

  @override
  void dispose() {
    _accountNo.dispose();
    _amount.dispose();
    _narration.dispose();
    _accountFocus.dispose();
    _amountFocus.dispose();
    _narrationFocus.dispose();
    super.dispose();
  }

  double _d(TextEditingController c) => c.text.toDoubleAmount();

  String? get _effectiveAccountNo {
    final fromPicker = _acc?.accNumber?.toString();
    if (fromPicker != null && fromPicker.isNotEmpty) return fromPicker;
    final typed = _accountNo.text.trim();
    if (typed.isEmpty) return null;
    final m = RegExp(r'^\d+').firstMatch(typed);
    return m?.group(0);
  }

  int? get _effectiveAccountId {
    final fromPicker = _acc?.accNumber;
    if (fromPicker != null) return fromPicker;
    final raw = _effectiveAccountNo;
    if (raw == null) return null;
    return int.tryParse(raw);
  }

  void _clearForm({bool refocus = true}) {
    if (!mounted) return;
    setState(() {
      _acc = null;
      _accountNo.clear();
      _amount.clear();
      _narration.clear();
      _editing = null;
      _error = null;
    });
    if (refocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _accountFocus.requestFocus();
      });
    }
  }

  void _fillForm(ShippingExpensesModel e) {
    setState(() {
      _editing = e;
      _accountNo.text = '${e.sPayAccount} | ${e.accName}';
      _amount.text = e.trdAmount.toAmount();
      _narration.text = e.narration;
      _error = null;
      _acc = null;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _amountFocus.requestFocus();
    });
  }

  // ─────────────────────────────────────────────────────────
  // ADD / UPDATE
  // ─────────────────────────────────────────────────────────
  void _onAddPressed() {
    final tr = AppLocalizations.of(context);
    if (tr == null) return;

    if (_effectiveAccountNo == null) {
      setState(() => _error = tr.accountRequired);
      return;
    }
    if (_d(_amount) <= 0) {
      setState(() => _error = tr.amountGreaterZero);
      return;
    }
    if (_narration.text.trim().isEmpty) {
      setState(() => _error = tr.required(tr.narration));
      return;
    }

    final accountId = _effectiveAccountId;
    if (accountId == null) {
      setState(() => _error = tr.accountRequired);
      return;
    }

    if (_isEditing) {
      final editing = _editing!;
      context.read<ShpExpenseBloc>().add(
        ShpUpdateExpenseEvent(
          request: ShpExpenseRequest(
            sPayId: editing.sPayId,
            shpId: widget.shpId,
            reference: editing.sPayTrnReference,
            accountNo: accountId,
            narration: _narration.text.trim(),
            amount: _d(_amount),
            user: widget.usrName,
          ),
        ),
      );
    } else {
      context.read<ShpExpenseBloc>().add(
        ShpAddExpenseEvent(
          request: ShpExpenseRequest(
            shpId: widget.shpId,
            accountNo: accountId,
            narration: _narration.text.trim(),
            amount: _d(_amount),
            user: widget.usrName,
          ),
        ),
      );
    }
  }

  Future<void> _confirmDelete(ShippingExpensesModel e) async {
    final tr = AppLocalizations.of(context);
    if (tr == null) return;

    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(tr.delete),
        content: Text(
          '${e.sPayTrnReference} | ${e.accName}\n${e.trdAmount} ${e.trdCcy}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(tr.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(tr.delete),
          ),
        ],
      ),
    );
    if (ok != true) return;
    if (!mounted) return;

    final accountId = int.tryParse(e.sPayAccount.toString()) ?? 0;
    context.read<ShpExpenseBloc>().add(
      ShpDeleteExpensesEvent(
        request: ShpExpenseRequest(
          sPayId: e.sPayId,
          shpId: widget.shpId,
          accountNo: accountId,
          narration: e.sPayTrnReference,
          amount: double.tryParse(e.trdAmount) ?? 0,
          user: widget.usrName,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tr = AppLocalizations.of(context);
    if (tr == null) return const SizedBox.shrink();
    final color = Theme.of(context).colorScheme;

    return BlocConsumer<ShpExpenseBloc, ShpExpenseState>(
      listener: (context, state) {
        if (state is ShpExpenseErrorState) {
          if (mounted) setState(() => _error = state.error);
        }
        if (state is ShpExpenseLoadedState && state.justSaved) {
          _clearForm();
        }
        if (state is ShpExpenseLoadedState) {
          if (_editing != null &&
              !state.expenses.any((x) => x.sPayId == _editing!.sPayId)) {
            _clearForm(refocus: false);
          }
        }
      },
      builder: (context, state) {
        final expenses = state is ShpExpenseLoadedState
            ? state.expenses
            : const <ShippingExpensesModel>[];
        final loading = state is ShpExpenseLoadingState;

        return ZFormDialog(
          title: _isEditing ? tr.edit : tr.addExpense,
          icon: _isEditing
              ? Icons.edit_outlined
              : Icons.trending_down_rounded,
          width: MediaQuery.of(context).size.width * .7,
          padding: const EdgeInsets.all(8),
          isLoading: _submitting,
          errorMessage: _error,
          isActionTrue: false,
          onAction: null,
          child: SizedBox(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // ── Form row ───────────────────────────────────
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(flex: 3, child: _buildAccountPicker()),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: ZTextFieldEntitled(
                        title: tr.amount,
                        isRequired: true,
                        controller: _amount,
                        focusNode: _amountFocus,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormat: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'^\d*\.?\d*'),
                          ),
                        ],
                        textInputAction: TextInputAction.next,
                        onFieldSubmitted: (_) =>
                            _narrationFocus.requestFocus(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 4,
                      child: ZTextFieldEntitled(
                        title: tr.narration,
                        controller: _narration,
                        focusNode: _narrationFocus,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _onAddPressed(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ZOutlineButton(
                      height: 46,
                      isActive: true,
                      label: loading
                          ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                          : Text(_isEditing ? tr.update : tr.addExpense),
                      onPressed: loading ? null : _onAddPressed,
                    ),
                    if (_isEditing) ...[
                      const SizedBox(width: 6),
                      ZOutlineButton(
                        height: 46,
                        label: Text(tr.cancel),
                        backgroundHover: color.error,
                        onPressed: loading ? null : () => _clearForm(),
                      ),
                    ],
                  ],
                ),

                const SizedBox(height: 12),

                // ── List area ────────────────────────────────
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: color.outlineVariant.withValues(alpha: .4),
                      ),
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: _buildListArea(
                      context,
                      tr,
                      color,
                      expenses: expenses,
                      loading: loading,
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                // ── Footer: total summary ─────────────────────
                _buildTotalSummary(tr, color, expenses),
              ],
            ),
          ),
        );
      },
    );
  }

  // ─────────────────────────────────────────────────────────
  // TOTAL SUMMARY
  // ─────────────────────────────────────────────────────────
  Widget _buildTotalSummary(AppLocalizations tr, ColorScheme color, List<ShippingExpensesModel> expenses) {
    final total = expenses.fold<double>(
      0, (sum, e) => sum + (double.tryParse(e.trdAmount) ?? 0),
    );
    final currency = expenses.isEmpty ? '' : expenses.first.trdCcy;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: color.primary.withValues(alpha: .06),
        borderRadius: BorderRadius.circular(3),
        border: Border.all(
          color: color.outlineVariant.withValues(alpha: .4),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(Icons.functions, size: 20, color: color.primary),
              const SizedBox(width: 4),
              Text(
                tr.total.toUpperCase(),
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: color.onSurface,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '(${expenses.length})',
                style: TextStyle(
                  fontSize: 14,
                  color: color.onSurfaceVariant,
                ),
              ),
            ],
          ),
          Text(
            '${total.toAmount()} $currency'.trim(),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: color.primary,
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────
  // LIST AREA (header + rows)
  // ─────────────────────────────────────────────────────────
  Widget _buildListArea(
      BuildContext context,
      AppLocalizations tr,
      ColorScheme color, {
        required List<ShippingExpensesModel> expenses,
        required bool loading,
      }) {
    if (loading && expenses.isEmpty) {
      return Center(child: UniversalShimmer.dataList(
        numberOfColumns: 4,
        itemCount: 8
      ));
    }

    if (expenses.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.receipt_long_outlined,
                  size: 44, color: color.outline),
              const SizedBox(height: 10),
              Text(
                tr.noExpensesFound,
                style: TextStyle(
                  fontSize: 13,
                  color: color.onSurfaceVariant,
                ),
              ),

              const SizedBox(height: 4),
              TextButton(
                  onPressed: (){
                    context.read<ShpExpenseBloc>().add(ShpLoadExpensesEvent(shpId: widget.shpId));
                  },
                  child: Text(tr.refresh))
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        _buildListHeader(tr, color),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 4),
            itemCount: expenses.length,
            separatorBuilder: (_, _) => Divider(
              height: 1,
              color: color.outlineVariant.withValues(alpha: .35),
            ),
            itemBuilder: (context, i) => _ExpenseRow(
              expense: expenses[i],
              isSelected: _editing?.sPayId == expenses[i].sPayId,
              onTap: () => _fillForm(expenses[i]),
              onEdit: () => _fillForm(expenses[i]),
              onDelete: () => _confirmDelete(expenses[i]),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildListHeader(AppLocalizations tr, ColorScheme color) {
    final style = TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w700,
      color: color.onSurfaceVariant,
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: color.primary.withValues(alpha: .06),
        border: Border(
          bottom: BorderSide(
            color: color.outlineVariant.withValues(alpha: .6),
          ),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: _ExpenseCols.date,
            child: Text(tr.date.toUpperCase(), style: style),
          ),
          SizedBox(
            width: _ExpenseCols.account,
            child: Text(tr.account.toUpperCase(), style: style),
          ),
          Expanded(
            child: Text(tr.narration.toUpperCase(), style: style),
          ),
          SizedBox(
            width: _ExpenseCols.amount,
            child: Text(
              tr.amount.toUpperCase(),
              textAlign: TextAlign.end,
              style: style,
            ),
          ),
          SizedBox(
            width: _ExpenseCols.status,
            child: Text(
              tr.status.toUpperCase(),
              textAlign: TextAlign.end,
              style: style,
            ),
          ),
          const SizedBox(width: _ExpenseCols.menu),
        ],
      ),
    );
  }

  Widget _buildAccountPicker() {
    final tr = AppLocalizations.of(context);
    if (tr == null) return const SizedBox.shrink();

    return GenericTextField<StkAccountModel, StkAccountsBloc, StkAccountsState>(
      controller: _accountNo,
      title: tr.account,
      hintText: tr.accNameOrNumber,
      isRequired: true,
      bloc: context.read<StkAccountsBloc>(),
      focusNode: _accountFocus,
      textInputAction: TextInputAction.next,
      showAllOnFocus: false,
      fetchAllFunction: null,
      isEnabled: !_submitting,
      searchFunction: (bloc, q) {
        if (q.trim().isEmpty) return;
        bloc.add(LoadStkAccountsEvent(query: q));
      },
      itemBuilder: (context, a) {
        final c = Theme.of(context).colorScheme;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${a.accNumber} | ${a.accName}',
                style: TextStyle(color: c.onSurface),
              ),
              Text(
                '${a.accBalance.toAmount()} ${a.accCurrency ?? ''}',
                style: TextStyle(color: c.onSurfaceVariant),
              ),
            ],
          ),
        );
      },
      itemToString: (a) => '${a.accNumber} | ${a.accName}',
      stateToItems: (s) {
        if (s is! StkAccountsLoadedState) return const <StkAccountModel>[];

        final filtered = s.accounts.where((a) {
          if (a.accCategory == _kCashCategory) {
            return a.accNumber?.toString() == '10101010';
          }
          if (a.accCategory == _kExpenseCategory) return true;
          return false;
        }).toList();

        return filtered;
      },
      stateToLoading: (s) => s is StkAccountsLoadingState,
      onSelected: (a) {
        setState(() {
          _acc = a;
          _accountNo.text = '${a.accNumber} | ${a.accName}';
          _error = null;
        });
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _amountFocus.requestFocus();
        });
      },
      validator: (_) => _effectiveAccountNo == null ? 'Required' : null,
    );
  }
}

/// A single expense row with a vertical 3-dot menu for Edit / Delete.
class _ExpenseRow extends StatelessWidget {
  final ShippingExpensesModel expense;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ExpenseRow({
    required this.expense,
    required this.isSelected,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    final tr = AppLocalizations.of(context);

    return Material(
      color: isSelected
          ? color.primary.withValues(alpha: .08)
          : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
          child: Row(
            children: [
              // Date
              SizedBox(
                width: _ExpenseCols.date,
                child: Text(
                  expense.entryDate.toFormattedDate(),
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: color.onSurface,
                  ),
                ),
              ),
              // Account
              SizedBox(
                width: _ExpenseCols.account,
                child: Text(
                  '${expense.sPayAccount} | ${expense.accName}',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: color.onSurfaceVariant,
                  ),
                ),
              ),

              // Narration
              Expanded(
                child: Text(
                  expense.narration,
                  textAlign: TextAlign.start,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: color.onSurface,
                  ),
                ),
              ),

              // Amount
              SizedBox(
                width: _ExpenseCols.amount,
                child: Text(
                  '${expense.trdAmount.toAmount()} ${expense.trdCcy}',
                  textAlign: TextAlign.end,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: color.onSurface,
                  ),
                ),
              ),

              // Status
              SizedBox(
                width: _ExpenseCols.status,
                child: Text(
                  expense.trnStateText.toUpperCase(),
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    fontSize: 11,
                    color: color.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              // 3-dot menu
              SizedBox(
                width: _ExpenseCols.menu,
                child: PopupMenuButton<String>(
                  tooltip: '',
                  padding: EdgeInsets.zero,
                  icon: Icon(
                    Icons.more_vert,
                    size: 20,
                    color: color.onSurfaceVariant,
                  ),
                  onSelected: (v) {
                    if (v == 'edit') onEdit();
                    if (v == 'delete') onDelete();
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          const Icon(Icons.edit_outlined, size: 18),
                          const SizedBox(width: 8),
                          Text(tr?.edit ?? 'Edit'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline,
                              size: 18, color: color.error),
                          const SizedBox(width: 8),
                          Text(
                            tr?.delete ?? 'Delete',
                            style: TextStyle(color: color.error),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}