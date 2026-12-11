class HistoryItem {
  const HistoryItem({
    required this.movieId,
    required this.name,
    required this.imageUrl,
    required this.year,
    required this.rating,
    required this.viewedAt,
  });

  final int movieId;
  final String name;
  final String imageUrl;
  final int year;
  final double rating;
  final DateTime viewedAt;

  factory HistoryItem.fromJson(Map<String, dynamic> json) {
    return HistoryItem(
      movieId: json['movieId'] as int? ?? 0,
      name: json['name'] as String? ?? 'Unknown',
      imageUrl: json['imageUrl'] as String? ?? '',
      year: json['year'] as int? ?? 0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      viewedAt: DateTime.tryParse(json['viewedAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  Map<String, dynamic> toJson() => {
    'movieId': movieId,
    'name': name,
    'imageUrl': imageUrl,
    'year': year,
    'rating': rating,
    'viewedAt': viewedAt.toIso8601String(),
  };
}