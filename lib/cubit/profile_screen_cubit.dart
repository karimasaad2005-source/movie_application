import 'package:flutter_bloc/flutter_bloc.dart';
import '../model/profile_model.dart';
import '../model/movie_model.dart';
import '../model/user_model.dart';
import '../serviers/profile_service.dart';
import 'profile_screen_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit() : super(ProfileInitial());

  /// جلب بيانات المستخدم مع Watchlist و History
  Future<void> getUser() async {
    emit(GetUserLoadingState());
    try {
      final response = await ProfileService.getUser();

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>? ?? {};

        // طباعة البيانات للتأكد من شكل الـ JSON
        print('API Response Data: $data');

        // استخراج بيانات المستخدم بشكل آمن
        final userJson = (data['data']?['user'] as Map<String, dynamic>?) ??
            (data['user'] as Map<String, dynamic>?);

        final watchlistJson = (data['data']?['watchlist'] as List?) ??
            (data['watchlist'] as List?) ??
            [];

        final historyJson = (data['data']?['history'] as List?) ??
            (data['history'] as List?) ??
            [];

        // إنشاء الموديلات مع حماية من null
        final profile = ProfileModel(
          message: data['message'] as String? ?? '',
          user: userJson != null ? User.fromJson(userJson) : User(
            id: '',
            name: 'No Name',
            email: '',
            avatarUrl: null,
          ),
          watchlist: watchlistJson
              .whereType<Map<String, dynamic>>()
              .map((e) => Movie.fromJson(e))
              .toList(),
          history: historyJson
              .whereType<Map<String, dynamic>>()
              .map((e) => Movie.fromJson(e))
              .toList(),
        );

        emit(GetUserSuccessState(
          profile: profile,
          watchlist: profile.watchlist,
          history: profile.history,
        ));
      } else {
        emit(GetUserErrorState(
            'Failed to fetch user data: ${response.statusMessage ?? 'Unknown error'}'));
      }
    } catch (e) {
      emit(GetUserErrorState('Exception: $e'));
    }
  }

  /// نقل فيلم من Watchlist إلى History
  Future<void> moveToHistory(Movie movie) async {
    try {
      await ProfileService.removeFavorite(movieId: movie.id.toString());
      await ProfileService.addFavorite(
        movieId: movie.id.toString(),
        name: movie.title,
        rating: movie.rating,
        imageUrl: movie.fullPosterUrl,
        year: movie.releaseDate.isNotEmpty
            ? movie.releaseDate.split('-')[0]
            : 'Unknown',
      );
      await getUser();
    } catch (e) {
      emit(GetUserErrorState('Exception: $e'));
    }
  }

  /// إزالة فيلم من Watchlist
  Future<void> removeFromWatchlist(Movie movie) async {
    try {
      await ProfileService.removeFavorite(movieId: movie.id.toString());
      await getUser();
    } catch (e) {
      emit(GetUserErrorState('Exception: $e'));
    }
  }

  /// إزالة فيلم من History
  Future<void> removeFromHistory(Movie movie) async {
    try {
      await ProfileService.removeFavorite(movieId: movie.id.toString());
      await getUser();
    } catch (e) {
      emit(GetUserErrorState('Exception: $e'));
    }
  }

  /// تسجيل خروج المستخدم
  Future<void> logoutUser() async {
    try {
      await ProfileService.deleteUser();
      emit(ProfileInitial());
    } catch (e) {
      emit(GetUserErrorState('Exception: $e'));
    }
  }
}