import 'dart:convert';

List<ShippingExpensesModel> shippingExpensesModelFromMap(String str) => List<ShippingExpensesModel>.from(json.decode(str).map((x) => ShippingExpensesModel.fromMap(x)));

String shippingExpensesModelToMap(List<ShippingExpensesModel> data) => json.encode(List<dynamic>.from(data.map((x) => x.toMap())));

class ShippingExpensesModel {
  final int sPayId;
  final String sPayTrnReference;
  final String narration;
  final int sPayAccount;
  final String accName;
  final String payType;
  final String trdAmount;
  final String trdCcy;
  final String entryDate;
  final String trnStateText;

  ShippingExpensesModel({
    required this.sPayId,
    required this.narration,
    required this.sPayTrnReference,
    required this.sPayAccount,
    required this.accName,
    required this.payType,
    required this.trdAmount,
    required this.trdCcy,
    required this.entryDate,
    required this.trnStateText,
  });

  ShippingExpensesModel copyWith({
    int? sPayId,
    String? sPayTrnReference,
    String? narration,
    int? sPayAccount,
    String? accName,
    String? payType,
    String? trdAmount,
    String? trdCcy,
    String? entryDate,
    String? trnStateText,
  }) =>
      ShippingExpensesModel(
        sPayId: sPayId ?? this.sPayId,
        sPayTrnReference: sPayTrnReference ?? this.sPayTrnReference,
        sPayAccount: sPayAccount ?? this.sPayAccount,
        accName: accName ?? this.accName,
        payType: payType ?? this.payType,
        trdAmount: trdAmount ?? this.trdAmount,
        trdCcy: trdCcy ?? this.trdCcy,
        entryDate: entryDate ?? this.entryDate,
        narration: narration ?? this.narration,
        trnStateText: trnStateText ?? this.trnStateText,
      );

  factory ShippingExpensesModel.fromMap(Map<String, dynamic> json) => ShippingExpensesModel(
    sPayId: json["sPayID"],
    sPayTrnReference: json["sPayTrnReference"],
    sPayAccount: json["sPayAccount"],
    accName: json["accName"],
    payType: json["payType"],
    trdAmount: json["trdAmount"],
    trdCcy: json["trdCcy"],
    entryDate: json["entryDate"],
    narration: json["narration"]?.toString() ?? '',
    trnStateText: json["trnStateText"],
  );

  Map<String, dynamic> toMap() => {
    "sPayID": sPayId,
    "sPayTrnReference": sPayTrnReference,
    "sPayAccount": sPayAccount,
    "accName": accName,
    "payType": payType,
    "trdAmount": trdAmount,
    "trdCcy": trdCcy,
    "entryDate": entryDate,
    "trnStateText": trnStateText,
  };
}

class ShpExpenseRequest{
  final int? sPayId;
  final String? reference;
  final int shpId;
  final int accountNo;
  final String narration;
  final double amount;
  final String user;

  const ShpExpenseRequest({
   this.sPayId,
   this.reference,
   required this.shpId,
   required this.accountNo,
   required this.narration,
   required this.amount,
   required this.user
  });

  Map<String, dynamic> toJson() => {
  if (sPayId != null) 'sPayID': sPayId,
  'user': user,
  "shippingID": shpId,
  "sPayTrnReference": reference,
  "amount": amount,
  "account": accountNo,
  "narration": narration,
  };
}
