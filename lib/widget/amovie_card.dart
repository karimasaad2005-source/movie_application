import 'package:flutter/material.dart';
import '../model/movie_model.dart';

import '../screens/tabs/details_screen.dart';

class MovieCard extends StatelessWidget {
  final Movie movie;

  const MovieCard({super.key, required this.movie});

  @override
  Widget build(BuildContext context) {

    final posterUrl = movie.posterPath.isNotEmpty
        ? movie.posterPath
        : movie.largeCoverImage.isNotEmpty
        ? movie.largeCoverImage

        : 'https://via.placeholder.com/120x160/1a1a1a/ffffff?text=No+Image';

    return GestureDetector(
      onTap: () {

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DetailsScreen(
              movieId: movie.id,
              posterUrl: posterUrl,
              title: movie.title, movie: '',
            ),
          ),
        );
      },
      child: Container(
        height: 200,
        width: 200,
        margin: const EdgeInsets.only(right: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                posterUrl,
                height: 240,
                width: 190,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 200,
                    width: 200,
                    color: Colors.grey[800],
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.movie, color: Colors.white, size: 40),
                        SizedBox(height: 5),
                        Text(
                          'No Image',
                          style: TextStyle(color: Colors.white54, fontSize: 10),
                        ),
                      ],
                    ),
                  );
                },

                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    height: 160,
                    width: 120,
                    color: Colors.grey[800],
                    child: Center(
                      child: CircularProgressIndicator(
                        color: Colors.amber,
                        value: loadingProgress.expectedTotalBytes != null
                            ? loadingProgress.cumulativeBytesLoaded /
                            loadingProgress.expectedTotalBytes!
                            : null,
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 6),
            Text(
              movie.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}