import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:okji/Constant/api.dart';
import 'package:okji/Model/BookingDetailsModel.dart';
import 'package:okji/Model/PaymentSessionModel.dart';

class BookingDetailsBloc
    extends Bloc<BookingDetailsEvent, BookingDetailsState> {
  BookingDetailsBloc() : super(BookingDetailsInitialState()) {
    BookingsApi bookingsApi = BookingsApi();

    on<BookingDetailsLoadEvent>((event, emit) async {
      emit(BookingDetailsLoadingState());

      var detailsResponse = await bookingsApi.getBookingsDetails(event.id);

      BookingDetailsModel bookingDetails = BookingDetailsModel.fromJson(
        detailsResponse['data'],
      );

      emit(BookingDetailsLoadedState(bookingDetails));
    });

    on<BookingDetailsCancelEvent>((event, emit) async {
      emit(BookingDetailsLoadingState());

      var detailsResponse = await bookingsApi.cancelBookingsDetails(
        event.id,
        event.cancelStatus,
      );

      BookingDetailsModel bookingDetails = BookingDetailsModel.fromJson(
        detailsResponse['data'],
      );

      emit(BookingDetailsLoadedState(bookingDetails));
    });

    on<PaymentEvent>((event, emit) async {
      emit(BookingDetailsLoadingState());

      var paymentResponse = await bookingsApi.bookingsPayment(event.bookingId);

      PaymentSessionModel paymentSessionModel = PaymentSessionModel.fromJson(
        paymentResponse['data'],
      );

      emit(
        PaymentSessionLoadedState(paymentSessionModel),
      ); // ✅ fixed: correct state type
    });

    on<VerifyPaymentEvent>((event, emit) async {
      emit(VerifyPaymentLoadingState());

      var verifyResponse = await bookingsApi.verifyPayment(event.orderId);

      if (verifyResponse['success'] == true) {
        emit(PaymentVerifiedState());
      } else {
        emit(PaymentVerifyErrorState());
      }
    });
  }
}

abstract class BookingDetailsEvent {}

class BookingDetailsLoadEvent extends BookingDetailsEvent {
  int id;

  BookingDetailsLoadEvent(this.id);
}

class BookingDetailsCancelEvent extends BookingDetailsEvent {
  int id;
  String cancelStatus;

  BookingDetailsCancelEvent(this.id, this.cancelStatus);
}

class PaymentEvent extends BookingDetailsEvent {
  int bookingId;

  PaymentEvent(this.bookingId);
}

class VerifyPaymentEvent extends BookingDetailsEvent {
  final String orderId;

  VerifyPaymentEvent(this.orderId);
}

abstract class BookingDetailsState {}

class BookingDetailsInitialState extends BookingDetailsState {}

class BookingDetailsLoadingState extends BookingDetailsState {}

class BookingDetailsLoadedState extends BookingDetailsState {
  BookingDetailsModel bookingDetails;

  BookingDetailsLoadedState(this.bookingDetails);
}

class PaymentSessionLoadedState extends BookingDetailsState {
  final PaymentSessionModel paymentSession;

  PaymentSessionLoadedState(this.paymentSession);
}

class VerifyPaymentLoadingState extends BookingDetailsState {}

class PaymentVerifiedState extends BookingDetailsState {}

class PaymentVerifyErrorState extends BookingDetailsState {}
