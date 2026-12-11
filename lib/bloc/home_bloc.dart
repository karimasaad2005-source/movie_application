import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/network/api_exception.dart';
import '../model/movie_model.dart';
import '../repository/movie_repository.dart';

sealed class HomeEvent {}

class HomeStarted extends HomeEvent {}

sealed class HomeState {}

class HomeLoading extends HomeState {}

class HomeLoaded extends HomeState {
  HomeLoaded({required this.nowPlaying, required this.watchNow});
  final List<Movie> nowPlaying;
  final List<Movie> watchNow;
}

class HomeFailure extends HomeState {
  HomeFailure(this.message);
  final String message;
}

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc(this._repository) : super(HomeLoading()) {
    on<HomeStarted>(_onStarted);
  }

  final MovieRepository _repository;

  Future<void> _onStarted(HomeStarted event, Emitter<HomeState> emit) async {
    emit(HomeLoading());
    try {
      final movies = await _repository.fetchHomeMovies();
      emit(HomeLoaded(
        nowPlaying: movies.take(5).toList(),
        watchNow: movies.take(10).toList(),
      ));
    } on ApiException catch (e) {
      emit(HomeFailure(e.message));
    } catch (_) {
      emit(HomeFailure('Something went wrong'));
    }
  }
}