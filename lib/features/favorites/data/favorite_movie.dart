class FavoriteMovie {
  const FavoriteMovie({
    required this.movieId,
    required this.name,
    required this.rating,
    required this.imageUrl,
    required this.year,
  });

  final String movieId;
  final String name;
  final double rating;
  final String imageUrl;
  final String year;

  factory FavoriteMovie.fromJson(Map<String, dynamic> json) {
    return FavoriteMovie(
      movieId: json['movieId']?.toString() ?? '',
      name: json['name'] as String? ?? 'Unknown',
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      imageUrl: json['imageURL'] as String? ?? '',
      year: json['year']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'movieId': movieId,
    'name': name,
    'rating': rating,
    'imageURL': imageUrl,
    'year': year,
  };
}