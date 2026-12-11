import 'package:dio/dio.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/storage/token_storage.dart';

class AuthRepository {
  AuthRepository({
    required DioClient dioClient,
    required TokenStorage tokenStorage,
  })  : _dio = dioClient.api,
        _tokenStorage = tokenStorage;

  final Dio _dio;
  final TokenStorage _tokenStorage;

  Future<void> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.login,
        data: {'email': email, 'password': password},
      );
      final body = response.data;
      final token = body is Map ? body['data'] : null;
      if (token is! String || token.isEmpty) {
        throw const ApiException('Login failed. Please try again.');
      }
      await _tokenStorage.saveToken(token);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<String> register({
    required String name,
    required String email,
    required String password,
    required String confirmPassword,
    required String phone,
    required int avaterId,
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.register,
        data: {
          'name': name,
          'email': email,
          'password': password,
          'confirmPassword': confirmPassword,
          'phone': phone,
          'avaterId': avaterId,
        },
      );
      return _messageOf(response.data, 'Account created successfully.');
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<String> resetPassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    try {
      final response = await _dio.patch(
        ApiConstants.resetPassword,
        data: {'oldPassword': oldPassword, 'newPassword': newPassword},
      );
      return _messageOf(response.data, 'Password updated successfully.');
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<bool> isLoggedIn() => _tokenStorage.hasToken();

  Future<void> logout() => _tokenStorage.deleteToken();

  String _messageOf(dynamic body, String fallback) {
    if (body is Map && body['message'] is String) {
      return body['message'] as String;
    }
    return fallback;
  }
}