import 'package:flutter/material.dart';
import '../../../../../../../Features/Other/zdropdown.dart';
import '../../../../../../../l10n/app_localizations.dart';

class RateTypeDropdown extends StatelessWidget {
  final String? value;
  final List<RateFilterItems>? items;
  final ValueChanged<String?> onChanged;
  final double? height;
  final bool disable;

  const RateTypeDropdown({
    super.key,
    required this.onChanged,
    this.items,
    this.value,
    this.height,
    this.disable = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final dropdownItems = items ?? [
      RateFilterItems('cbm', l10n.cbm),
      RateFilterItems('Weight', l10n.weight),
    ];

    // Find the selected item
    RateFilterItems? selectedItem = dropdownItems.firstWhere(
          (e) => e.value == value,
      orElse: () => dropdownItems.first,
    );

    return ZDropdown<RateFilterItems>(
      title: "",
      height: 35,
      radius: 1,
      items: dropdownItems,
      selectedItem: selectedItem,
      initialValue: selectedItem.label,
      disableAction: disable,
      itemLabel: (item) => item.label,
      onItemSelected: (item) => onChanged(item.value),
    );
  }
}
class RateFilterItems {
  final String? value;
  final String label;

  const RateFilterItems(this.value, this.label);
}