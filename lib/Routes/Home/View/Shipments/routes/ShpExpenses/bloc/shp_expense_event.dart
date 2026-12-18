part of 'shp_expense_bloc.dart';

sealed class ShpExpenseEvent extends Equatable {
  const ShpExpenseEvent();
}

class ShpLoadExpensesEvent extends ShpExpenseEvent{
  final int shpId;
  const ShpLoadExpensesEvent({required this.shpId});
  @override
  List<Object?> get props => [shpId];
}

class ShpAddExpenseEvent extends ShpExpenseEvent{
  final ShpExpenseRequest request;
  const ShpAddExpenseEvent({required this.request});
  @override
  List<Object?> get props => [request];
}

class ShpUpdateExpenseEvent extends ShpExpenseEvent{
  final ShpExpenseRequest request;
  const ShpUpdateExpenseEvent({required this.request});
  @override
  List<Object?> get props => [request];
}

class ShpDeleteExpensesEvent extends ShpExpenseEvent{
  final ShpExpenseRequest request;
  const ShpDeleteExpensesEvent({required this.request});
  @override
  List<Object?> get props => [request];
}