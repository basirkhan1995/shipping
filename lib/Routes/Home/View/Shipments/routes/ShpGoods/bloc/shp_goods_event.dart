part of 'shp_goods_bloc.dart';

sealed class ShpGoodsEvent extends Equatable {
  const ShpGoodsEvent();
}

class LoadGoodsEvent extends ShpGoodsEvent{
  @override
  List<Object?> get props => [];
}

class AddGoodsEvent extends ShpGoodsEvent{
  final GoodsModel newGoods;
  const AddGoodsEvent(this.newGoods);
  @override
  List<Object?> get props => [newGoods];
}


class UpdateGoodsEvent extends ShpGoodsEvent{
  final GoodsModel newGoods;
  const UpdateGoodsEvent(this.newGoods);
  @override
  List<Object?> get props => [newGoods];
}