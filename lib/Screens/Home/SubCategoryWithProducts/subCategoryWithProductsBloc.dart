import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:okji/Constant/api.dart';
import 'package:okji/Model/ServiceModel.dart';
import 'package:okji/Model/SubCategoryModel.dart';

class SubCategoryWithProductsBloc
    extends Bloc<SubCategoryWithProductsEvent, SubCategoryWithProductsState> {
  SubCategoryWithProductsBloc() : super(SubCategoryWithProductsInitialState()) {
    HomeApi homeApi = HomeApi();

    on<SubCategoryWithProductsLoadEvent>((event, emit) async {
      emit(SubCategoryWithProductsLoadingState());

      var subCategoryResponse = await homeApi.getSubCategoryById(
        event.categoryId,
      );

      List<SubCategoryModel> subCategoryModel = List<SubCategoryModel>.from(
        subCategoryResponse['data'].map(
          (model) => SubCategoryModel.fromJson(model),
        ),
      );

      emit(SubCategoryLoadedState(subCategoryModel));
    });

    on<SubCategoryWithProductsServiceLoadEvent>((event, emit) async {
      emit(SubCategoryWithProductsLoadingState());

      var serviceResponse = await homeApi.getServiceById(event.subCategoryId);

      List<ServiceModel> serviceModel = List<ServiceModel>.from(
        serviceResponse['data'].map((model) => ServiceModel.fromJson(model)),
      );

      emit(ServicesLoadedState(serviceModel));
    });
  }
}

abstract class SubCategoryWithProductsEvent {}

class SubCategoryWithProductsLoadEvent extends SubCategoryWithProductsEvent {
  int categoryId;

  SubCategoryWithProductsLoadEvent(this.categoryId);
}

class SubCategoryWithProductsServiceLoadEvent
    extends SubCategoryWithProductsEvent {
  int subCategoryId;

  SubCategoryWithProductsServiceLoadEvent(this.subCategoryId);
}

abstract class SubCategoryWithProductsState {}

class SubCategoryWithProductsInitialState
    extends SubCategoryWithProductsState {}

class SubCategoryWithProductsLoadingState
    extends SubCategoryWithProductsState {}

class SubCategoryLoadedState extends SubCategoryWithProductsState {
  List<SubCategoryModel> subCategoryModel;

  SubCategoryLoadedState(this.subCategoryModel);
}

class ServicesLoadedState extends SubCategoryWithProductsState {
  List<ServiceModel> serviceModel;

  ServicesLoadedState(this.serviceModel);
}

class SubCategoryWithProductsErrorState extends SubCategoryWithProductsState {}
