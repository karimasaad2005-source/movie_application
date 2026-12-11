import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_exception.dart';
import '../../data/favorite_movie.dart';
import '../../data/favorites_repository.dart';

class FavoriteButtonState {
  const FavoriteButtonState({
    this.isFavorite = false,
    this.busy = false,
    this.error,
  });

  final bool isFavorite;
  final bool busy;
  final String? error;
}

class FavoriteButtonCubit extends Cubit<FavoriteButtonState> {
  FavoriteButtonCubit(this._repository, this._movie)
      : super(const FavoriteButtonState(busy: true));

  final FavoritesRepository _repository;
  final FavoriteMovie _movie;

  void _safeEmit(FavoriteButtonState state) {
    if (!isClosed) emit(state);
  }

  /// Asks the API if this movie is already in the Watch List.
  Future<void> check() async {
    try {
      final isFav = await _repository.isFavorite(_movie.movieId);
      _safeEmit(FavoriteButtonState(isFavorite: isFav));
    } catch (_) {
      _safeEmit(const FavoriteButtonState());
    }
  }

  Future<void> toggle() async {
    if (state.busy) return;
    final wasFavorite = state.isFavorite;
    emit(FavoriteButtonState(isFavorite: wasFavorite, busy: true));
    try {
      if (wasFavorite) {
        await _repository.remove(_movie.movieId);
      } else {
        await _repository.add(_movie);
      }
      _safeEmit(FavoriteButtonState(isFavorite: !wasFavorite));
    } on ApiException catch (e) {
      _safeEmit(FavoriteButtonState(isFavorite: wasFavorite, error: e.message));
    } catch (_) {
      _safeEmit(
        FavoriteButtonState(
          isFavorite: wasFavorite,
          error: 'Something went wrong',
        ),
      );
    }
  }
}