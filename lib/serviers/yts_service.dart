import 'dart:convert';
import 'package:http/http.dart' as http;
import '../model/movie_model.dart';
import 'api_endpoints.dart';


class YtsService {
  // Fetch list of movies
  static Future<List<Movie>> fetchMovies({
    int limit = 20,
    int page = 1,
    String quality = 'All',
    int minimumRating = 0,
    String queryTerm = '',
    String genre = 'All',
    String sortBy = 'date_added',
    String orderBy = 'desc',
    bool withRtRatings = false,
  }) async {
    final uri = Uri.parse(ApiEndPoints.ytsListMovies).replace(queryParameters: {
      'limit': limit.toString(),
      'page': page.toString(),
      'quality': quality,
      'minimum_rating': minimumRating.toString(),
      'query_term': queryTerm,
      'genre': genre,
      'sort_by': sortBy,
      'order_by': orderBy,
      'with_rt_ratings': withRtRatings.toString(),
    });

    try {
      final response = await http.get(uri);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>?;
        final moviesList = (data?['data']?['movies'] as List?)
            ?.whereType<Map<String, dynamic>>()
            .map((e) => Movie.fromJson(e))
            .toList() ??
            [];
        return moviesList;
      } else {
        return [];
      }
    } catch (e) {
      print('Error fetching movies: $e');
      return [];
    }
  }

  // Fetch movie details
  static Future<Movie?> fetchMovieDetails(int movieId, {bool withImages = false, bool withCast = false}) async {
    final uri = Uri.parse(ApiEndPoints.ytsMovieDetails).replace(queryParameters: {
      'movie_id': movieId.toString(),
      'with_images': withImages.toString(),
      'with_cast': withCast.toString(),
    });

    try {
      final response = await http.get(uri);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>?;
        final movieJson = (data?['data']?['movie'] as Map<String, dynamic>?);
        if (movieJson != null) {
          return Movie.fromJson(movieJson);
        }
      }
    } catch (e) {
      print('Error fetching movie details: $e');
    }
    return null;
  }

  // Fetch movie suggestions
  static Future<List<Movie>> fetchMovieSuggestions(int movieId) async {
    final uri = Uri.parse(ApiEndPoints.ytsMovieSuggestions).replace(queryParameters: {
      'movie_id': movieId.toString(),
    });

    try {
      final response = await http.get(uri);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>?;
        final suggestions = (data?['data']?['movies'] as List?)
            ?.whereType<Map<String, dynamic>>()
            .map((e) => Movie.fromJson(e))
            .toList() ??
            [];
        return suggestions;
      }
    } catch (e) {
      print('Error fetching movie suggestions: $e');
    }
    return [];
  }

  // Fetch movie parental guides
  static Future<List<Map<String, dynamic>>> fetchParentalGuides(int movieId) async {
    final uri = Uri.parse(ApiEndPoints.ytsMovieParentalGuides).replace(queryParameters: {
      'movie_id': movieId.toString(),
    });

    try {
      final response = await http.get(uri);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>?;
        final guides = (data?['data']?['parental_guide'] as List?)
            ?.whereType<Map<String, dynamic>>()
            .toList() ??
            [];
        return guides;
      }
    } catch (e) {
      print('Error fetching parental guides: $e');
    }
    return [];
  }
}