import 'dart:convert';

List<StorageItemsModel> storageItemsModelFromMap(String str) => List<StorageItemsModel>.from(json.decode(str).map((x) => StorageItemsModel.fromMap(x)));

String storageItemsModelToMap(List<StorageItemsModel> data) => json.encode(List<dynamic>.from(data.map((x) => x.toMap())));

class StorageItemsModel {
  final int? itemId;
  final String? itemName;
  final String? itemDescription;
  final String? itemUnit;
  final int? itemQty;
  final int? itemQtyPerPiece;
  final String? itemWeight;
  final String? totalWeight;
  final String? unitCbm;
  final String? totalCbm;
  final int? receivingNo;
  final int? perId;
  final String? fullName;
  final String? customerCode;
  final int? stgId;
  final String? stgName;
  final String? shiCBMPrice;
  final String? shiWeightPrice;

  StorageItemsModel({
    this.itemId,
    this.itemName,
    this.itemDescription,
    this.itemUnit,
    this.itemQty,
    this.itemQtyPerPiece,
    this.itemWeight,
    this.totalWeight,
    this.unitCbm,
    this.totalCbm,
    this.receivingNo,
    this.perId,
    this.fullName,
    this.customerCode,
    this.stgId,
    this.stgName,
    this.shiCBMPrice,
    this.shiWeightPrice
  });

  StorageItemsModel copyWith({
    int? itemId,
    String? itemName,
    String? itemDescription,
    String? itemUnit,
    int? itemQty,
    int? itemQtyPerPiece,
    String? itemWeight,
    String? totalWeight,
    String? unitCbm,
    String? totalCbm,
    int? receivingNo,
    int? perId,
    String? fullName,
    String? customerCode,
    int? stgId,
    String? stgName,
    String? shiCBMPrice,
    String? shiWeightPrice,
  }) =>
      StorageItemsModel(
        itemId: itemId ?? this.itemId,
        itemName: itemName ?? this.itemName,
        itemDescription: itemDescription ?? this.itemDescription,
        itemUnit: itemUnit ?? this.itemUnit,
        itemQty: itemQty ?? this.itemQty,
        itemQtyPerPiece: itemQtyPerPiece ?? this.itemQtyPerPiece,
        itemWeight: itemWeight ?? this.itemWeight,
        totalWeight: totalWeight ?? this.totalWeight,
        unitCbm: unitCbm ?? this.unitCbm,
        totalCbm: totalCbm ?? this.totalCbm,
        receivingNo: receivingNo ?? this.receivingNo,
        perId: perId ?? this.perId,
        fullName: fullName ?? this.fullName,
        customerCode: customerCode ?? this.customerCode,
        stgId: stgId ?? this.stgId,
        stgName: stgName ?? this.stgName,
        shiCBMPrice: shiCBMPrice ?? this.shiCBMPrice,
        shiWeightPrice: shiWeightPrice ?? this.shiWeightPrice
      );

  factory StorageItemsModel.fromMap(Map<String, dynamic> json) => StorageItemsModel(
    itemId: json["itemID"],
    itemName: json["itemName"],
    itemDescription: json["itemDescription"],
    itemUnit: json["itemUnit"],
    itemQty: json["itemQty"],
    itemQtyPerPiece: json["itemQtyPerPeice"],
    itemWeight: json["itemWeight"],
    totalWeight: json["totalWeight"],
    unitCbm: json["unitCBM"],
    totalCbm: json["totalCBM"],
    receivingNo: json["receivingNo"],
    perId: json["perID"],
    fullName: json["fullName"],
    customerCode: json["customerCode"],
    stgId: json["stgID"],
    stgName: json["stgName"],
    shiCBMPrice: json["shiCBMPrice"],
    shiWeightPrice: json["shiWeightPrice"]
  );

  Map<String, dynamic> toMap() => {
    "itemID": itemId,
    "itemName": itemName,
    "itemDescription": itemDescription,
    "itemUnit": itemUnit,
    "itemQty": itemQty,
    "itemQtyPerPiece": itemQtyPerPiece,
    "itemWeight": itemWeight,
    "totalWeight": totalWeight,
    "unitCBM": unitCbm,
    "totalCBM": totalCbm,
    "receivingNo": receivingNo,
    "perID": perId,
    "fullName": fullName,
    "customerCode": customerCode,
    "stgID": stgId,
    "stgName": stgName,
    "shiCBMPrice":shiCBMPrice,
    "shiWeightPrice": shiWeightPrice
  };
}
