
class ShipmentDetailsModel {
  final ShippingHeaderModel shipment;
  final List<ShippingItemModel> items;

  const ShipmentDetailsModel({
    required this.shipment,
    required this.items,
  });

  factory ShipmentDetailsModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> shipmentJson =
    Map<String, dynamic>.from(json)..remove('items');

    return ShipmentDetailsModel(
      shipment: ShippingHeaderModel.fromJson(shipmentJson),
      items: (json['items'] as List? ?? const [])
          .map(
            (e) => ShippingItemModel.fromJson(
          Map<String, dynamic>.from(e as Map),
        ),
      )
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    ...shipment.toJson(),
    'items': items.map((e) => e.toJson()).toList(),
  };
}

// ======================================================
// SEPARATE HEADER MODEL FOR CURRENT API RESPONSE
// ======================================================

class ShippingHeaderModel {
  final int shpId;
  final String shpPortName;
  final String shpContainerNo;
  final String shpSequenceNo;
  final DateTime shpLoadingDate;
  final DateTime? shpUnloadingDate;
  final String shpDescription;
  final String shpEntryDate;
  final DateTime? shpUpdatedAt;
  final int shpCreatedBy;
  final String shpStatus;
  final String totalRent;
  final String totalExpense;

  const ShippingHeaderModel({
    required this.shpId,
    required this.shpPortName,
    required this.shpContainerNo,
    required this.shpSequenceNo,
    required this.shpLoadingDate,
    required this.shpUnloadingDate,
    required this.shpDescription,
    required this.shpEntryDate,
    required this.shpUpdatedAt,
    required this.shpCreatedBy,
    required this.shpStatus,
    required this.totalRent,
    required this.totalExpense
  });

  factory ShippingHeaderModel.fromJson(Map<String, dynamic> json) {
    return ShippingHeaderModel(
      shpId: _toInt(json['shpID']),
      shpPortName: json['shpPortName']?.toString() ?? '',
      shpContainerNo: json['shpContainerNo']?.toString() ?? '',
      shpSequenceNo: json['shpSequenceNo']?.toString() ?? '',
      shpLoadingDate: _parseDate(json['shpLoadingDate']) ?? DateTime.now(),
      shpUnloadingDate: _parseDate(json['shpUnloadingDate']),
      shpDescription: json['shpDescription']?.toString() ?? '',
      shpEntryDate: json['shpEntryDate']?.toString() ?? '',
      shpUpdatedAt: _parseDate(json['shpUpdatedAt']),
      shpCreatedBy: _toInt(json['shpCreatedBy']),
      shpStatus: json['shpStatus']?.toString() ?? 'pending',
      totalExpense: json['totalExpense'],
      totalRent: json['totalRent'],
    );
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;

    return int.tryParse(value.toString()) ??
        double.tryParse(value.toString())?.toInt() ??
        0;
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null || value.toString().isEmpty) return null;
    if (value is DateTime) return value;

    return DateTime.tryParse(value.toString());
  }

  static String _formatDate(DateTime? date) {
    if (date == null) return '';

    return '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  Map<String, dynamic> toJson() => {
    'shpID': shpId,
    'shpPortName': shpPortName,
    'shpContainerNo': shpContainerNo,
    'shpSequenceNo': shpSequenceNo,
    'shpLoadingDate': _formatDate(shpLoadingDate),
    'shpUnloadingDate': _formatDate(shpUnloadingDate),
    'shpDescription': shpDescription,
    'shpEntryDate': shpEntryDate,
    'shpUpdatedAt': _formatDate(shpUpdatedAt),
    'shpCreatedBy': shpCreatedBy,
    'shpStatus': shpStatus,
  };
}

// ======================================================
// SHIPMENT ITEM MODEL
// ======================================================

class ShippingItemModel {
  final int shpItmId;
  final int shpId;
  final int? shiItem;
  final int? perID;

  final String? fullName;
  final String? perPhone;
  final String? customerCode;

  final String? itemName;
  final String? itemDescription;
  final String? itemUnit;

  final double qty;
  final double weight;
  final double weightAvg;
  final double unitCBM;
  final double totalCBM;

  final double ratePerWeight;
  final double ratePerCbm;
  final double extraCharges;
  final double itemRent;

  final int? payReference;
  final int? sPayTrnReference;
  final String? sPayAccount;
  final String? status;

  const ShippingItemModel({
    required this.shpItmId,
    required this.shpId,
    this.shiItem,
    this.perID,
    this.fullName,
    this.perPhone,
    this.customerCode,
    this.itemName,
    this.itemDescription,
    this.itemUnit,
    required this.qty,
    required this.weight,
    required this.weightAvg,
    required this.unitCBM,
    required this.totalCBM,
    required this.ratePerWeight,
    required this.ratePerCbm,
    required this.extraCharges,
    required this.itemRent,
    this.payReference,
    this.sPayTrnReference,
    this.sPayAccount,
    this.status,
  });

  factory ShippingItemModel.fromJson(Map<String, dynamic> json) {
    return ShippingItemModel(
      shpItmId: _toInt(json['shiID']),
      shpId: _toInt(json['shiShippingID']),
      shiItem: _toNullableInt(json['shiItem']),
      perID: _toNullableInt(json['perID']),

      fullName: json['fullName']?.toString(),
      perPhone: json['perPhone']?.toString(),
      customerCode: json['customerCode']?.toString(),

      itemName: json['itemName']?.toString(),
      itemDescription: json['itemDescription']?.toString(),
      itemUnit: json['itemUnit']?.toString(),

      qty: _toDouble(json['itemQty']),
      weight: _toDouble(json['itemWeight']),
      weightAvg: _toDouble(json['weightAvg']),
      unitCBM: _toDouble(json['unitCBM']),
      totalCBM: _toDouble(json['totalCBM']),

      ratePerWeight: _toDouble(json['shiWeightPrice']),
      ratePerCbm: _toDouble(json['shiCBMPrice']),
      extraCharges: _toDouble(json['shiExtraCharges']),
      itemRent: _toDouble(json['totalRent']),

      payReference: _toNullableInt(json['shiPayReference']),
      sPayTrnReference: _toNullableInt(json['sPayTrnReference']),
      sPayAccount: json['sPayAccount']?.toString(),
      status: json['shiStatus']?.toString(),
    );
  }

  String get itemFullName {
    return (fullName ?? '').trim();
  }

  Map<String, dynamic> toJson() => {
    'shiID': shpItmId,
    'shiShippingID': shpId,
    'shiItem': shiItem,
    'perID': perID,
    'fullName': fullName,
    'perPhone': perPhone,
    'customerCode': customerCode,
    'itemName': itemName,
    'itemDescription': itemDescription,
    'itemUnit': itemUnit,
    'itemQty': qty,
    'itemWeight': weight,
    'weightAvg': weightAvg,
    'unitCBM': unitCBM,
    'totalCBM': totalCBM,
    'shiTotalWeightPrice': ratePerWeight,
    'shiTotalCBMPrice': ratePerCbm,
    'shiExtraCharges': extraCharges,
    'totalRent': itemRent,
    'shiPayReference': payReference,
    'sPayTrnReference': sPayTrnReference,
    'sPayAccount': sPayAccount,
    'shiStatus': status,
  };

  static int _toInt(dynamic value) {
    if (value == null) return 0;

    return int.tryParse(value.toString()) ??
        double.tryParse(value.toString())?.toInt() ??
        0;
  }

  static int? _toNullableInt(dynamic value) {
    if (value == null || value.toString().isEmpty) return null;
    return _toInt(value);
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    return double.tryParse(value.toString()) ?? 0.0;
  }
}
