import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/movie_model.dart';


class MovieRepository {
  final http.Client client;

  final String baseUrl;

  final FirebaseFirestore firestore;

  MovieRepository({
    http.Client? client,
    this.baseUrl = 'https://yts.lt/api/v2',
    FirebaseFirestore? firestoreInstance,
  })  : client = client ?? http.Client(),
        firestore = firestoreInstance ?? FirebaseFirestore.instance;

  Future<List<Movie>> fetchMovies({
    int page = 1,
    String? genre,
    int limit = 20,
  }) async {
    final params = {
      'page': page.toString(),
      'limit': limit.toString(),
    };

    if (genre != null && genre != 'All' && genre.isNotEmpty) {
      params['genre'] = genre;
    }

    final uri = Uri.parse('$baseUrl/list_movies.json')
        .replace(queryParameters: params);

    final resp = await client.get(uri);

    if (resp.statusCode != 200) {
      throw Exception('Failed to load movies: ${resp.statusCode}');
    }

    final data = json.decode(resp.body);

    final moviesJson = data['data']?['movies'] as List<dynamic>?;

    if (moviesJson == null) return [];

    return moviesJson
        .map((m) => Movie.fromJson(m))
        .toList();
  }

  Future<List<String>> fetchGenresSample() async {
    final movies = await fetchMovies(page: 1, limit: 50);
    final set = <String>{};

    for (final m in movies) {
      set.addAll(m.genres);
    }

    final list = set.toList()..sort();
    return ['All', ...list];
  }

  Future<void> saveToHistory(String userId, Movie movie) async {
    final docRef = firestore
        .collection('users')
        .doc(userId)
        .collection('history')
        .doc(movie.id.toString());

    await docRef.set({
      'id': movie.id,
      'title': movie.title,
      'timestamp': FieldValue.serverTimestamp(),
      'cover': movie.largeCoverImage,
      'year': movie.year,
    }, SetOptions(merge: true));
  }
}