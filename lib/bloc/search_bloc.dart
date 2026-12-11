import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/network/api_exception.dart';
import '../model/movie_model.dart';
import '../repository/movie_repository.dart';

sealed class SearchEvent {}

class SearchQueryChanged extends SearchEvent {
  SearchQueryChanged(this.query);
  final String query;
}

sealed class SearchState {}

class SearchInitial extends SearchState {}

class SearchLoading extends SearchState {}

class SearchLoaded extends SearchState {
  SearchLoaded(this.movies);
  final List<Movie> movies;
}

class SearchFailure extends SearchState {
  SearchFailure(this.message);
  final String message;
}

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  SearchBloc(this._repository) : super(SearchInitial()) {
    on<SearchQueryChanged>(_onQueryChanged);
  }

  final MovieRepository _repository;
  String _latestQuery = '';

  Future<void> _onQueryChanged(
      SearchQueryChanged event,
      Emitter<SearchState> emit,
      ) async {
    final query = event.query.trim();
    _latestQuery = query;

    if (query.isEmpty) {
      emit(SearchInitial());
      return;
    }

    emit(SearchLoading());
    try {
      final movies = await _repository.searchMovies(query);
      // Ignore the answer if the user already typed something newer.
      if (query != _latestQuery) return;
      emit(SearchLoaded(movies));
    } on ApiException catch (e) {
      if (query != _latestQuery) return;
      emit(SearchFailure(e.message));
    } catch (_) {
      if (query != _latestQuery) return;
      emit(SearchFailure('Something went wrong'));
    }
  }
}