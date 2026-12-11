import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:shipping/Routes/Home/View/Shipments/routes/GoodsReceipt/model/goods_rece_model.dart';
import 'package:shipping/Routes/Home/View/Shipments/routes/GoodsReceipt/model/shp_goods_model.dart';
import 'package:shipping/Routes/Home/View/Shipments/routes/StorageGoods/model/storage_items_model.dart';
import 'package:shipping/Services/repository.dart';

import '../../../../../../../Services/localization_services.dart';

part 'goods_receipt_event.dart';
part 'goods_receipt_state.dart';

class GoodsReceiptBloc extends Bloc<GoodsReceiptEvent, GoodsReceiptState> {
  final Repositories repo;

  GoodsReceiptBloc(this.repo) : super(GoodsReceiptInitial()) {
    on<LoadGoodsEvent>(_onLoad);
    on<FetchGoodsByIdEvent>(_onFetchById);
    on<AddGoodsEvent>(_onAdd);
    on<UpdateGoodsEvent>(_onUpdate);
    on<DeleteGoodsEvent>(_onDelete);
  }

  bool _ok(Map<String, dynamic> res) =>
      res['success'] == true ||
          res['status'] == 'success' ||
          res['msg'] == 'success';

  // ── List ────────────────────────────────────────────────────────────────
  Future<void> _onLoad(LoadGoodsEvent _, Emitter<GoodsReceiptState> emit) async {
    emit(ShpGoodsReceivingLoadingState());
    try {
      final list = await repo.getAllGoods();
      emit(ShpGoodsReceivingLoadedState(list));
    } catch (e) {
      emit(ShpGoodsErrorState(e.toString()));
    }
  }

  // ── Fetch single ────────────────────────────────────────────────────────
  Future<void> _onFetchById(
      FetchGoodsByIdEvent e, Emitter<GoodsReceiptState> emit) async {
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

  // ── Add ─────────────────────────────────────────────────────────────────
  Future<void> _onAdd(AddGoodsEvent e, Emitter<GoodsReceiptState> emit) async {
    emit(ShpGoodsLoadingState());
    try {
      final res = await repo.addGoods(newItem: e.request);
      if (!_ok(res)) {
        emit(ShpGoodsErrorState(
          res['message']?.toString() ??
              res['error']?.toString() ??
              'Add failed',
        ));
        return;
      }
      final data = Map<String, dynamic>.from(res['data'] as Map? ?? {});
      emit(ShpGoodsSubmittedState(
        data,
        goods: _modelFromSubmit(data, request: e.request),
        wasUpdate: false,
      ));
      try {
        final list = await repo.getAllGoods();
        emit(ShpGoodsReceivingLoadedState(list));
      } catch (_) {}
    } catch (err) {
      emit(ShpGoodsErrorState(err.toString()));
    }
  }

  // ── Update ──────────────────────────────────────────────────────────────
  Future<void> _onUpdate(UpdateGoodsEvent e, Emitter<GoodsReceiptState> emit) async {
    emit(ShpGoodsLoadingState());
    try {
      final res = await repo.updateGoods(newItem: e.request);
      if (!_ok(res)) {
        emit(ShpGoodsErrorState(
          res['message']?.toString() ??
              res['error']?.toString() ??
              'Update failed',
        ));
        return;
      }
      final data = Map<String, dynamic>.from(res['data'] as Map? ?? {});
      emit(ShpGoodsSubmittedState(
        data,
        goods: _modelFromSubmit(data, request: e.request),
        wasUpdate: true,
      ));
      try {
        final list = await repo.getAllGoods();
        emit(ShpGoodsReceivingLoadedState(list));
      } catch (_) {}
    } catch (err) {
      emit(ShpGoodsErrorState(err.toString()));
    }
  }

  // ── Delete ──────────────────────────────────────────────────────────────
  Future<void> _onDelete(DeleteGoodsEvent e, Emitter<GoodsReceiptState> emit) async {

    final tr = localizationService.loc;
    debugPrint('tr.onboard = "${tr.onboard}"');   // ← add this
    emit(ShpGoodsLoadingState());
    try {
      final res = await repo.deleteGoodReceiving(user: e.user, id: e.itrID);

      final msg = (res['msg'] ?? '').toString().toLowerCase().trim();

      if (msg == 'onboard') {
        emit(ShpGoodsErrorState(tr.onboard));
        return;
      }

      if (!_ok(res)) {
        emit(ShpGoodsErrorState(
          res['msg']?.toString() ?? res['error']?.toString() ?? 'Delete failed',
        ));
        return;
      }

      emit(ShpGoodsDeletedState(e.itrID));
      try {
        final list = await repo.getAllGoods();
        emit(ShpGoodsReceivingLoadedState(list));
      } catch (_) {}
    } catch (err) {
      emit(ShpGoodsErrorState(err.toString()));
    }
  }

  // ── Helper ──────────────────────────────────────────────────────────────
  GoodsModel _modelFromSubmit(Map<String, dynamic> data, {required AddItemRequest request}) {
    final items = (data['items'] as List?)
        ?.whereType<Map>()
        .map((item) => GoodsItemModel.fromJson(
      Map<String, dynamic>.from(item),
    ))
        .toList() ??
        <GoodsItemModel>[];

    return GoodsModel(
      receivingNo: (data['receivingNo'] as num?)?.toInt() ??
          request.itrID ??
          0,
      perID: (data['perID'] as num?)?.toInt() ?? request.itrCustomer,
      fullName: data['fullName']?.toString() ?? '',
      customerCode: data['customerCode']?.toString() ??
          request.itrReferalCode,
      stgName: data['stgName']?.toString() ?? '',
      remarks: data['itrRemarks']?.toString() ?? request.irtRemarks,
      entryDate: request.itrEntryDate,
      items: items,
    );
  }
}