import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Fake server used while the real API is down.
/// It answers the same endpoints as the Postman docs.
class MockApiInterceptor extends Interceptor {
  static const _usersKey = 'mock_users';
  static const _favsKey = 'mock_favorites';
  static const _tokenPrefix = 'mock-token:';
  static const _delay = Duration(seconds: 3);

  @override
  Future<void> onRequest(
      RequestOptions options,
      RequestInterceptorHandler handler,
      ) async {
    await Future<void>.delayed(_delay); // so the loading state is visible

    final prefs = await SharedPreferences.getInstance();
    final users = _read(prefs, _usersKey);
    final favs = _read(prefs, _favsKey);

    // Demo account, ready to log in with.
    users.putIfAbsent(
      'test@test.com',
          () => {
        '_id': '1',
        'email': 'test@test.com',
        'password': 'Test123@',
        'name': 'Test User',
        'phone': '+201000000000',
        'avaterId': 1,
      },
    );

    final path = options.path;
    final method = options.method;
    final body = options.data is Map ? options.data as Map : {};

    String? email;
    final auth = options.headers['Authorization'] as String?;
    if (auth != null && auth.contains(_tokenPrefix)) {
      email = auth.split(_tokenPrefix).last;
    }

    final needsToken =
        !path.startsWith('auth/login') && !path.startsWith('auth/register');
    if (needsToken && (email == null || users[email] == null)) {
      return _fail(handler, options, 401, 'Unauthorized');
    }

    if (method == 'POST' && path == 'auth/login') {
      final user = users[body['email']];
      if (user == null || user['password'] != body['password']) {
        return _fail(handler, options, 401, 'Invalid email or password');
      }
      return _ok(
        handler,
        options,
        200,
        'success',
        '$_tokenPrefix${body['email']}',
      );
    }

    if (method == 'POST' && path == 'auth/register') {
      if (users[body['email']] != null) {
        return _fail(handler, options, 409, 'Email already exists');
      }
      if (body['password'] != body['confirmPassword']) {
        return _fail(handler, options, 400, 'Passwords do not match');
      }
      users[body['email']] = {
        '_id': DateTime.now().millisecondsSinceEpoch.toString(),
        'email': body['email'],
        'password': body['password'],
        'name': body['name'],
        'phone': body['phone'],
        'avaterId': body['avaterId'],
      };
      await _write(prefs, _usersKey, users);
      return _ok(handler, options, 201, 'Account created successfully', null);
    }

    final user = users[email]!;

    if (method == 'PATCH' && path == 'auth/reset-password') {
      if (user['password'] != body['oldPassword']) {
        return _fail(handler, options, 400, 'Old password is wrong');
      }
      user['password'] = body['newPassword'];
      await _write(prefs, _usersKey, users);
      return _ok(handler, options, 200, 'Password updated successfully', null);
    }

    if (path == 'profile') {
      if (method == 'GET') {
        final data = Map<String, dynamic>.from(user)..remove('password');
        return _ok(handler, options, 200, 'success', data);
      }
      if (method == 'PATCH') {
        for (final k in ['email', 'name', 'phone', 'avaterId']) {
          if (body[k] != null) user[k] = body[k];
        }
        await _write(prefs, _usersKey, users);
        return _ok(handler, options, 200, 'Profile updated', null);
      }
      if (method == 'DELETE') {
        users.remove(email);
        favs.remove(email);
        await _write(prefs, _usersKey, users);
        await _write(prefs, _favsKey, favs);
        return _ok(handler, options, 200, 'Profile deleted', null);
      }
    }

    final myFavs = List<Map<String, dynamic>>.from(
      (favs[email] as List?)?.map((e) => Map<String, dynamic>.from(e)) ?? [],
    );

    if (method == 'POST' && path == 'favorites/add') {
      myFavs.removeWhere((m) => m['movieId'] == body['movieId']);
      myFavs.add(Map<String, dynamic>.from(body));
      favs[email!] = myFavs;
      await _write(prefs, _favsKey, favs);
      return _ok(handler, options, 201, 'Added to favorites', null);
    }

    if (method == 'GET' && path == 'favorites/all') {
      return _ok(handler, options, 200, 'success', myFavs);
    }

    if (method == 'DELETE' && path.startsWith('favorites/remove/')) {
      final id = path.split('/').last;
      myFavs.removeWhere((m) => m['movieId'].toString() == id);
      favs[email!] = myFavs;
      await _write(prefs, _favsKey, favs);
      return _ok(handler, options, 200, 'Removed from favorites', null);
    }

    if (method == 'GET' && path.startsWith('favorites/is-favorite/')) {
      final id = path.split('/').last;
      final found = myFavs.any((m) => m['movieId'].toString() == id);
      return _ok(handler, options, 200, 'success', found);
    }

    _fail(handler, options, 404, 'Not found');
  }

  Map<String, dynamic> _read(SharedPreferences prefs, String key) {
    final raw = prefs.getString(key);
    return raw == null ? {} : Map<String, dynamic>.from(jsonDecode(raw));
  }

  Future<void> _write(
      SharedPreferences prefs,
      String key,
      Map<String, dynamic> value,
      ) =>
      prefs.setString(key, jsonEncode(value));

  void _ok(
      RequestInterceptorHandler handler,
      RequestOptions o,
      int code,
      String message,
      dynamic data,
      ) {
    handler.resolve(
      Response(
        requestOptions: o,
        statusCode: code,
        data: {'message': message, 'data': data},
      ),
    );
  }

  void _fail(
      RequestInterceptorHandler handler,
      RequestOptions o,
      int code,
      String message,
      ) {
    handler.reject(
      DioException(
        requestOptions: o,
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: o,
          statusCode: code,
          data: {'message': message},
        ),
      ),
    );
  }
}