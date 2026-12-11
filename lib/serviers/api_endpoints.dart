class ApiEndPoints {

  // Favorites
  static const String addFavourite = 'favorites/add';
  static const String getAllFavourites = 'favorites/all';
  static const String deleteMovie = 'favorites/remove';
  static const String movieIsFavourite = 'favorites/is-favorite';
  static const String profile = 'profile';

  // YTS Movies API
  static const String ytsListMovies = 'https://yts.lt/api/v2/list_movies.json';
  static const String ytsMovieDetails = 'https://yts.lt/api/v2/movie_details.json';
  static const String ytsMovieSuggestions = 'https://yts.lt/api/v2/movie_suggestions.json';
  static const String ytsMovieParentalGuides = 'https://yts.lt/api/v2/movie_parental_guides.json';
}