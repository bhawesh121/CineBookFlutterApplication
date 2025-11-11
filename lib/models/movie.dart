import 'package:moviebooking/models/showtime.dart';

class Movie {
  final String id;
  final String title;
  final String description;
  final List<String> genre;
  final double rating;
  final String posterUrl;
  final String? backdropUrl;
  final int duration;
  final DateTime? releaseDate;
  final String? language;
  final double price;
  final List<Showtime> showtimes;

  Movie({
    required this.id,
    required this.title,
    required this.description,
    required this.genre,
    required this.rating,
    required this.posterUrl,
    this.backdropUrl,
    required this.duration,
    this.releaseDate,
    this.language,
    required this.price,
    this.showtimes = const [],
  });

  factory Movie.fromJson(Map<String, dynamic> json) {
    return Movie(
      id: json['_id'] ?? json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      genre: json['genre'] != null
          ? List<String>.from(json['genre'])
          : [],
      rating: (json['rating'] ?? 0).toDouble(),
      posterUrl: json['posterUrl'] ?? '',
      backdropUrl: json['backdropUrl'],
      duration: json['duration'] ?? 0,
      releaseDate: json['releaseDate'] != null
          ? DateTime.tryParse(json['releaseDate'])
          : null,
      language: json['language'],
      price: (json['price'] ?? 250).toDouble(),
      showtimes: json['showtimes'] != null
          ? (json['showtimes'] as List)
          .map((s) => Showtime.fromJson(s))
          .toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'genre': genre,
      'rating': rating,
      'posterUrl': posterUrl,
      'backdropUrl': backdropUrl,
      'duration': duration,
      'releaseDate': releaseDate?.toIso8601String(),
      'language': language,
      'price': price,
      'showtimes': showtimes.map((s) => s.toJson()).toList(),
    };
  }

  Movie copyWith({
    String? id,
    String? title,
    String? description,
    List<String>? genre,
    double? rating,
    String? posterUrl,
    String? backdropUrl,
    int? duration,
    DateTime? releaseDate,
    String? language,
    double? price,
    List<Showtime>? showtimes,
  }) {
    return Movie(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      genre: genre ?? this.genre,
      rating: rating ?? this.rating,
      posterUrl: posterUrl ?? this.posterUrl,
      backdropUrl: backdropUrl ?? this.backdropUrl,
      duration: duration ?? this.duration,
      releaseDate: releaseDate ?? this.releaseDate,
      language: language ?? this.language,
      price: price ?? this.price,
      showtimes: showtimes ?? this.showtimes,
    );
  }

  String get durationFormatted {
    final hours = duration ~/ 60;
    final minutes = duration % 60;
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }
    return '${minutes}m';
  }

  String get genresFormatted {
    if (genre.isEmpty) return 'Unknown';
    return genre.take(3).join(', ');
  }
}