import 'package:dio/dio.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/dio_client.dart';
import 'user_profile.dart';

class ProfileRepository {
  ProfileRepository({required DioClient dioClient}) : _dio = dioClient.api;

  final Dio _dio;

  Future<UserProfile> getProfile() async {
    try {
      final response = await _dio.get(ApiConstants.profile);
      final body = response.data;
      final data = body is Map ? body['data'] : null;
      if (data is! Map) {
        throw const ApiException('Could not load your profile.');
      }
      return UserProfile.fromJson(Map<String, dynamic>.from(data));
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<String> updateProfile({
    required String name,
    required String phone,
    required int avaterId,
  }) async {
    try {
      final response = await _dio.patch(
        ApiConstants.profile,
        data: {'name': name, 'phone': phone, 'avaterId': avaterId},
      );
      final body = response.data;
      if (body is Map && body['message'] is String) {
        return body['message'] as String;
      }
      return 'Profile updated successfully.';
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}