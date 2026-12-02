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
    on<FetchGoodsByIdEvent>(_onFetchById);
    on<AddGoodsEvent>(_onAdd);
    on<UpdateGoodsEvent>(_onUpdate);
  }

  Future<void> _onLoad(LoadGoodsEvent _, Emitter<ShpGoodsState> emit) async {
    emit(ShpGoodsLoadingState());
    try {
      final list = await repo.getGoods();
      emit(ShpGoodsLoadedState(list));
    } catch (e) {
      emit(ShpGoodsErrorState(e.toString()));
    }
  }

  Future<void> _onFetchById(
      FetchGoodsByIdEvent e, Emitter<ShpGoodsState> emit) async {
    emit(ShpGoodsLoadingState());
    try {
      final g = await repo.getGoodsById(e.id);
      if (g == null) {
        emit(ShpGoodsNotFoundState(e.id));
      } else {
        emit(ShpGoodsFetchedByIdState(g));
      }
    } catch (err) {
      emit(ShpGoodsErrorState(err.toString()));
    }
  }

  Future<void> _onAdd(AddGoodsEvent e, Emitter<ShpGoodsState> emit) async {
    emit(ShpGoodsLoadingState());
    try {
      final res = await repo.addGoods(newItem: e.request);
      if (res['msg'] == "success") {
        final data = Map<String, dynamic>.from(res['data'] as Map? ?? {});
        emit(ShpGoodsSubmittedState(
          data,
          goods: _modelFromSubmit(data, request: e.request),
          wasUpdate: false,
        ));
      } else {
        emit(ShpGoodsErrorState(res['error']?.toString() ?? 'Add failed'));
      }
    } catch (err) {
      emit(ShpGoodsErrorState(err.toString()));
    }
  }

  Future<void> _onUpdate(UpdateGoodsEvent e, Emitter<ShpGoodsState> emit) async {
    emit(ShpGoodsLoadingState());
    try {
      final res = await repo.updateGoods(newItem: e.request);
      if (res['msg'] == "success") {
        final data = Map<String, dynamic>.from(res['data'] as Map? ?? {});
        emit(ShpGoodsSubmittedState(
          data,
          goods: _modelFromSubmit(data, request: e.request),
          wasUpdate: true,
        ));
      } else {
        emit(ShpGoodsErrorState(res['error']?.toString() ?? 'Update failed'));
      }
    } catch (err) {
      emit(ShpGoodsErrorState(err.toString()));
    }
  }


  GoodsModel _modelFromSubmit(
      Map<String, dynamic> data, {
        required AddItemRequest request,
      }) {
    // 1) Parse what the server gave us (works for the parts it returns).
    final parsed = GoodsModel.fromJson(data);

    // 2) Merge header fields the response doesn't include but the request has.
    final items = (data['items'] as List?)
        ?.whereType<Map<String, dynamic>>()
        .map(GoodsItemModel.fromJson)
        .toList() ??
        const <GoodsItemModel>[];

    return GoodsModel(
      receivingNo: (data['itrID'] as num?)?.toInt() ?? request.itrID ?? 0,
      perID: request.itrCustomer,
      fullName: parsed.fullName,                    // '' if server doesn't send it
      customerCode: request.itrReferalCode,
      stgName: parsed.stgName,                      // '' if server doesn't send it
      remarks: request.irtRemarks.isEmpty ? null : request.irtRemarks,
      entryDate: request.itrEntryDate.isEmpty ? null : request.itrEntryDate,
      items: items,
    );
  }
}