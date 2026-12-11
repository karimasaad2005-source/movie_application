class ApiConstants {
  ApiConstants._();

  /// true = fake server (the real API is down).
  /// Set to false when the real API works again.
  static const bool useMockApi = true;

  // Route API (Auth, Profile, Favorites)
  static const String baseUrl = 'https://route-movie-apis.vercel.app/';
  static const String login = 'auth/login';
  static const String register = 'auth/register';
  static const String resetPassword = 'auth/reset-password';
  static const String profile = 'profile';
  static const String addFavorite = 'favorites/add';
  static const String allFavorites = 'favorites/all';
  static String removeFavorite(String id) => 'favorites/remove/$id';
  static String isFavorite(String id) => 'favorites/is-favorite/$id';

  // YTS API (Movies)
  static const String ytsBaseUrl = 'https://yts.lt/api/v2/';
  static const String listMovies = 'list_movies.json';
  static const String movieDetails = 'movie_details.json';
  static const String movieSuggestions = 'movie_suggestions.json';
}