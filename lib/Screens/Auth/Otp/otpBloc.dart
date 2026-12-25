import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:okji/Constant/api.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OtpBloc extends Bloc<OtpEvent, OtpState> {
  OtpBloc() : super(OtpInitialState()) {
    LoginFlowApi loginFlowApi = LoginFlowApi();

    on<OtpSubmitEvent>((event, emit) async {
      emit(OtpLoadingState());

      final value = await loginFlowApi.otpVerify(
        event.mobileNumber,
        event.otp,
        event.role,
        event.deviceId,
      );

      if (value['success'] == true) {
        SharedPreferences prefs = await SharedPreferences.getInstance();
        prefs.setString('token', value['data']['token']);
        if (value['data']['refreshToken'] != null) {
          prefs.setString(
            'refreshToken',
            value['data']['refreshToken'].toString(),
          );
        }
        emit(OtpSubmitSuccessState());
      }

      String otpError = '';

      final errors = value['error'];

      if (errors != null) {
        for (var error in errors) {
          String message = error['message'].toString();

          List path = error['path'];

          if (path.contains('server_error') || path.contains('otp')) {
            otpError = message;
          }
        }
      }

      if (otpError.isNotEmpty) {
        emit(OtpSubmitErrorState(otpError));
      }
    });

    on<OtpResendSubmitEvent>((event, emit) async {
      emit(OtpResendLoadingState());
      final value = await loginFlowApi.loginApi(event.mobileNumber);

      if (value['success'] == true) {
        emit(OtpResendSuccessState());
      } else {
        emit(OtpResendErrorState());
      }
    });
  }
}

abstract class OtpEvent {}

class OtpLoadEvent extends OtpEvent {}

class OtpSubmitEvent extends OtpEvent {
  String mobileNumber;
  String otp;
  String role;
  String deviceId;

  OtpSubmitEvent(this.mobileNumber, this.otp, this.role, this.deviceId);
}

class OtpResendSubmitEvent extends OtpEvent {
  String mobileNumber;

  OtpResendSubmitEvent(this.mobileNumber);
}

abstract class OtpState {}

class OtpInitialState extends OtpState {}

class OtpLoadingState extends OtpState {}

class OtpResendLoadingState extends OtpState {}

class OtpLoadedState extends OtpState {}

class OtpSubmitSuccessState extends OtpState {}

class OtpSubmitErrorState extends OtpState {
  String otpError;

  OtpSubmitErrorState(this.otpError);
}

class OtpResendSuccessState extends OtpState {}

class OtpResendErrorState extends OtpState {}
