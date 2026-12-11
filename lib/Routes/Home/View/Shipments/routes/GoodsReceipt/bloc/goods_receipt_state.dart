part of 'goods_receipt_bloc.dart';

sealed class GoodsReceiptState extends Equatable {
  const GoodsReceiptState();
}

final class GoodsReceiptInitial extends GoodsReceiptState {
  @override
  List<Object?> get props => [];
}


final class ShpGoodsLoadingState extends GoodsReceiptState {
  @override
  List<Object?> get props => [];
}

final class ShpGoodsReceivingLoadingState extends GoodsReceiptState {
  @override
  List<Object?> get props => [];
}

final class ShpGoodsReceivingLoadedState extends GoodsReceiptState {
  final List<GoodsReceivingModel> receiving;
  const ShpGoodsReceivingLoadedState(this.receiving);
  @override
  List<Object?> get props => [receiving];
}

/// Single fetch (form-only)
final class ShpGoodsFetchedByIdState extends GoodsReceiptState {
  final GoodsModel goods;
  const ShpGoodsFetchedByIdState(this.goods);
  @override
  List<Object?> get props => [goods];
}

/// Add/update success (form-only)
final class ShpGoodsSubmittedState extends GoodsReceiptState {
  final Map<String, dynamic> data;
  final GoodsModel goods;
  final bool wasUpdate;
  const ShpGoodsSubmittedState(
      this.data, {
        required this.goods,
        required this.wasUpdate,
      });
  @override
  List<Object?> get props => [data, goods, wasUpdate];
}

final class ShpGoodsNotFoundState extends GoodsReceiptState {
  final int id;
  const ShpGoodsNotFoundState(this.id);
  @override
  List<Object?> get props => [id];
}

final class ShpGoodsErrorState extends GoodsReceiptState {
  final String error;
  const ShpGoodsErrorState(this.error);
  @override
  List<Object?> get props => [error];
}

final class ShpGoodsDeletedState extends GoodsReceiptState {
  final int itrID;
  const ShpGoodsDeletedState(this.itrID);
  @override
  List<Object?> get props => [itrID];
}

final class StorageItemsLoadedState extends GoodsReceiptState {
  final List<StorageItemsModel> items;
  const StorageItemsLoadedState(this.items);
  @override
  List<Object?> get props => [items];
}

final class StorageItemsLoadingState extends GoodsReceiptState {
  @override
  List<Object?> get props => [];
}