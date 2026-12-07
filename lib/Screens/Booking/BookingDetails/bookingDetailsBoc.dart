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
      if (paymentResponse['success'] == true &&
          paymentResponse['data'] != null) {
        PaymentSessionModel paymentSessionModel = PaymentSessionModel.fromJson(
          paymentResponse['data'],
        );

        emit(PaymentSessionLoadedState(paymentSessionModel));
      } else {
        emit(
          PaymentVerifyErrorState(
            paymentResponse['message']?.toString() ??
                'Unable to start payment. Please try again.',
          ),
        );
      }
    });

    on<VerifyPaymentEvent>((event, emit) async {
      emit(VerifyPaymentLoadingState());

      var verifyResponse = await bookingsApi.verifyPayment(event.orderId);
      final bool isVerified =
          verifyResponse['success'] == true &&
          verifyResponse['data'] != null &&
          verifyResponse['data']['verified'] == true;

      if (isVerified) {
        emit(PaymentVerifiedState());
      } else {
        String reason =
            verifyResponse['data']?['reason']?.toString() ??
            verifyResponse['message']?.toString() ??
            'Payment was not completed. Please retry payment.';
        emit(PaymentVerifyErrorState(reason));
      }
    });

    on<RefundBookingPaymentEvent>((event, emit) async {
      emit(BookingDetailsLoadingState());

      var refundResponse = await bookingsApi.refundPayment(
        event.id,
        event.reason,
      );

      var detailsResponse = await bookingsApi.getBookingsDetails(event.id);
      if (detailsResponse['data'] != null) {
        BookingDetailsModel bookingDetails = BookingDetailsModel.fromJson(
          detailsResponse['data'],
        );
        emit(BookingDetailsLoadedState(bookingDetails));
      }

      if (refundResponse['success'] == true) {
        emit(BookingRefundSuccessState());
      } else {
        emit(
          PaymentVerifyErrorState(
            refundResponse['message']?.toString() ??
                'Failed to process refund. Please try again.',
          ),
        );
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

class RefundBookingPaymentEvent extends BookingDetailsEvent {
  final int id;
  final String reason;

  RefundBookingPaymentEvent(this.id, this.reason);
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

class BookingRefundSuccessState extends BookingDetailsState {}

class PaymentVerifyErrorState extends BookingDetailsState {
  final String message;

  PaymentVerifyErrorState([
    this.message = 'Payment was not completed. Please try again.',
  ]);
}
