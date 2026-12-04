import 'package:bloc/bloc.dart';
import 'package:okji/Constant/api.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  LoginBloc() : super(LoginInitialState()) {
    LoginFlowApi loginFlowApi = LoginFlowApi();

    on<LoginSubmitEvent>((event, emit) async {
      emit(LoginLoadingState());

      final value = await loginFlowApi.loginApi(event.mobileNumber);

      if (value['success'] == true) {
        emit(LoginSubmitSuccessState());
      }

      String mobileError = '';

      final errors = value['error'];

      if (errors != null) {
        for (var error in errors) {
          String message = error['message'].toString();

          List path = error['path'];

          if (path.contains('phone')) {
            mobileError = message;
          }
        }
      }

      // ERROR STATE
      if (mobileError.isNotEmpty) {
        emit(LoginSubmitErrorState(mobileError));
      }
    });
  }
}

abstract class LoginEvent {}

class LoginLoadEvent extends LoginEvent {}

class LoginSubmitEvent extends LoginEvent {
  String mobileNumber;

  LoginSubmitEvent(this.mobileNumber);
}

abstract class LoginState {}

class LoginInitialState extends LoginState {}

class LoginLoadingState extends LoginState {}

class LoginLoadedState extends LoginState {}

class LoginSubmitSuccessState extends LoginState {}

class LoginSubmitErrorState extends LoginState {
  String mobileError;

  LoginSubmitErrorState(this.mobileError);
}
