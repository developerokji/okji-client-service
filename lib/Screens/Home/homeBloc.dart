import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:okjihomeservice/Constant/api.dart';
import 'package:okjihomeservice/Model/SliderModel.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc() : super(HomeInitialState()) {
    HomeApi homeApi = HomeApi();

    on<HomeLoadEvent>((event, emit) async {
      emit(HomeLoadingState());

      var sliderResponse = await homeApi.getBanners();
      List<SliderModel> homeSlider = List<SliderModel>.from(
        sliderResponse['data']['items'].map(
          (model) => SliderModel.fromJson(model),
        ),
      );

      emit(HomeLoadedState(homeSlider));
    });
  }
}

abstract class HomeEvent {}

class HomeLoadEvent extends HomeEvent {}

abstract class HomeState {}

class HomeInitialState extends HomeState {}

class HomeLoadingState extends HomeState {}

class HomeLoadedState extends HomeState {
  List<SliderModel> homeSlider;

  HomeLoadedState(this.homeSlider);
}
