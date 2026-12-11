import 'package:dio/dio.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  factory ApiException.fromDio(DioException e) {

// ignore: avoid_print
print('API ERROR: ${e.response?.statusCode} ${e.response?.data}');

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const ApiException('Connection timed out. Please try again.');
      case DioExceptionType.connectionError:
        return const ApiException('No internet connection.');
      default:
        break;
    }

    final data = e.response?.data;
    String? message;
    if (data is Map) {
      final value = data['message'];
      if (value is String) {
        message = value;
      } else if (value is List) {
        message = value.join('\n');
      }
    }
    return ApiException(
      message ?? 'Something went wrong. Please try again.',
      statusCode: e.response?.statusCode,
    );
  }

  @override
  String toString() => message;
}