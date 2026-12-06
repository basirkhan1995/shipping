import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';
import 'package:shipping/Routes/Home/View/Shipments/routes/StorageItems/bloc/storage_items_event.dart';
import 'package:shipping/Routes/Home/View/Shipments/routes/StorageItems/bloc/storage_items_state.dart';
import 'package:shipping/Services/repository.dart';

import '../../ShpGoods/model/storage_items_model.dart';


class StorageItemsBloc extends Bloc<StorageItemsEvent, StorageItemsState> {
  final Repositories _service;

  CancelToken? _cancelToken;

  /// Debounce for keystroke searches.
  Timer? _debounce;

  StorageItemsBloc(this._service) : super(StorageItemsInitial()) {
    on<FetchStorageItemsEvent>(_onFetch);
    on<SearchStorageItemsEvent>(_onSearch);
    on<RefreshStorageItemsEvent>(_onRefresh);
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    _cancelToken?.cancel('bloc closed');
    return super.close();
  }

  // ── handlers ──────────────────────────────────────────────────────

  Future<void> _onFetch(
      FetchStorageItemsEvent event,
      Emitter<StorageItemsState> emit,
      ) async {
    _debounce?.cancel();
    await _load(
      emit,
      input: event.input,
      dateFrom: event.dateFrom,
      dateTo: event.dateTo,
    );
  }

  Future<void> _onSearch(
      SearchStorageItemsEvent event,
      Emitter<StorageItemsState> emit,
      ) async {
    _debounce?.cancel();

    // Emit loading immediately so the UI reacts to the keystroke.
    final prev = state;
    final previous = prev is StorageItemsLoaded
        ? prev.items
        : prev is StorageItemsLoading
        ? prev.previous
        : const <StorageItemsModel>[];
    emit(StorageItemsLoading(previous: previous));

    // Debounce by re-dispatching a Fetch event instead of awaiting a Timer
    // inside the handler (avoids the stale-emitter problem).
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (isClosed) return;
      add(FetchStorageItemsEvent(
        input: event.input,
        dateFrom: null,
        dateTo: null,
      ));
    });
  }

  Future<void> _onRefresh(
      RefreshStorageItemsEvent event,
      Emitter<StorageItemsState> emit,
      ) async {
    _debounce?.cancel();
    final prev = state;
    String? input;
    String? from;
    String? to;
    if (prev is StorageItemsLoaded) {
      input = prev.activeQuery;
      from = prev.dateFrom;
      to = prev.dateTo;
    }
    add(FetchStorageItemsEvent(input: input, dateFrom: from, dateTo: to));
  }

  // ── shared fetch ──────────────────────────────────────────────────

  Future<void> _load(
      Emitter<StorageItemsState> emit, {
        String? input,
        String? dateFrom,
        String? dateTo,
      }) async {
    // Preserve previous items so the list doesn't flash empty while a
    // debounced keystroke is resolving.
    final prev = state;
    final previous = prev is StorageItemsLoaded
        ? prev.items
        : prev is StorageItemsLoading
        ? prev.previous
        : const <StorageItemsModel>[];

    emit(StorageItemsLoading(previous: previous));

    _cancelToken?.cancel('superseded');
    final token = CancelToken();
    _cancelToken = token;

    try {
      final items = await _service.getStorageItems(
        input: (input == null || input.trim().isEmpty) ? null : input.trim(),
        cancelToken: token,
      );

      // A newer request superseded this one — drop the result.
      if (token.isCancelled) return;

      emit(StorageItemsLoaded(
        items: items,
        activeQuery: input,
        dateFrom: dateFrom,
        dateTo: dateTo,
      ));
    } on DioException catch (e) {
      if (CancelToken.isCancel(e)) return;
      emit(StorageItemsError(_messageFrom(e)));
    } catch (e) {
      emit(StorageItemsError(e.toString()));
    } finally {
      if (identical(_cancelToken, token)) _cancelToken = null;
    }
  }

  String _messageFrom(DioException e) {
    final data = e.response?.data;
    if (data is Map && data['message'] is String) {
      return data['message'] as String;
    }
    return e.message ?? 'Failed to load storage items';
  }
}