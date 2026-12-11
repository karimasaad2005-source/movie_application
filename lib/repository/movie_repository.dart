import 'package:dio/dio.dart';

import '../core/constants/api_constants.dart';
import '../core/network/api_exception.dart';
import '../core/network/dio_client.dart';
import '../model/movie_details_model.dart';
import '../model/movie_model.dart';

class MovieRepository {
  MovieRepository({required DioClient dioClient}) : _dio = dioClient.yts;

  final Dio _dio;

  Future<List<Movie>> fetchMovies({
    int page = 1,
    String? genre,
    int limit = 20,
  }) async {
    final params = <String, dynamic>{
      'page': page,
      'limit': limit,
    };
    if (genre != null && genre != 'All' && genre.isNotEmpty) {
      params['genre'] = genre;
    }

    try {
      final response = await _dio.get(
        ApiConstants.listMovies,
        queryParameters: params,
      );
      final moviesJson = response.data['data']?['movies'] as List<dynamic>?;
      if (moviesJson == null) return [];
      return moviesJson
          .map((m) => Movie.fromJson(m as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// Movies for the Home screen (uses the same request as Browse).
  Future<List<Movie>> fetchHomeMovies({int limit = 20}) {
    return fetchMovies(limit: limit);
  }

  /// Search by movie title / actor / director.
  Future<List<Movie>> searchMovies(String query, {int limit = 30}) async {
    try {
      final response = await _dio.get(
        ApiConstants.listMovies,
        queryParameters: {'query_term': query, 'limit': limit},
      );
      final moviesJson = response.data['data']?['movies'] as List<dynamic>?;
      if (moviesJson == null) return [];
      return moviesJson
          .map((m) => Movie.fromJson(m as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<MovieDetails> fetchMovieDetails(int movieId) async {
    try {
      final response = await _dio.get(
        'movie_details.json',
        queryParameters: {'movie_id': movieId, 'with_cast': true},
      );
      final movie = response.data['data']?['movie'];
      if (movie == null) throw Exception('Movie not found');
      return MovieDetails.fromJson(movie as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<Movie>> fetchSuggestions(int movieId) async {
    try {
      final response = await _dio.get(
        'movie_suggestions.json',
        queryParameters: {'movie_id': movieId},
      );
      final moviesJson = response.data['data']?['movies'] as List<dynamic>?;
      if (moviesJson == null) return [];
      return moviesJson
          .map((m) => Movie.fromJson(m as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<String>> fetchGenresSample() async {
    final movies = await fetchMovies(page: 1, limit: 50);
    final genres = <String>{};
    for (final movie in movies) {
      genres.addAll(movie.genres);
    }
    final sorted = genres.toList()..sort();
    return ['All', ...sorted];
  }
}