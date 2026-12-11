import 'package:movie_app/model/profile_model.dart';
import '../model/movie_model.dart';

abstract class ProfileState {}

class ProfileInitial extends ProfileState {}

/// ========== USER DATA ==========
class GetUserLoadingState extends ProfileState {}

class GetUserSuccessState extends ProfileState {
  final ProfileModel profile;
  final List<Movie> watchlist;
  final List<Movie> history;

  GetUserSuccessState({
    required this.profile,
    required this.watchlist,
    required this.history,
  });
}

class GetUserErrorState extends ProfileState {
  final String error;
  GetUserErrorState(this.error);
}

/// ========== FAVORITES ==========
class AddFavoriteLoadingState extends ProfileState {}

class AddFavoriteSuccessState extends ProfileState {}

class AddFavoriteErrorState extends ProfileState {
  final String error;
  AddFavoriteErrorState(this.error);
}

class RemoveFavoriteLoadingState extends ProfileState {}

class RemoveFavoriteSuccessState extends ProfileState {}

class RemoveFavoriteErrorState extends ProfileState {
  final String error;
  RemoveFavoriteErrorState(this.error);
}

class GetFavoritesLoadingState extends ProfileState {}

class GetFavoritesSuccessState extends ProfileState {
  final List<Movie> favorites;
  GetFavoritesSuccessState(this.favorites);
}

class GetFavoritesErrorState extends ProfileState {
  final String error;
  GetFavoritesErrorState(this.error);
}