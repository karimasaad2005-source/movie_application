class CastMember {
  const CastMember({
    required this.name,
    required this.character,
    required this.imageUrl,
  });

  final String name;
  final String character;
  final String imageUrl;

  factory CastMember.fromJson(Map<String, dynamic> json) {
    return CastMember(
      name: json['name'] as String? ?? 'Unknown',
      character: json['character_name'] as String? ?? 'Unknown',
      imageUrl: json['url_small_image'] as String? ?? '',
    );
  }
}

class MovieDetails {
  const MovieDetails({
    required this.id,
    required this.title,
    required this.year,
    required this.rating,
    required this.likes,
    required this.downloads,
    required this.runtime,
    required this.genres,
    required this.description,
    required this.backgroundImage,
    required this.coverImage,
    required this.screenshots,
    required this.cast,
  });

  final int id;
  final String title;
  final int year;
  final double rating;
  final int likes;
  final int downloads;
  final int runtime;
  final List<String> genres;
  final String description;
  final String backgroundImage;
  final String coverImage;
  final List<String> screenshots;
  final List<CastMember> cast;

  factory MovieDetails.fromJson(Map<String, dynamic> json) {
    final shots = <String>[
      for (final key in [
        'large_screenshot_image1',
        'large_screenshot_image2',
        'large_screenshot_image3',
      ])
        if ((json[key] as String?)?.isNotEmpty ?? false) json[key] as String,
    ];

    return MovieDetails(
      id: int.tryParse(json['id'].toString()) ?? 0,
      title: json['title'] as String? ?? 'Unknown',
      year: int.tryParse(json['year'].toString()) ?? 0,
      rating: (json['rating'] ?? 0).toDouble(),
      likes: int.tryParse(json['like_count'].toString()) ?? 0,
      downloads: int.tryParse(json['download_count'].toString()) ?? 0,
      runtime: int.tryParse(json['runtime'].toString()) ?? 0,
      genres: (json['genres'] as List<dynamic>?)
          ?.map((g) => g.toString())
          .toList() ??
          [],
      description: (json['description_full'] as String?)?.isNotEmpty ?? false
          ? json['description_full'] as String
          : 'No description available',
      backgroundImage: json['background_image_original'] as String? ??
          json['background_image'] as String? ??
          '',
      coverImage: json['large_cover_image'] as String? ??
          json['medium_cover_image'] as String? ??
          '',
      screenshots: shots,
      cast: (json['cast'] as List<dynamic>?)
          ?.map((c) => CastMember.fromJson(c as Map<String, dynamic>))
          .toList() ??
          [],
    );
  }
}