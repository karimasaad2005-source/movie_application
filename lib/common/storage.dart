import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenManager {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();
  static const String _key = 'auth_token';

  // Save token
  static Future<void> saveToken(String token) =>
      _storage.write(key: _key, value: token);

  // Get token
  static Future<String?> getToken() => _storage.read(key: _key);

  // Delete token
  static Future<void> deleteToken() => _storage.delete(key: _key);

  // Check if token exists
  static Future<bool> get hasToken async => await getToken() != null;
}