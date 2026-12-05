import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shipping/Features/Widgets/ztextfield.dart';
import 'package:shipping/l10n/app_localizations.dart';
import '../../../../../../Features/Other/form_dialog.dart';
import '../../../../../../Features/Other/generic_textfield.dart';
import '../../../../../../Features/Widgets/extensions.dart';
import '../../../Stakeholder/View/StkAccount/bloc/stk_accounts_bloc.dart';
import '../../../Stakeholder/View/StkAccount/bloc/stk_accounts_event.dart';
import '../../../Stakeholder/View/StkAccount/bloc/stk_accounts_state.dart';
import '../../../Stakeholder/model/stk_model.dart';
import '../ShpGoods/bloc/shp_goods_bloc.dart';
import '../ShpGoods/features/storage_items_field.dart';
import 'bloc/shp_by_id_bloc.dart';
import 'model/shp_details_model.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Account category filter — stakeholders only (matches CashTxnForm)
// ─────────────────────────────────────────────────────────────────────────────
const int _kStakeholderCategory = 8;

// ─────────────────────────────────────────────────────────────────────────────
// Numeric input formatters
// ─────────────────────────────────────────────────────────────────────────────
final List<TextInputFormatter> _intFormatters = [
  FilteringTextInputFormatter.digitsOnly,
];

final List<TextInputFormatter> _decimalFormatters = [
  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
];

// ─────────────────────────────────────────────────────────────────────────────
// Result
// ─────────────────────────────────────────────────────────────────────────────
class ShpItemFormResult {
  final String accountNo;
  final String itemDescription;
  final double qty;
  final double cbm;
  final double weight;
  final double ratePerCbm;
  final double ratePerWeight;
  final double extraCharges;

  const ShpItemFormResult({
    required this.accountNo,
    required this.itemDescription,
    required this.qty,
    required this.cbm,
    required this.weight,
    required this.ratePerCbm,
    required this.ratePerWeight,
    required this.extraCharges,
  });
}

Future<ShpItemFormResult?> showShpItemForm(
    BuildContext context, {
      ShipmentItemModel? existing,
      required int shpId,
      required String usrName,
    }) {
  final bloc = context.read<ShpByIdBloc>();

  return showDialog<ShpItemFormResult>(
    context: context,
    barrierDismissible: false,
    builder: (_) => BlocProvider<ShpByIdBloc>.value(
      value: bloc,
      child: ShpItemForm(
        existing: existing,
        shpId: shpId,
        usrName: usrName,
      ),
    ),
  );
}

class ShpItemForm extends StatefulWidget {
  final ShipmentItemModel? existing;
  final int shpId;
  final String usrName;

  const ShpItemForm({
    super.key,
    this.existing,
    required this.shpId,
    required this.usrName,
  });

  @override
  State<ShpItemForm> createState() => _ShpItemFormState();
}

class _ShpItemFormState extends State<ShpItemForm> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  late final TextEditingController _accountNo;
  late final TextEditingController _description;
  late final TextEditingController _qty;
  late final TextEditingController _cbm;
  late final TextEditingController _weight;
  late final TextEditingController _ratePerCbm;
  late final TextEditingController _ratePerWeight;
  late final TextEditingController _extraCharges;

  // Focus nodes
  late final FocusNode _accountFocus;
  late final FocusNode _descFocus;
  late final FocusNode _qtyFocus;
  late final FocusNode _cbmFocus;
  late final FocusNode _weightFocus;
  late final FocusNode _rateCbmFocus;
  late final FocusNode _rateWeightFocus;
  late final FocusNode _extraFocus;

  StkAccountModel? _acc;
  String? _error;
  bool _submitting = false;
  int? _selectedItemId;
  // ✅ Values captured from the selected storage item.
  //    qty * unitCbm * rateCbm and qty * unitWeight * rateKg drive the total.
  double _unitCbm = 0;
  double _unitWeight = 0;
  String _unitLabel = '';

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;

    // Controllers — all 8 assigned
    _accountNo     = TextEditingController(text: e?.sPayAccount ?? '');
    _description   = TextEditingController(text: e?.itemDescription ?? '');
    _qty           = TextEditingController(text: e?.qty.toAmountInt() ?? '');
    _cbm           = TextEditingController(text: e?.unitCBM.toAmount(decimal: 4) ?? '');
    _weight        = TextEditingController(text: e?.weight.toAmount(decimal: 3) ?? '');
    _ratePerCbm    = TextEditingController(text: e?.ratePerCbm.toAmount(decimal: 4) ?? '');
    _ratePerWeight = TextEditingController(text: e?.ratePerWeight.toAmount(decimal: 4) ?? '');
    _extraCharges  = TextEditingController(text: e?.extraCharges.toAmount(decimal: 2) ?? '');

    // If editing, derive units back from stored totals so qty edits stay sane.
    if (e != null && e.qty > 0) {
      if (e.unitCBM > 0)   _unitCbm    = e.unitCBM / e.qty;
      if (e.weight  > 0)   _unitWeight = e.weight  / e.qty;
    }

    // Focus nodes — all 8 assigned
    _accountFocus    = FocusNode();
    _descFocus       = FocusNode();
    _qtyFocus        = FocusNode();
    _cbmFocus        = FocusNode();
    _weightFocus     = FocusNode();
    _rateCbmFocus    = FocusNode();
    _rateWeightFocus = FocusNode();
    _extraFocus      = FocusNode();

    // Mutual exclusion on rates
    _ratePerCbm.addListener(_onRateChanged);
    _ratePerWeight.addListener(_onRateChanged);

    // ✅ Recompute cbm / weight when qty changes (only if a unit was captured)
    _qty.addListener(_onQtyChanged);

    // Re-render on any numeric change so the grand total updates live
    _cbm.addListener(_rebuild);
    _weight.addListener(_rebuild);
    _extraCharges.addListener(_rebuild);
    _rateCbmFocus.addListener(_rebuild);
    _rateWeightFocus.addListener(_rebuild);

    // Autofocus first field
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _accountFocus.requestFocus();
    });
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _ratePerCbm.removeListener(_onRateChanged);
    _ratePerWeight.removeListener(_onRateChanged);
    _qty.removeListener(_onQtyChanged);
    _accountNo.dispose();
    _description.dispose();
    _qty.dispose();
    _cbm.dispose();
    _weight.dispose();
    _ratePerCbm.dispose();
    _ratePerWeight.dispose();
    _extraCharges.dispose();
    _accountFocus.dispose();
    _descFocus.dispose();
    _qtyFocus.dispose();
    _cbmFocus.dispose();
    _weightFocus.dispose();
    _rateCbmFocus.dispose();
    _rateWeightFocus.dispose();
    _extraFocus.dispose();
    super.dispose();
  }

  // ───────────────────────────────────────────────────────────────────────
  // qty → recompute the visible cbm / weight fields from captured units.
  // ───────────────────────────────────────────────────────────────────────
  void _onQtyChanged() {
    final qty = _d(_qty);

    // Avoid recursive listener triggers.
    _cbm.removeListener(_rebuild);
    _weight.removeListener(_rebuild);

    if (qty > 0) {
      if (_unitCbm > 0)    _cbm.text    = (qty * _unitCbm).toAmount(decimal: 4);
      if (_unitWeight > 0) _weight.text = (qty * _unitWeight).toAmount(decimal: 3);
    }

    _cbm.addListener(_rebuild);
    _weight.addListener(_rebuild);

    _rebuild(); // repaint the grand-total bar
  }

  // ───────────────────────────────────────────────────────────────────────
  // Rate lock: only one may be non-zero.
  // ───────────────────────────────────────────────────────────────────────
  void _onRateChanged() {
    final cbmRate = _d(_ratePerCbm);
    final kgRate = _d(_ratePerWeight);

    if (cbmRate > 0 && kgRate > 0) {
      final clearCbm = !_rateCbmFocus.hasFocus;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _ratePerCbm.removeListener(_onRateChanged);
        _ratePerWeight.removeListener(_onRateChanged);
        if (clearCbm) {
          _ratePerCbm.clear();
        } else {
          _ratePerWeight.clear();
        }
        _ratePerCbm.addListener(_onRateChanged);
        _ratePerWeight.addListener(_onRateChanged);
        _rebuild();
      });
    } else {
      _rebuild();
    }
  }

  bool get _lockRateCbm => _d(_ratePerWeight) > 0;
  bool get _lockRateWeight => _d(_ratePerCbm) > 0;

  double _d(TextEditingController c) => c.text.toDoubleAmount();

  // ───────────────────────────────────────────────────────────────────────
  // GRAND TOTAL
  //   cbmLine    = unitCbm    × qty × rateCbm
  //   weightLine = unitWeight × qty × rateKg
  //   total      = cbmLine + weightLine + extraCharges
  //
  // Fallback: if the user manually edits cbm / weight fields, honour them
  // (so they can override the derived line) — otherwise use unit × qty.
  // ───────────────────────────────────────────────────────────────────────
  double get _grandTotal {
    final qty   = _d(_qty);
    final extra = _d(_extraCharges);

    final cbm    = _d(_cbm)    > 0 ? _d(_cbm)    : _unitCbm    * qty;
    final weight = _d(_weight) > 0 ? _d(_weight) : _unitWeight * qty;

    return (cbm * _d(_ratePerCbm)) +
        (weight * _d(_ratePerWeight)) +
        extra;
  }

  // ───────────────────────────────────────────────────────────────────────
  // SUBMIT
  // ───────────────────────────────────────────────────────────────────────
  Future<void> _submit() async {
    if (_submitting) return;
    setState(() => _error = null);

    final tr = AppLocalizations.of(context)!;

    if (_effectiveAccountNo == null) {
      setState(() => _error = tr.accountRequired);
      return;
    }
    if (_description.text.trim().isEmpty) {
      setState(() => _error = tr.itemDescriptionRequired);
      return;
    }
    if (_qty.text.trim().isEmpty || _d(_qty) <= 0) {
      setState(() => _error = tr.qtyMustBeGreaterThanZero);
      return;
    }
    if (_d(_ratePerCbm) > 0 && _d(_ratePerWeight) > 0) {
      setState(() => _error = tr.onlyOneRateAllowed);
      return;
    }

    setState(() => _submitting = true);

    final bloc = context.read<ShpByIdBloc>();

    final completer = Completer<String?>();
    late final StreamSubscription<ShpByIdState> sub;
    sub = bloc.stream.listen((s) {
      if (s is! ShpByIdLoaded) return;
      if (!completer.isCompleted) {
        if (s.actionError != null) {
          completer.complete(s.actionError);
        } else if (s.successMessage != null) {
          completer.complete(null);
        }
      }
    });

    try {
      if (_isEdit) {
        bloc.add(ShpByIdUpdateItemRequested(
          shpId: widget.shpId,
          shpItmId: widget.existing!.shpItmId,
          usrName: widget.usrName,
          accountNo: _effectiveAccountNo!,
          itemDescription: _description.text.trim(),
          qty: _d(_qty),
          itemId: widget.existing!.shpItmId,
          ratePerCbm: _d(_ratePerCbm),
          ratePerWeight: _d(_ratePerWeight),
          extraCharges: _d(_extraCharges),
        ));
      } else {
        bloc.add(ShpByIdAddItemRequested(
          shpId: widget.shpId,
          usrName: widget.usrName,
          accountNo: _effectiveAccountNo!,
          itemDescription: _description.text.trim(),
          qty: _d(_qty),
          cbm: _unitCbm,
          weight: _unitWeight,
          itemId: _selectedItemId!,
          ratePerCbm: _d(_ratePerCbm),
          ratePerWeight: _d(_ratePerWeight),
          extraCharges: _d(_extraCharges),
        ));
      }

      final errMsg = await completer.future;

      if (!mounted) return;

      if (errMsg == null) {
        final result = ShpItemFormResult(
          accountNo: _effectiveAccountNo!,
          itemDescription: _description.text.trim(),
          qty: _d(_qty),
          cbm: _d(_cbm),
          weight: _d(_weight),
          ratePerCbm: _d(_ratePerCbm),
          ratePerWeight: _d(_ratePerWeight),
          extraCharges: _d(_extraCharges),
        );

        Navigator.of(context).pop(result);
        return;
      }

      setState(() {
        _error = errMsg;
        _submitting = false;
      });
      bloc.add(const ShpByIdActionErrorCleared());
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = tr.unexpectedError(e.toString());
        _submitting = false;
      });
    } finally {
      await sub.cancel();
    }
  }

  String? get _effectiveAccountNo {
    final fromPicker = _acc?.accNumber?.toString();
    if (fromPicker != null && fromPicker.isNotEmpty) return fromPicker;
    final typed = _accountNo.text.trim();
    if (typed.isEmpty) return null;
    if (!RegExp(r'^\d+$').hasMatch(typed)) return null;
    return typed;
  }

  // ───────────────────────────────────────────────────────────────────────
  // BUILD
  // ───────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    final tr = AppLocalizations.of(context)!;
    return ZFormDialog(
      title: _isEdit
          ? "${tr.editItem} | ${widget.existing?.itemDescription}"
          : tr.addItem,
      icon: _isEdit ? Icons.edit_outlined : Icons.add_box_outlined,
      padding: EdgeInsets.all(8),
      width: 620,
      errorMessage: _error,
      onAction: _submitting ? null : _submit,
      actionLabel: _submitting
          ? const SizedBox(
        height: 18,
        width: 18,
        child: CircularProgressIndicator(strokeWidth: 2),
      )
          : Text(_isEdit ? tr.update : tr.create),
      child: AbsorbPointer(
        absorbing: _submitting,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.existing != null) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    spacing: 5,
                    children: [
                      Text(
                        tr.entryUpdated,
                        style: TextStyle(
                            color: Theme.of(context).colorScheme.outline),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                ],
                _buildAccountPicker(),
                const SizedBox(height: 10),

                // ── Storage item picker ─────────────────────────────
                StorageItemsField(
                  controller: _description,
                  bloc: context.read<ShpGoodsBloc>(),
                  title: tr.itemName,
                  hintText: tr.itemDescription,
                  itemToString: (s) => s.itemName ?? '',
                  searchFunction: (b, q) => b.add(LoadStorageItemsEvent(input: q)),
                  fetchAllFunction: (b) => b.add(const LoadStorageItemsEvent()),
                  onItemSelected: (item) {
                    if (item == null) {
                      setState(() {
                        _unitCbm = 0;
                        _unitWeight = 0;
                        _unitLabel = '';
                        _selectedItemId = null;
                      });
                      return;
                    }

                    // Capture UNIT values so qty changes recompute totals.
                    final unitCbm = double.tryParse(item.unitCbm ?? '') ?? 0;
                    final unitWt  = double.tryParse(item.itemWeight ?? '') ?? 0;
                    final qty     = (item.itemQty ?? 0).toDouble();

                    setState(() {
                      _unitCbm    = unitCbm;
                      _unitWeight = unitWt;
                      _unitLabel  = item.itemUnit ?? '';

                      _description.text = item.itemName ?? '';
                      _selectedItemId = item.itemId;
                      if (qty > 0) {
                        _qty.text = qty.toAmountInt();
                      }
                      // Derive visible totals from unit × qty.
                      if (unitCbm > 0 && qty > 0) {
                        _cbm.text = (unitCbm * qty).toAmount(decimal: 4);
                      }
                      if (unitWt > 0 && qty > 0) {
                        _weight.text = (unitWt * qty).toAmount(decimal: 3);
                      }
                    });

                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted) _qtyFocus.requestFocus();
                    });
                  },
                ),
                const SizedBox(height: 10),

                Row(
                  children: [
                    Expanded(
                      child: ZTextFieldEntitled(
                        title: _unitLabel.isEmpty
                            ? tr.qty
                            : '${tr.qty} ($_unitLabel)',
                        isRequired: true,
                        controller: _qty,
                        focusNode: _qtyFocus,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        inputFormat: _intFormatters,
                        textInputAction: TextInputAction.next,
                        onFieldSubmitted: (_) => _cbmFocus.requestFocus(),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ZTextFieldEntitled(
                        title: tr.extraCharges,
                        controller: _extraCharges,
                        focusNode: _extraFocus,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        inputFormat: _decimalFormatters,
                        textInputAction: TextInputAction.next,
                        onFieldSubmitted: (_) => _focusFirstEnabledRate(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                Row(
                  children: [
                    Expanded(
                      child: ZTextFieldEntitled(
                        title: tr.cbm,
                        controller: _cbm,
                        readOnly: true,
                        isEnabled: false,
                        focusNode: _cbmFocus,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        inputFormat: _decimalFormatters,
                        textInputAction: TextInputAction.next,
                        onFieldSubmitted: (_) => _weightFocus.requestFocus(),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ZTextFieldEntitled(
                        title: '${tr.weight.toUpperCase()} (kg)',
                        controller: _weight,
                        readOnly: true,
                        isEnabled: false,
                        focusNode: _weightFocus,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        inputFormat: _decimalFormatters,
                        textInputAction: TextInputAction.next,
                        onFieldSubmitted: (_) => _focusFirstEnabledRate(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                Row(
                  children: [
                    Expanded(
                      child: ZTextFieldEntitled(
                        title: tr.cbmRate.toUpperCase(),
                        controller: _ratePerCbm,
                        focusNode: _rateCbmFocus,
                        isEnabled: !_lockRateCbm,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        inputFormat: _decimalFormatters,
                        textInputAction: TextInputAction.done,
                        hint:
                        _lockRateCbm ? 'Disabled (Rate/kg is set)' : null,
                        onFieldSubmitted: (_) => _onLastRateFieldSubmitted(),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ZTextFieldEntitled(
                        title: tr.weightRate.toUpperCase(),
                        controller: _ratePerWeight,
                        focusNode: _rateWeightFocus,
                        isEnabled: !_lockRateWeight,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        inputFormat: _decimalFormatters,
                        textInputAction: TextInputAction.done,
                        hint: _lockRateWeight
                            ? 'Disabled (Rate/CBM is set)'
                            : null,
                        onFieldSubmitted: (_) => _onLastRateFieldSubmitted(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                _GrandTotalBar(
                  unitCbm: _unitCbm,
                  unitWeight: _unitWeight,
                  qty: _d(_qty),
                  rateCbm: _d(_ratePerCbm),
                  rateKg: _d(_ratePerWeight),
                  extra: _d(_extraCharges),
                  total: _grandTotal,
                  unitLabel: _unitLabel,
                  color: color,
                ),
                const SizedBox(height: 6),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _onLastRateFieldSubmitted() {
    if (_submitting) return;
    _submit();
  }

  void _focusFirstEnabledRate() {
    if (!_lockRateCbm) {
      _rateCbmFocus.requestFocus();
    } else if (!_lockRateWeight) {
      _rateWeightFocus.requestFocus();
    } else {
      _onLastRateFieldSubmitted();
    }
  }

  // ───────────────────────────────────────────────────────────────────────
  // ACCOUNT PICKER — filtered to stakeholders
  // ───────────────────────────────────────────────────────────────────────
  Widget _buildAccountPicker() {
    return GenericTextField<StkAccountModel, StkAccountsBloc, StkAccountsState>(
      controller: _accountNo,
      title: AppLocalizations.of(context)!.customerAndAccount,
      hintText: AppLocalizations.of(context)!.accNameOrNumber,
      isRequired: true,
      bloc: context.read<StkAccountsBloc>(),
      focusNode: _accountFocus,
      textInputAction: TextInputAction.none,
      showAllOnFocus: false,
      fetchAllFunction: null,
      readOnly: false,
      isEnabled: !_submitting,
      searchFunction: (bloc, q) {
        if (q.trim().isEmpty) return;
        bloc.add(LoadStkAccountsEvent(query: q));
      },
      itemBuilder: (context, account) {
        final c = Theme.of(context).colorScheme;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${account.accNumber} | ${account.accName}',
                style: TextStyle(color: c.onSurface),
              ),
              Text(
                '${account.accBalance.toAmount()} '
                    '${account.accCurrency ?? ''}',
                style: TextStyle(color: c.onSurfaceVariant),
              ),
            ],
          ),
        );
      },
      itemToString: (a) => '${a.accNumber} | ${a.accName}',
      stateToItems: (s) {
        if (s is! StkAccountsLoadedState) {
          return const <StkAccountModel>[];
        }
        return _filterAccounts(s.accounts);
      },
      stateToLoading: (s) => s is StkAccountsLoadingState,
      onSelected: (a) {
        setState(() {
          _acc = a;
          _accountNo.text = '${a.accNumber} | ${a.accName}';
          _error = null;
        });
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _descFocus.requestFocus();
        });
      },
      validator: (_) => _effectiveAccountNo == null ? 'Required' : null,
    );
  }

  List<StkAccountModel> _filterAccounts(List<StkAccountModel> all) {
    return all
        .where((a) => a.accCategory == _kStakeholderCategory)
        .toList();
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Grand-total bar — unit × qty × rate
// ─────────────────────────────────────────────────────────────────────────────
class _GrandTotalBar extends StatelessWidget {
  final double unitCbm;
  final double unitWeight;
  final double qty;
  final double rateCbm;
  final double rateKg;
  final double extra;
  final double total;
  final String unitLabel;
  final ColorScheme color;

  const _GrandTotalBar({
    required this.unitCbm,
    required this.unitWeight,
    required this.qty,
    required this.rateCbm,
    required this.rateKg,
    required this.extra,
    required this.total,
    required this.unitLabel,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final tr = AppLocalizations.of(context)!;

    final cbmLine    = unitCbm    * qty;
    final weightLine = unitWeight * qty;

    final cbmTotal    = cbmLine    * rateCbm;
    final weightTotal = weightLine * rateKg;

    final showCbmRow    = cbmTotal > 0;
    final showWeightRow = weightTotal > 0;
    final showAvgRow    = weightLine > 0 && cbmLine > 0;
    final showExtraRow  = extra > 0;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.primaryContainer.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(
          color: color.primary.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showCbmRow) ...[
            _row(
              '${tr.cbm} × ${tr.rate}',
              '${unitCbm.toAmount(decimal: 4)} × $qty × '
                  '${rateCbm.toAmount(decimal: 4)}',
              cbmTotal.toAmount(),
            ),
            const SizedBox(height: 4),
          ],
          if (showWeightRow) ...[
            _row(
              '${tr.weight} × ${tr.rate}',
              '${unitWeight.toAmount(decimal: 3)} × $qty × '
                  '${rateKg.toAmount(decimal: 4)}',
              weightTotal.toAmount(),
            ),
            const SizedBox(height: 4),
          ],
          if (showAvgRow) ...[
            _row(
              tr.weightAvg,
              '${weightLine.toAmount(decimal: 2)} / '
                  '${cbmLine.toAmount(decimal: 2)}',
              (weightLine / cbmLine).toAmount(),
            ),
            const SizedBox(height: 4),
          ],
          if (showExtraRow) ...[
            _row(tr.extraCharges, '', extra.toAmount()),
            const SizedBox(height: 4),
          ],

          if (showAvgRow || showExtraRow || showWeightRow || showCbmRow) ...[
            const SizedBox(height: 4),
            Divider(height: 1, color: color.primary.withValues(alpha: 0.2)),
            const SizedBox(height: 8),
          ],
          Row(
            children: [
              Expanded(
                child: Text(
                  tr.grandTotal.toUpperCase(),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: color.onPrimaryContainer,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                total.toAmount(),
                textAlign: TextAlign.end,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: color.primary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String detail, String amount) {
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: color.onPrimaryContainer.withValues(alpha: 0.85),
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (detail.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              detail,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 14,
                color: color.onPrimaryContainer.withValues(alpha: 0.6),
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 1),
          child: Text(
            amount,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: color.onPrimaryContainer,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}