import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:okji/Constant/api.dart';

class AddAddressBloc extends Bloc<AddAddressEvent, AddAddressState> {
  AddAddressBloc() : super(AddAddressInitialState()) {
    AddressApi addressApi = AddressApi();

    on<CreateAddressEvent>((event, emit) async {
      emit(AddAddressLoadingState());

      final value = await addressApi.addAddress(
        event.latitude,
        event.longitude,
        event.address,
        event.state,
        event.city,
        event.pincode,
        event.name,
        event.flatHouse,
        event.landmark,
        event.isDefault,
        event.tag,
      );

      // SUCCESS
      if (value['success'] == true) {
        emit(AddAddressSuccessState());
      }

      String stateError = '';
      String cityError = '';
      String addressError = '';
      String pincodeError = '';
      String landmarkError = '';

      final errors = value['error'];

      if (errors != null) {
        for (var error in errors) {
          String message = error['message'].toString();

          List path = error['path'];

          if (path.contains('state')) {
            stateError = message;
          } else if (path.contains('city')) {
            cityError = message;
          } else if (path.contains('address')) {
            addressError = message;
          } else if (path.contains('pincode')) {
            pincodeError = message;
          } else if (path.contains('landmark')) {
            landmarkError = message;
          }
        }
      }

      // ERROR STATE
      if (stateError.isNotEmpty ||
          cityError.isNotEmpty ||
          addressError.isNotEmpty ||
          pincodeError.isNotEmpty ||
          landmarkError.isNotEmpty) {
        emit(
          AddAddressErrorState(
            stateError,
            cityError,
            addressError,
            pincodeError,
            landmarkError,
          ),
        );
      }
    });
  }
}

abstract class AddAddressEvent {}

class AddAddressLoadEvent extends AddAddressEvent {}

class CreateAddressEvent extends AddAddressEvent {
  double latitude;
  double longitude;
  String address;
  String state;
  String city;
  String pincode;
  String name;
  String flatHouse;
  String landmark;
  bool isDefault;
  String tag;

  CreateAddressEvent(
    this.latitude,
    this.longitude,
    this.address,
    this.state,
    this.city,
    this.pincode,
    this.name,
    this.flatHouse,
    this.landmark,
    this.isDefault,
    this.tag,
  );
}

abstract class AddAddressState {}

class AddAddressInitialState extends AddAddressState {}

class AddAddressLoadingState extends AddAddressState {}

class AddAddressLoadedState extends AddAddressState {}

class AddAddressSuccessState extends AddAddressState {}

class AddAddressErrorState extends AddAddressState {
  String stateError;
  String cityError;
  String addressError;
  String pincodeError;
  String landmarkError;

  AddAddressErrorState(
    this.stateError,
    this.cityError,
    this.addressError,
    this.pincodeError,
      this.landmarkError
  );
}
