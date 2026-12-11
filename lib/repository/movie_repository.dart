import 'package:dio/dio.dart';

import '../core/network/api_exception.dart';
import '../core/network/dio_client.dart';
import '../core/constants/api_constants.dart';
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