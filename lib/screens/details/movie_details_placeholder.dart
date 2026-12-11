import 'package:flutter/material.dart';

import '../../common/app_color.dart';
import '../../model/movie_model.dart';

/// Temporary screen. It will be replaced by the real Details screen
/// (with Bloc) in the next phase.
class MovieDetailsPlaceholder extends StatelessWidget {
  const MovieDetailsPlaceholder({super.key, required this.movie});

  final Movie movie;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.blackColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.yellowColor,
        title: Text(movie.title),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            movie.summary,
            style: const TextStyle(color: AppColors.whiteColor),
          ),
        ),
      ),
    );
  }
}