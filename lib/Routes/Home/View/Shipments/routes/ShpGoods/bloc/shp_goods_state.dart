part of 'shp_goods_bloc.dart';

sealed class ShpGoodsState extends Equatable {
  const ShpGoodsState();
}

final class ShpGoodsInitial extends ShpGoodsState {
  @override
  List<Object?> get props => [];
}

/// Used for BOTH list loads and single fetches while in-flight.
/// Kept for compatibility with existing form code — the form listens for
/// it. The list view should NOT react to this.
final class ShpGoodsLoadingState extends ShpGoodsState {
  @override
  List<Object?> get props => [];
}

/// NEW — list is loading (init / refresh)
final class ShpGoodsReceivingsLoadingState extends ShpGoodsState {
  @override
  List<Object?> get props => [];
}

/// List rows — the ONLY state the list view renders
final class ShpGoodsReceivingsLoadedState extends ShpGoodsState {
  final List<GoodsReceivingModel> receivings;
  const ShpGoodsReceivingsLoadedState(this.receivings);
  @override
  List<Object?> get props => [receivings];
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