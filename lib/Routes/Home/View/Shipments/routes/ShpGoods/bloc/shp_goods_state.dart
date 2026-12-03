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
final class ShpGoodsReceivingsLoadedState extends ShpGoodsState {
  final List<GoodsReceivingModel> receivings;
  const ShpGoodsReceivingsLoadedState(this.receivings);
  @override
  List<Object?> get props => [receivings];
}

final class ShpGoodsSuccessState extends ShpGoodsState {
  @override
  List<Object?> get props => [];
}

final class ShpGoodsLoadedState extends ShpGoodsState {
  final List<GoodsReceivingModel> goods;
  const ShpGoodsLoadedState(this.goods);
  @override
  List<Object?> get props => [goods];
}

final class ShpGoodsFetchedByIdState extends ShpGoodsState {
  final GoodsModel goods;
  const ShpGoodsFetchedByIdState(this.goods);
  @override
  List<Object?> get props => [goods];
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

final class ShpGoodsSubmittedState extends ShpGoodsState {
  final Map<String, dynamic> data;
  final GoodsModel goods;
  final bool wasUpdate;

  const ShpGoodsSubmittedState(
      this.data, {
        required this.goods,
        required this.wasUpdate,
      });

  int? get itrID => (data['itrID'] as num?)?.toInt();

  @override
  List<Object?> get props => [data, goods, wasUpdate];
}