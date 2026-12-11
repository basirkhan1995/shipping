part of 'goods_receipt_bloc.dart';

sealed class GoodsReceiptEvent extends Equatable {
  const GoodsReceiptEvent();
}

/// Load full list (no id)
class LoadGoodsEvent extends GoodsReceiptEvent {
  const LoadGoodsEvent();
  @override
  List<Object?> get props => [];
}

/// NEW — fetch a single receipt by ID; UI uses this to populate form
class FetchGoodsByIdEvent extends GoodsReceiptEvent {
  final int id;
  const FetchGoodsByIdEvent(this.id);
  @override
  List<Object?> get props => [id];
}

class AddGoodsEvent extends GoodsReceiptEvent {
  final AddItemRequest request;
  const AddGoodsEvent(this.request);
  @override
  List<Object?> get props => [request];
}

class UpdateGoodsEvent extends GoodsReceiptEvent {
  final AddItemRequest request;
  const UpdateGoodsEvent(this.request);
  @override
  List<Object?> get props => [request];
}

class DeleteGoodsEvent extends GoodsReceiptEvent {
  final String user;
  final int itrID;
  const DeleteGoodsEvent({required this.user, required this.itrID});
  @override
  List<Object?> get props => [user, itrID];
}

class LoadStorageItemsEvent extends GoodsReceiptEvent {
  final String? input;
  const LoadStorageItemsEvent({this.input});
  @override
  List<Object?> get props => [input];
}