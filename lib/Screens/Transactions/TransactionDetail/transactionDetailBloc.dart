import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:okji/Constant/api.dart';
import 'package:okji/Model/TransactionModel.dart';

class TransactionDetailBloc
    extends Bloc<TransactionDetailEvent, TransactionDetailState> {
  TransactionDetailBloc() : super(TransactionDetailInitialState()) {
    TransactionApi transactionApi = TransactionApi();

    on<TransactionDetailLoadEvent>((event, emit) async {
      emit(TransactionDetailLoadingState());

      var response = await transactionApi.getTransactionDetails(
        event.transactionId,
      );

      if (response['success'] == true) {
        final model = TransactionModel.fromJson(response['data']);
        emit(TransactionDetailLoadedState(model));
      } else {
        emit(TransactionDetailErrorState());
      }
    });
  }
}

// ─── Events ──────────────────────────────────────────────────

abstract class TransactionDetailEvent {}

class TransactionDetailLoadEvent extends TransactionDetailEvent {
  final int transactionId;
  TransactionDetailLoadEvent(this.transactionId);
}

// ─── States ──────────────────────────────────────────────────

abstract class TransactionDetailState {}

class TransactionDetailInitialState extends TransactionDetailState {}

class TransactionDetailLoadingState extends TransactionDetailState {}

class TransactionDetailErrorState extends TransactionDetailState {}

class TransactionDetailLoadedState extends TransactionDetailState {
  final TransactionModel transaction;
  TransactionDetailLoadedState(this.transaction);
}
