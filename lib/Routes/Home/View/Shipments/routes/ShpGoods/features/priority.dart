import 'package:flutter/material.dart';
import '../../../../../../../Features/Other/zdropdown.dart';


class PriorityDropdown extends StatelessWidget {
  final int? value;
  final ValueChanged<int?> onChanged;
  final double? height;
  final bool disable;
  final bool showColor;
  final bool showText;

  const PriorityDropdown({
    super.key,
    required this.onChanged,
    this.value,
    this.height,
    this.disable = false,
    this.showColor = true,
    this.showText = false,
  });

  static const List<PriorityItems> priorities = [
    PriorityItems(0, 'No Priority', Colors.grey),
    PriorityItems(1, 'Urgent', Colors.red),
    PriorityItems(2, 'Very High', Colors.deepOrange),
    PriorityItems(3, 'High', Colors.orange),
    PriorityItems(4, 'Above Normal', Colors.amber),
    PriorityItems(5, 'Normal', Colors.green),
    PriorityItems(6, 'Below Normal', Colors.teal),
    PriorityItems(7, 'Low', Colors.lightBlue),
    PriorityItems(8, 'Very Low', Colors.blue),
    PriorityItems(9, 'Deferred', Colors.indigo),
    PriorityItems(10, 'Last', Colors.deepPurple),
  ];

  Widget _buildPriority(PriorityItems item) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (showColor) ...[
          Container(
            width: 13,
            height: 13,
            decoration: BoxDecoration(
              color: item.color,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 7),
        ],
        Text(
          item.value.toString(),
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (showText) ...[
          const SizedBox(width: 7),
          Flexible(
            child: Text(
              item.label,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12),
            ),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final selected = priorities.firstWhere(
          (item) => item.value == (value ?? 0),
      orElse: () => priorities.first,
    );

    return ZDropdown<PriorityItems>(
      title: '',
      height: height ?? 35,
      radius: 1,
      items: priorities,
      selectedItem: selected,
      initialValue: '0',
      disableAction: disable,
      itemLabel: (item) => item.label,
      itemBuilder: _buildPriority,
      onItemSelected: (item) => onChanged(item.value),
    );
  }
}

class PriorityItems {
  final int value;
  final String label;
  final Color color;

  const PriorityItems(
      this.value,
      this.label,
      this.color,
      );
}
