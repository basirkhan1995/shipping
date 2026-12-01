part of 'shp_goods_bloc.dart';

sealed class ShpGoodsState extends Equatable {
  const ShpGoodsState();
}

final class ShpGoodsInitial extends ShpGoodsState {
  @override
  List<Object> get props => [];
}

final class ShpGoodsLoadingState extends ShpGoodsState{
  @override
  List<Object> get props => [];
}

final class ShpGoodsLoadedState extends ShpGoodsState{
  final List<GoodsModel> goods;
  const ShpGoodsLoadedState(this.goods);
  @override
  List<Object> get props => [goods];
}

final class ShpGoodsErrorState extends ShpGoodsState{
  final String error;
  const ShpGoodsErrorState(this.error);
  @override
  List<Object> get props => [error];
}