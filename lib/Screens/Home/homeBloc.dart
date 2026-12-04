import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:okji/Constant/api.dart';
import 'package:okji/Model/CategoryModel.dart';
import 'package:okji/Model/ProfileModel.dart';
import 'package:okji/Model/SliderModel.dart';
import 'package:okji/Model/SubCategoryModel.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc() : super(HomeInitialState()) {
    HomeApi homeApi = HomeApi();
    ProfileApi profileApi = ProfileApi();

    on<HomeLoadEvent>((event, emit) async {
      emit(HomeLoadingState());

      var sliderResponse = await homeApi.getBanners();

      List<SliderModel> homeSlider = List<SliderModel>.from(
        sliderResponse['data']['items'].map(
          (model) => SliderModel.fromJson(model),
        ),
      );

      var serviceResponse = await homeApi.getServices();
      List<CategoryModel> serviceModel = List<CategoryModel>.from(
        serviceResponse['data']['items'].map(
          (model) => CategoryModel.fromJson(model),
        ),
      );

      var profileResponse = await profileApi.getProfile();
      ProfileModel profileModel = ProfileModel.fromJson(
        profileResponse['data'],
      );

      emit(HomeLoadedState(homeSlider, serviceModel, profileModel));
    });

    on<SubCategoryLoadEvent>((event, emit) async {
      var subCategoryResponse = await homeApi.getSubCategoryById(
        event.categoryId,
      );
      if (subCategoryResponse['success'] == true) {
        List<SubCategoryModel> subCategoryModel = List<SubCategoryModel>.from(
          subCategoryResponse['data'].map(
            (model) => SubCategoryModel.fromJson(model),
          ),
        );
        emit(SubSuccessState(subCategoryModel));
      } else {
        emit(SubErrorState());
      }
    });
  }
}

abstract class HomeEvent {}

class HomeLoadEvent extends HomeEvent {}

class SubCategoryLoadEvent extends HomeEvent {
  int categoryId;

  SubCategoryLoadEvent(this.categoryId);
}

abstract class HomeState {}

class HomeInitialState extends HomeState {}

class HomeLoadingState extends HomeState {}

class HomeLoadedState extends HomeState {
  List<SliderModel> homeSlider;
  List<CategoryModel> serviceModel;
  ProfileModel profileModel;

  HomeLoadedState(this.homeSlider, this.serviceModel, this.profileModel);
}

class SubSuccessState extends HomeState {
  List<SubCategoryModel> subCategoryModel;

  SubSuccessState(this.subCategoryModel);
}

class SubErrorState extends HomeState {}
