import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:okji/Constant/api.dart';

class EditAddressBloc extends Bloc<EditAddressEvent, EditAddressState> {
  EditAddressBloc() : super(EditAddressInitialState()) {
    AddressApi addressApi = AddressApi();

    // on<EditSubmitAddressEvent>((event, emit) async {
    //   emit(EditAddressLoadingState());
    //
    //   final value = await addressApi.editAddress(
    //     addressId: event.id,
    //     latitude: event.latitude.toString(),
    //     longitude: event.longitude.toString(),
    //     state: event.state,
    //     city: event.city,
    //     address: event.address,
    //     pincode: event.pincode,
    //     secondaryName: event.name,
    //     houseFlat: event.flatHouse,
    //     landmark: event.landmark,
    //     isDefault: event.isDefault,
    //     tag: event.tag,
    //   );
    //
    //   // SUCCESS
    //   if (value['success'] == true) {
    //     emit(EditAddressSuccessState());
    //     return;
    //   }
    //
    //   String stateError = '';
    //   String cityError = '';
    //   String addressError = '';
    //   String pincodeError = '';
    //
    //   final errors = value['error'];
    //
    //   if (errors != null) {
    //     for (var error in errors) {
    //       String message = error['message'].toString();
    //
    //       List path = error['path'];
    //
    //       if (path.contains('state')) {
    //         stateError = message;
    //       } else if (path.contains('city')) {
    //         cityError = message;
    //       } else if (path.contains('address')) {
    //         addressError = message;
    //       } else if (path.contains('pincode')) {
    //         pincodeError = message;
    //       } else if (path.contains('landmark')) {
    //         pincodeError = message;
    //       }
    //     }
    //   }
    //
    //   // ERROR STATE
    //   if (stateError.isNotEmpty ||
    //       cityError.isNotEmpty ||
    //       addressError.isNotEmpty ||
    //       pincodeError.isNotEmpty) {
    //     emit(
    //       EditAddressErrorState(
    //         stateError,
    //         cityError,
    //         addressError,
    //         pincodeError,
    //       ),
    //     );
    //   }
    // });

    on<EditSubmitAddressEvent>((event, emit) async {
      emit(EditAddressLoadingState());

      final value = await addressApi.editAddress(
        addressId: event.id,
        latitude: event.latitude.toString(),
        longitude: event.longitude.toString(),
        state: event.state,
        city: event.city,
        address: event.address,
        pincode: event.pincode,
        secondaryName: event.name,
        houseFlat: event.flatHouse,
        landmark: event.landmark,
        isDefault: event.isDefault,
        tag: event.tag,
      );

      if (value['success'] == true) {
        emit(EditAddressSuccessState());
        return;
      }

      String stateError = '';
      String cityError = '';
      String addressError = '';
      String pincodeError = '';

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
          }
        }
      }

      emit(
        EditAddressErrorState(
          stateError,
          cityError,
          addressError,
          pincodeError,
        ),
      );
    });
  }
}

abstract class EditAddressEvent {}

class EditAddressLoadEvent extends EditAddressEvent {}

class EditSubmitAddressEvent extends EditAddressEvent {
  int id;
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

  EditSubmitAddressEvent(
    this.id,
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

abstract class EditAddressState {}

class EditAddressInitialState extends EditAddressState {}

class EditAddressLoadingState extends EditAddressState {}

class EditAddressLoadedState extends EditAddressState {}

class EditAddressSuccessState extends EditAddressState {}

class EditAddressErrorState extends EditAddressState {
  String stateError;
  String cityError;
  String addressError;
  String pincodeError;

  EditAddressErrorState(
    this.stateError,
    this.cityError,
    this.addressError,
    this.pincodeError,
  );
}
