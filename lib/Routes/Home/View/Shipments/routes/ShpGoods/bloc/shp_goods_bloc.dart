import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:shipping/Routes/Home/View/Shipments/routes/ShpGoods/model/shp_goods_model.dart';
import 'package:shipping/Services/repository.dart';

part 'shp_goods_event.dart';
part 'shp_goods_state.dart';

class ShpGoodsBloc extends Bloc<ShpGoodsEvent, ShpGoodsState> {
  final Repositories repo;
  ShpGoodsBloc(this.repo) : super(ShpGoodsInitial()) {
    on<LoadGoodsEvent>(_onLoad);
    on<AddGoodsEvent>(_onAdd);
    on<UpdateGoodsEvent>(_onUpdate);
  }

  Future<void> _onLoad(LoadGoodsEvent event, Emitter<ShpGoodsState> emit) async {
    emit(ShpGoodsLoadingState());
    try {
      final res = await repo.getGoods();
      emit(ShpGoodsLoadedState(res));
    } catch (e) {
      emit(ShpGoodsErrorState(e.toString()));
    }
  }

  Future<void> _onAdd(AddGoodsEvent event, Emitter<ShpGoodsState> emit) async {
    final prev = state;
    emit(ShpGoodsLoadingState());
    try {
      // Keep the existing list in memory so we can re-emit quickly
      final res = await repo.addGoods(newItem: event.request);
      final success = res['success'] == true || res['status'] == 'success';

      if (!success) {
        emit(ShpGoodsErrorState(res['message']?.toString() ?? 'Add failed'));
        if (prev is ShpGoodsLoadedState) emit(prev);
        return;
      }

      // Reload from server to keep list in sync
      final goods = await repo.getGoods();
      emit(ShpGoodsLoadedState(goods));
    } catch (e) {
      emit(ShpGoodsErrorState(e.toString()));
      if (prev is ShpGoodsLoadedState) emit(prev);
    }
  }

  Future<void> _onUpdate(UpdateGoodsEvent event, Emitter<ShpGoodsState> emit) async {
    // Same shape as _onAdd, but calls repo.updateGoods(event.request)
  }
}