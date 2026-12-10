import 'package:equatable/equatable.dart';

// ── Header + items ──────────────────────────────────────────────────────────
class GoodsModel extends Equatable {
  final int receivingNo;
  final int perID;
  final String fullName;
  final String customerCode;
  final int? stgId;
  final String stgName;
  final String? remarks;
  final String? entryDate;
  final List<GoodsItemModel> items;

  const GoodsModel({
    required this.receivingNo,
    required this.perID,
    this.stgId,
    required this.fullName,
    required this.customerCode,
    required this.stgName,
    this.remarks,
    this.entryDate,
    this.items = const [],
  });

  factory GoodsModel.fromJson(Map<String, dynamic> json) => GoodsModel(
    receivingNo: _int(json['receivingNo']),
    perID: _int(json['perID']),
    fullName: json['fullName']?.toString() ?? '',
    customerCode: json['customerCode']?.toString() ?? '',
    stgId: json['stgID'],
    stgName: json['stgName']?.toString() ?? '',
    remarks: json['remarks']?.toString(),
    entryDate: json['entryDate']?.toString(),
    items: ((json['items'] as List?) ?? const []).whereType<Map<String, dynamic>>().map(GoodsItemModel.fromJson).toList(),
  );

  GoodsModel copyWith({
    int? receivingNo,
    int? perID,
    String? fullName,
    String? customerCode,
    String? stgName,
    String? remarks,
    int? stgID,
    String? entryDate,
    List<GoodsItemModel>? items,
  }) => GoodsModel(
    receivingNo: receivingNo ?? this.receivingNo,
    perID: perID ?? this.perID,
    fullName: fullName ?? this.fullName,
    stgId: stgID ?? stgId,
    customerCode: customerCode ?? this.customerCode,
    stgName: stgName ?? this.stgName,
    remarks: remarks ?? this.remarks,
    entryDate: entryDate ?? this.entryDate,
    items: items ?? this.items,
  );
  static int _int(dynamic v) => v is int ? v : int.tryParse(v?.toString() ?? '') ?? 0;
  @override
  List<Object?> get props => [
    receivingNo, perID, fullName, stgId, customerCode,
    stgName, remarks, entryDate, items,
  ];
}

// ── Item row ────────────────────────────────────────────────────────────────
class GoodsItemModel extends Equatable {
  final int itemID;
  final String itemName;
  final String itemDescription;
  final String itemUnit;
  final double itemLength;
  final double itemHeight;
  final double itemWidth;
  final double itemWeight;
  final String itemCategory;
  final int itemQty;
  final int itemQtyPerPiece;
  final String cbm;
  final String totalCBM;
  final String status;
  final int priority;
  final String rate;
  final String weightCBM;

  const GoodsItemModel({
    required this.itemID,
    required this.itemName,
    required this.itemDescription,
    required this.itemUnit,
    required this.itemLength,
    required this.itemHeight,
    required this.itemWidth,
    required this.itemWeight,
    required this.itemCategory,
    required this.itemQty,
    required this.itemQtyPerPiece,
    required this.cbm,
    required this.totalCBM,
    required this.status,
    required this.priority,
    required this.rate,
    required this.weightCBM
  });

  factory GoodsItemModel.fromJson(Map<String, dynamic> json) => GoodsItemModel(
    itemID: GoodsModel._int(json['itemID']),
    itemName: json['itemName']?.toString() ?? '',
    itemDescription: json['itemDescription']?.toString() ?? '',
    itemUnit: json['itemUnit']?.toString() ?? 'Piece',
    itemLength: _dbl(json['itemLength']),
    itemHeight: _dbl(json['itemHeight']),
    itemWidth: _dbl(json['itemWidth']),
    itemWeight: _dbl(json['itemWeight']),
    itemCategory: json['itemCategory']?.toString() ?? '',
    itemQty: GoodsModel._int(json['itemQty']),
    itemQtyPerPiece: GoodsModel._int(json['itemQtyPerPeice']),
    cbm: json['CBM']?.toString() ?? '0.000',
    totalCBM: json['totalCBM']?.toString() ?? '0.000',
    status: json['itemStatus']?.toString() ?? '',
    priority: GoodsModel._int(json['itemShpPriority']),
    weightCBM: json['weightCBM']?.toString() ?? 'cbm',
    rate: json['price']?.toString() ?? '0',
  );

  static double _dbl(dynamic v) => v is num ? v.toDouble() : double.tryParse(v?.toString() ?? '') ?? 0;

  @override
  List<Object?> get props => [
    itemID, itemName, itemDescription, itemUnit,
    itemLength, itemHeight, itemWidth, itemWeight,
    itemCategory, itemQty, itemQtyPerPiece, cbm, totalCBM, status, priority,weightCBM
  ];
}

// ── Requests ────────────────────────────────────────────────────────────────
class ItemRequest {
  final int? itemID;
  final String itemName;
  final String itemDescription;
  final String itemUnit;
  final num itemLength;
  final num itemHeight;
  final num itemWidth;
  final num itemWeight;
  final int itemCategory;
  final int itemQty;
  final int priority;
  final int itemQtyPerPiece;
  final String itemStatus;
  final String rate;
  final String rateType;

  const ItemRequest({
    this.itemID,
    required this.itemName,
    required this.itemDescription,
    required this.itemUnit,
    required this.itemLength,
    required this.itemHeight,
    required this.itemWidth,
    required this.itemWeight,
    required this.itemCategory,
    required this.itemQty,
    required this.itemQtyPerPiece,
    required this.itemStatus,
    required this.rate,
    this.priority = 0,
    required this.rateType,
  });

  Map<String, dynamic> toJson() => {
    if (itemID != null) 'itemID': itemID,
    'itemName': itemName,
    'itemDescription': itemDescription,
    'itemUnit': itemUnit,
    'itemLength': itemLength,
    'itemHeight': itemHeight,
    'itemWidth': itemWidth,
    'itemWeight': itemWeight,
    'itemCategory': itemCategory,
    'itemQty': itemQty,
    'itemQtyPerPeice': itemQtyPerPiece,
    'itemStatus': itemStatus,
    'price': rate,
    'itemShpPriority': priority,
    'weightCBM': rateType
  };
}

class AddItemRequest {
  final String user;
  final int? itrID;
  final int itrCustomer;
  final String itrReferalCode;
  final int itrStorage;
  final String irtRemarks;
  final String itrEntryDate;
  final List<ItemRequest> items;

  const AddItemRequest({
    required this.user,
    this.itrID,
    required this.itrCustomer,
    required this.itrReferalCode,
    required this.itrStorage,
    required this.irtRemarks,
    required this.itrEntryDate,
    required this.items,
  });

  Map<String, dynamic> toJson() => {
    'user': user,
    if (itrID != null) 'itrID': itrID,
    'itrCustomer': itrCustomer,
    'itrReferalCode': itrReferalCode,
    'itrStorage': itrStorage,
    'irtRemarks': irtRemarks,
    'itrEntryDate': itrEntryDate,
    'items': items.map((e) => e.toJson()).toList(),
  };
}