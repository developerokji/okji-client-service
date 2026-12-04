import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:okji/Constant/api.dart';
import 'package:okji/Model/CategoryModel.dart';

class CategoryWithSubcategoryBloc
    extends Bloc<CategoryWithSubcategoryEvent, CategoryWithSubcategoryState> {
  CategoryWithSubcategoryBloc() : super(CategoryWithSubcategoryInitialState()) {
    HomeApi homeApi = HomeApi();

    on<CategoryWithSubcategoryLoadEvent>((event, emit) async {
      emit(CategoryWithSubcategoryLoadingState());

      var serviceResponse = await homeApi.getServicesWithCategory();
      List<CategoryModel> serviceModel = List<CategoryModel>.from(
        serviceResponse['data'].map((model) => CategoryModel.fromJson(model)),
      );

      emit(CategoryWithSubcategoryLoadedState(serviceModel));
    });
  }
}

abstract class CategoryWithSubcategoryEvent {}

class CategoryWithSubcategoryLoadEvent extends CategoryWithSubcategoryEvent {}

abstract class CategoryWithSubcategoryState {}

class CategoryWithSubcategoryInitialState
    extends CategoryWithSubcategoryState {}

class CategoryWithSubcategoryLoadingState
    extends CategoryWithSubcategoryState {}

class CategoryWithSubcategoryLoadedState extends CategoryWithSubcategoryState {
  List<CategoryModel> serviceModel;

  CategoryWithSubcategoryLoadedState(this.serviceModel);
}
