part of 'shp_goods_bloc.dart';

sealed class ShpGoodsEvent extends Equatable {
  const ShpGoodsEvent();
}

class LoadGoodsEvent extends ShpGoodsEvent{
  @override
  List<Object?> get props => [];
}