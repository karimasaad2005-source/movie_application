import 'package:flutter_bloc/flutter_bloc.dart';
import '../model/movie_model.dart';
import '../repository/movie_repository.dart';
import 'browse_event.dart';
import 'browse_state.dart';

class BrowseBloc extends Bloc<BrowseEvent, BrowseState> {
  final MovieRepository movieRepository;

  BrowseBloc({required this.movieRepository}) : super(BrowseLoading()) {
    on<FetchBrowse>(_onFetchBrowse);
  }

  Future<void> _onFetchBrowse(FetchBrowse event, Emitter<BrowseState> emit) async {
    emit(BrowseLoading());
    try {

      final movies = await movieRepository.fetchMovies(limit: 100);

      final Set<String> genreSet = {};
      for (final m in movies) {
        for (final g in m.genres) {
          genreSet.add(g);
        }
      }
      final genres = genreSet.toList()..sort();

      final Map<String, List<Movie>> moviesByGenre = {};
      for (final genre in genres) {
        moviesByGenre[genre] = movies.where((m) => m.genres.contains(genre)).toList();
      }

      emit(BrowseLoaded(movies: movies, genres: genres, moviesByGenre: moviesByGenre));
    } catch (e) {
      emit(BrowseError(e.toString()));
    }
  }
}