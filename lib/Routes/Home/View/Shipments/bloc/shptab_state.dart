part of 'shptab_bloc.dart';

enum ShpTabName {shipping, goods}

class ShpTabState extends Equatable {
  final ShpTabName tabs;
  const ShpTabState({this.tabs = ShpTabName.shipping});
  @override
  List<Object> get props => [tabs];
}