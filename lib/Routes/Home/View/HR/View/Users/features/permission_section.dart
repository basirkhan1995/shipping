import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../../../../../l10n/app_localizations.dart';

/// Inline permissions editor for the Edit User dialog.
///
/// Layout:
///  - Cards are distributed into N columns by their estimated height
///    (masonry) so short cards don't leave huge gaps under tall ones.
///  - The whole block lives inside a bounded, scrollable surface so
///    the dialog's Save button stays reachable even with ~135 rows.
class PermissionsSection extends StatelessWidget {
  final Map<int, bool> permissions;
  final Map<int, bool> roleCeiling;
  final Map<int, bool> pendingChanges;
  final void Function(int rsgID, bool enabled) onChanged;

  const PermissionsSection({
    super.key,
    required this.permissions,
    required this.roleCeiling,
    required this.pendingChanges,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final tr = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;

    // IDs match roleSubGroup.rsgID from the new seed (1–135).
    final categories = <_Category>[
      _Category(tr.dashboard, Icons.dashboard, const [
        1, 2, 3, 4, 5, 6, 7, 8, 9, 10,
      ]),
      _Category(tr.finance, Icons.attach_money, const [
        11, 12, 13, 14, 15, 16, 17,
      ]),
      _Category(tr.journal, Icons.book, const [
        18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31,
      ]),
      _Category(tr.stakeholders, Icons.people, const [
        32, 33, 34, 35, 36,
      ]),
      _Category(tr.hrTitle, Icons.person, const [
        37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47, 48,
      ]),
      _Category(tr.transport, Icons.local_shipping, const [
        49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60, 61, 62, 63,
        64, 65, 66, 67, 68,
      ]),
      _Category(tr.inventory, Icons.inventory, const [
        69, 70, 71, 72, 73, 74, 75, 76, 77, 78, 79, 80, 81, 82, 83,
      ]),
      _Category(tr.settings, Icons.settings, const [
        84, 85, 86, 87, 88, 89, 90, 91, 92, 93, 94, 95, 96, 97, 98, 99,
        100, 101, 102, 103, 104, 105, 106, 107,
      ]),
      _Category(tr.report, Icons.bar_chart, const [
        108, 109, 110, 111, 112, 113, 114, 115, 116, 117, 118, 119, 120,
        121, 122, 123, 124, 125, 126, 127, 128, 129, 130, 131, 132, 133,
        134, 135,
      ]),
    ];

    // Pre-compute visible ids per category (only ids present in the
    // user's permission set or the role ceiling are rendered).
    final visibleCategories = <_Category>[
      for (final cat in categories)
        if (cat.ids.any((id) =>
        roleCeiling.containsKey(id) || permissions.containsKey(id)))
          cat,
    ];

    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header ────────────────────────────────────────────
          Row(
            children: [
              Icon(Icons.lock_outline, size: 18, color: scheme.primary),
              const SizedBox(width: 8),
              Text(tr.permissions,
                  style: Theme.of(context).textTheme.titleSmall),
              const Spacer(),
              if (pendingChanges.isNotEmpty)
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${pendingChanges.length} ${tr.changed}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: scheme.primary,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),

          // ── Masonry grid inside a bounded scroll ──────────────
          LayoutBuilder(builder: (context, constraints) {
            final crossAxisCount = constraints.maxWidth > 1000
                ? 3
                : constraints.maxWidth > 620
                ? 2
                : 1;

            // Max visible height for the permissions block.
            final maxHeight = math.min(420.0, constraints.maxWidth * .55);

            final columnWidgets = _distributeToColumns(
              visibleCategories,
              crossAxisCount,
              permissions,
              roleCeiling,
              pendingChanges,
              onChanged,
            );

            return ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxHeight),
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(right: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (int i = 0; i < columnWidgets.length; i++) ...[
                      if (i > 0) const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: columnWidgets[i],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  /// Greedy masonry: each category goes into the currently shortest
  /// column. Height is estimated as `rowHeight * rowCount + header`.
  List<List<Widget>> _distributeToColumns(
      List<_Category> cats,
      int columns,
      Map<int, bool> permissions,
      Map<int, bool> roleCeiling,
      Map<int, bool> pendingChanges,
      void Function(int, bool) onChanged,
      ) {
    const rowHeight = 30.0; // matches _PermissionRow height
    const headerHeight = 36.0;
    const gap = 12.0;

    final columnHeights = List<double>.filled(columns, 0);
    final columnWidgets = List.generate(columns, (_) => <Widget>[]);

    for (final cat in cats) {
      final visibleIds = cat.ids
          .where((id) =>
      roleCeiling.containsKey(id) || permissions.containsKey(id))
          .toList();
      if (visibleIds.isEmpty) continue;

      final estimated = headerHeight + visibleIds.length * rowHeight + gap;

      // Shortest column
      int target = 0;
      for (int i = 1; i < columns; i++) {
        if (columnHeights[i] < columnHeights[target]) target = i;
      }

      columnWidgets[target].add(
        Padding(
          padding: const EdgeInsets.only(bottom: gap),
          child: _CategoryCard(
            category: cat,
            visibleIds: visibleIds,
            permissions: permissions,
            roleCeiling: roleCeiling,
            pendingChanges: pendingChanges,
            onChanged: onChanged,
          ),
        ),
      );
      columnHeights[target] += estimated;
    }

    return columnWidgets;
  }
}

class _Category {
  final String name;
  final IconData icon;
  final List<int> ids;
  const _Category(this.name, this.icon, this.ids);
}

class _CategoryCard extends StatelessWidget {
  final _Category category;
  final List<int> visibleIds;
  final Map<int, bool> permissions;
  final Map<int, bool> roleCeiling;
  final Map<int, bool> pendingChanges;
  final void Function(int, bool) onChanged;

  const _CategoryCard({
    required this.category,
    required this.visibleIds,
    required this.permissions,
    required this.roleCeiling,
    required this.pendingChanges,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final onCount = visibleIds.where((id) => permissions[id] == true).length;

    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: .4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: scheme.primary.withValues(alpha: .05),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(8),
                topRight: Radius.circular(8),
              ),
              border: Border(
                bottom: BorderSide(
                    color: scheme.outlineVariant.withValues(alpha: .4)),
              ),
            ),
            child: Row(
              children: [
                Icon(category.icon, size: 14, color: scheme.primary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    category.name,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: .1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$onCount/${visibleIds.length}',
                    style: TextStyle(
                      fontSize: 10,
                      color: scheme.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Rows
          for (final id in visibleIds)
            _PermissionRow(
              rsgID: id,
              currentValue: permissions[id] ?? false,
              roleAllows: roleCeiling[id] ?? false,
              isPending: pendingChanges.containsKey(id),
              onChanged: (v) => onChanged(id, v),
            ),
        ],
      ),
    );
  }
}

class _PermissionRow extends StatelessWidget {
  final int rsgID;
  final bool currentValue;
  final bool roleAllows;
  final bool isPending;
  final ValueChanged<bool> onChanged;

  const _PermissionRow({
    required this.rsgID,
    required this.currentValue,
    required this.roleAllows,
    required this.isPending,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
   // final tr = AppLocalizations.of(context)!;

    // Fixed height keeps masonry estimates accurate.
    return SizedBox(
      height: 30,
      child: InkWell(
        onTap: roleAllows ? () => onChanged(!currentValue) : null,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: isPending ? scheme.primary.withValues(alpha: .06) : null,
          ),
          child: Row(
            children: [
              SizedBox(
                width: 24,
                child: Checkbox(
                  visualDensity:
                  const VisualDensity(horizontal: -4, vertical: -4),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  value: currentValue,
                  onChanged: roleAllows
                      ? (v) {
                    if (v != null) onChanged(v);
                  }
                      : null,
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  _localizeName(context, rsgID),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: isPending ? FontWeight.w600 : FontWeight.w500,
                    color: roleAllows
                        ? scheme.onSurface
                        : scheme.onSurface.withValues(alpha: .4),
                  ),
                ),
              ),
              if (isPending)
                Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: Icon(Icons.pending, size: 12, color: scheme.primary),
                ),
              const SizedBox(width: 4),
              _StatusDot(active: currentValue),
            ],
          ),
        ),
      ),
    );
  }

  /// Resolve a permission label from the AppLocalizations mapper first,
  /// then fall back to the raw English name from the seed, then to
  /// `Permission #id`.
  String _localizeName(BuildContext context, int id) {
    final raw = _nameFor(id);
    // If your AppLocalizations has a `permissionLabel(String)` mapper,
    // call it here. Otherwise the raw English string is used.
    // Example:
    //   return PermissionLabelMapper.localize(context, raw);
    return raw;
  }

  static String _nameFor(int id) {
    const names = <int, String>{
      // Dashboard (1–10)
      1: 'Dashboard',
      2: 'Counts',
      3: 'Cash Flow',
      4: 'Income Expense Flow',
      5: 'Total Purchased',
      6: 'Total Sales',
      7: 'Exchange Rates Widget',
      8: 'Profit Loss Graph',
      9: 'Backup Widget',
      10: 'Reminder Notifications',
      // Finance (11–17)
      11: 'Finance',
      12: 'Currency',
      13: 'Exchange rates',
      14: 'GL Accounts',
      15: 'Payroll',
      16: 'EOY Operation',
      17: 'Reminders',
      // Journal (18–31)
      18: 'Journal',
      19: 'Cash Receipt',
      20: 'Cash Payment',
      21: 'Income Entry',
      22: 'Expense Entry',
      23: 'Fund Transfer',
      24: 'Bulk Transfer',
      25: 'FX Transactions',
      26: 'Authorization',
      27: 'Edit Transaction',
      28: 'Delete Transaction',
      29: 'UnAuthorization',
      30: 'Reverse',
      31: 'Reprint',
      // Stakeholders (32–36)
      32: 'Stakeholders',
      33: 'New Stakeholder',
      34: 'Edit Stakeholder',
      35: 'Delete Stakeholder',
      36: 'Lock Stakeholder',
      // HR (37–48)
      37: 'HR - Human Resource',
      38: 'Employees',
      39: 'New Employee',
      40: 'Edit Employee',
      41: 'Delete Employee',
      42: 'Users',
      43: 'New User',
      44: 'Edit User',
      45: 'Delete User',
      46: 'Manage Permissions',
      47: 'Attendance',
      48: 'Add Attendance',
      // Transport / Shipping (49–68)
      49: 'Transport',
      50: 'shipping',
      51: 'New Shipping',
      52: 'Edit Shipping',
      53: 'Delete Shipping',
      54: 'Close Shipping',
      55: 'Shipping Details View',
      56: 'New Item',
      57: 'Edit Item',
      58: 'Delete Item',
      59: 'Shipping Win Loss',
      60: 'Shipping Expenses',
      61: 'New Expense',
      62: 'Edit Expense',
      63: 'Delete Expense',
      64: 'Goods Receipt',
      65: 'New Receipt',
      66: 'Edit Receipt',
      67: 'Delete Recipt',
      68: 'Goods',
      // Inventory (69–83)
      69: 'Inventory',
      70: 'New Sale',
      71: 'Edit Sale',
      72: 'Delete Sale',
      73: 'Stock Paper',
      74: 'Invoice Benefit',
      75: 'New Purchase',
      76: 'Edit Purchase',
      77: 'Delete Purchase',
      78: 'Goods Shift',
      79: 'Find Invoice',
      80: 'Products',
      81: 'New Product',
      82: 'Edit Product',
      83: 'Delete Product',
      // Settings (84–107)
      84: 'Settings',
      85: 'General Tab',
      86: 'System Settings',
      87: 'Roles and Permissions',
      88: 'User Profile',
      89: 'Company Settings',
      90: 'Profile',
      91: 'Edit Profile',
      92: 'Branches',
      93: 'New Branch',
      94: 'Edit Branch',
      95: 'Branch Limit',
      96: 'Storage',
      97: 'New Storage',
      98: 'Edit Storage',
      99: 'Delete Storage',
      100: 'Product Category',
      101: 'New Category',
      102: 'Edit Category',
      103: 'Delete Category',
      104: 'Backup',
      105: 'Create Backup',
      106: 'Restore Backup',
      107: 'About',
      // Reports (108–135)
      108: 'Reports',
      109: 'Account Statement',
      110: 'GL Statement',
      111: 'Balance Sheet',
      112: 'Trial Balance',
      113: 'Transaction Details',
      114: 'Cash Balance',
      115: 'Cash Balance Branch Wise',
      116: 'Profit And Loss',
      117: 'Receivables',
      118: 'Payables',
      119: 'All Balances',
      120: 'All Transactions',
      121: 'Expenses',
      122: 'Cash Balance',
      123: 'Cash Balance Branch Wise',
      124: 'Exchange Rate History',
      125: 'Product Movements',
      126: 'Stock Balance',
      127: 'Sale Invoices',
      128: 'Purchase Invoices',
      129: 'All Balances',
      130: 'User Log',
      131: 'Attendance Report',
      132: 'Shipping Report',
      133: 'Shipping Inventory Items',
      134: 'Shipping Invoices',
      135: 'Shipping Items Report',
    };
    return names[id] ?? 'Permission #$id';
  }
}

class _StatusDot extends StatelessWidget {
  final bool active;
  const _StatusDot({required this.active});

  @override
  Widget build(BuildContext context) {
    final c = active ? Colors.green : Colors.red;
    return Container(
      width: 6,
      height: 6,
      decoration: BoxDecoration(color: c, shape: BoxShape.circle),
    );
  }
}