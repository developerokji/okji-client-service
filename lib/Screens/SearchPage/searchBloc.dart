import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:okji/Constant/api.dart';

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  HomeApi searchApi = HomeApi();

  SearchBloc() : super(SearchInitialState()) {
    on<SearchLoadEvent>((event, emit) async {
      emit(SearchLoadingState());

      final response = await searchApi.getSearchServices(event.serviceName);

      if (response['success'] == true) {
        emit(SearchLoadedState(response['data']['items']));
      } else {
        emit(SearchErrorState(response['message'] ?? 'Something went wrong'));
      }
    });
  }
}

// EVENTS
abstract class SearchEvent {}

class SearchLoadEvent extends SearchEvent {
  final String serviceName;

  SearchLoadEvent(this.serviceName);
}

// STATES
abstract class SearchState {}

class SearchInitialState extends SearchState {}

class SearchLoadingState extends SearchState {}

class SearchLoadedState extends SearchState {
  final List services;

  SearchLoadedState(this.services);
}

class SearchErrorState extends SearchState {
  final String message;

  SearchErrorState(this.message);
}
