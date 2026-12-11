import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/browse_bloc.dart';
import '../../bloc/browse_state.dart';
import '../../common/app_color.dart';
import '../../model/movie_model.dart';
import 'details_screen.dart';

class BrowsePage extends StatefulWidget {
  const BrowsePage({super.key});

  @override
  State<BrowsePage> createState() => _BrowsePageState();
}

class _BrowsePageState extends State<BrowsePage> with TickerProviderStateMixin {
  TabController? _tabController;

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  void _openMovieDetails(Movie movie) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailsScreen(
          movieId: movie.id,
          posterUrl: movie.largeCoverImage,
          title: movie.title,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.blackColor,
      body: SafeArea(
        child: BlocBuilder<BrowseBloc, BrowseState>(
          builder: (context, state) {
            if (state is BrowseLoading) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.yellowColor),
              );
            }
            if (state is BrowseError) {
              return Center(
                child: Text(
                  'Error: ${state.message}',
                  style: const TextStyle(color: AppColors.whiteColor),
                ),
              );
            }
            if (state is BrowseLoaded) {
              final genres = state.genres;

              _tabController ??= TabController(length: genres.length, vsync: this)
                ..addListener(() => setState(() {}));

              return Column(
                children: [
                  const SizedBox(height: 16),
                  _GenreChips(
                    genres: genres,
                    selectedIndex: _tabController!.index,
                    onSelected: (i) => _tabController!.animateTo(i),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: genres.map((genre) {
                        final movies = state.moviesByGenre[genre] ?? [];
                        if (movies.isEmpty) {
                          return const Center(
                            child: Text(
                              'No movies',
                              style: TextStyle(color: AppColors.whiteColor),
                            ),
                          );
                        }
                        return _MoviesGrid(
                          movies: movies,
                          onTap: _openMovieDetails,
                        );
                      }).toList(),
                    ),
                  ),
                ],
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

class _GenreChips extends StatelessWidget {
  const _GenreChips({
    required this.genres,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<String> genres;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 55,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        itemCount: genres.length,
        itemBuilder: (context, i) {
          final selected = selectedIndex == i;
          return GestureDetector(
            onTap: () => onSelected(i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 7),
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
              decoration: BoxDecoration(
                color: selected ? AppColors.yellowColor : AppColors.blackColor,
                border: Border.all(color: AppColors.yellowColor, width: 2),
                borderRadius: BorderRadius.circular(25),
              ),
              child: Text(
                genres[i],
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: selected ? AppColors.blackColor : AppColors.yellowColor,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _MoviesGrid extends StatelessWidget {
  const _MoviesGrid({required this.movies, required this.onTap});

  final List<Movie> movies;
  final ValueChanged<Movie> onTap;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      // Column count grows with the screen width (2 on phones, more on
      // tablets / desktop) instead of being fixed.
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 220,
        childAspectRatio: 0.58,
        crossAxisSpacing: 15,
        mainAxisSpacing: 20,
      ),
      itemCount: movies.length,
      itemBuilder: (context, index) {
        final movie = movies[index];
        return GestureDetector(
          onTap: () => onTap(movie),
          child: _MovieTile(movie: movie),
        );
      },
    );
  }
}

class _MovieTile extends StatelessWidget {
  const _MovieTile({required this.movie});

  final Movie movie;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Image.network(
              movie.largeCoverImage,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: Colors.grey[850],
                child: const Icon(Icons.movie, color: Colors.white54),
              ),
            ),
          ),
        ),
        Positioned(
          top: 10,
          left: 10,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.blackColor.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Text(
                  movie.rating.toString(),
                  style: const TextStyle(
                    color: AppColors.whiteColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.star, color: AppColors.yellowColor, size: 16),
              ],
            ),
          ),
        ),
      ],
    );
  }
}