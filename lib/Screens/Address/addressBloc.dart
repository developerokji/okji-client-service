import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:okji/Constant/api.dart';
import 'package:okji/Model/AddressModel.dart';

class AddressBloc extends Bloc<AddressEvent, AddressState> {
  AddressBloc() : super(AddressInitialState()) {
    AddressApi addressApi = AddressApi();

    on<AddressLoadEvent>((event, emit) async {
      emit(AddressLoadingState());

      var bookingsResponse = await addressApi.getAddress();
      List<AddressModel> bookingsModel = List<AddressModel>.from(
        bookingsResponse['data'].map((model) => AddressModel.fromJson(model)),
      );

      emit(AddressLoadedState(bookingsModel));
    });

    on<AddressDefaultEvent>((event, emit) async {
      emit(AddressDefaultLoadingState());

      final defaultResponse = await addressApi.makeDefaultAddress(
        addressId: event.addressId,
        isDefault: event.isDefault,
      );

      if (defaultResponse['success'] == true) {
        emit(AddressDefaultSuccessState());
      } else {
        emit(AddressDefaultFailureState());
      }
    });
  }
}

abstract class AddressEvent {}

class AddressLoadEvent extends AddressEvent {}

class AddressDefaultEvent extends AddressEvent {
  final int addressId;
  final bool isDefault;

  AddressDefaultEvent({required this.addressId, required this.isDefault});
}

abstract class AddressState {}

class AddressInitialState extends AddressState {}

class AddressLoadingState extends AddressState {}

class AddressDefaultLoadingState extends AddressState {}

class AddressLoadedState extends AddressState {
  List<AddressModel> addressModel;

  AddressLoadedState(this.addressModel);
}

class AddressDefaultSuccessState extends AddressState {}

class AddressDefaultFailureState extends AddressState {}
