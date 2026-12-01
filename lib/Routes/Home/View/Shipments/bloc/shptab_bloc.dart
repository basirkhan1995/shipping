import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'shptab_event.dart';
part 'shptab_state.dart';

class ShpTabBloc extends Bloc<ShpTabEvent, ShpTabState> {
  ShpTabBloc() : super(ShpTabState(tabs: ShpTabName.shipping)) {
    on<ShpOnchangeEvent>((event, emit) {
      emit(ShpTabState(tabs: event.tab));
    });
  }
}
