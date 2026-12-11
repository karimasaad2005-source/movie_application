import 'package:flutter/material.dart';
import '../model/movie_model.dart';
import 'movie_card.dart';

Widget buildMoviesGrid({
  required List<Movie> movies,
  required bool isWatchlist,
  required Function(Movie) onLongPress,
}) {
  return GridView.builder(
    shrinkWrap: true,
    physics: NeverScrollableScrollPhysics(),
    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 3,
      childAspectRatio: 0.6,
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
    ),
    itemCount: movies.length,
    itemBuilder: (context, index) {
      return buildMovieCard(
        movie: movies[index],
        onLongPress: () => onLongPress(movies[index]),
      );
    },
  );
}