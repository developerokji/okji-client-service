import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:okji/Constant/api.dart';
import 'package:okji/Model/ServiceModel.dart';

class ServiceDetailsBloc
    extends Bloc<ServiceDetailsEvent, ServiceDetailsState> {
  ServiceDetailsBloc() : super(ServiceDetailsInitialState()) {
    HomeApi homeApi = HomeApi();
    CartApi cartApi = CartApi();

    on<ServiceDetailsLoadEvent>((event, emit) async {
      emit(ServiceDetailsLoadingState());

      var serviceDetailResponse = await homeApi.getServiceDetails(
        event.serviceId,
      );

      ServiceModel serviceModel = ServiceModel.fromJson(
        serviceDetailResponse['data'],
      );

      emit(ServiceDetailsLoadedState(serviceModel));
    });

    on<AddToCartEvent>((event, emit) async {
      emit(ServiceDetailsLoadingState());

      var addCartResponse = await cartApi.addToCart(
        event.serviceId,
        event.quantity,
      );

      if (addCartResponse['success'] == true) {
        emit(ServiceDetailsAddCartSuccessState());
      } else {
        emit(ServiceDetailsAddCartErrorState());
      }
    });
  }
}

abstract class ServiceDetailsEvent {}

class ServiceDetailsLoadEvent extends ServiceDetailsEvent {
  int serviceId;

  ServiceDetailsLoadEvent(this.serviceId);
}

class AddToCartEvent extends ServiceDetailsEvent {
  int serviceId;
  int quantity;

  AddToCartEvent(this.serviceId, this.quantity);
}

abstract class ServiceDetailsState {}

class ServiceDetailsInitialState extends ServiceDetailsState {}

class ServiceDetailsLoadingState extends ServiceDetailsState {}

class ServiceDetailsLoadedState extends ServiceDetailsState {
  ServiceModel serviceModel;

  ServiceDetailsLoadedState(this.serviceModel);
}

class ServiceDetailsAddCartSuccessState extends ServiceDetailsState {}

class ServiceDetailsAddCartErrorState extends ServiceDetailsState {}
