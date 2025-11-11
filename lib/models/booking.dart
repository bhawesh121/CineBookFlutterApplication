class Booking {
  final String id;
  final String movieId;
  final String movieTitle;
  final String? moviePosterUrl;
  final String showtimeId;
  final String showtime;
  final UserDetails userDetails;
  final List<String> selectedSeats;
  final double totalAmount;
  final String paymentStatus;
  final String? transactionId;
  final String bookingStatus;
  final DateTime bookingDate;
  final DateTime? expiresAt;

  Booking({
    required this.id,
    required this.movieId,
    required this.movieTitle,
    this.moviePosterUrl,
    required this.showtimeId,
    required this.showtime,
    required this.userDetails,
    required this.selectedSeats,
    required this.totalAmount,
    this.paymentStatus = 'pending',
    this.transactionId,
    this.bookingStatus = 'confirmed',
    required this.bookingDate,
    this.expiresAt,
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['_id'] ?? json['id'] ?? '',
      movieId: json['movieId'] ?? '',
      movieTitle: json['movieTitle'] ??
          (json['movieId'] is Map ? json['movieId']['title'] : ''),
      moviePosterUrl: json['moviePosterUrl'] ??
          (json['movieId'] is Map ? json['movieId']['posterUrl'] : null),
      showtimeId: json['showtimeId'] ?? '',
      showtime: json['showtime'] ?? '',
      userDetails: UserDetails.fromJson(json['userDetails'] ?? {}),
      selectedSeats: List<String>.from(json['selectedSeats'] ?? []),
      totalAmount: (json['totalAmount'] ?? 0).toDouble(),
      paymentStatus: json['paymentStatus'] ?? 'pending',
      transactionId: json['transactionId'],
      bookingStatus: json['bookingStatus'] ?? 'confirmed',
      bookingDate: json['bookingDate'] != null
          ? DateTime.parse(json['bookingDate'])
          : DateTime.now(),
      expiresAt: json['expiresAt'] != null
          ? DateTime.parse(json['expiresAt'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'movieId': movieId,
      'movieTitle': movieTitle,
      'moviePosterUrl': moviePosterUrl,
      'showtimeId': showtimeId,
      'showtime': showtime,
      'userDetails': userDetails.toJson(),
      'selectedSeats': selectedSeats,
      'totalAmount': totalAmount,
      'paymentStatus': paymentStatus,
      'transactionId': transactionId,
      'bookingStatus': bookingStatus,
      'bookingDate': bookingDate.toIso8601String(),
      'expiresAt': expiresAt?.toIso8601String(),
    };
  }

  bool get isPaid => paymentStatus == 'completed';
  bool get isConfirmed => bookingStatus == 'confirmed';
  bool get isCancelled => bookingStatus == 'cancelled';
  bool get isExpired => expiresAt != null && DateTime.now().isAfter(expiresAt!);

  String get seatsFormatted => selectedSeats.join(', ');
  String get statusText {
    if (isCancelled) return 'Cancelled';
    if (isExpired) return 'Expired';
    if (isPaid) return 'Confirmed';
    return 'Pending Payment';
  }

  Booking copyWith({
    String? id,
    String? movieId,
    String? movieTitle,
    String? moviePosterUrl,
    String? showtimeId,
    String? showtime,
    UserDetails? userDetails,
    List<String>? selectedSeats,
    double? totalAmount,
    String? paymentStatus,
    String? transactionId,
    String? bookingStatus,
    DateTime? bookingDate,
    DateTime? expiresAt,
  }) {
    return Booking(
      id: id ?? this.id,
      movieId: movieId ?? this.movieId,
      movieTitle: movieTitle ?? this.movieTitle,
      moviePosterUrl: moviePosterUrl ?? this.moviePosterUrl,
      showtimeId: showtimeId ?? this.showtimeId,
      showtime: showtime ?? this.showtime,
      userDetails: userDetails ?? this.userDetails,
      selectedSeats: selectedSeats ?? this.selectedSeats,
      totalAmount: totalAmount ?? this.totalAmount,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      transactionId: transactionId ?? this.transactionId,
      bookingStatus: bookingStatus ?? this.bookingStatus,
      bookingDate: bookingDate ?? this.bookingDate,
      expiresAt: expiresAt ?? this.expiresAt,
    );
  }
}

class UserDetails {
  final String name;
  final String email;
  final String phone;

  UserDetails({
    required this.name,
    required this.email,
    required this.phone,
  });

  factory UserDetails.fromJson(Map<String, dynamic> json) {
    return UserDetails(
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
    };
  }

  UserDetails copyWith({
    String? name,
    String? email,
    String? phone,
  }) {
    return UserDetails(
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
    );
  }
}

class BookingRequest {
  final String movieId;
  final String showtimeId;
  final UserDetails userDetails;
  final List<String> selectedSeats;

  BookingRequest({
    required this.movieId,
    required this.showtimeId,
    required this.userDetails,
    required this.selectedSeats,
  });

  Map<String, dynamic> toJson() {
    return {
      'movieId': movieId,
      'showtimeId': showtimeId,
      'userDetails': userDetails.toJson(),
      'selectedSeats': selectedSeats,
    };
  }
}