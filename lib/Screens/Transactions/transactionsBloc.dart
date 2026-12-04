import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:okji/Constant/api.dart';
import 'package:okji/Model/TransactionModel.dart';

class TransactionsBloc extends Bloc<TransactionsEvent, TransactionsState> {
  TransactionsBloc() : super(TransactionsInitialState()) {
    TransactionApi transactionApi = TransactionApi();

    on<TransactionsLoadEvent>((event, emit) async {
      emit(TransactionsLoadingState());

      var response = await transactionApi.getTransactions();

      if (response['success'] == true) {
        var data = response['data'];
        var items = data != null && data['items'] != null
            ? data['items']
            : (data is List ? data : []);

        List<TransactionModel> transactions = List<TransactionModel>.from(
          items.map((model) => TransactionModel.fromJson(model)),
        );

        emit(TransactionsLoadedState(transactions));
      } else {
        emit(TransactionsErrorState());
      }
    });
  }
}

abstract class TransactionsEvent {}

class TransactionsLoadEvent extends TransactionsEvent {}

abstract class TransactionsState {}

class TransactionsInitialState extends TransactionsState {}

class TransactionsLoadingState extends TransactionsState {}

class TransactionsErrorState extends TransactionsState {}

class TransactionsLoadedState extends TransactionsState {
  final List<TransactionModel> transactions;

  TransactionsLoadedState(this.transactions);
}
