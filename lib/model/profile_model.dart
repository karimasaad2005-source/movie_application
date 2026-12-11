import 'movie_model.dart';
import 'user_model.dart';

class ProfileModel {
  final String message;
  final User? user;
  final List<Movie> watchlist;
  final List<Movie> history;

  ProfileModel({
    required this.message,
    this.user,
    required this.watchlist,
    required this.history,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {

    final userJson = (json['data']?['user'] as Map<String, dynamic>?) ??
        (json['user'] as Map<String, dynamic>?);


    final watchlistJson = (json['data']?['watchlist'] as List?) ??
        (json['watchlist'] as List?) ??
        [];


    final historyJson = (json['data']?['history'] as List?) ??
        (json['history'] as List?) ??
        [];

    return ProfileModel(
      message: json['message'] as String? ?? '',
      user: userJson != null ? User.fromJson(userJson) : null,
      watchlist: watchlistJson
          .whereType<Map<String, dynamic>>()
          .map((e) => Movie.fromJson(e))
          .toList(),
      history: historyJson
          .whereType<Map<String, dynamic>>()
          .map((e) => Movie.fromJson(e))
          .toList(),
    );
  }
}