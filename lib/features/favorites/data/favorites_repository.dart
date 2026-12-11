import 'package:dio/dio.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/dio_client.dart';
import 'favorite_movie.dart';

class FavoritesRepository {
  FavoritesRepository({required DioClient dioClient}) : _dio = dioClient.api;

  final Dio _dio;

  Future<void> add(FavoriteMovie movie) async {
    try {
      await _dio.post(ApiConstants.addFavorite, data: movie.toJson());
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<FavoriteMovie>> getAll() async {
    try {
      final response = await _dio.get(ApiConstants.allFavorites);
      final body = response.data;
      final data = body is Map ? body['data'] : null;
      if (data is! List) return [];
      return data
          .map((m) => FavoriteMovie.fromJson(Map<String, dynamic>.from(m)))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<void> remove(String movieId) async {
    try {
      await _dio.delete(ApiConstants.removeFavorite(movieId));
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<bool> isFavorite(String movieId) async {
    try {
      final response = await _dio.get(ApiConstants.isFavorite(movieId));
      final body = response.data;
      return body is Map && body['data'] == true;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}