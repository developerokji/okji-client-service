import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:okji/Constant/api.dart';
import 'package:okji/Model/BookingModel.dart';

class BookingBloc extends Bloc<BookingEvent, BookingState> {
  List<BookingModel> bookings = [];

  BookingBloc() : super(BookingInitialState()) {
    BookingsApi bookingsApi = BookingsApi();

    on<BookingLoadEvent>((event, emit) async {
      emit(BookingLoadingState());

      var bookingsResponse = await bookingsApi.getBookings();

      if (bookingsResponse['success'] == true) {
        var data = bookingsResponse['data'];
        var items = data != null && data['items'] != null ? data['items'] : [];

        List<BookingModel> allBookings = List<BookingModel>.from(
          items.map((model) => BookingModel.fromJson(model)),
        );

        // Deduplicate by id (backend returns duplicates per location)
        // final seen = <int>{};
        // bookings = allBookings.where((b) => seen.add(b.id)).toList();

        emit(BookingLoadedState(allBookings));
      } else {
        emit(BookingErrorState());
      }
    });
  }
}

abstract class BookingEvent {}

class BookingLoadEvent extends BookingEvent {}

abstract class BookingState {}

class BookingInitialState extends BookingState {}

class BookingLoadingState extends BookingState {}

class BookingErrorState extends BookingState {}

class BookingLoadedState extends BookingState {
  List<BookingModel> bookingsModel;

  BookingLoadedState(this.bookingsModel);
}
