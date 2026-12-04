import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:okji/Constant/api.dart';
import 'package:okji/Model/ProfileModel.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  ProfileBloc() : super(ProfileInitialState()) {
    ProfileApi profileApi = ProfileApi();

    on<ProfileLoadEvent>((event, emit) async {
      emit(ProfileLoadingState());
      var cartResponse = await profileApi.getProfile();

      ProfileModel profileModel = ProfileModel.fromJson(cartResponse['data']);

      emit(ProfileLoadedState(profileModel));
    });
  }
}

abstract class ProfileEvent {}

class ProfileLoadEvent extends ProfileEvent {}

abstract class ProfileState {}

class ProfileInitialState extends ProfileState {}

class ProfileLoadingState extends ProfileState {}

class ProfileLoadedState extends ProfileState {
  ProfileModel profileModel;

  ProfileLoadedState(this.profileModel);
}
