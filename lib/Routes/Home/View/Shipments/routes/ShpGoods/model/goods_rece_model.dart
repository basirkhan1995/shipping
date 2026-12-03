import 'dart:convert';

List<GoodsReceivingModel> goodsReceivingModelFromJson(String str) => List<GoodsReceivingModel>.from(json.decode(str).map((x) => GoodsReceivingModel.fromJson(x)));

String goodsReceivingModelToJson(List<GoodsReceivingModel> data) => json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class GoodsReceivingModel {
  final int receivingNo;
  final int perId;
  final String fullName;
  final String customerCode;
  final String itrRemarks;
  final String totalQty;
  final String totalCbm;
  final String totalWeight;

  GoodsReceivingModel({
    required this.receivingNo,
    required this.perId,
    required this.fullName,
    required this.customerCode,
    required this.itrRemarks,
    required this.totalQty,
    required this.totalCbm,
    required this.totalWeight,
  });

  factory GoodsReceivingModel.fromJson(Map<String, dynamic> json) => GoodsReceivingModel(
    receivingNo: json["receivingNo"],
    perId: json["perID"],
    fullName: json["fullName"],
    customerCode: json["customerCode"],
    itrRemarks: json["itrRemarks"],
    totalQty: json["totalQty"],
    totalCbm: json["totalCBM"],
    totalWeight: json["totalWeight"],
  );

  Map<String, dynamic> toJson() => {
    "receivingNo": receivingNo,
    "perID": perId,
    "fullName": fullName,
    "customerCode": customerCode,
    "itrRemarks":itrRemarks,
    "totalQty": totalQty,
    "totalCBM": totalCbm,
    "totalWeight": totalWeight,
  };
}