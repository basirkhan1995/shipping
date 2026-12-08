import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shipping/l10n/app_localizations.dart';
import '../../../../Features/Date/zdate_picker.dart';
import '../../../../Features/Other/form_dialog.dart';
import '../../../../Features/Other/image_crop.dart';
import '../../../../Features/Other/image_helper.dart';
import '../../../../Features/Widgets/utils.dart';
import '../../../../Features/Widgets/ztextfield.dart';
import '../../../../Features/Other/zdropdown.dart';
import 'bloc/stakeholder_bloc.dart';
import 'model/stk_model.dart';

class StakeholderFormDialog extends StatefulWidget {
  final StakeholdersModel? existing;
  const StakeholderFormDialog({super.key, this.existing});

  @override
  State<StakeholderFormDialog> createState() =>
      _StakeholderFormDialogState();
}

class _StakeholderFormDialogState extends State<StakeholderFormDialog> {
  final _formKey = GlobalKey<FormState>();

  static const _genders = ['Male', 'Female', 'Other'];

  late final TextEditingController _perCode;
  late final TextEditingController _firstName;
  late final TextEditingController _lastName;
  late final TextEditingController _phone;
  late final TextEditingController _email;
  late final TextEditingController _enidNo;
  late final TextEditingController _addName;
  late final TextEditingController _addCity;
  late final TextEditingController _addProvince;
  late final TextEditingController _addCountry;
  late final TextEditingController _addZip;

  late final FocusNode _perCodeFocus;
  late final FocusNode _firstNameFocus;
  late final FocusNode _lastNameFocus;
  late final FocusNode _phoneFocus;
  late final FocusNode _emailFocus;
  late final FocusNode _enidNoFocus;
  late final FocusNode _addNameFocus;
  late final FocusNode _addCityFocus;
  late final FocusNode _addProvinceFocus;
  late final FocusNode _addCountryFocus;
  late final FocusNode _addZipFocus;

  Uint8List? _selectedImageBytes;

  // ── Submit state (drives spinner + inline error) ────────────────
  bool _isSubmitting = false;
  String? _submitError;
  late final StakeholderBloc _bloc;

  Future<void> _pickAndCropImage() async {
    final messenger = ScaffoldMessenger.of(context);
    final perId = widget.existing?.perId;

    final imageBytes = await Utils.pickImage();
    if (!mounted || imageBytes == null || imageBytes.isEmpty) return;

    try {
      final cropped = await showImageCropper(
        context: context,
        imageBytes: imageBytes,
      );
      if (!mounted || cropped == null || cropped.isEmpty) return;

      setState(() => _selectedImageBytes = cropped);

      if (perId != null) {
        _bloc.add(
          UploadStkProfileImageEvent(perId: perId, image: cropped),
        );
      }
    } catch (e) {
      debugPrint('Image crop failed: $e');
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(content: Text('Image crop failed: $e')),
        );
      }
    }
  }

  static Widget _buildHeroShuttle(
      BuildContext flightContext,
      Animation<double> animation,
      HeroFlightDirection direction,
      BuildContext fromHeroContext,
      BuildContext toHeroContext,
      ) {
    return ClipOval(
      child: Material(
        color: Colors.transparent,
        child: (toHeroContext.widget as Hero).child,
      ),
    );
  }

  String? _dobIso;
  String? _gender;
  bool _isMailing = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;

    _perCode = TextEditingController(text: e?.perCode ?? '');
    _firstName = TextEditingController(text: e?.perName ?? '');
    _lastName = TextEditingController(text: e?.perLastName ?? '');
    _phone = TextEditingController(text: e?.perPhone ?? '');
    _email = TextEditingController(text: e?.perEmail ?? '');
    _enidNo = TextEditingController(text: e?.perEnidNo ?? '');
    _addName = TextEditingController(text: e?.addName ?? '');
    _addCity = TextEditingController(text: e?.addCity ?? '');
    _addProvince = TextEditingController(text: e?.addProvince ?? '');
    _addCountry = TextEditingController(text: e?.addCountry ?? '');
    _addZip = TextEditingController(text: e?.addZipCode ?? '');
    _gender = e?.perGender;
    _isMailing = (e?.addMailing ?? 0) == 1;

    _perCodeFocus = FocusNode();
    _firstNameFocus = FocusNode();
    _lastNameFocus = FocusNode();
    _phoneFocus = FocusNode();
    _emailFocus = FocusNode();
    _enidNoFocus = FocusNode();
    _addNameFocus = FocusNode();
    _addCityFocus = FocusNode();
    _addProvinceFocus = FocusNode();
    _addCountryFocus = FocusNode();
    _addZipFocus = FocusNode();

    final dob = e?.perDoB;
    if (dob != null) {
      _dobIso = '${dob.year.toString().padLeft(4, '0')}-'
          '${dob.month.toString().padLeft(2, '0')}-'
          '${dob.day.toString().padLeft(2, '0')}';
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Resolve the bloc once — the dialog is always shown under the same
    // BlocProvider as the calling screen.
    _bloc = context.read<StakeholderBloc>();
  }

  @override
  void dispose() {
    _perCode.dispose();
    _firstName.dispose();
    _lastName.dispose();
    _phone.dispose();
    _email.dispose();
    _enidNo.dispose();
    _addName.dispose();
    _addCity.dispose();
    _addProvince.dispose();
    _addCountry.dispose();
    _addZip.dispose();

    _perCodeFocus.dispose();
    _firstNameFocus.dispose();
    _lastNameFocus.dispose();
    _phoneFocus.dispose();
    _emailFocus.dispose();
    _enidNoFocus.dispose();
    _addNameFocus.dispose();
    _addCityFocus.dispose();
    _addProvinceFocus.dispose();
    _addCountryFocus.dispose();
    _addZipFocus.dispose();

    super.dispose();
  }

  DateTime? _parseIso(String? s) {
    if (s == null || s.isEmpty) return null;
    return DateTime.tryParse(s);
  }

  /// Validate → build model → dispatch via bloc → keep dialog open.
  /// Success pops the dialog; failure keeps it open with inline error.
  void _submit() {
    if (_isSubmitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final model = StakeholdersModel(
      perId: widget.existing?.perId,
      perCode: _perCode.text.trim().isEmpty ? null : _perCode.text.trim(),
      perLock: widget.existing?.perLock ?? 0,
      perName: _firstName.text.trim(),
      perLastName: _lastName.text.trim(),
      perGender: _gender,
      perDoB: _parseIso(_dobIso),
      perEnidNo: _enidNo.text.trim().isEmpty ? null : _enidNo.text.trim(),
      perPhone: _phone.text.trim().isEmpty ? null : _phone.text.trim(),
      perEmail: _email.text.trim().isEmpty ? null : _email.text.trim(),
      addId: widget.existing?.addId,
      addName: _addName.text.trim().isEmpty ? null : _addName.text.trim(),
      addCity: _addCity.text.trim().isEmpty ? null : _addCity.text.trim(),
      addProvince:
      _addProvince.text.trim().isEmpty ? null : _addProvince.text.trim(),
      addCountry:
      _addCountry.text.trim().isEmpty ? null : _addCountry.text.trim(),
      addZipCode: _addZip.text.trim().isEmpty ? null : _addZip.text.trim(),
      addMailing: _isMailing ? 1 : 0,
    );

    setState(() {
      _isSubmitting = true;
      _submitError = null;
    });

    // Dispatch here — the caller no longer needs to add the event.
    if (_isEdit) {
      _bloc.add(UpdateStakeholderEvent(model));
    } else {
      _bloc.add(AddStakeholderEvent(model));
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    final tr = AppLocalizations.of(context)!;

    return BlocListener<StakeholderBloc, StakeholderState>(
      bloc: _bloc,
      listenWhen: (_, s) =>
      s is AddStakeholderSuccessState ||
          s is AddStakeholderFailureState ||
          s is UpdateStakeholderSuccessState ||
          s is UpdateStakeholderFailureState,
      listener: (context, state) {
        if (!mounted) return;

        if (state is AddStakeholderSuccessState ||
            state is UpdateStakeholderSuccessState) {
          // Success → close dialog (returns null, caller handles snackbar
          // via its own success listener).
          Navigator.of(context).pop();
          return;
        }

        // Failure → keep dialog open, show error inline.
        final message = state is AddStakeholderFailureState
            ? state.message
            : state is UpdateStakeholderFailureState
            ? state.message
            : 'Unexpected error';

        setState(() {
          _isSubmitting = false;
          _submitError = message;
        });
      },
      child: ZFormDialog(
        title:
        _isEdit ? tr.editStakeholder.toUpperCase() : tr.addStakeholder,
        icon: _isEdit ? Icons.edit_outlined : Icons.person_add_alt_1_outlined,
        width: 750,
        isButtonEnabled: !_isSubmitting,
        isLoading: _isSubmitting,
        errorMessage: _submitError,
        actionLabel: Text(_isEdit ? tr.save : tr.create),
        onAction: _submit,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_isEdit) ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          Hero(
                            tag:
                            'stakeholder_viewer_${widget.existing?.perId}',
                            flightShuttleBuilder: _buildHeroShuttle,
                            child: Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    blurRadius: 20,
                                    spreadRadius: 2,
                                    color:
                                    color.primary.withValues(alpha: .15),
                                  ),
                                ],
                              ),
                              child: ImageHelper.stakeholderProfile(
                                imageName: widget.existing?.imageProfile,
                                localImageBytes: _selectedImageBytes,
                                size: 120,
                                border: Border.all(
                                  color:
                                  color.outline.withValues(alpha: .3),
                                  width: 2,
                                ),
                                shapeStyle: ShapeStyle.circle,
                                onImageTap: () =>
                                    ImageHelper.showImageViewer(
                                      context: context,
                                      imageName: widget.existing?.imageProfile,
                                      localImageBytes: _selectedImageBytes,
                                      heroTag:
                                      'stakeholder_viewer_${widget.existing?.perId}',
                                    ),
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: _pickAndCropImage,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: color.primary,
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: color.surface, width: 2),
                              ),
                              child: const Icon(
                                Icons.edit,
                                size: 16,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],

                _section(tr.personal),
                const SizedBox(height: 8),

                // ── Code + First + Last name (one row) ───────────────
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    SizedBox(
                      width: 140,
                      child: ZTextFieldEntitled(
                        title: tr.perCode,
                        hint: 'MZ-340',
                        controller: _perCode,
                        isRequired: true,
                        focusNode: _perCodeFocus,
                        autoFocus: false,
                        textInputAction: TextInputAction.next,
                        onFieldSubmitted: (_) =>
                            _firstNameFocus.requestFocus(),
                        inputFormat: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'[A-Za-z0-9._-]'),
                          ),
                          LengthLimitingTextInputFormatter(30),
                        ],
                        validator: (v) {
                          final s = (v ?? '').trim();
                          if (s.isEmpty) return null; // backend defaults to perID
                          if (!RegExp(r'^[A-Za-z0-9._-]{1,30}$')
                              .hasMatch(s)) {
                            return 'A–Z, 0–9, . _ - only (max 30)';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ZTextFieldEntitled(
                        title: tr.firstName,
                        hint: 'John',
                        isRequired: true,
                        controller: _firstName,
                        focusNode: _firstNameFocus,
                        autoFocus: true,
                        textInputAction: TextInputAction.next,
                        onFieldSubmitted: (_) =>
                            _lastNameFocus.requestFocus(),
                        validator: (v) =>
                        (v == null || v.trim().isEmpty)
                            ? 'Required'
                            : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ZTextFieldEntitled(
                        title: tr.lastName,
                        hint: 'Doe',
                        controller: _lastName,
                        focusNode: _lastNameFocus,
                        autoFocus: false,
                        textInputAction: TextInputAction.next,
                        onFieldSubmitted: (_) =>
                            _phoneFocus.requestFocus(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: ZTextFieldEntitled(
                        title: tr.phone,
                        hint: '+930000000000',
                        controller: _phone,
                        focusNode: _phoneFocus,
                        autoFocus: false,
                        textInputAction: TextInputAction.next,
                        keyboardType: TextInputType.phone,
                        onFieldSubmitted: (_) =>
                            _emailFocus.requestFocus(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ZTextFieldEntitled(
                        title: tr.email,
                        hint: 'you@example.com',
                        controller: _email,
                        focusNode: _emailFocus,
                        autoFocus: false,
                        textInputAction: TextInputAction.next,
                        keyboardType: TextInputType.emailAddress,
                        onFieldSubmitted: (_) =>
                            _enidNoFocus.requestFocus(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: ZTextFieldEntitled(
                        title: tr.nationalId,
                        hint: 'Tazkira',
                        controller: _enidNo,
                        focusNode: _enidNoFocus,
                        autoFocus: false,
                        textInputAction: TextInputAction.next,
                        onFieldSubmitted: (_) =>
                            _addNameFocus.requestFocus(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ZDropdown<String>(
                        title: tr.gender,
                        items: _genders,
                        itemLabel: (g) => g,
                        initialValue: tr.gender,
                        selectedItem: _gender,
                        onItemSelected: (v) =>
                            setState(() => _gender = v),
                        height: 40,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GenericDatePicker(
                        label: tr.dob,
                        initialGregorianDate: _dobIso,
                        onDateChanged: (iso) =>
                            setState(() => _dobIso = iso),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                _section(tr.address),
                const SizedBox(height: 8),

                ZTextFieldEntitled(
                  title: tr.address,
                  hint: 'Home / Office',
                  controller: _addName,
                  focusNode: _addNameFocus,
                  autoFocus: false,
                  textInputAction: TextInputAction.next,
                  onFieldSubmitted: (_) =>
                      _addCityFocus.requestFocus(),
                ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: ZTextFieldEntitled(
                        title: tr.city,
                        hint: 'Mazar-e Sharif',
                        controller: _addCity,
                        focusNode: _addCityFocus,
                        autoFocus: false,
                        textInputAction: TextInputAction.next,
                        onFieldSubmitted: (_) =>
                            _addProvinceFocus.requestFocus(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ZTextFieldEntitled(
                        title: tr.province,
                        hint: 'Balkh',
                        controller: _addProvince,
                        focusNode: _addProvinceFocus,
                        autoFocus: false,
                        textInputAction: TextInputAction.next,
                        onFieldSubmitted: (_) =>
                            _addCountryFocus.requestFocus(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ZTextFieldEntitled(
                        title: tr.country,
                        hint: 'Afghanistan',
                        controller: _addCountry,
                        focusNode: _addCountryFocus,
                        autoFocus: false,
                        textInputAction: TextInputAction.next,
                        onFieldSubmitted: (_) =>
                            _addZipFocus.requestFocus(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ZTextFieldEntitled(
                        title: tr.zipCode,
                        hint: '1701',
                        controller: _addZip,
                        focusNode: _addZipFocus,
                        autoFocus: false,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _submit(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _section(String label) => Text(
    label,
    style: const TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.5,
    ),
  );
}