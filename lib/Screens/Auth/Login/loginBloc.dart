import 'package:bloc/bloc.dart';
import 'package:okjihomeservice/Constant/api.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  LoginBloc() : super(LoginInitialState()) {
    LoginFlowApi loginFlowApi = LoginFlowApi();

    on<LoginSubmitEvent>((event, emit) async {
      emit(LoginLoadingState());

      final value = await loginFlowApi.loginApi(event.mobileNumber);

      if (value['success'] == true) {
        emit(LoginSubmitSuccessState());
      } else {
        emit(LoginSubmitErrorState());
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

class LoginSubmitErrorState extends LoginState {}
