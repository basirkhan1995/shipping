part of 'shptab_bloc.dart';

enum ShpTabName {shipping, goodsReceipt, items}

class ShpTabState extends Equatable {
  final ShpTabName tabs;
  const ShpTabState({this.tabs = ShpTabName.shipping});
  @override
  List<Object> get props => [tabs];
}