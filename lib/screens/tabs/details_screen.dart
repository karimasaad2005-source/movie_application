import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/details_bloc.dart';
import '../../common/app_color.dart';
import '../../features/favorites/data/favorite_movie.dart';
import '../../features/favorites/presentation/widgets/favorite_button.dart';
import '../../features/history/data/history_repository.dart';
import '../../model/movie_details_model.dart';
import '../../model/movie_model.dart';
import '../../repository/movie_repository.dart';

class DetailsScreen extends StatelessWidget {
  const DetailsScreen({
    super.key,
    required this.movieId,
    required this.posterUrl,
    required this.title,
    // Kept only so old callers that pass `movie: ''` still compile.
    String movie = '',
  });

  final int movieId;
  final String posterUrl;
  final String title;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => DetailsBloc(
        context.read<MovieRepository>(),
        HistoryRepository(),
      )..add(DetailsStarted(movieId)),
      child: _DetailsView(movieId: movieId, posterUrl: posterUrl),
    );
  }
}

class _DetailsView extends StatelessWidget {
  const _DetailsView({required this.movieId, required this.posterUrl});

  final int movieId;
  final String posterUrl;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.blackColor,
      body: BlocBuilder<DetailsBloc, DetailsState>(
        builder: (context, state) => switch (state) {
          DetailsLoading() => const Center(
            child: CircularProgressIndicator(color: AppColors.yellowColor),
          ),
          DetailsFailure() => _buildError(context, state.message),
          DetailsLoaded() => _buildContent(context, state),
        },
      ),
    );
  }

  Widget _buildError(BuildContext context, String message) {
    return SafeArea(
      child: Stack(
        children: [
          const Positioned(top: 8, left: 8, child: _BackButton()),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 60),
                const SizedBox(height: 16),
                Text(message,
                    style: const TextStyle(color: AppColors.whiteColor)),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () =>
                      context.read<DetailsBloc>().add(DetailsStarted(movieId)),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context, DetailsLoaded state) {
    final d = state.details;
    final headerHeight = MediaQuery.of(context).size.height * 0.55;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Header(details: d, posterUrl: posterUrl, height: headerHeight),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Wrap(
              alignment: WrapAlignment.spaceEvenly,
              spacing: 12,
              runSpacing: 12,
              children: [
                _StatChip(Icons.star, Colors.amber, d.rating.toString()),
                _StatChip(Icons.thumb_up, Colors.blue, d.likes.toString()),
                _StatChip(
                    Icons.download, Colors.green, d.downloads.toString()),
              ],
            ),
          ),
          if (d.screenshots.isNotEmpty) ...[
            const _SectionTitle('Screen Shots'),
            const SizedBox(height: 10),
            for (final url in d.screenshots)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    url,
                    height: 160,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const SizedBox(height: 160),
                  ),
                ),
              ),
            const SizedBox(height: 10),
          ],
          if (state.similar.isNotEmpty) ...[
            const _SectionTitle('Similar'),
            const SizedBox(height: 10),
            SizedBox(
              height: 200,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: state.similar.length,
                itemBuilder: (context, i) =>
                    _SimilarCard(movie: state.similar[i]),
              ),
            ),
            const SizedBox(height: 20),
          ],
          const _SectionTitle('Summary'),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
            child: Text(
              d.description,
              style: TextStyle(
                color: AppColors.whiteColor.withValues(alpha: 0.7),
                fontSize: 14,
                height: 1.5,
              ),
            ),
          ),
          if (d.cast.isNotEmpty) ...[
            const _SectionTitle('Cast'),
            const SizedBox(height: 10),
            for (final member in d.cast.take(5)) _CastRow(member: member),
          ],
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _InfoRow(
                  'Genre',
                  d.genres.isEmpty ? 'N/A' : d.genres.join(', '),
                ),
                _InfoRow(
                  'Duration',
                  d.runtime == 0 ? 'N/A' : '${d.runtime} mins',
                ),
                _InfoRow('Released', d.year == 0 ? 'N/A' : d.year.toString()),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.details,
    required this.posterUrl,
    required this.height,
  });

  final MovieDetails details;
  final String posterUrl;
  final double height;

  @override
  Widget build(BuildContext context) {
    final image = details.backgroundImage.isNotEmpty
        ? details.backgroundImage
        : posterUrl;

    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            image,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(color: Colors.grey[900]),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  AppColors.blackColor.withValues(alpha: 0.7),
                  AppColors.blackColor,
                ],
              ),
            ),
          ),
          // Back button (top left)
          const SafeArea(
            child: Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: EdgeInsets.all(8),
                child: _BackButton(),
              ),
            ),
          ),
          // Heart button (top right)
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: FavoriteButton(
                  movie: FavoriteMovie(
                    movieId: details.id.toString(),
                    name: details.title,
                    rating: details.rating,
                    imageUrl: posterUrl,
                    year: details.year.toString(),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  width: 70,
                  height: 70,
                  decoration: const BoxDecoration(
                    color: Colors.amber,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.play_arrow,
                      color: Colors.black, size: 40),
                ),
                const SizedBox(height: 16),
                Text(
                  details.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.whiteColor,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  details.year == 0 ? '' : details.year.toString(),
                  style: TextStyle(
                    color: AppColors.whiteColor.withValues(alpha: 0.7),
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Watch',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pop(context),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(Icons.arrow_back, color: Colors.white),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip(this.icon, this.color, this.value);

  final IconData icon;
  final Color color;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 5),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.whiteColor,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.whiteColor,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _SimilarCard extends StatelessWidget {
  const _SimilarCard({required this.movie});

  final Movie movie;

  @override
  Widget build(BuildContext context) {
    final url = movie.largeCoverImage;
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => DetailsScreen(
            movieId: movie.id,
            posterUrl: url,
            title: movie.title,
          ),
        ),
      ),
      child: Container(
        width: 130,
        margin: const EdgeInsets.only(right: 10),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.network(
            url,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(color: Colors.grey[800]),
          ),
        ),
      ),
    );
  }
}

class _CastRow extends StatelessWidget {
  const _CastRow({required this.member});

  final CastMember member;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 15),
      child: Row(
        children: [
          CircleAvatar(
            radius: 25,
            backgroundColor: Colors.grey[800],
            backgroundImage: member.imageUrl.isNotEmpty
                ? NetworkImage(member.imageUrl)
                : null,
            onBackgroundImageError:
            member.imageUrl.isNotEmpty ? (_, __) {} : null,
            child: member.imageUrl.isEmpty
                ? const Icon(Icons.person, color: Colors.white)
                : null,
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  member.name,
                  style: const TextStyle(
                    color: AppColors.whiteColor,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'Character: ${member.character}',
                  style: TextStyle(
                    color: AppColors.whiteColor.withValues(alpha: 0.6),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(
                color: AppColors.whiteColor.withValues(alpha: 0.6),
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppColors.whiteColor,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}