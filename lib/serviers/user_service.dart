import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../model/movie_model.dart';

class User {
  final String id;
  final String name;
  final String email;
  final String? avatarUrl;

  User({
    required this.id,
    required this.name,
    required this.email,
    this.avatarUrl,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id']?.toString() ?? '0',
      name: json['name'] as String? ?? 'User',  // اسم افتراضي
      email: json['email'] as String? ?? 'user@example.com',
      avatarUrl: json['avatarUrl'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'avatarUrl': avatarUrl,
    };
  }
}

class UserService {
  static const String _userKey = 'current_user';
  static const String _watchlistKey = 'watchlist';
  static const String _historyKey = 'history';

  // Validation
  bool isValidUser(User user) {
    return user.name.isNotEmpty &&
        user.email.isNotEmpty &&
        user.id.isNotEmpty;
  }

  // User
  Future<void> saveUser(User user) async {
    try {
      if (!isValidUser(user)) {
        throw ArgumentError('Invalid user data');
      }
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_userKey, jsonEncode(user.toJson()));
    } catch (e) {
      print('Error saving user: $e');
      rethrow;
    }
  }

  Future<User?> getCurrentUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString(_userKey);
      if (userJson != null && userJson.isNotEmpty) {
        final Map<String, dynamic> decoded =
        jsonDecode(userJson) as Map<String, dynamic>;
        return User.fromJson(decoded);
      }
      return null;
    } catch (e) {
      print('Error loading user: $e');
      return null;
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
  }

  Future<void> updateUser(User user) async {
    await saveUser(user);
  }

  // Watchlist
  Future<List<Movie>> getWatchlist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_watchlistKey);
      if (jsonString != null && jsonString.isNotEmpty) {
        final List decoded = jsonDecode(jsonString) as List;
        return decoded
            .whereType<Map<String, dynamic>>()
            .map((e) => Movie.fromJson(e))
            .toList();
      }
      return [];
    } catch (e) {
      print('Error loading watchlist: $e');
      return [];
    }
  }

  Future<void> saveWatchlist(List<Movie> movies) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString =
      jsonEncode(movies.map((m) => m.toJson()).toList());
      await prefs.setString(_watchlistKey, jsonString);
    } catch (e) {
      print('Error saving watchlist: $e');
      rethrow;
    }
  }

  Future<void> addToWatchlist(Movie movie) async {
    final list = await getWatchlist();
    if (!list.any((m) => m.id == movie.id)) {
      list.add(movie);
      await saveWatchlist(list);
    }
  }

  Future<void> removeFromWatchlist(int id) async {
    final list = await getWatchlist();
    list.removeWhere((m) => m.id == id);
    await saveWatchlist(list);
  }

  // History
  Future<List<Movie>> getHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_historyKey);
      if (jsonString != null && jsonString.isNotEmpty) {
        final List decoded = jsonDecode(jsonString) as List;
        return decoded
            .whereType<Map<String, dynamic>>()
            .map((e) => Movie.fromJson(e))
            .toList();
      }
      return [];
    } catch (e) {
      print('Error loading history: $e');
      return [];
    }
  }

  Future<void> saveHistory(List<Movie> movies) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString =
      jsonEncode(movies.map((m) => m.toJson()).toList());
      await prefs.setString(_historyKey, jsonString);
    } catch (e) {
      print('Error saving history: $e');
      rethrow;
    }
  }

  Future<void> addToHistory(Movie movie) async {
    final list = await getHistory();
    if (!list.any((m) => m.id == movie.id)) {
      list.add(movie);
      await saveHistory(list);
    }
  }

  Future<void> removeFromHistory(int id) async {
    final list = await getHistory();
    list.removeWhere((m) => m.id == id);
    await saveHistory(list);  // ← كان ناقص!
  }
}