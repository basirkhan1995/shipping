part of 'shp_by_id_bloc.dart';

sealed class ShpByIdEvent extends Equatable {
  const ShpByIdEvent();

  @override
  List<Object?> get props => [];
}

/// Load shipment details (initial load).
final class ShpByIdLoadRequested extends ShpByIdEvent {
  final int shpId;
  const ShpByIdLoadRequested(this.shpId);

  @override
  List<Object?> get props => [shpId];
}

/// Pull-to-refresh.
final class ShpByIdRefreshed extends ShpByIdEvent {
  final int shpId;
  const ShpByIdRefreshed(this.shpId);

  @override
  List<Object?> get props => [shpId];
}

/// ── ADD ITEM ────────────────────────────────────────────────
final class ShpByIdAddItemRequested extends ShpByIdEvent {
  final int shpId;
  final String usrName;
  final String accountNo;
  final String itemDescription;
  final double qty;
  final int itemId;
  final double cbm;
  final double weight;
  final double ratePerCbm;
  final double ratePerWeight;
  final double extraCharges;

  const ShpByIdAddItemRequested({
    required this.shpId,
    required this.usrName,
    required this.accountNo,
    required this.cbm,
    required this.weight,
    required this.itemDescription,
    required this.qty,
    required this.itemId,
    this.ratePerCbm = 0,
    this.ratePerWeight = 0,
    this.extraCharges = 0,
  });

  @override
  List<Object?> get props => [
    shpId,
    usrName,
    accountNo,
    cbm,
    weight,
    itemDescription,
    qty,
    itemId,
    ratePerCbm,
    ratePerWeight,
    extraCharges,
  ];
}

/// ── UPDATE ITEM ─────────────────────────────────────────────
final class ShpByIdUpdateItemRequested extends ShpByIdEvent {
  final int shpId;
  final int shpItmId;
  final String usrName;
  final String? accountNo;
  final String? itemDescription;
  final double? qty;
  final int itemId;
  final double? ratePerCbm;
  final double? ratePerWeight;
  final double? extraCharges;

  const ShpByIdUpdateItemRequested({
    required this.shpId,
    required this.shpItmId,
    required this.usrName,
    this.accountNo,
    this.itemDescription,
    this.qty,
    required this.itemId,
    this.ratePerCbm,
    this.ratePerWeight,
    this.extraCharges,
  });

  @override
  List<Object?> get props => [
    shpId,
    shpItmId,
    usrName,
    accountNo,
    itemDescription,
    qty,
    itemId,
    ratePerCbm,
    ratePerWeight,
    extraCharges,
  ];
}

/// ── DELETE ITEM ─────────────────────────────────────────────
final class ShpByIdDeleteItemRequested extends ShpByIdEvent {
  final int shpId;
  final int shpItmId;
  final String usrName;

  const ShpByIdDeleteItemRequested({
    required this.shpId,
    required this.shpItmId,
    required this.usrName,
  });

  @override
  List<Object?> get props => [shpId, shpItmId, usrName];
}

final class ShpByIdActionErrorCleared extends ShpByIdEvent {
  const ShpByIdActionErrorCleared();
}


class ShpByIdUpdateItemStatusRequested extends ShpByIdEvent {
  final String usrName;
  final int shpId;
  final int shpItmId;
  final String status;

  const ShpByIdUpdateItemStatusRequested({
    required this.usrName,
    required this.shpId,
    required this.shpItmId,
    required this.status,
  });

  @override
  List<Object?> get props => [
    usrName,
    shpId,
    shpItmId,
    status,
  ];
}
/// ── EXPORT ITEMS ─────────────────────────────────────────────
final class ShpByIdExportRequested extends ShpByIdEvent {
  final int shpId;

  const ShpByIdExportRequested({
    required this.shpId,
  });

  @override
  List<Object?> get props => [shpId];
}

