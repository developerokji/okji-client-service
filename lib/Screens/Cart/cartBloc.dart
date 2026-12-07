import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:okji/Constant/api.dart';
import 'package:okji/Model/CartAddressModel.dart';
import 'package:okji/Model/CartItemModel.dart';
import 'package:okji/Model/CartModel.dart';
import 'package:okji/Model/CartSummaryModel.dart';
import 'package:okji/Model/DatesModel.dart';
import 'package:okji/Model/PaymentSessionModel.dart';
import 'package:okji/Model/SlotModel.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  CartBloc() : super(CartInitialState()) {
    CartApi cartApi = CartApi();
    BookingsApi bookingsApi = BookingsApi();

    on<CartLoadEvent>((event, emit) async {
      emit(CartLoadingState());

      var cartResponse = await cartApi.getCart();

      CartModel cartModel = cartResponse['data'] != null
          ? CartModel.fromJson(cartResponse['data'])
          : CartModel.object();

      List<CartItemModel> cartItemsModel =
          cartResponse['data'] != null && cartResponse['data']['items'] != null
              ? List<CartItemModel>.from(
                  cartResponse['data']['items'].map(
                    (model) => CartItemModel.fromJson(model),
                  ),
                )
              : [];

      CartSummaryModel cartSummaryModel =
          cartResponse['data'] != null && cartResponse['data']['summary'] != null
              ? CartSummaryModel.fromJson(cartResponse['data']['summary'])
              : CartSummaryModel.object();

      DefaultAddressModel defaultAddressModel = DefaultAddressModel.object();
      if (cartResponse['data'] != null &&
          cartResponse['data']['defaultAddress'] != null) {
        defaultAddressModel = DefaultAddressModel.fromJson(
          cartResponse['data']['defaultAddress'],
        );
      } else if (cartResponse['defaultAddress'] != null) {
        defaultAddressModel = DefaultAddressModel.fromJson(
          cartResponse['defaultAddress'],
        );
      }

      emit(
        CartLoadedState(
          cartModel,
          cartItemsModel,
          cartSummaryModel,
          defaultAddressModel,
        ),
      );
    });

    on<CartDeleteServiceEvent>((event, emit) async {
      emit(CartLoadingState());

      var response = await cartApi.removeService(event.serviceId);

      if (response['success'] == true) {
        emit(CartDeleteServiceSuccessState());
      } else {
        emit(CartDeleteServiceErrorState());
      }
    });

    on<CartDeleteCartEvent>((event, emit) async {
      emit(CartLoadingState());
      var response = await cartApi.deleteCart();

      if (response['success'] == true) {
        emit(CartDeleteSuccessState());
      } else {
        emit(CartDeleteErrorState());
      }
    });

    on<CartUpdateEvent>((event, emit) async {
      emit(CartLoadingState());
      var response = await cartApi.updateCart(
        cartId: event.cartId,
        quantity: event.quantity,
      );

      if (response['success'] == true) {
        emit(CartUpdateSuccessState());
      } else {
        emit(CartUpdateErrorState());
      }
    });

    // on<DatesEvent>((event, emit) async {
    //   emit(CartDatesLoadingState());
    //   var cartResponse = await cartApi.getDates();
    //
    //   List<DateModel> dateModel = List<DateModel>.from(
    //     cartResponse['data'].map((model) => DateModel.fromJson(model)),
    //   );
    //
    //   emit(CartDatesLoadedState(dateModel));
    // });
    //
    // on<SlotsEvent>((event, emit) async {
    //   emit(CartSlotsLoadingState());
    //
    //   var slotsResponse = await cartApi.getAvailableSlots(
    //     cartId: event.cartId,
    //     workDate: event.workDate,
    //   );
    //
    //   List<AvailableSlotModel> dateModel = List<AvailableSlotModel>.from(
    //     slotsResponse['data'].map(
    //       (model) => AvailableSlotModel.fromJson(model),
    //     ),
    //   );
    //
    //   emit(CartSlotsLoadedState(dateModel));
    // });
    //
    // on<CreateBookingEvent>((event, emit) async {
    //   emit(CreateBookingLoadingState());
    //
    //   var response = await cartApi.createBooking(
    //     event.cartId,
    //     event.workDate,
    //     event.workTime,
    //   );
    //
    //   if (response['success'] == true) {
    //     emit(CreateBookingSuccessState());
    //   }
    // });

    on<DatesEvent>((event, emit) async {
      emit(CartDatesLoadingState());

      var cartResponse = await cartApi.getDates();

      if (cartResponse['success'] == true) {
        List<DateModel> dateModel = List<DateModel>.from(
          cartResponse['data'].map((model) => DateModel.fromJson(model)),
        );

        emit(CartDatesLoadedState(dateModel));
      } else {
        String errorMessage =
            cartResponse['message']?.toString() ??
            cartResponse['error']?[0]?['message']?.toString() ??
            "Unable to load dates";

        emit(CartDatesErrorState(errorMessage));
      }
    });

    on<SlotsEvent>((event, emit) async {
      emit(CartSlotsLoadingState());

      var slotsResponse = await cartApi.getAvailableSlots(
        workDate: event.workDate,
        cartId: event.cartId,
      );

      if (slotsResponse['success'] == true) {
        List<AvailableSlotModel> slotModel = List<AvailableSlotModel>.from(
          slotsResponse['data'].map(
            (model) => AvailableSlotModel.fromJson(model),
          ),
        );

        emit(CartSlotsLoadedState(slotModel));
      } else {
        String errorMessage =
            slotsResponse['message']?.toString() ??
            slotsResponse['error']?[0]?['message']?.toString() ??
            "Unable to load slots";

        emit(CartSlotsErrorState(errorMessage));
      }
    });

    on<CreateBookingEvent>((event, emit) async {
      emit(CreateBookingLoadingState());

      var response = await cartApi.createBooking(
        event.cartId,
        event.workDate,
        event.workTime,
      );

      if (response['success'] == true && response['data'] != null) {
        final int bookingId = response['data']['id'] ?? 0;

        var paymentResponse = await bookingsApi.bookingsPayment(bookingId);
        if (paymentResponse['success'] == true &&
            paymentResponse['data'] != null) {
          PaymentSessionModel paymentSession = PaymentSessionModel.fromJson(
            paymentResponse['data'],
          );
          emit(CreateBookingPaymentSessionState(bookingId, paymentSession));
        } else {
          String payErr =
              paymentResponse['message']?.toString() ??
              "Order placed, but could not start payment. Please retry payment.";
          emit(CartPaymentFailedState(bookingId, payErr));
        }
      } else {
        String errorMessage =
            response['message']?.toString() ??
            response['error']?[0]?['message']?.toString() ??
            "Booking failed. Please try again.";

        emit(CreateBookingErrorState(errorMessage));
      }
    });

    on<CartRetryPaymentEvent>((event, emit) async {
      emit(CartVerifyPaymentLoadingState());
      var paymentResponse = await bookingsApi.bookingsPayment(event.bookingId);
      if (paymentResponse['success'] == true &&
          paymentResponse['data'] != null) {
        PaymentSessionModel paymentSession = PaymentSessionModel.fromJson(
          paymentResponse['data'],
        );
        emit(CreateBookingPaymentSessionState(event.bookingId, paymentSession));
      } else {
        String payErr =
            paymentResponse['message']?.toString() ??
            "Could not initiate payment retry. Please try again.";
        emit(CartPaymentFailedState(event.bookingId, payErr));
      }
    });

    on<CartVerifyPaymentEvent>((event, emit) async {
      emit(CartVerifyPaymentLoadingState());

      var verifyResponse = await bookingsApi.verifyPayment(event.orderId);
      final bool isVerified =
          verifyResponse['success'] == true &&
          verifyResponse['data'] != null &&
          verifyResponse['data']['verified'] == true;

      if (isVerified) {
        emit(CreateBookingSuccessState(event.bookingId));
      } else {
        String reason =
            verifyResponse['data']?['reason']?.toString() ??
            verifyResponse['message']?.toString() ??
            "Payment was not completed. Please retry payment to confirm your booking.";
        emit(CartPaymentFailedState(event.bookingId, reason));
      }
    });
  }
}

// Event
abstract class CartEvent {}

class CartLoadEvent extends CartEvent {}

class CartDeleteServiceEvent extends CartEvent {
  int serviceId;

  CartDeleteServiceEvent(this.serviceId);
}

class CartDeleteCartEvent extends CartEvent {
  CartDeleteCartEvent();
}

class CartUpdateEvent extends CartEvent {
  int cartId;
  int quantity;

  CartUpdateEvent(this.cartId, this.quantity);
}

class DatesEvent extends CartEvent {}

class SlotsEvent extends CartEvent {
  int cartId;
  String workDate;

  SlotsEvent(this.cartId, this.workDate);
}

class CreateBookingEvent extends CartEvent {
  int cartId;
  String workDate;
  String workTime;

  CreateBookingEvent(this.cartId, this.workDate, this.workTime);
}

class CartRetryPaymentEvent extends CartEvent {
  final int bookingId;
  CartRetryPaymentEvent(this.bookingId);
}

class CartVerifyPaymentEvent extends CartEvent {
  final int bookingId;
  final String orderId;
  CartVerifyPaymentEvent(this.bookingId, this.orderId);
}

// States
abstract class CartState {}

class CartInitialState extends CartState {}

class CartLoadingState extends CartState {}

class CartDatesLoadingState extends CartState {}

class CartSlotsLoadingState extends CartState {}

class CartLoadedState extends CartState {
  CartModel cartModel;
  List<CartItemModel> cartItemsModel;
  CartSummaryModel cartSummaryModel;
  DefaultAddressModel defaultAddressModel;

  CartLoadedState(
    this.cartModel,
    this.cartItemsModel,
    this.cartSummaryModel,
    this.defaultAddressModel,
  );
}

class CartDatesLoadedState extends CartState {
  List<DateModel> dateModel;

  CartDatesLoadedState(this.dateModel);
}

class CartSlotsLoadedState extends CartState {
  List<AvailableSlotModel> slotModel;

  CartSlotsLoadedState(this.slotModel);
}

class CartDeleteServiceSuccessState extends CartState {}

class CartDeleteServiceErrorState extends CartState {}

class CartDeleteSuccessState extends CartState {}

class CartDeleteErrorState extends CartState {}

class CartUpdateSuccessState extends CartState {}

class CartUpdateErrorState extends CartState {}

class CreateBookingLoadingState extends CartState {}

class CreateBookingPaymentSessionState extends CartState {
  final int bookingId;
  final PaymentSessionModel paymentSession;

  CreateBookingPaymentSessionState(this.bookingId, this.paymentSession);
}

class CartVerifyPaymentLoadingState extends CartState {}

class CreateBookingSuccessState extends CartState {
  final int bookingId;
  CreateBookingSuccessState([this.bookingId = 0]);
}

class CartPaymentFailedState extends CartState {
  final int bookingId;
  final String reason;

  CartPaymentFailedState(this.bookingId, this.reason);
}

class CartDatesErrorState extends CartState {
  String error;

  CartDatesErrorState(this.error);
}

class CartSlotsErrorState extends CartState {
  String error;

  CartSlotsErrorState(this.error);
}

class CreateBookingErrorState extends CartState {
  String error;

  CreateBookingErrorState(this.error);
}
