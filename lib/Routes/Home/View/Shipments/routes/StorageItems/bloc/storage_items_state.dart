import 'package:equatable/equatable.dart';

import '../../ShpGoods/model/storage_items_model.dart';

abstract class StorageItemsState extends Equatable {
  const StorageItemsState();
  @override
  List<Object?> get props => [];
}

class StorageItemsInitial extends StorageItemsState {}

class StorageItemsLoading extends StorageItemsState {
  /// Preserved so the list doesn't blank during a debounced re-query.
  final List<StorageItemsModel> previous;
  const StorageItemsLoading({this.previous = const []});

  @override
  List<Object?> get props => [previous];
}

class StorageItemsLoaded extends StorageItemsState {
  final List<StorageItemsModel> items;
  final String? activeQuery;
  final String? dateFrom;
  final String? dateTo;

  const StorageItemsLoaded({
    required this.items,
    this.activeQuery,
    this.dateFrom,
    this.dateTo,
  });

  @override
  List<Object?> get props => [items, activeQuery, dateFrom, dateTo];
}

class StorageItemsError extends StorageItemsState {
  final String message;
  const StorageItemsError(this.message);

  @override
  List<Object?> get props => [message];
}