import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/network/api_exception.dart';
import '../model/movie_details_model.dart';
import '../model/movie_model.dart';
import '../repository/movie_repository.dart';

sealed class DetailsEvent {}

class DetailsStarted extends DetailsEvent {
  DetailsStarted(this.movieId);
  final int movieId;
}

sealed class DetailsState {}

class DetailsLoading extends DetailsState {}

class DetailsLoaded extends DetailsState {
  DetailsLoaded({required this.details, required this.similar});
  final MovieDetails details;
  final List<Movie> similar;
}

class DetailsFailure extends DetailsState {
  DetailsFailure(this.message);
  final String message;
}

class DetailsBloc extends Bloc<DetailsEvent, DetailsState> {
  DetailsBloc(this._repository) : super(DetailsLoading()) {
    on<DetailsStarted>(_onStarted);
  }

  final MovieRepository _repository;

  Future<void> _onStarted(
      DetailsStarted event,
      Emitter<DetailsState> emit,
      ) async {
    emit(DetailsLoading());
    try {
      final details = await _repository.fetchMovieDetails(event.movieId);

      // Suggestions are optional: if they fail, the page still opens.
      List<Movie> similar = [];
      try {
        similar = await _repository.fetchSuggestions(event.movieId);
      } catch (_) {}

      emit(DetailsLoaded(details: details, similar: similar));
    } on ApiException catch (e) {
      emit(DetailsFailure(e.message));
    } catch (_) {
      emit(DetailsFailure('Something went wrong'));
    }
  }
}