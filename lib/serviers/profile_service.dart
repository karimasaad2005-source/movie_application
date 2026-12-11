import 'package:dio/dio.dart';
import 'api_endpoints.dart';
import 'dio_helper.dart';

class ProfileService {
  static Future<Response> getUser() async {
    try {
      final response = await DioHelper.getData(url: ApiEndPoints.profile);
      return response;
    } catch (e) {
      throw Exception('Failed to fetch user: $e');
    }
  }


  static Future<Response> updateUser({
    String? name,
    String? phone,
    int? avatarId,
  }) async {
    try {
      final response = await DioHelper.updateData(
        url: ApiEndPoints.profile,
        data: {
          if (name != null) "name": name,
          if (phone != null) "phone": phone,
          if (avatarId != null) "avatarId": avatarId, //
        },
      );
      return response;
    } catch (e) {
      throw Exception('Failed to update user: $e');
    }
  }


  static Future<Response> deleteUser() async {
    try {
      final response = await DioHelper.deleteData(url: ApiEndPoints.profile);
      return response;
    } catch (e) {
      throw Exception('Failed to delete user: $e');
    }
  }

  static Future<Response> addFavorite({
    required String movieId,
    required String name,
    required double rating,
    required String imageUrl,
    required String year,
  }) async {
    try {
      final response = await DioHelper.postData(
        url: ApiEndPoints.addFavourite,
        data: {
          "movieId": movieId,
          "name": name,
          "rating": rating,
          "imageURL": imageUrl,
          "year": year,
        },
      );
      return response;
    } catch (e) {
      throw Exception('Failed to add favorite: $e');
    }
  }


  static Future<Response> removeFavorite({required String movieId}) async {
    try {
      final response =
      await DioHelper.deleteData(url: '${ApiEndPoints.deleteMovie}/$movieId');
      return response;
    } catch (e) {
      throw Exception('Failed to remove favorite: $e');
    }
  }


  static Future<Response> getFavorite({required String movieId}) async {
    try {
      final response = await DioHelper.getData(
        url: '${ApiEndPoints.movieIsFavourite}/$movieId',
      );
      return response;
    } catch (e) {
      throw Exception('Failed to get favorite status: $e');
    }
  }


  static Future<Response> getAllFavorite() async {
    try {
      final response = await DioHelper.getData(url: ApiEndPoints.getAllFavourites);
      return response;
    } catch (e) {
      throw Exception('Failed to get all favorites: $e');
    }
  }
}