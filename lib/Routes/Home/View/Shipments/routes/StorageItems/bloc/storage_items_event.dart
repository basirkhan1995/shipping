// bloc/storage_items_bloc.dart
import 'package:equatable/equatable.dart';

abstract class StorageItemsEvent extends Equatable {
  const StorageItemsEvent();
  @override
  List<Object?> get props => [];
}

/// Fired on mount / refresh / clear-search.
/// Pass `input: null` to load everything.
class FetchStorageItemsEvent extends StorageItemsEvent {
  final String? input;
  final String? dateFrom;
  final String? dateTo;

  const FetchStorageItemsEvent({
    this.input,
    this.dateFrom,
    this.dateTo,
  });

  @override
  List<Object?> get props => [input, dateFrom, dateTo];
}

/// Debounced keystroke search.
class SearchStorageItemsEvent extends StorageItemsEvent {
  final String input;
  const SearchStorageItemsEvent(this.input);

  @override
  List<Object?> get props => [input];
}

/// Manual refresh (Ctrl+R / refresh button).
class RefreshStorageItemsEvent extends StorageItemsEvent {
  const RefreshStorageItemsEvent();
}