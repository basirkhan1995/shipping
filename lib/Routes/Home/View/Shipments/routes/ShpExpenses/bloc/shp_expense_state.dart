part of 'shp_expense_bloc.dart';

sealed class ShpExpenseState extends Equatable {
  const ShpExpenseState();
}

final class ShpExpenseInitial extends ShpExpenseState {
  @override
  List<Object> get props => [];
}

final class ShpExpenseSuccessState extends ShpExpenseState {
  @override
  List<Object> get props => [];
}

final class ShpExpenseErrorState extends ShpExpenseState {
  final String error;
  const ShpExpenseErrorState(this.error);
  @override
  List<Object> get props => [error];
}

final class ShpExpenseLoadingState extends ShpExpenseState {
  @override
  List<Object> get props => [];
}

final class ShpExpenseLoadedState extends ShpExpenseState{
  final List<ShippingExpensesModel> expenses;
  const ShpExpenseLoadedState(this.expenses);
  @override
  List<Object> get props => [expenses];
}