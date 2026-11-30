
// To parse this JSON data, do
//
//     final shipmentModel = shipmentModelFromJson(jsonString);

import 'dart:convert';

List<ShipmentModel> shipmentModelFromJson(String str) => List<ShipmentModel>.from(json.decode(str).map((x) => ShipmentModel.fromJson(x)));

String shipmentModelToJson(List<ShipmentModel> data) => json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class ShipmentModel {
  final int shpId;
  final String shpPortName;
  final String shpContainerNo;
  final String shpSequenceNo;
  final DateTime shpLoadingDate;
  final DateTime shpUnloadingDate;
  final String shpDescription;
  final String shpEntryDate;
  final DateTime shpUpdatedAt;
  final int shpCreatedBy;
  final String shpStatus;
  final String createdByName;
  final int totalQuantity;
  final String totalWeight;
  final String totalCbm;
  final int totalItems;
  final String weightAverage;
  final String totalPrice;

  ShipmentModel({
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
    required this.createdByName,
    required this.totalQuantity,
    required this.totalWeight,
    required this.totalCbm,
    required this.totalItems,
    required this.weightAverage,
    required this.totalPrice,
  });

  factory ShipmentModel.fromJson(Map<String, dynamic> json) => ShipmentModel(
    shpId:           json["shpID"] ?? 0,
    shpPortName:     json["shpPortName"] ?? '',
    shpContainerNo:  json["shpContainerNo"] ?? '',
    shpSequenceNo:   json["shpSequenceNo"] ?? '',
    shpLoadingDate:  _parseDate(json["shpLoadingDate"]),
    shpUnloadingDate: _parseDate(json["shpUnloadingDate"]),
    shpDescription:  json["shpDescription"] ?? '',
    shpEntryDate:    json["shpEntryDate"] ?? '',
    shpUpdatedAt:    _parseDate(json["shpUpdatedAt"]),
    shpCreatedBy:    json["shpCreatedBy"] ?? 0,
    shpStatus:       json["shpStatus"] ?? 'pending',
    createdByName:   json["createdByName"] ?? '',
    totalQuantity:   json["totalQuantity"] ?? 0,
    totalWeight:     json["totalWeight"]  ?? '0',
    totalCbm:        json["totalCBM"]     ?? '0',
    totalItems:      json["totalItems"]   ?? 0,
    weightAverage:   json["weightAverage"]?? '0',
    totalPrice:      json["totalPrice"]   ?? '0',
  );

  static DateTime _parseDate(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is DateTime) return value;
    return DateTime.tryParse(value.toString()) ?? DateTime.now();
  }

  Map<String, dynamic> toJson() => {
    "shpID": shpId,
    "shpPortName": shpPortName,
    "shpContainerNo": shpContainerNo,
    "shpSequenceNo": shpSequenceNo,
    "shpLoadingDate": "${shpLoadingDate.year.toString().padLeft(4, '0')}-${shpLoadingDate.month.toString().padLeft(2, '0')}-${shpLoadingDate.day.toString().padLeft(2, '0')}",
    "shpUnloadingDate": "${shpUnloadingDate.year.toString().padLeft(4, '0')}-${shpUnloadingDate.month.toString().padLeft(2, '0')}-${shpUnloadingDate.day.toString().padLeft(2, '0')}",
    "shpDescription": shpDescription,
    "shpEntryDate": shpEntryDate,
    "shpUpdatedAt": "${shpUpdatedAt.year.toString().padLeft(4, '0')}-${shpUpdatedAt.month.toString().padLeft(2, '0')}-${shpUpdatedAt.day.toString().padLeft(2, '0')}",
    "shpCreatedBy": shpCreatedBy,
    "shpStatus": shpStatus,
    "createdByName": createdByName,
    "totalQuantity": totalQuantity,
    "totalWeight": totalWeight,
    "totalCBM": totalCbm,
    "totalItems": totalItems,
    "weightAverage": weightAverage,
    "totalPrice": totalPrice,
  };
}


// -------------------------
// ADD CONTAINER REQUEST
// -------------------------
class AddContainerRequest {
  final String user;
  final String portName;
  final String containerNo;
  final String loadingDate;      // "YYYY-MM-DD"
  final String? sequenceNo;
  final String? unloadingDate;   // "YYYY-MM-DD" or null
  final String? description;
  final String status;           // "pending" | "shipped" | "delivered"

  const AddContainerRequest({
    required this.user,
    required this.portName,
    required this.containerNo,
    required this.loadingDate,
    this.sequenceNo,
    this.unloadingDate,
    this.description,
    this.status = 'pending',
  });

  Map<String, dynamic> toJson() => {
    'user': user,
    'portName': portName,
    'containerNo': containerNo,
    'sequenceNo': sequenceNo,
    'loadingDate': loadingDate,
    'unloadingDate': unloadingDate,
    'description': description,
    'status': status,
  };
}

// -------------------------
// UPDATE CONTAINER REQUEST (partial)
//   Only non-null fields are sent, matching the backend's
//   dynamic SET clause in updateContainer().
// -------------------------
class UpdateContainerRequest {
  final int shpId;
  final String user;
  final String? portName;
  final String? containerNo;
  final String? sequenceNo;
  final String? loadingDate;
  final String? unloadingDate;
  final String? description;
  final String? status;

  const UpdateContainerRequest({
    required this.shpId,
    required this.user,
    this.portName,
    this.containerNo,
    this.sequenceNo,
    this.loadingDate,
    this.unloadingDate,
    this.description,
    this.status,
  });

  Map<String, dynamic> toJson() => {
    'shpId': shpId,
    'user': user,
    if (portName != null) 'portName': portName,
    if (containerNo != null) 'containerNo': containerNo,
    if (sequenceNo != null) 'sequenceNo': sequenceNo,
    if (loadingDate != null) 'loadingDate': loadingDate,
    if (unloadingDate != null) 'unloadingDate': unloadingDate,
    if (description != null) 'description': description,
    if (status != null) 'status': status,
  };
}

// -------------------------
// DELETE CONTAINER REQUEST
// -------------------------
class DeleteContainerRequest {
  final int shpId;
  final String user;
  final bool force;

  const DeleteContainerRequest({
    required this.shpId,
    required this.user,
    this.force = false,
  });

  Map<String, dynamic> toJson() => {
    'shpId': shpId,
    'user': user,
    'force': force,
  };
}