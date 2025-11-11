class Showtime {
  final String id;
  final String time;
  final DateTime date;
  final int availableSeats;
  final List<String> bookedSeats;

  Showtime({
    required this.id,
    required this.time,
    required this.date,
    required this.availableSeats,
    this.bookedSeats = const [],
  });

  factory Showtime.fromJson(Map<String, dynamic> json) {
    return Showtime(
      id: json['_id'] ?? json['id'] ?? '',
      time: json['time'] ?? '',
      date: json['date'] != null
          ? DateTime.parse(json['date'])
          : DateTime.now(),
      availableSeats: json['availableSeats'] ?? 0,
      bookedSeats: json['bookedSeats'] != null
          ? List<String>.from(json['bookedSeats'])
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'time': time,
      'date': date.toIso8601String(),
      'availableSeats': availableSeats,
      'bookedSeats': bookedSeats,
    };
  }

  bool get isAvailable => availableSeats > 0;

  String get availabilityText {
    if (availableSeats <= 0) return 'Sold Out';
    if (availableSeats < 10) return 'Filling Fast';
    return '$availableSeats seats available';
  }
}