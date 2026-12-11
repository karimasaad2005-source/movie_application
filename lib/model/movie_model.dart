class Movie {
  final int id;
  final String title;
  final String summary;
  final String posterPath;
  final String largeCoverImage;
  final List<String> genres;
  final double rating;
  final int year;
  final String releaseDate;
  final int? likes;
  final int? views;
  final List<String>? screenshots;
  final String? poster;

  Movie({
    required this.id,
    required this.title,
    required this.summary,
    required this.posterPath,
    required this.largeCoverImage,
    required this.genres,
    required this.rating,
    required this.year,
    required this.releaseDate,
    this.poster,
    this.likes,
    this.views,
    this.screenshots
  });

  factory Movie.fromJson(Map<String, dynamic> json) {
    return Movie(
      id: json['id'] != null
          ? int.tryParse(json['id'].toString()) ?? 0
          : 0, // حماية id من null أو أي نوع غير int
      title: json['title'] as String? ?? 'Unknown',
      summary: json['summary'] as String? ?? '',
      posterPath: json['poster_path'] as String? ?? '',
      largeCoverImage: json['large_cover_image'] as String?
          ?? json['medium_cover_image'] as String?
          ?? '',
      genres: (json['genres'] as List<dynamic>?)
          ?.map((g) => g.toString())
          .toList() ?? [],
      rating: (json['vote_average'] ?? json['rating'] ?? 0).toDouble(),
      year: json['year'] != null
          ? int.tryParse(json['year'].toString()) ?? 0
          : 0,
      releaseDate: json['release_date'] as String? ?? '',
    );
  }


  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'summary': summary,
    'poster_path': posterPath,
    'large_cover_image': largeCoverImage,
    'genres': genres,
    'vote_average': rating,
    'rating': rating,
    'year': year,
    'release_date': releaseDate,

  };

  factory Movie.fromYtsJson(Map<String, dynamic> json) {
    return Movie(
      id: json['id'] ?? 0,
      title: json['title'] ?? 'Unknown',
      summary: json['summary'] ?? '',
      posterPath: json['medium_cover_image'] ?? '',
      largeCoverImage: json['large_cover_image'] ?? json['medium_cover_image'] ?? '',
      genres: List<String>.from(json['genres'] ?? []),
      rating: (json['rating'] ?? 0).toDouble(),
      year: json['year'] ?? 0,
      releaseDate: json['date_uploaded'] ?? '',
    );
  }

  String get fullPosterUrl {
    if (posterPath.isNotEmpty) {
      return 'https://image.tmdb.org/t/p/w500$posterPath';
    } else if (largeCoverImage.isNotEmpty) {
      return largeCoverImage;
    }
    return 'https://via.placeholder.com/300x450/1a1a1a/ffffff?text=No+Image';
  }
}