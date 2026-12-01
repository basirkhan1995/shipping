

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:shipping/Routes/Home/View/Shipments/routes/ShpGoods/model/shp_goods_model.dart';
import 'package:shipping/Services/repository.dart';

part 'shp_goods_event.dart';
part 'shp_goods_state.dart';

class ShpGoodsBloc extends Bloc<ShpGoodsEvent, ShpGoodsState> {
  final Repositories _repo;
  ShpGoodsBloc(this._repo) : super(ShpGoodsInitial()) {
    on<ShpGoodsEvent>((event, emit) async{
      emit(ShpGoodsLoadingState());
      try{
       final res = await _repo.getGoods();
       emit(ShpGoodsLoadedState(res));
      }catch(e){
        emit(ShpGoodsErrorState(e.toString()));
      }
    });
  }
}
