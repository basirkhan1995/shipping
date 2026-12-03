import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shipping/Features/PrintSettings/report_model.dart';

import '../../../../../../../Features/Date/shamsi_converter.dart';           // ✅ toFullDateTime
import '../../../../../../../Features/Other/form_dialog.dart';
import '../../../../../../../Features/Other/generic_textfield.dart';
import '../../../../../../../Features/Other/responsive_widget.dart';
import '../../../../../../../Features/PrintSettings/print_preview.dart';
import '../../../../../../../Features/Widgets/no_data_widget.dart';
import '../../../../../../../Features/Widgets/toast.dart';
import '../../../../../../../Features/Widgets/zbutton.dart';
import '../../../../../../../Features/Widgets/ztextfield.dart';
import '../../../../../../../l10n/app_localizations.dart';
import '../../../../../../Auth/bloc/auth_bloc.dart';
import '../../../../../../Auth/features/com_logo.dart';                      // ✅ CompanyLogoUtils
import '../../../../Settings/View/Company/Storage/bloc/storage_bloc.dart';
import '../../../../Settings/View/Company/Storage/model/storage_model.dart';
import '../../../../Settings/Visibility/bloc/settings_visible_bloc.dart';
import '../../../../Stakeholder/bloc/stakeholder_bloc.dart';
import '../../../../Stakeholder/model/stk_model.dart';
import '../PDF/goods_receipt_pdf.dart';
import '../bloc/shp_goods_bloc.dart';
import '../model/shp_goods_model.dart';

class ShpGoodsForm extends StatelessWidget {
  final int? initialId;
  const ShpGoodsForm({super.key,this.initialId});

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      mobile: _ShpGoodsFormBody(initialId),
      tablet: _ShpGoodsFormBody(initialId),
      desktop: _ShpGoodsFormBody(initialId),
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

  /// Source itemID from the server; null for brand-new rows.
  int? itemId;

  /// Called whenever a value that affects the summary changes.
  final VoidCallback onChanged;

  _ItemRowControllers(this.rowId, {required this.onChanged})
      : name = TextEditingController(),
        unit = TextEditingController(text: 'Pcs'),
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

  factory _ItemRowControllers.fromItem(
      GoodsItemModel it, {
        required VoidCallback onChanged,
      }) {
    final r = _ItemRowControllers(
      'item-${it.itemID}',
      onChanged: onChanged,
    )..itemId = it.itemID;

    r.name.text = it.itemName;
    r.unit.text = it.itemUnit.isEmpty ? 'Pcs' : it.itemUnit;
    r.length.text = _num(it.itemLength);
    r.height.text = _num(it.itemHeight);
    r.width.text = _num(it.itemWidth);
    r.weight.text = _num(it.itemWeight);
    r.qty.text = '${it.itemQty}';
    r.qtyPerPiece.text = '${it.itemQtyPerPeice}';
    r._recompute();
    return r;
  }

  static String _num(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  void _recompute() {
    final l = double.tryParse(length.text.trim()) ?? 0;
    final w = double.tryParse(width.text.trim()) ?? 0;
    final h = double.tryParse(height.text.trim()) ?? 0;
    final wt = double.tryParse(weight.text.trim()) ?? 0;
    final q = int.tryParse(qty.text.trim()) ?? 0;

    final perUnitCbm = (l * w * h) / 1000000;
    cbm.text = (perUnitCbm * q).toStringAsFixed(3);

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
      itemID: itemId,
      itemName: nameText,
      itemDescription: '',
      itemUnit: unit.text.trim().isEmpty ? 'Pcs' : unit.text.trim(),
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
  final int? initialId;
  const _ShpGoodsFormBody(this.initialId);

  @override
  State<_ShpGoodsFormBody> createState() => _ShpGoodsFormBodyState();
}

class _ShpGoodsFormBodyState extends State<_ShpGoodsFormBody> {
  final _formKey = GlobalKey<FormState>();

  // ── Header focus nodes ───────────────────────────────────────────────
  final _entryDateFocus = FocusNode();
  final _customerFocus = FocusNode();
  final _storageFocus = FocusNode();
  final _referralFocus = FocusNode();
  final _remarksFocus = FocusNode();
  final _idFocus = FocusNode();

  // Header controllers
  final customerCtrl = TextEditingController();
  final _itrReferalCodeCtrl = TextEditingController();
  final _itrStorageCtrl = TextEditingController();
  final _irtRemarksCtrl = TextEditingController();
  final _itrEntryDateCtrl = TextEditingController();
  final _idCtrl = TextEditingController();

  // Header selections
  int? customerId;
  int? selectedStorageId;

  // Edit mode
  int? _editingId; // receivingNo when editing
  bool _isFetching = false;
  bool _isSubmitting = false;
  bool _showFetchBar = false;

  GoodsModel? _lastFetched;
  int? _pendingServerId;

  // Rows
  final List<_ItemRowControllers> _rows = [];
  final ScrollController _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _itrEntryDateCtrl.text =
    '${now.year.toString().padLeft(4, '0')}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
    _addRow(focus: false);


    final initial = widget.initialId;
    if (initial != null && initial > 0) {
      _idCtrl.text   = '$initial';
      _showFetchBar  = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _fetchById();
      });
    }
  }

  @override
  void dispose() {
    _entryDateFocus.dispose();
    _customerFocus.dispose();
    _storageFocus.dispose();
    _referralFocus.dispose();
    _remarksFocus.dispose();
    _idFocus.dispose();
    customerCtrl.dispose();
    _itrReferalCodeCtrl.dispose();
    _itrStorageCtrl.dispose();
    _irtRemarksCtrl.dispose();
    _itrEntryDateCtrl.dispose();
    _idCtrl.dispose();
    for (final r in _rows) {
      r.dispose();
    }
    _scrollCtrl.dispose();
    super.dispose();
  }

  // ── Row management ─────────────────────────────────────────────────────
  void _addRow({bool focus = true}) {
    final row = _ItemRowControllers(
      DateTime.now().microsecondsSinceEpoch.toString(),
      onChanged: _onRowChanged,
    );
    row._recompute();
    setState(() => _rows.add(row));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
      if (!focus) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        row.focusNodes.first.requestFocus();
      });
    });
  }

  void _focusFirstItem() {
    if (_rows.isEmpty) {
      _addRow();
      return;
    }
    if (_scrollCtrl.hasClients) {
      _scrollCtrl.animateTo(
        0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    }
    _rows.first.focusNodes.first.requestFocus();
  }

  void _removeRow(int index) {
    if (_rows.length == 1) {
      setState(() {
        final r = _rows[index];
        r.name.clear();
        r.unit.text = 'Pcs';
        r.length.clear();
        r.width.clear();
        r.height.clear();
        r.weight.clear();
        r.qty.text = '1';
        r.qtyPerPiece.text = '1';
        r.itemId = null;
        r._recompute();
      });
      return;
    }
    setState(() {
      final removed = _rows.removeAt(index);
      removed.dispose();
    });
  }

  void _onRowChanged() {
    if (mounted) setState(() {});
  }

  // ── Summary helpers ────────────────────────────────────────────────────
  double get _totalCbm =>
      _rows.fold(0, (s, r) => s + (double.tryParse(r.cbm.text) ?? 0));

  double get _totalWeight =>
      _rows.fold(0, (s, r) => s + (double.tryParse(r.totalWeight.text) ?? 0));

  int get _totalQty =>
      _rows.fold(0, (s, r) => s + (int.tryParse(r.qty.text.trim()) ?? 0));

  int get _totalItems =>
      _rows.where((r) => r.name.text.trim().isNotEmpty).length;

  // ── Fetch by ID ────────────────────────────────────────────────────────
  Future<void> _fetchById() async {
    final raw = _idCtrl.text.trim();
    final id = int.tryParse(raw);
    if (id == null) {
      ToastManager.show(
        context: context,
        title: 'Validation',
        message: 'Enter a valid numeric ID.',
        type: ToastType.error,
      );
      return;
    }
    setState(() => _isFetching = true);
    context.read<ShpGoodsBloc>().add(FetchGoodsByIdEvent(id));
  }

  void _populateFromFetch(GoodsModel g) {
    _lastFetched = g;
    customerCtrl.text = g.fullName;
    _itrReferalCodeCtrl.text = g.customerCode;
    _itrStorageCtrl.text = g.stgName;
    _irtRemarksCtrl.text = g.remarks ?? '';
    if ((g.entryDate ?? '').isNotEmpty) {
      _itrEntryDateCtrl.text = g.entryDate!;
    }
    customerId = g.perID;
    selectedStorageId = g.stgId;

    for (final r in _rows) {
      r.dispose();
    }
    _rows.clear();
    for (final it in g.items) {
      _rows.add(_ItemRowControllers.fromItem(it, onChanged: _onRowChanged));
    }
    if (_rows.isEmpty) {
      _addRow(focus: false);
    }

    setState(() {
      _editingId = g.receivingNo;
      _showFetchBar = true;
    });
  }

  // ── Submit ─────────────────────────────────────────────────────────────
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

    final items = _rows
        .map((r) => r.toRequest())
        .whereType<ItemRequest>()
        .toList();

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

    final isUpdate = _editingId != null;

    final request = AddItemRequest(
      user: user,
      itrID: _editingId,
      itrCustomer: customerId!,
      itrReferalCode: _itrReferalCodeCtrl.text.trim(),
      itrStorage: selectedStorageId!,
      irtRemarks: _irtRemarksCtrl.text.trim(),
      itrEntryDate: _itrEntryDateCtrl.text.trim(),
      items: items,
    );

    setState(() => _isSubmitting = true);
    try {
      final bloc = context.read<ShpGoodsBloc>();
      if (isUpdate) {
        bloc.add(UpdateGoodsEvent(request));
      } else {
        bloc.add(AddGoodsEvent(request));
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ToastManager.show(
        context: context,
        title: 'Error',
        message: e.toString(),
        type: ToastType.error,
      );
    }
  }

  void _resetForm() {
    _idCtrl.clear();
    _itrReferalCodeCtrl.clear();
    _itrStorageCtrl.clear();
    _irtRemarksCtrl.clear();
    customerCtrl.clear();
    customerId = null;
    selectedStorageId = null;
    _lastFetched = null;
    _pendingServerId = null;
    _editingId = null;
    _isFetching = false;
    _showFetchBar = false;
    for (final r in _rows) {
      r.dispose();
    }
    _rows.clear();
    setState(() => _addRow(focus: false));
  }

  GoodsModel _currentFormAsModel() {
    final items = <GoodsItemModel>[];
    final fetchedItems = _lastFetched?.items ?? const <GoodsItemModel>[];

    GoodsItemModel? findFetched(int? id) {
      if (id == null) return null;
      for (final it in fetchedItems) {
        if (it.itemID == id) return it;
      }
      return null;
    }

    for (final r in _rows) {
      final name = r.name.text.trim();
      if (name.isEmpty) continue;

      final l  = double.tryParse(r.length.text.trim()) ?? 0;
      final w  = double.tryParse(r.width.text.trim())  ?? 0;
      final h  = double.tryParse(r.height.text.trim()) ?? 0;
      final wt = double.tryParse(r.weight.text.trim()) ?? 0;
      final q  = int.tryParse(r.qty.text.trim()) ?? 0;

      final perUnitCbm = (l * w * h) / 1000000;
      final rowCbm     = perUnitCbm * q;

      final src = findFetched(r.itemId);

      items.add(GoodsItemModel(
        itemID: r.itemId ?? 0,
        itemName: name,
        itemDescription: '',
        itemUnit: r.unit.text.trim().isEmpty ? 'Pcs' : r.unit.text.trim(),
        itemLength: l,
        itemHeight: h,
        itemWidth: w,
        itemWeight: wt,
        itemCategory: src?.itemCategory ?? '1',
        itemQty: q,
        itemQtyPerPeice: int.tryParse(r.qtyPerPiece.text.trim()) ?? 1,
        cbm: perUnitCbm.toStringAsFixed(3),
        totalCBM: rowCbm.toStringAsFixed(3),
        status: src?.status ?? '',
      ));
    }

    final fetched = _lastFetched;

    return GoodsModel(
      receivingNo: fetched?.receivingNo ?? _editingId ?? _pendingServerId ?? 0,
      perID: customerId ?? fetched?.perID ?? 0,
      fullName: customerCtrl.text.trim().isNotEmpty
          ? customerCtrl.text.trim()
          : (fetched?.fullName ?? ''),
      customerCode: _itrReferalCodeCtrl.text.trim().isNotEmpty
          ? _itrReferalCodeCtrl.text.trim()
          : (fetched?.customerCode ?? ''),
      stgName: _itrStorageCtrl.text.trim().isNotEmpty
          ? _itrStorageCtrl.text.trim()
          : (fetched?.stgName ?? ''),
      remarks: _irtRemarksCtrl.text.trim().isEmpty
          ? null
          : _irtRemarksCtrl.text.trim(),
      entryDate: _itrEntryDateCtrl.text.trim().isEmpty
          ? null
          : _itrEntryDateCtrl.text.trim(),
      items: items,
    );
  }


  bool get _canPrint => _rows.any((r) => r.name.text.trim().isNotEmpty) || _lastFetched != null;

  void _openPdfPreview() {
    if (!_canPrint) {
      ToastManager.show(
        context: context,
        title: 'Nothing to print',
        message: 'Add at least one item or fetch a receipt first.',
        type: ToastType.warning,
      );
      return;
    }
    _pdfPreview(_currentFormAsModel());
  }


  Future<void> _pdfPreview(GoodsModel goods) async {
    final visibilityState = context.read<SettingsVisibleBloc>().state;
    final authState = context.read<AuthBloc>().state;

    final settings = ReportModel();

    if (authState is AuthenticatedState) {
      final auth = authState.loginData;

      settings.comName = auth.company?.comName ?? '';
      settings.comAddress = auth.company?.comAddress ?? '';
      settings.usrPrintedBy = auth.usrName ?? '';
      settings.compPhone = auth.company?.comPhone ?? '';
      settings.comEmail = auth.company?.comEmail ?? '';
      settings.comWhatsApp = auth.company?.comWhatsapp ?? '';
      settings.comWebsite = auth.company?.comWebsite ?? '';
      settings.comFacebook = auth.company?.comFb ?? '';
      settings.comInstagram = auth.company?.comInsta ?? '';
      settings.slogan = auth.company?.comDetails ?? '';
      settings.statementDate = DateTime.now().toFullDateTime;

      final logo = CompanyLogoUtils.safeBytes(auth.company?.comLogo);
      settings.comLogo =
      (logo == null || logo.isEmpty) ? null : logo;
    }

    final company = settings.copyWith(
      visible: visibilityState,
      customTermsAndConditions:
      visibilityState.customTermsAndConditions,
    );

    if (!mounted) return;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return PrintPreviewDialog<GoodsModel>(
          data: goods,
          company: company,

          buildPreview: ({
            required data,
            required language,
            required orientation,
            required pageFormat,
          }) {
            return GoodsReceiptPrintSettings().printPreview(
              company: company,
              language: language,
              orientation: orientation,
              pageFormat: pageFormat,
              info: data,
            );
          },

          onPrint: ({
            required data,
            required language,
            required orientation,
            required pageFormat,
            required selectedPrinter,
            required copies,
            required pages,
          }) {
            return GoodsReceiptPrintSettings().printDocument(
              info: data,
              company: company,
              language: language,
              orientation: orientation,
              pageFormat: pageFormat,
              selectedPrinter: selectedPrinter,
              copies: copies,
              pages: pages,
            );
          },

          onSave: ({
            required data,
            required language,
            required orientation,
            required pageFormat,
          }) {
            return GoodsReceiptPrintSettings().createDocument(
              info: data,
              company: company,
              language: language,
              orientation: orientation,
              pageFormat: pageFormat,
            );
          },
        );
      },
    );
  }
  Future<void> _confirmAndDelete() async {
    final id = _editingId;
    if (id == null) return;

    final bloc = context.read<ShpGoodsBloc>();
    final auth = context.read<AuthBloc>().state;
    final user = (auth is AuthenticatedState)
        ? (auth.loginData.usrName ?? '')
        : '';

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete receipt?'),
        content: Text('Receipt #$id will be permanently removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (!mounted) return;
    if (ok != true) return;

    setState(() => _isSubmitting = true);
    bloc.add(DeleteGoodsEvent(user: user, itrID: id));
  }

  // ── Build ──────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final tr = AppLocalizations.of(context)!;
    final isEdit = _editingId != null;

    return BlocListener<ShpGoodsBloc, ShpGoodsState>(
      listener: (context, state) {

        final trLocal = AppLocalizations.of(context)!;

        // ── fetch results ──────────────────────────────────────────────
        if (state is ShpGoodsFetchedByIdState && _isFetching) {
          _populateFromFetch(state.goods);
          setState(() => _isFetching = false);
          ToastManager.show(
            context: context,
            title: 'Loaded',
            message: 'Goods #${state.goods.receivingNo} loaded for editing.',
            type: ToastType.success,
          );
          return;
        }
        if (state is ShpGoodsNotFoundState && _isFetching) {
          setState(() => _isFetching = false);
          ToastManager.show(
            context: context,
            title: 'Not Found',
            message: 'No goods with ID ${state.id}.',
            type: ToastType.error,
          );
          return;
        }

        // ── errors only if they came from THIS form ────────────────────
        if (state is ShpGoodsErrorState && (_isSubmitting || _isFetching)) {
          if (_isFetching) setState(() => _isFetching = false);
          if (_isSubmitting) setState(() => _isSubmitting = false);
          ToastManager.show(
            context: context,
            title: 'Error',
            message: state.error,
            type: ToastType.error,
          );
          return;
        }

        // ── submit success ────────────────────────────────────────────
        if (state is ShpGoodsSubmittedState) {
          if (!_isSubmitting) return;
          setState(() => _isSubmitting = false);

          final merged = state.goods.copyWith(
            fullName: customerCtrl.text.trim(),
            stgName: _itrStorageCtrl.text.trim(),
            perID: customerId ?? state.goods.perID,
          );
          _lastFetched = merged;

          ToastManager.show(
            context: context,
            title: trLocal.successTitle,
            message: 'Goods ${state.wasUpdate ? 'updated' : 'added'} successfully.',
            type: ToastType.success,
          );

          _pdfPreview(_currentFormAsModel());

          final navigator = Navigator.of(context);

          Future.delayed(const Duration(milliseconds: 400), () {
            if (!mounted) return;
            _resetForm();
            navigator.maybePop();
          });
          return;
        }
      },
      child: ZFormDialog(
        title:
        isEdit ? '${tr.update.toUpperCase()} #$_editingId' : tr.goodsReceipt,
        icon: isEdit ? Icons.edit_outlined : Icons.inventory_2_outlined,
        width: MediaQuery.sizeOf(context).width * 0.85,
        height: MediaQuery.sizeOf(context).height * 0.9,
        isLoading: _isSubmitting,
        onAction: _submit,
        actionLabel: Text(isEdit ? tr.update : tr.save),

        headerLeading: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isEdit)
              IconButton(
                tooltip: tr.addNew,
                icon: const Icon(Icons.add, size: 22),
                onPressed: _resetForm,
              ),
            IconButton(
              tooltip: 'Print',
              icon: const Icon(Icons.print, size: 22),
              // ✅ guarded, uses _openPdfPreview (no args), not _pdfPreview
              onPressed: _canPrint ? _openPdfPreview : null,
            ),
            if (isEdit)
              IconButton(
                tooltip: 'Delete',
                icon: const Icon(Icons.delete, size: 22),
                onPressed: (_isSubmitting || _isFetching) ? null : _confirmAndDelete,
              ),
            IconButton(
              tooltip: _showFetchBar ? 'Hide ID lookup' : 'Show ID lookup',
              icon: Icon(
                _showFetchBar ? Icons.search_off_rounded : Icons.search,
                size: 22,
              ),
              onPressed: () => setState(() => _showFetchBar = !_showFetchBar),
            ),
          ],
        ),

        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AnimatedSize(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeInOut,
                alignment: Alignment.topCenter,
                child: _showFetchBar
                    ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildIdBar(context, color, tr, isEdit),
                    const SizedBox(height: 5),
                  ],
                )
                    : const SizedBox.shrink(),
              ),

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
                    onPressed: () => _addRow(),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _buildSummaryBar(context, color, textTheme),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIdBar(
      BuildContext context, ColorScheme color, AppLocalizations tr, bool isEdit) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: 200,
            child: ZTextFieldEntitled(
              title: '',
              controller: _idCtrl,
              trailing: _isFetching
                  ? const SizedBox(
                  width: 15,
                  height: 15,
                  child: CircularProgressIndicator())
                  : null,
              focusNode: _idFocus,
              showClearButton: true,
              icon: Icons.qr_code_2_rounded,
              hint: "0001",
              keyboardType: TextInputType.number,
              inputFormat: [FilteringTextInputFormatter.digitsOnly],
              textInputAction: TextInputAction.search,
              onFieldSubmitted: (_) => _fetchById(),
            ),
          ),
        ],
      ),
    );
  }

  // ── Header ─────────────────────────────────────────────────────────────
  Widget _buildHeaderSection(
      BuildContext context, ColorScheme color, TextTheme textTheme) {
    final tr = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              flex: 1,
              child: ZTextFieldEntitled(
                controller: _itrEntryDateCtrl,
                focusNode: _entryDateFocus,
                textInputAction: TextInputAction.next,
                title: '${tr.entryDate.toUpperCase()} (YYYY-MM-DD)',
                isRequired: true,
                showClearButton: true,
                onFieldSubmitted: (_) => _customerFocus.requestFocus(),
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
              child: GenericTextField<StakeholdersModel, StakeholderBloc,
                  StakeholderState>(
                showAllOnFocus: true,
                controller: customerCtrl,
                focusNode: _customerFocus,
                textInputAction: TextInputAction.next,
                title: tr.customer,
                hintText: tr.customer,
                isRequired: true,
                bloc: context.read<StakeholderBloc>(),
                fetchAllFunction: (bloc) => bloc.add(GetStakeholdersEvent()),
                searchFunction: (bloc, q) =>
                    bloc.add(GetStakeholdersEvent(search: q)),
                validator: (v) =>
                (v == null || v.isEmpty) ? tr.required(tr.stakeholders) : null,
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
                    customerId = v.perId;
                  });
                },
                onFieldSubmitted: (_) => _storageFocus.requestFocus(),
                noResultsText: tr.noDataFound,
                showClearButton: true,
              ),
            ),
            const SizedBox(width: 8),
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
                validator: (v) =>
                (v == null || v.isEmpty) ? tr.required(tr.storage) : null,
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
                stateToItems: (s) => s is StorageLoadedState ? s.storage : [],
                onSelected: (v) {
                  setState(() {
                    selectedStorageId = v.stgId;
                  });
                },
                onFieldSubmitted: (_) => _referralFocus.requestFocus(),
                noResultsText: tr.noDataFound,
                showClearButton: true,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ZTextFieldEntitled(
                controller: _itrReferalCodeCtrl,
                focusNode: _referralFocus,
                textInputAction: TextInputAction.next,
                title: tr.referralCode,
                hint: 'REF-2026-001',
                showClearButton: true,
                onFieldSubmitted: (_) => _focusFirstItem(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ZTextFieldEntitled(
          controller: _irtRemarksCtrl,
          focusNode: _remarksFocus,
          textInputAction: TextInputAction.next,
          title: tr.remark,
          hint: '',
          maxLength: 200,
          showClearButton: true,
          onFieldSubmitted: (_) => _focusFirstItem(),
        ),
      ],
    );
  }

  // ── Items table header ─────────────────────────────────────────────────
  Widget _buildItemsHeader(
      BuildContext context, ColorScheme color, TextTheme textTheme) {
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
          Expanded(
              flex: 3,
              child: Text(tr.itemDescription.toUpperCase(), style: style)),
          const SizedBox(width: 4),
          SizedBox(width: 90, child: Text(tr.unit.toUpperCase(), style: style)),
          const SizedBox(width: 4),
          SizedBox(width: 70, child: Text(tr.qty.toUpperCase(), style: style)),
          const SizedBox(width: 4),
          SizedBox(width: 80, child: Text(tr.qtyPcs.toUpperCase(), style: style)),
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
          SizedBox(
              width: 100,
              child: Text(tr.totalWeight.toUpperCase(), style: style)),
          const SizedBox(width: 40),
        ],
      ),
    );
  }

  // ── Item row ───────────────────────────────────────────────────────────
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
          Expanded(
            flex: 3,
            child: _inlineField(
              controller: row.name,
              focusNode: row.focusNodes[0],
              hint: tr.itemName,
              textInputAction: TextInputAction.next,
              validator: (v) =>
              (v == null || v.trim().isEmpty) ? 'Required' : null,
              onSubmitted: () => row.focusNodes[1].requestFocus(),
            ),
          ),
          const SizedBox(width: 4),
          SizedBox(
            width: 90,
            child: _inlineField(
              controller: row.unit,
              focusNode: row.focusNodes[1],
              hint: tr.pcs,
              textInputAction: TextInputAction.next,
              onSubmitted: () => row.focusNodes[2].requestFocus(),
            ),
          ),
          const SizedBox(width: 4),
          SizedBox(
            width: 70,
            child: _inlineField(
              controller: row.qty,
              focusNode: row.focusNodes[2],
              hint: '1',
              textInputAction: TextInputAction.next,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onSubmitted: () => row.focusNodes[3].requestFocus(),
            ),
          ),
          const SizedBox(width: 4),
          SizedBox(
            width: 80,
            child: _inlineField(
              controller: row.qtyPerPiece,
              focusNode: row.focusNodes[3],
              hint: '1',
              textInputAction: TextInputAction.next,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onSubmitted: () => row.focusNodes[4].requestFocus(),
            ),
          ),
          const SizedBox(width: 4),
          SizedBox(
            width: 70,
            child: _inlineField(
              controller: row.length,
              focusNode: row.focusNodes[4],
              hint: '0',
              textInputAction: TextInputAction.next,
              keyboardType:
              const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*'))
              ],
              onSubmitted: () => row.focusNodes[5].requestFocus(),
            ),
          ),
          const SizedBox(width: 4),
          SizedBox(
            width: 70,
            child: _inlineField(
              controller: row.width,
              focusNode: row.focusNodes[5],
              hint: '0',
              textInputAction: TextInputAction.next,
              keyboardType:
              const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*'))
              ],
              onSubmitted: () => row.focusNodes[6].requestFocus(),
            ),
          ),
          const SizedBox(width: 4),
          SizedBox(
            width: 70,
            child: _inlineField(
              controller: row.height,
              focusNode: row.focusNodes[6],
              hint: '0',
              textInputAction: TextInputAction.next,
              keyboardType:
              const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*'))
              ],
              onSubmitted: () => row.focusNodes[7].requestFocus(),
            ),
          ),
          const SizedBox(width: 4),
          SizedBox(
            width: 90,
            child: _readOnlyField(
                controller: row.cbm, color: color, hint: '0.000'),
          ),
          const SizedBox(width: 4),
          SizedBox(
            width: 80,
            child: _inlineField(
              controller: row.weight,
              focusNode: row.focusNodes[7],
              hint: '0',
              textInputAction: TextInputAction.next,
              keyboardType:
              const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*'))
              ],
              onSubmitted: () => _addRow(focus: true),
            ),
          ),
          const SizedBox(width: 4),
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

  // ── Summary bar ────────────────────────────────────────────────────────
  Widget _buildSummaryBar(
      BuildContext context, ColorScheme color, TextTheme textTheme) {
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

  // ── Field helpers ──────────────────────────────────────────────────────
  Widget _inlineField({
    required TextEditingController controller,
    required FocusNode focusNode,
    String? hint,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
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
      textInputAction: textInputAction ?? TextInputAction.next,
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