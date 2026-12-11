import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../common/app_color.dart';
import '../../../../core/utils/app_snackbar.dart';
import '../../data/favorite_movie.dart';
import '../../data/favorites_repository.dart';
import '../cubit/favorite_button_cubit.dart';

class FavoriteButton extends StatelessWidget {
  const FavoriteButton({super.key, required this.movie});

  final FavoriteMovie movie;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
      FavoriteButtonCubit(context.read<FavoritesRepository>(), movie)
        ..check(),
      child: const _HeartView(),
    );
  }
}

class _HeartView extends StatelessWidget {
  const _HeartView();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<FavoriteButtonCubit, FavoriteButtonState>(
      listener: (context, state) {
        if (state.error != null) {
          showAppSnackBar(context, state.error!, isError: true);
        }
      },
      builder: (context, state) {
        return GestureDetector(
          onTap: () => context.read<FavoriteButtonCubit>().toggle(),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(8),
            ),
            child: state.busy
                ? const Padding(
              padding: EdgeInsets.all(10),
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.yellowColor,
              ),
            )
                : Icon(
              state.isFavorite ? Icons.favorite : Icons.favorite_border,
              color: state.isFavorite ? Colors.red : Colors.white,
            ),
          ),
        );
      },
    );
  }
}