part of 'shp_goods_bloc.dart';

sealed class ShpGoodsEvent extends Equatable {
  const ShpGoodsEvent();
}

/// Load full list (no id)
class LoadGoodsEvent extends ShpGoodsEvent {
  const LoadGoodsEvent();
  @override
  List<Object?> get props => [];
}

/// NEW — fetch a single receipt by ID; UI uses this to populate form
class FetchGoodsByIdEvent extends ShpGoodsEvent {
  final int id;
  const FetchGoodsByIdEvent(this.id);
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
  final AddItemRequest request;   // itrID already inside
  const UpdateGoodsEvent(this.request);
  @override
  List<Object?> get props => [request];
}