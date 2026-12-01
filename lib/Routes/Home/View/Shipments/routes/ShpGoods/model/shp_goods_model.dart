

import 'dart:convert';

List<GoodsModel> goodsModelFromJson(String str) => List<GoodsModel>.from(json.decode(str).map((x) => GoodsModel.fromJson(x)));

String goodsModelToJson(List<GoodsModel> data) => json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class GoodsModel {
  final int itemId;
  final String itemName;
  final String itemDescription;
  final String itemUnit;
  final String itemLength;
  final String itemHeight;
  final String itemWidth;
  final String itemWeight;
  final String itemCategory;
  final int itemQty;
  final int itemQtyPerPeice;
  final int itemStorage;
  final String cbm;
  final String totalCbm;
  final String customerCode;
  final String fullName;
  final String godown;

  GoodsModel({
    required this.itemId,
    required this.itemName,
    required this.itemDescription,
    required this.itemUnit,
    required this.itemLength,
    required this.itemHeight,
    required this.itemWidth,
    required this.itemWeight,
    required this.itemCategory,
    required this.itemQty,
    required this.itemQtyPerPeice,
    required this.itemStorage,
    required this.cbm,
    required this.totalCbm,
    required this.customerCode,
    required this.fullName,
    required this.godown,
  });

  factory GoodsModel.fromJson(Map<String, dynamic> json) => GoodsModel(
    itemId: json["itemID"],
    itemName: json["itemName"],
    itemDescription: json["itemDescription"],
    itemUnit: json["itemUnit"],
    itemLength: json["itemLength"],
    itemHeight: json["itemHeight"],
    itemWidth: json["itemWidth"],
    itemWeight: json["itemWeight"],
    itemCategory: json["itemCategory"],
    itemQty: json["itemQty"],
    itemQtyPerPeice: json["itemQtyPerPeice"],
    itemStorage: json["itemStorage"],
    cbm: json["CBM"],
    totalCbm: json["totalCBM"],
    customerCode: json["customerCode"],
    fullName: json["fullName"],
    godown: json["Godown"],
  );

  Map<String, dynamic> toJson() => {
    "itemID": itemId,
    "itemName": itemName,
    "itemDescription": itemDescription,
    "itemUnit": itemUnit,
    "itemLength": itemLength,
    "itemHeight": itemHeight,
    "itemWidth": itemWidth,
    "itemWeight": itemWeight,
    "itemCategory": itemCategory,
    "itemQty": itemQty,
    "itemQtyPerPeice": itemQtyPerPeice,
    "itemStorage": itemStorage,
    "CBM": cbm,
    "totalCBM": totalCbm,
    "customerCode": customerCode,
    "fullName": fullName,
    "Godown": godown,
  };
}
