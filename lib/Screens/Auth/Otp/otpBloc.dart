import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:okjihomeservice/Constant/api.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OtpBloc extends Bloc<OtpEvent, OtpState> {
  OtpBloc() : super(OtpInitialState()) {
    LoginFlowApi loginFlowApi = LoginFlowApi();

    on<OtpSubmitEvent>((event, emit) async {
      emit(OtpLoadingState());

      final value = await loginFlowApi.otpVerify(event.mobileNumber, event.otp);

      if (value['success'] == true) {
        SharedPreferences prefs = await SharedPreferences.getInstance();
        prefs.setString('token', value['data']['token']);
        emit(OtpSubmitSuccessState());
      } else {
        emit(OtpSubmitErrorState());
      }
    });
  }
}

abstract class OtpEvent {}

class OtpLoadEvent extends OtpEvent {}

class OtpSubmitEvent extends OtpEvent {
  String mobileNumber;
  String otp;

  OtpSubmitEvent(this.mobileNumber, this.otp);
}

abstract class OtpState {}

class OtpInitialState extends OtpState {}

class OtpLoadingState extends OtpState {}

class OtpLoadedState extends OtpState {}

class OtpSubmitSuccessState extends OtpState {}

class OtpSubmitErrorState extends OtpState {}
