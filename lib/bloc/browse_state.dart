
import 'package:equatable/equatable.dart';
import '../model/movie_model.dart';



abstract class BrowseState extends Equatable {
  const BrowseState();
  @override
  List<Object?> get props => [];
}

class BrowseLoading extends BrowseState {}

class BrowseLoaded extends BrowseState {
  final List<Movie> movies;
  final List<String> genres; // ordered list of genres
  final Map<String, List<Movie>> moviesByGenre;

  const BrowseLoaded({
    required this.movies,
    required this.genres,
    required this.moviesByGenre,
  });

  @override
  List<Object?> get props => [movies, genres, moviesByGenre];
}

class BrowseError extends BrowseState {
  final String message;
  const BrowseError(this.message);
  @override
  List<Object?> get props => [message];
}