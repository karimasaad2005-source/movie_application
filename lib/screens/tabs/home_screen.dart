import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/home_bloc.dart';
import '../../common/app_color.dart';
import '../../repository/movie_repository.dart';
import '../../widget/action_movie.dart';
import '../../widget/amovie_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
      HomeBloc(context.read<MovieRepository>())..add(HomeStarted()),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatefulWidget {
  const _HomeView();

  @override
  State<_HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<_HomeView> {
  int _carouselIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.blackColor,
      body: BlocBuilder<HomeBloc, HomeState>(
        builder: (context, state) => switch (state) {
          HomeLoading() => const Center(
            child: CircularProgressIndicator(color: AppColors.yellowColor),
          ),
          HomeFailure() => _buildError(context, state.message),
          HomeLoaded() => _buildContent(state),
        },
      ),
    );
  }

  Widget _buildError(BuildContext context, String message) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, color: Colors.red, size: 60),
          const SizedBox(height: 16),
          Text(message, style: const TextStyle(color: AppColors.whiteColor)),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => context.read<HomeBloc>().add(HomeStarted()),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(HomeLoaded state) {
    if (state.nowPlaying.isEmpty) {
      return const Center(
        child: Text(
          'No movies found',
          style: TextStyle(color: AppColors.whiteColor, fontSize: 18),
        ),
      );
    }
    final index = _carouselIndex.clamp(0, state.nowPlaying.length - 1);
    return Stack(
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 800),
          child: Container(
            key: ValueKey(index),
            decoration: BoxDecoration(
              image: DecorationImage(
                image: NetworkImage(state.nowPlaying[index].fullPosterUrl),
                fit: BoxFit.cover,
              ),
            ),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.blackColor.withValues(alpha: 0.7),
                    AppColors.blackColor.withValues(alpha: 0.85),
                    AppColors.blackColor,
                  ],
                ),
              ),
            ),
          ),
        ),
        SafeArea(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                const _SectionTitle('Available Now', center: true),
                const SizedBox(height: 20),
                CarouselSlider.builder(
                  itemCount: state.nowPlaying.length,
                  options: CarouselOptions(
                    height: 320,
                    enlargeCenterPage: true,
                    autoPlay: true,
                    aspectRatio: 1.0,
                    autoPlayInterval: const Duration(seconds: 3),
                    viewportFraction: 0.55,
                    onPageChanged: (i, _) => setState(() => _carouselIndex = i),
                  ),
                  itemBuilder: (context, i, _) =>
                      MovieCard(movie: state.nowPlaying[i]),
                ),
                const SizedBox(height: 30),
                const _SectionTitle('Watch Now'),
                const SizedBox(height: 10),
                SizedBox(
                  height: 250,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    itemCount: state.watchNow.length,
                    itemBuilder: (context, i) =>
                        ActionMovieCard(movie: state.watchNow[i]),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text, {this.center = false});

  final String text;
  final bool center;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: SizedBox(
        width: double.infinity,
        child: Text(
          text,
          textAlign: center ? TextAlign.center : TextAlign.start,
          style: const TextStyle(
            color: AppColors.whiteColor,
            fontSize: 32,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}