part of 'shptab_bloc.dart';

sealed class ShpTabEvent extends Equatable {
  const ShpTabEvent();
}

class ShpOnchangeEvent extends ShpTabEvent{
  final ShpTabName tab;
  const ShpOnchangeEvent(this.tab);
  @override
  List<Object?> get props => [tab];
}