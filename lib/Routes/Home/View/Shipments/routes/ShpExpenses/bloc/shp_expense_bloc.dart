import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:shipping/Routes/Home/View/Shipments/routes/ShpExpenses/model/shp_exp_model.dart';
import 'package:shipping/Services/repository.dart';
import '../../../../../../../Services/api_exception.dart';

part 'shp_expense_event.dart';
part 'shp_expense_state.dart';

class ShpExpenseBloc extends Bloc<ShpExpenseEvent, ShpExpenseState> {
  final Repositories _repo;
  ShpExpenseBloc(this._repo) : super(ShpExpenseInitial()){
    on<ShpLoadExpensesEvent>(_onLoad);
    on<ShpAddExpenseEvent>(_onAdd);
    on<ShpUpdateExpenseEvent>(_onUpdate);
    on<ShpDeleteExpensesEvent>(_onDelete);
  }

  Future<void> _onLoad(ShpLoadExpensesEvent event, Emitter<ShpExpenseState> emit) async {
    emit(ShpExpenseLoadingState());
    try {
      final list = await _repo.getShpExpenses(shpId: event.shpId);
      emit(ShpExpenseLoadedState(list));
    } on ApiException catch (e) {
      emit(ShpExpenseErrorState(e.toString()));
    }
  }

  Future<void> _onAdd(ShpAddExpenseEvent e, Emitter<ShpExpenseState> emit) async{
    emit(ShpExpenseLoadingState());
    try{
      final res = await _repo.addShippingExpense(req: e.request);
      final msg = res["msg"];
      if(msg == "over limit"){
        emit(ShpExpenseErrorState("Account debit is over limit"));
      }
      if(msg == "success"){
        emit(ShpExpenseSuccessState());
        final list = await _repo.getShpExpenses(shpId: e.request.shpId);
        emit(ShpExpenseLoadedState(list));
      }
    }on ApiException catch(e){
      emit(ShpExpenseErrorState(e.toString()));
    }
  }

  Future<void> _onUpdate(ShpUpdateExpenseEvent e, Emitter<ShpExpenseState> emit) async{
    emit(ShpExpenseLoadingState());
    try{
      final res = await _repo.updateShippingExpense(req: e.request);
      final msg = res["msg"];
      if(msg == "over limit"){
        emit(ShpExpenseErrorState("Account debit is over limit"));
      }
      if(msg == "success"){
        emit(ShpExpenseSuccessState());
        final list = await _repo.getShpExpenses(shpId: e.request.shpId);
        emit(ShpExpenseLoadedState(list));
      }
    }on ApiException catch(e){
      emit(ShpExpenseErrorState(e.toString()));
    }
  }

  Future<void> _onDelete(ShpDeleteExpensesEvent e, Emitter<ShpExpenseState> emit) async{
    emit(ShpExpenseLoadingState());
    try{
      final res = await _repo.deleteShippingExpense(req: e.request);
      final msg = res["msg"];
      if(msg == "success"){
        emit(ShpExpenseSuccessState());
        final list = await _repo.getShpExpenses(shpId: e.request.shpId);
        emit(ShpExpenseLoadedState(list));
      }
    }on ApiException catch(e){
      emit(ShpExpenseErrorState(e.toString()));
    }
  }


}
