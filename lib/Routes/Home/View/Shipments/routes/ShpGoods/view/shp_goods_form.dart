import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../Features/Other/form_dialog.dart';
import '../../../../../../../Features/Other/generic_textfield.dart';
import '../../../../../../../Features/Other/responsive_widget.dart';
import '../../../../../../../Features/Widgets/no_data_widget.dart';
import '../../../../../../../Features/Widgets/toast.dart';
import '../../../../../../../Features/Widgets/zbutton.dart';
import '../../../../../../../Features/Widgets/ztextfield.dart';
import '../../../../../../../l10n/app_localizations.dart';
import '../../../../../../Auth/bloc/auth_bloc.dart';
import '../../../../Settings/View/Company/Storage/bloc/storage_bloc.dart';
import '../../../../Settings/View/Company/Storage/model/storage_model.dart';
import '../../../../Stakeholder/bloc/stakeholder_bloc.dart';
import '../../../../Stakeholder/model/stk_model.dart';
import '../bloc/shp_goods_bloc.dart';
import '../model/shp_goods_model.dart';

class ShpGoodsForm extends StatelessWidget {
  const ShpGoodsForm({super.key});

  @override
  Widget build(BuildContext context) {
    return const ResponsiveLayout(
      mobile: _ShpGoodsFormBody(),
      tablet: _ShpGoodsFormBody(),
      desktop: _ShpGoodsFormBody(),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Row model — 8 focus nodes + read-only cbm / totalWeight
// ─────────────────────────────────────────────────────────────────────────────

class _ItemRowControllers {
  final String rowId;
  final TextEditingController name;
  final TextEditingController unit;
  final TextEditingController length;
  final TextEditingController height;
  final TextEditingController width;
  final TextEditingController weight;
  final TextEditingController qty;
  final TextEditingController qtyPerPiece;

  final TextEditingController cbm;
  final TextEditingController totalWeight;

  final List<FocusNode> focusNodes;

  /// Called whenever a value that affects the summary changes.
  final VoidCallback onChanged;

  _ItemRowControllers(this.rowId, {required this.onChanged})
      : name = TextEditingController(),
        unit = TextEditingController(text: 'Piece'),
        length = TextEditingController(),
        height = TextEditingController(),
        width = TextEditingController(),
        weight = TextEditingController(),
        qty = TextEditingController(text: '1'),
        qtyPerPiece = TextEditingController(text: '1'),
        cbm = TextEditingController(text: '0.0000'),
        totalWeight = TextEditingController(text: '0.00'),
        focusNodes = List.generate(8, (_) => FocusNode()) {
    length.addListener(_recompute);
    width.addListener(_recompute);
    height.addListener(_recompute);
    weight.addListener(_recompute);
    qty.addListener(_recompute);
  }

  void _recompute() {
    final l = double.tryParse(length.text.trim()) ?? 0;
    final w = double.tryParse(width.text.trim()) ?? 0;
    final h = double.tryParse(height.text.trim()) ?? 0;
    final wt = double.tryParse(weight.text.trim()) ?? 0;
    final q = int.tryParse(qty.text.trim()) ?? 0;

    final computedCbm = (l * w * h) / 1000000;
    cbm.text = computedCbm.toStringAsFixed(4);

    totalWeight.text = (wt * q).toStringAsFixed(2);

    onChanged();
  }

  void dispose() {
    name.dispose();
    unit.dispose();
    length.dispose();
    height.dispose();
    width.dispose();
    weight.dispose();
    qty.dispose();
    qtyPerPiece.dispose();
    cbm.dispose();
    totalWeight.dispose();
    for (final n in focusNodes) {
      n.dispose();
    }
  }

  ItemRequest? toRequest() {
    final nameText = name.text.trim();
    if (nameText.isEmpty) return null;

    return ItemRequest(
      itemName: nameText,
      itemDescription: '',
      itemUnit: unit.text.trim().isEmpty ? 'Piece' : unit.text.trim(),
      itemLength: num.tryParse(length.text.trim()) ?? 0,
      itemHeight: num.tryParse(height.text.trim()) ?? 0,
      itemWidth: num.tryParse(width.text.trim()) ?? 0,
      itemWeight: num.tryParse(weight.text.trim()) ?? 0,
      itemCategory: 1,
      itemQty: int.tryParse(qty.text.trim()) ?? 1,
      itemQtyPerPeice: int.tryParse(qtyPerPiece.text.trim()) ?? 1,
      itemStatus: '',
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Form body
// ─────────────────────────────────────────────────────────────────────────────

class _ShpGoodsFormBody extends StatefulWidget {
  const _ShpGoodsFormBody();

  @override
  State<_ShpGoodsFormBody> createState() => _ShpGoodsFormBodyState();
}

class _ShpGoodsFormBodyState extends State<_ShpGoodsFormBody> {
  final _formKey = GlobalKey<FormState>();

  // Header
  final _customerFocus = FocusNode();
  final _storageFocus = FocusNode();

  final customerCtrl = TextEditingController();
  final _itrReferalCodeCtrl = TextEditingController();
  final _itrStorageCtrl = TextEditingController();
  final _irtRemarksCtrl = TextEditingController();
  final _itrEntryDateCtrl = TextEditingController();

  StakeholdersModel? selectedIndividual;
  int? customerId;

  StorageModel? selectedStorage;
  int? selectedStorageId;

  // Rows
  final List<_ItemRowControllers> _rows = [];
  final ScrollController _scrollCtrl = ScrollController();

  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _itrEntryDateCtrl.text = '${now.year.toString().padLeft(4, '0')}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
    _addRow();
  }

  @override
  void dispose() {
    _customerFocus.dispose();
    _storageFocus.dispose();
    customerCtrl.dispose();
    _itrReferalCodeCtrl.dispose();
    _itrStorageCtrl.dispose();
    _irtRemarksCtrl.dispose();
    _itrEntryDateCtrl.dispose();
    for (final r in _rows) {
      r.dispose();
    }
    _scrollCtrl.dispose();
    super.dispose();
  }

  // ── Row management ─────────────────────────────────────────────────────────

  void _addRow() {
    final row = _ItemRowControllers(
      DateTime.now().microsecondsSinceEpoch.toString(),
      onChanged: _onRowChanged,
    );
    row._recompute();
    setState(() => _rows.add(row));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _removeRow(int index) {
    if (_rows.length == 1) {
      setState(() {
        _rows[index].name.clear();
        _rows[index].length.clear();
        _rows[index].width.clear();
        _rows[index].height.clear();
        _rows[index].weight.clear();
        _rows[index].qty.text = '1';
        _rows[index].qtyPerPiece.text = '1';
        _rows[index]._recompute();
      });
      return;
    }
    setState(() {
      final removed = _rows.removeAt(index);
      removed.dispose();
    });
  }

  /// Called from `_ItemRowControllers._recompute()`. Rebuilds the summary.
  void _onRowChanged() {
    if (mounted) setState(() {});
  }

  // ── Summary helpers ────────────────────────────────────────────────────────

  double get _totalCbm {
    double total = 0;
    for (final r in _rows) {
      total += double.tryParse(r.cbm.text) ?? 0;
    }
    return total;
  }

  int get _totalQty {
    int total = 0;
    for (final r in _rows) {
      total += int.tryParse(r.qty.text.trim()) ?? 0;
    }
    return total;
  }

  double get _totalWeight {
    double total = 0;
    for (final r in _rows) {
      total += double.tryParse(r.totalWeight.text) ?? 0;
    }
    return total;
  }

  int get _totalItems {
    int n = 0;
    for (final r in _rows) {
      if (r.name.text.trim().isNotEmpty) n++;
    }
    return n;
  }

  // ── Submit ─────────────────────────────────────────────────────────────────

  Future<void> _submit() async {
    if (_isSubmitting) return;

    if (!(_formKey.currentState?.validate() ?? false)) {
      ToastManager.show(
        context: context,
        title: 'Validation',
        message: 'Please fill all required fields.',
        type: ToastType.error,
      );
      return;
    }

    if (customerId == null) {
      ToastManager.show(
        context: context,
        title: 'Validation',
        message: 'Please select a customer.',
        type: ToastType.error,
      );
      return;
    }

    if (selectedStorageId == null) {
      ToastManager.show(
        context: context,
        title: 'Validation',
        message: 'Please select a storage.',
        type: ToastType.error,
      );
      return;
    }

    final items = <ItemRequest>[];
    for (final row in _rows) {
      final req = row.toRequest();
      if (req != null) items.add(req);
    }

    if (items.isEmpty) {
      ToastManager.show(
        context: context,
        title: 'Validation',
        message: 'Add at least one item.',
        type: ToastType.error,
      );
      return;
    }

    String user = '';
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthenticatedState) {
      user = authState.loginData.usrName ?? '';
    }

    final request = AddItemRequest(
      user: user,
      itrCustomer: customerId!,
      itrReferalCode: _itrReferalCodeCtrl.text.trim(),
      itrStorage: selectedStorageId!,
      irtRemarks: _irtRemarksCtrl.text.trim(),
      itrEntryDate: _itrEntryDateCtrl.text.trim(),
      items: items,
    );

    setState(() => _isSubmitting = true);
    try {
      final res =
      await context.read<ShpGoodsBloc>().repo.addGoods(newItem: request);
      if (!mounted) return;

      final success = res['success'] == true || res['status'] == 'success';
      final errMsg = res['message']?.toString() ??
          res['error']?.toString() ??
          'Failed to add goods.';

      ToastManager.show(
        context: context,
        title: success ? 'Success' : 'Error',
        message: success ? 'Goods added successfully.' : errMsg,
        type: success ? ToastType.success : ToastType.error,
      );

      if (success) {
        _resetForm();
        Navigator.of(context).maybePop();
      }
    } catch (e) {
      if (!mounted) return;
      ToastManager.show(
        context: context,
        title: 'Error',
        message: e.toString(),
        type: ToastType.error,
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _resetForm() {
    _itrReferalCodeCtrl.clear();
    _itrStorageCtrl.clear();
    _irtRemarksCtrl.clear();
    customerCtrl.clear();
    selectedIndividual = null;
    customerId = null;
    selectedStorage = null;
    selectedStorageId = null;
    for (final r in _rows) {
      r.dispose();
    }
    _rows.clear();
    setState(() => _addRow());
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final tr = AppLocalizations.of(context)!;
    return ZFormDialog(
      title: tr.goodsReceipt,
      icon: Icons.inventory_2_outlined,
      width: MediaQuery.sizeOf(context).width * 0.85,
      height: MediaQuery.sizeOf(context).height * 0.9,
      isLoading: _isSubmitting,
      onAction: _submit,
      actionLabel: Text(tr.save),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeaderSection(context, color, textTheme),
            const SizedBox(height: 12),
            _buildItemsHeader(context, color, textTheme),
            const SizedBox(height: 6),
            Expanded(
              child: _rows.isEmpty
                  ? const Center(
                child: NoDataWidget(
                  title: 'No items',
                  message: 'Click "Add item" below to start.',
                  enableAction: false,
                ),
              )
                  : ListView.separated(
                controller: _scrollCtrl,
                itemCount: _rows.length,
                separatorBuilder: (_, _) => const SizedBox(height: 4),
                itemBuilder: (context, index) =>
                    _buildItemRow(context, index, color),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                ZOutlineButton(
                  icon: Icons.add,
                  label: Text(tr.addItem),
                  onPressed: _addRow,
                ),
              ],
            ),
            const SizedBox(height: 10),
            _buildSummaryBar(context, color, textTheme),
          ],
        ),
      ),
    );
  }

  // ── Header ─────────────────────────────────────────────────────────────────

  Widget _buildHeaderSection(BuildContext context, ColorScheme color, TextTheme textTheme) {
    final tr = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // ── Customer ─────────────────────────────────────────────
            Expanded(
              child: GenericTextField<StakeholdersModel, StakeholderBloc, StakeholderState>(
                showAllOnFocus: true,
                controller: customerCtrl,
                focusNode: _customerFocus,
                textInputAction: TextInputAction.next,
                title: tr.customer,
                hintText: tr.customer,
                isRequired: true,
                bloc: context.read<StakeholderBloc>(),
                fetchAllFunction: (bloc) => bloc.add(GetStakeholdersEvent()),
                searchFunction: (bloc, q) => bloc.add(GetStakeholdersEvent(search: q)),
                validator: (v) => (v == null || v.isEmpty)
                    ? tr.required(tr.stakeholders)
                    : null,
                itemBuilder: (context, s) => Padding(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
                  child: Text(
                    '${s.perName} ${s.perLastName}',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
                itemToString: (s) => '${s.perName} ${s.perLastName}',
                stateToLoading: (s) => s is GetStakeholdersLoadingState,
                loadingBuilder: (_) => const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                stateToItems: (s) =>
                s is GetStakeholdersSuccessState ? s.stakeholders : [],
                onSelected: (v) {
                  setState(() {
                    selectedIndividual = v;
                    customerId = v.perId;
                  });
                },
                noResultsText: tr.noDataFound,
                showClearButton: true,
              ),
            ),
            const SizedBox(width: 8),

            // ── Referral ─────────────────────────────────────────────
            Expanded(
              child: ZTextFieldEntitled(
                controller: _itrReferalCodeCtrl,
                title: tr.referralCode,
                hint: 'REF-2026-001',
                showClearButton: true,
              ),
            ),
            const SizedBox(width: 8),

            // ── Storage ──────────────────────────────────────────────
            Expanded(
              child:
              GenericTextField<StorageModel, StorageBloc, StorageState>(
                showAllOnFocus: true,
                controller: _itrStorageCtrl,
                focusNode: _storageFocus,
                textInputAction: TextInputAction.next,
                title: tr.storage,
                hintText: tr.storage,
                isRequired: true,
                bloc: context.read<StorageBloc>(),
                fetchAllFunction: (bloc) => bloc.add(LoadStorageEvent()),
                searchFunction: (bloc, q) => bloc.add(LoadStorageEvent()),
                validator: (v) => (v == null || v.isEmpty)
                    ? tr.required(tr.storage)
                    : null,
                itemBuilder: (context, s) => Padding(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.stgName ?? '',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ],
                  ),
                ),
                itemToString: (s) => s.stgName ?? '',
                stateToLoading: (s) => s is StorageLoadingState,
                loadingBuilder: (_) => const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                stateToItems: (s) =>
                s is StorageLoadedState ? s.storage : [],
                onSelected: (v) {
                  setState(() {
                    selectedStorage = v;
                    selectedStorageId = v.stgId;
                  });
                },
                noResultsText: tr.noDataFound,
                showClearButton: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              flex: 2,
              child: ZTextFieldEntitled(
                controller: _itrEntryDateCtrl,
                title: '${tr.entryDate.toUpperCase()} (YYYY-MM-DD)',
                isRequired: true,
                showClearButton: true,
                validator: (v) {
                  final s = v?.trim() ?? '';
                  if (s.isEmpty) return 'Required';
                  if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(s)) {
                    return 'Format YYYY-MM-DD';
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 4,
              child: ZTextFieldEntitled(
                controller: _irtRemarksCtrl,
                title: tr.remark,
                hint: '',
                maxLength: 200,
                showClearButton: true,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ── Items table header ─────────────────────────────────────────────────────

  Widget _buildItemsHeader(BuildContext context, ColorScheme color, TextTheme textTheme) {
    final tr = AppLocalizations.of(context)!;
    final style = textTheme.titleSmall?.copyWith(
      fontWeight: FontWeight.w700,
      color: color.surface,
      fontSize: 12,
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: color.primary,
        borderRadius: BorderRadius.circular(2),
      ),
      child: Row(
        children: [
          SizedBox(
              width: 30,
              child: Text('#', style: style, textAlign: TextAlign.center)),
          const SizedBox(width: 4),
          Expanded(flex: 3, child: Text(tr.itemDescription.toUpperCase(), style: style)),
          const SizedBox(width: 4),
          SizedBox(width: 90, child: Text(tr.unit.toUpperCase(), style: style)),
          const SizedBox(width: 4),
          SizedBox(width: 70, child: Text(tr.length, style: style)),
          const SizedBox(width: 4),
          SizedBox(width: 70, child: Text(tr.width, style: style)),
          const SizedBox(width: 4),
          SizedBox(width: 70, child: Text(tr.height, style: style)),
          const SizedBox(width: 4),
          SizedBox(width: 90, child: Text(tr.cbm.toUpperCase(), style: style)),
          const SizedBox(width: 4),
          SizedBox(width: 80, child: Text(tr.weight.toUpperCase(), style: style)),
          const SizedBox(width: 4),
          SizedBox(width: 70, child: Text(tr.qty.toUpperCase(), style: style)),
          const SizedBox(width: 4),
          SizedBox(width: 80, child: Text(tr.qtyPcs.toUpperCase(), style: style)),
          const SizedBox(width: 4),
          SizedBox(width: 100, child: Text(tr.totalWeight.toUpperCase(), style: style)),
          const SizedBox(width: 40),
        ],
      ),
    );
  }

  // ── Item row ───────────────────────────────────────────────────────────────

  Widget _buildItemRow(BuildContext context, int index, ColorScheme color) {
    final row = _rows[index];
    final tr = AppLocalizations.of(context)!;
    return Container(
      key: ValueKey(row.rowId),
      decoration: BoxDecoration(
        color:
        index.isEven ? color.surface : color.outline.withValues(alpha: .03),
      ),
      padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 30,
            child: Text(
              '${index + 1}',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: color.onSurfaceVariant,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 4),

          // name
          Expanded(
            flex: 3,
            child: _inlineField(
              controller: row.name,
              focusNode: row.focusNodes[0],
              hint: tr.itemName,
              validator: (v) =>
              (v == null || v.trim().isEmpty) ? 'Required' : null,
              onSubmitted: () => row.focusNodes[1].requestFocus(),
            ),
          ),
          const SizedBox(width: 4),

          // unit
          SizedBox(
            width: 90,
            child: _inlineField(
              controller: row.unit,
              focusNode: row.focusNodes[1],
              hint: tr.pcs,
              onSubmitted: () => row.focusNodes[2].requestFocus(),
            ),
          ),
          const SizedBox(width: 4),

          // L
          SizedBox(
            width: 70,
            child: _inlineField(
              controller: row.length,
              focusNode: row.focusNodes[2],
              hint: '0',
              keyboardType:
              const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*'))
              ],
              onSubmitted: () => row.focusNodes[3].requestFocus(),
            ),
          ),
          const SizedBox(width: 4),

          // W
          SizedBox(
            width: 70,
            child: _inlineField(
              controller: row.width,
              focusNode: row.focusNodes[3],
              hint: '0',
              keyboardType:
              const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*'))
              ],
              onSubmitted: () => row.focusNodes[4].requestFocus(),
            ),
          ),
          const SizedBox(width: 4),

          // H
          SizedBox(
            width: 70,
            child: _inlineField(
              controller: row.height,
              focusNode: row.focusNodes[4],
              hint: '0',
              keyboardType:
              const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*'))
              ],
              onSubmitted: () => row.focusNodes[5].requestFocus(),
            ),
          ),
          const SizedBox(width: 4),

          // CBM (read-only)
          SizedBox(
            width: 90,
            child: _readOnlyField(
                controller: row.cbm, color: color, hint: '0.000'),
          ),
          const SizedBox(width: 4),

          // weight
          SizedBox(
            width: 80,
            child: _inlineField(
              controller: row.weight,
              focusNode: row.focusNodes[5],
              hint: '0',
              keyboardType:
              const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*'))
              ],
              onSubmitted: () => row.focusNodes[6].requestFocus(),
            ),
          ),
          const SizedBox(width: 4),

          // qty
          SizedBox(
            width: 70,
            child: _inlineField(
              controller: row.qty,
              focusNode: row.focusNodes[6],
              hint: '1',
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onSubmitted: () => row.focusNodes[7].requestFocus(),
            ),
          ),
          const SizedBox(width: 4),

          // qty per piece
          SizedBox(
            width: 80,
            child: _inlineField(
              controller: row.qtyPerPiece,
              focusNode: row.focusNodes[7],
              hint: '1',
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onSubmitted: _addRow,
            ),
          ),
          const SizedBox(width: 4),

          // total weight (read-only)
          SizedBox(
            width: 100,
            child: _readOnlyField(
                controller: row.totalWeight, color: color, hint: '0.00'),
          ),
          const SizedBox(width: 4),

          SizedBox(
            width: 40,
            child: IconButton(
              tooltip: 'Remove',
              icon: Icon(Icons.delete_outline, size: 18, color: color.error),
              onPressed: () => _removeRow(index),
            ),
          ),
        ],
      ),
    );
  }

  // ── Summary bar ────────────────────────────────────────────────────────────
  Widget _buildSummaryBar(BuildContext context, ColorScheme color, TextTheme textTheme) {
    final tr = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.primary.withValues(alpha: .06),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.primary.withValues(alpha: .2)),
      ),
      child: Row(
        children: [
          _summaryCell(
            context,
            label: tr.totalItems.toUpperCase(),
            value: '$_totalItems',
            color: color,
          ),
          _summaryDivider(color),
          _summaryCell(
            context,
            label: tr.totalQty.toUpperCase(),
            value: '$_totalQty',
            color: color,
          ),
          _summaryDivider(color),
          _summaryCell(
            context,
            label: tr.cbm.toUpperCase(),
            value: _totalCbm.toStringAsFixed(3),
            color: color,
            highlight: true,
          ),
          _summaryDivider(color),
          _summaryCell(
            context,
            label: tr.totalWeight.toUpperCase(),
            value: '${_totalWeight.toStringAsFixed(2)} kg',
            color: color,
            highlight: true,
          ),
        ],
      ),
    );
  }

  Widget _summaryCell(
      BuildContext context, {
        required String label,
        required String value,
        required ColorScheme color,
        bool highlight = false,
      }) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.4,
              color: color.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: highlight ? color.primary : color.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryDivider(ColorScheme color) {
    return Container(
      width: 1,
      height: 30,
      margin: const EdgeInsets.symmetric(horizontal: 12),
      color: color.outlineVariant.withValues(alpha: .5),
    );
  }

  // ── Field helpers ──────────────────────────────────────────────────────────

  Widget _inlineField({
    required TextEditingController controller,
    required FocusNode focusNode,
    String? hint,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
    VoidCallback? onSubmitted,
  }) {
    final scheme = Theme.of(context).colorScheme;

    final idleBorder = OutlineInputBorder(
      borderRadius: BorderRadius.zero,
      borderSide: BorderSide(color: scheme.outlineVariant, width: 1),
    );
    final focusedBorder = OutlineInputBorder(
      borderRadius: BorderRadius.zero,
      borderSide: BorderSide(color: scheme.primary, width: 1.4),
    );
    final errorBorder = OutlineInputBorder(
      borderRadius: BorderRadius.zero,
      borderSide: BorderSide(color: scheme.error, width: 1.2),
    );
    final focusedErrorBorder = OutlineInputBorder(
      borderRadius: BorderRadius.zero,
      borderSide: BorderSide(color: scheme.error, width: 1.4),
    );

    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      validator: validator,
      cursorColor: scheme.primary,
      style: const TextStyle(fontSize: 12),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(fontSize: 12, color: scheme.outline),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        border: idleBorder,
        enabledBorder: idleBorder,
        focusedBorder: focusedBorder,
        errorBorder: errorBorder,
        focusedErrorBorder: focusedErrorBorder,
        disabledBorder: idleBorder,
      ),
      onFieldSubmitted: (_) => onSubmitted?.call(),
    );
  }

  Widget _readOnlyField({
    required TextEditingController controller,
    required ColorScheme color,
    String? hint,
  }) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.zero,
      borderSide: BorderSide(color: color.outlineVariant, width: 1),
    );

    return TextFormField(
      controller: controller,
      readOnly: true,
      enabled: false,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(fontSize: 12, color: color.outline),
        isDense: true,
        filled: true,
        fillColor: color.surfaceContainerHigh.withValues(alpha: .6),
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        border: border,
        enabledBorder: border,
        disabledBorder: border,
        focusedBorder: border,
        errorBorder: border,
        focusedErrorBorder: border,
      ),
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: color.onSurfaceVariant,
      ),
    );
  }
}