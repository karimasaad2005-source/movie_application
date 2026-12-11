import 'package:dio/dio.dart';
import '../constants/api_constants.dart';
import '../storage/token_storage.dart';
import 'mock_api_interceptor.dart';

class DioClient {
  DioClient({
    required TokenStorage tokenStorage,
    void Function()? onUnauthorized,
  })  : api = _createDio(ApiConstants.baseUrl),
        yts = _createDio(ApiConstants.ytsBaseUrl) {
    api.interceptors.add(_AuthInterceptor(tokenStorage, onUnauthorized));
    if (ApiConstants.useMockApi) {
      api.interceptors.add(MockApiInterceptor());
    }
  }

  final Dio api;
  final Dio yts;

  static Dio _createDio(String baseUrl) => Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 20),
      headers: {'Content-Type': 'application/json'},
    ),
  );
}

class _AuthInterceptor extends Interceptor {
  _AuthInterceptor(this._tokenStorage, this._onUnauthorized);

  final TokenStorage _tokenStorage;
  final void Function()? _onUnauthorized;

  @override
  Future<void> onRequest(
      RequestOptions options,
      RequestInterceptorHandler handler,
      ) async {
    final token = await _tokenStorage.getToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
      DioException err,
      ErrorInterceptorHandler handler,
      ) async {
    final hadToken = err.requestOptions.headers.containsKey('Authorization');
    if (err.response?.statusCode == 401 && hadToken) {
      await _tokenStorage.deleteToken();
      _onUnauthorized?.call();
    }
    handler.next(err);
  }
}