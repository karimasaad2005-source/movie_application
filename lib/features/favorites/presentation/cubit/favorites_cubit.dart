import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_exception.dart';
import '../../data/favorite_movie.dart';
import '../../data/favorites_repository.dart';

sealed class FavoritesState {}

class FavoritesLoading extends FavoritesState {}

class FavoritesLoaded extends FavoritesState {
  FavoritesLoaded(this.items);
  final List<FavoriteMovie> items;
}

class FavoritesFailure extends FavoritesState {
  FavoritesFailure(this.message);
  final String message;
}

class FavoritesCubit extends Cubit<FavoritesState> {
  FavoritesCubit(this._repository) : super(FavoritesLoading());

  final FavoritesRepository _repository;

  Future<void> load() async {
    // Keep the old list on screen while refreshing.
    if (state is! FavoritesLoaded) emit(FavoritesLoading());
    try {
      final items = await _repository.getAll();
      if (!isClosed) emit(FavoritesLoaded(items));
    } on ApiException catch (e) {
      if (!isClosed) emit(FavoritesFailure(e.message));
    } catch (_) {
      if (!isClosed) emit(FavoritesFailure('Something went wrong'));
    }
  }
}