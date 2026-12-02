part of 'shp_goods_bloc.dart';

sealed class ShpGoodsEvent extends Equatable {
  const ShpGoodsEvent();
}

class LoadGoodsEvent extends ShpGoodsEvent {
  final int id;
  const LoadGoodsEvent(this.id);
  @override
  List<Object?> get props => [id];
}

class AddGoodsEvent extends ShpGoodsEvent {
  final AddItemRequest request;
  const AddGoodsEvent(this.request);
  @override
  List<Object?> get props => [request];
}

class UpdateGoodsEvent extends ShpGoodsEvent {
  final AddItemRequest request;
  const UpdateGoodsEvent(this.request);
  @override
  List<Object?> get props => [request];
}