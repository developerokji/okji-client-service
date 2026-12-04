import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:okji/Constant/api.dart';

class UpdateProfileBloc extends Bloc<UpdateProfileEvent, UpdateProfileState> {
  UpdateProfileBloc() : super(UpdateProfileInitialState()) {
    ProfileApi profileApi = ProfileApi();

    on<UpdateProfileSubmitEvent>((event, emit) async {
      emit(UpdateProfileLoadingState());

      final value = await profileApi.updateProfile(event.name, event.mail);

      // SUCCESS
      if (value['success'] == true) {
        emit(UpdateProfileSuccessState());
      }

      String nameError = '';
      String mailError = '';

      final errors = value['error'];

      if (errors != null) {
        for (var error in errors) {
          String message = error['message'].toString();

          List path = error['path'];

          if (path.contains('state')) {
            nameError = message;
          } else if (path.contains('city')) {
            mailError = message;
          }
        }
      }

      // ERROR STATE
      if (nameError.isNotEmpty || mailError.isNotEmpty) {
        emit(UpdateProfileErrorsState(nameError, mailError));
      }
    });
  }
}

abstract class UpdateProfileEvent {}

class UpdateProfileLoadEvent extends UpdateProfileEvent {}

class UpdateProfileSubmitEvent extends UpdateProfileEvent {
  String name;
  String mail;

  UpdateProfileSubmitEvent(this.name, this.mail);
}

abstract class UpdateProfileState {}

class UpdateProfileInitialState extends UpdateProfileState {}

class UpdateProfileLoadingState extends UpdateProfileState {}

class UpdateProfileLoadedState extends UpdateProfileState {}

class UpdateProfileSuccessState extends UpdateProfileState {}

class UpdateProfileErrorsState extends UpdateProfileState {
  String nameError;
  String mailError;

  UpdateProfileErrorsState(this.nameError, this.mailError);
}
