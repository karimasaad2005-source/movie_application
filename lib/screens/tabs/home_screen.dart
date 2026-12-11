import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:http/http.dart' as http;

import '../../model/movie_model.dart';
import '../../widget/action_movie.dart';
import '../../widget/amovie_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Movie> nowPlayingMovies = [];
  List<Movie> actionMovies = [];
  bool isLoading = true;
  int currentCarouselIndex = 0;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    loadMovies();
  }

  Future<void> loadMovies() async {

    final domains = [
      'https://yts.lt/api/v2/list_movies.json?limit=20',
      'https://yts.lt/api/v2/movie_suggestions.json?limit=20',
      'https://yts.torrentbay.st/api/v2/list_movies.json?limit=20',
    ];

    for (String url in domains) {
      try {
        print('🔍 Trying: $url');

        final response = await http.get(
          Uri.parse(url),
        ).timeout(const Duration(seconds: 10));

        print('📡 Status Code: ${response.statusCode}');

        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          print('📦 Response Data: ${data.toString().substring(0, 200)}...');


          if (data['data'] != null && data['data']['movies'] != null) {
            final moviesJson = data['data']['movies'] as List<dynamic>;
            print('🎬 Movies Count: ${moviesJson.length}');

            if (moviesJson.isNotEmpty) {
              final moviesList = moviesJson.map((json) {
                try {
                  return Movie.fromYtsJson(json);
                } catch (e) {
                  print('❌ Error parsing movie: $e');
                  print('Movie JSON: $json');
                  return null;
                }
              }).whereType<Movie>().toList();

              setState(() {
                nowPlayingMovies = moviesList.take(5).toList();
                actionMovies = moviesList.take(10).toList();
                isLoading = false;
                errorMessage = '';
              });

              print('✅ Success! Loaded ${moviesList.length} movies');
              return;
            }
          } else {
            print('⚠️ No movies in response');
          }
        } else {
          print('❌ Failed with status: ${response.statusCode}');
        }
      } catch (e) {
        print('❌ Error with $url: $e');
      }
    }


    setState(() {
      isLoading = false;
      errorMessage = 'Failed to load movies. Check console for details.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [

          if (!isLoading && nowPlayingMovies.isNotEmpty)
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 800),
              child: Container(
                key: ValueKey(currentCarouselIndex),
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: NetworkImage(nowPlayingMovies[currentCarouselIndex].fullPosterUrl),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        const Color(0xFF1a1a1a).withValues(alpha: 0.7),
                        const Color(0xFF1a1a1a).withValues(alpha: 0.85),
                        const Color(0xFF1a1a1a),
                      ],
                    ),
                  ),
                ),
              ),
            )
          else
            Container(color: const Color(0xFF1a1a1a)),


          SafeArea(
            child: isLoading
                ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Colors.amber),
                  SizedBox(height: 20),
                  Text(
                    'Loading movies...',
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
            )
                : errorMessage.isNotEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline,
                      color: Colors.red, size: 60),
                  const SizedBox(height: 20),
                  Text(
                    errorMessage,
                    style: const TextStyle(color: Colors.white),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        isLoading = true;
                        errorMessage = '';
                      });
                      loadMovies();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )
                : nowPlayingMovies.isEmpty
                ? const Center(
              child: Text(
                'No movies found',
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
            )
                : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),


                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      'Available Now',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 20),


                  CarouselSlider.builder(
                    itemCount: nowPlayingMovies.length,
                    options: CarouselOptions(
                      height: 320,
                      enlargeCenterPage: true,
                      autoPlay: true,
                      aspectRatio: 1.0,
                      autoPlayInterval: const Duration(seconds: 3),
                      viewportFraction: 0.55,
                      onPageChanged: (index, reason) {
                        setState(() {
                          currentCarouselIndex = index;
                        });
                      },
                    ),
                    itemBuilder: (context, index, realIndex) {
                      final movie = nowPlayingMovies[index];
                      return MovieCard(movie: movie);
                    },
                  ),
                  const SizedBox(height: 30),


                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      'Watch Now',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),


                  SizedBox(
                    height: 250,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      itemCount: actionMovies.length,
                      itemBuilder: (context, index) {
                        final movie = actionMovies[index];
                        return ActionMovieCard(movie: movie);
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}