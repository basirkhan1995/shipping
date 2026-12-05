part of 'shp_goods_bloc.dart';

sealed class ShpGoodsState extends Equatable {
  const ShpGoodsState();
}

final class ShpGoodsInitial extends ShpGoodsState {
  @override
  List<Object?> get props => [];
}


final class ShpGoodsLoadingState extends ShpGoodsState {
  @override
  List<Object?> get props => [];
}

final class ShpGoodsReceivingLoadingState extends ShpGoodsState {
  @override
  List<Object?> get props => [];
}

final class ShpGoodsReceivingLoadedState extends ShpGoodsState {
  final List<GoodsReceivingModel> receiving;
  const ShpGoodsReceivingLoadedState(this.receiving);
  @override
  List<Object?> get props => [receiving];
}

/// Single fetch (form-only)
final class ShpGoodsFetchedByIdState extends ShpGoodsState {
  final GoodsModel goods;
  const ShpGoodsFetchedByIdState(this.goods);
  @override
  List<Object?> get props => [goods];
}

/// Add/update success (form-only)
final class ShpGoodsSubmittedState extends ShpGoodsState {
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

final class ShpGoodsNotFoundState extends ShpGoodsState {
  final int id;
  const ShpGoodsNotFoundState(this.id);
  @override
  List<Object?> get props => [id];
}

final class ShpGoodsErrorState extends ShpGoodsState {
  final String error;
  const ShpGoodsErrorState(this.error);
  @override
  List<Object?> get props => [error];
}

final class ShpGoodsDeletedState extends ShpGoodsState {
  final int itrID;
  const ShpGoodsDeletedState(this.itrID);
  @override
  List<Object?> get props => [itrID];
}

final class StorageItemsLoadedState extends ShpGoodsState {
  final List<StorageItemsModel> items;
  const StorageItemsLoadedState(this.items);
  @override
  List<Object?> get props => [items];
}

final class StorageItemsLoadingState extends ShpGoodsState {
  @override
  List<Object?> get props => [];
}