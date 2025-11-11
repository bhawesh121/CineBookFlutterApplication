import 'dart:async';
import 'package:dio/dio.dart';
import '../models/movie.dart';
import '../models/booking.dart';
import '../models/showtime.dart';

class ApiService {
  // ==================== BASE URLS ====================
  static const String baseUrl = 'http://localhost:5000/api';
  static const String tmdbBaseUrl = 'https://api.themoviedb.org/3';
  static const String tmdbApiKey = 'e7abd065d5bcd7ddb36cc68b5a205835';

  final Dio _dio;
  final Dio _tmdbDio;

  ApiService()
      : _dio = Dio(BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
    headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    },
  )),
        _tmdbDio = Dio(BaseOptions(
          baseUrl: tmdbBaseUrl,
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
          headers: {'Accept': 'application/json'},
        )) {
    _dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
      error: true,
    ));

    _tmdbDio.interceptors.add(LogInterceptor(
      requestBody: false,
      responseBody: true,
      error: true,
    ));
  }

  // ==================== MOVIE ENDPOINTS (TMDB) ====================

  /// Get movies from TMDB with pagination, search, and genre filter
  Future<Map<String, dynamic>> getMovies({
    int page = 1,
    int limit = 20,
    String search = '',
    String genre = '',
  }) async {
    try {
      Response response;

      // ======= SEARCH =======
      if (search.isNotEmpty) {
        response = await _tmdbDio.get(
          '/search/movie',
          queryParameters: {
            'api_key': tmdbApiKey,
            'language': 'en-US',
            'page': page,
            'query': search,
            'include_adult': false,
          },
        );
      }
      // ======= FILTER BY GENRE =======
      else if (genre.isNotEmpty && genre != 'All Genres') {
        // Step 1: Get all genre IDs
        final genreResponse = await _tmdbDio.get(
          '/genre/movie/list',
          queryParameters: {
            'api_key': tmdbApiKey,
            'language': 'en-US',
          },
        );

        final genreList = genreResponse.data['genres'] as List;
        final genreMap = {for (var g in genreList) g['name']: g['id']};
        final genreId = genreMap[genre];
        if (genreId == null) throw Exception('Invalid genre: $genre');

        // Step 2: Get movies by genre
        response = await _tmdbDio.get(
          '/discover/movie',
          queryParameters: {
            'api_key': tmdbApiKey,
            'language': 'en-US',
            'page': page,
            'with_genres': genreId,
          },
        );
      }
      // ======= DEFAULT (POPULAR MOVIES) =======
      else {
        response = await _tmdbDio.get(
          '/movie/popular',
          queryParameters: {
            'api_key': tmdbApiKey,
            'language': 'en-US',
            'page': page,
          },
        );
      }

      final List results = response.data['results'] ?? [];

      final movies = results.map((json) {
        return Movie(
          id: json['id'].toString(),
          title: json['title'] ?? 'Unknown',
          description: json['overview'] ?? '',
          genre: [],
          rating: (json['vote_average'] ?? 0).toDouble(),
          posterUrl: json['poster_path'] != null
              ? 'https://image.tmdb.org/t/p/w500${json['poster_path']}'
              : '',
          duration: 0,
          price: 250,
          showtimes: _generateMockShowtimes(), // ✅ Updated
        );
      }).toList();

      return {
        'movies': movies,
        'totalPages': response.data['total_pages'] ?? 1,
        'currentPage': response.data['page'] ?? 1,
        'total': response.data['total_results'] ?? movies.length,
      };
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Get movie details by ID from TMDB
  Future<Movie> getMovieById(String id) async {
    try {
      final response = await _tmdbDio.get(
        '/movie/$id',
        queryParameters: {
          'api_key': tmdbApiKey,
          'language': 'en-US',
        },
      );

      final data = response.data;

      return Movie(
        id: data['id'].toString(),
        title: data['title'] ?? 'Unknown',
        description: data['overview'] ?? '',
        genre: (data['genres'] as List<dynamic>)
            .map((g) => g['name'].toString())
            .toList(),
        rating: (data['vote_average'] ?? 0).toDouble(),
        posterUrl: data['poster_path'] != null
            ? 'https://image.tmdb.org/t/p/w500${data['poster_path']}'
            : '',
        duration: data['runtime'] ?? 0,
        price: 250,
        showtimes: _generateMockShowtimes(), // ✅ Updated
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Get all available genres from TMDB
  Future<List<String>> getGenres() async {
    try {
      final response = await _tmdbDio.get(
        '/genre/movie/list',
        queryParameters: {
          'api_key': tmdbApiKey,
          'language': 'en-US',
        },
      );

      final genres = response.data['genres'] as List<dynamic>;
      return genres.map((g) => g['name'].toString()).toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ==================== BOOKING ENDPOINTS (BACKEND) ====================

  Future<Booking> createBooking(BookingRequest bookingRequest) async {
    try {
      final response = await _dio.post(
        '/bookings',
        data: bookingRequest.toJson(),
      );

      if (response.data['success'] == true) {
        return Booking.fromJson(response.data['data']);
      } else {
        throw Exception(response.data['message'] ?? 'Failed to create booking');
      }
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<Booking>> getUserBookings(String email) async {
    try {
      final response = await _dio.get('/bookings/user/$email');

      if (response.data['success'] == true) {
        return (response.data['data'] as List)
            .map((json) => Booking.fromJson(json))
            .toList();
      } else {
        throw Exception(response.data['message'] ?? 'Failed to load bookings');
      }
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Booking> getBookingById(String id) async {
    try {
      final response = await _dio.get('/bookings/$id');

      if (response.data['success'] == true) {
        return Booking.fromJson(response.data['data']);
      } else {
        throw Exception(response.data['message'] ?? 'Failed to load booking');
      }
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Booking> confirmPayment(
      String bookingId, {
        String? paymentMethod,
        String? paymentId,
      }) async {
    try {
      final response = await _dio.post(
        '/bookings/$bookingId/payment',
        data: {
          if (paymentMethod != null) 'paymentMethod': paymentMethod,
          if (paymentId != null) 'paymentId': paymentId,
        },
      );

      if (response.data['success'] == true) {
        return Booking.fromJson(response.data['data']);
      } else {
        throw Exception(response.data['message'] ?? 'Payment failed');
      }
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Booking> cancelBooking(String bookingId) async {
    try {
      final response = await _dio.delete('/bookings/$bookingId');

      if (response.data['success'] == true) {
        return Booking.fromJson(response.data['data']);
      } else {
        throw Exception(response.data['message'] ?? 'Failed to cancel booking');
      }
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getAvailableSeats(
      String movieId,
      String showtimeId,
      ) async {
    try {
      final response = await _dio.get('/bookings/seats/$movieId/$showtimeId');

      if (response.data['success'] == true) {
        return {
          'availableSeats': response.data['data']['availableSeats'] ?? 0,
          'bookedSeats': List<String>.from(
            response.data['data']['bookedSeats'] ?? [],
          ),
          'totalSeats': response.data['data']['totalSeats'] ?? 64,
        };
      } else {
        throw Exception(response.data['message'] ?? 'Failed to load seats');
      }
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ==================== ERROR HANDLING ====================

  String _handleError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Connection timeout. Please check your internet connection.';

      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final message = error.response?.data?['message'];

        if (statusCode == 400) {
          return message ?? 'Bad request. Please check your input.';
        } else if (statusCode == 404) {
          return message ?? 'Resource not found.';
        } else if (statusCode == 409) {
          return message ?? 'Conflict. Some seats may already be booked.';
        } else if (statusCode == 500) {
          return 'Server error. Please try again later.';
        }
        return message ?? 'Something went wrong. Please try again.';

      case DioExceptionType.cancel:
        return 'Request cancelled.';

      case DioExceptionType.unknown:
        if (error.message?.contains('SocketException') ?? false) {
          return 'No internet connection. Please check your network.';
        }
        return 'An unexpected error occurred. Please try again.';

      default:
        return 'Something went wrong. Please try again.';
    }
  }

  // ==================== MOCK SHOWTIMES FOR EACH MOVIE ====================
  List<Showtime> _generateMockShowtimes() {
    return [
      Showtime(
        id: 'st1',
        time: '10:00 AM',
        date: DateTime.now(),
        availableSeats: 45,
        bookedSeats: ['A1', 'A2', 'B3'],
      ),
      Showtime(
        id: 'st2',
        time: '2:00 PM',
        date: DateTime.now(),
        availableSeats: 32,
        bookedSeats: ['C1', 'C2'],
      ),
      Showtime(
        id: 'st3',
        time: '6:00 PM',
        date: DateTime.now(),
        availableSeats: 58,
        bookedSeats: [],
      ),
      Showtime(
        id: 'st4',
        time: '9:30 PM',
        date: DateTime.now(),
        availableSeats: 64,
        bookedSeats: [],
      ),
    ];
  }

}

//
// import 'dart:async';
// import 'package:dio/dio.dart';
// import '../models/movie.dart';
// import '../models/booking.dart';
// import '../models/showtime.dart';
//
// class ApiService {
//   static const String baseUrl = 'http://localhost:5000/api';
//   // For Android Emulator: 'http://10.0.2.2:5000/api'
//   // For Production: 'https://your-backend-url.com/api'
//
//   final Dio _dio;
//
//   ApiService() : _dio = Dio(BaseOptions(
//     baseUrl: baseUrl,
//     connectTimeout: const Duration(seconds: 10),
//     receiveTimeout: const Duration(seconds: 10),
//     headers: {
//       'Content-Type': 'application/json',
//       'Accept': 'application/json',
//     },
//   )) {
//     _dio.interceptors.add(LogInterceptor(
//       requestBody: true,
//       responseBody: true,
//       error: true,
//     ));
//   }
//
//   // ==================== MOVIE ENDPOINTS ====================
//
//   /// Get all movies with pagination, search, and filter
//   Future<Map<String, dynamic>> getMovies({
//     int page = 1,
//     int limit = 20,
//     String search = '',
//     String genre = '',
//   }) async {
//     try {
//       final response = await _dio.get('/movies', queryParameters: {
//         'page': page,
//         'limit': limit,
//         if (search.isNotEmpty) 'search': search,
//         if (genre.isNotEmpty && genre != 'All Genres') 'genre': genre,
//       });
//
//       if (response.data['success'] == true) {
//         return {
//           'movies': (response.data['data'] as List)
//               .map((json) => Movie.fromJson(json))
//               .toList(),
//           'totalPages': response.data['totalPages'] ?? 1,
//           'currentPage': response.data['currentPage'] ?? 1,
//           'total': response.data['total'] ?? 0,
//         };
//       } else {
//         throw Exception(response.data['message'] ?? 'Failed to load movies');
//       }
//     } on DioException catch (e) {
//       throw _handleError(e);
//     }
//   }
//
//   /// Get single movie by ID
//   Future<Movie> getMovieById(String id) async {
//     try {
//       final response = await _dio.get('/movies/$id');
//
//       if (response.data['success'] == true) {
//         return Movie.fromJson(response.data['data']);
//       } else {
//         throw Exception(response.data['message'] ?? 'Failed to load movie');
//       }
//     } on DioException catch (e) {
//       throw _handleError(e);
//     }
//   }
//
//   /// Get all available genres
//   Future<List<String>> getGenres() async {
//     try {
//       final response = await _dio.get('/movies/filters/genres');
//
//       if (response.data['success'] == true) {
//         return List<String>.from(response.data['data'] ?? []);
//       } else {
//         throw Exception(response.data['message'] ?? 'Failed to load genres');
//       }
//     } on DioException catch (e) {
//       throw _handleError(e);
//       // Return default genres if API fails
//     }
//   }
//
//   // ==================== BOOKING ENDPOINTS ====================
//
//   /// Create a new booking
//   Future<Booking> createBooking(BookingRequest bookingRequest) async {
//     try {
//       final response = await _dio.post(
//         '/bookings',
//         data: bookingRequest.toJson(),
//       );
//
//       if (response.data['success'] == true) {
//         return Booking.fromJson(response.data['data']);
//       } else {
//         throw Exception(response.data['message'] ?? 'Failed to create booking');
//       }
//     } on DioException catch (e) {
//       throw _handleError(e);
//     }
//   }
//
//   /// Get user bookings by email
//   Future<List<Booking>> getUserBookings(String email) async {
//     try {
//       final response = await _dio.get('/bookings/user/$email');
//
//       if (response.data['success'] == true) {
//         return (response.data['data'] as List)
//             .map((json) => Booking.fromJson(json))
//             .toList();
//       } else {
//         throw Exception(response.data['message'] ?? 'Failed to load bookings');
//       }
//     } on DioException catch (e) {
//       throw _handleError(e);
//     }
//   }
//
//   /// Get booking by ID
//   Future<Booking> getBookingById(String id) async {
//     try {
//       final response = await _dio.get('/bookings/$id');
//
//       if (response.data['success'] == true) {
//         return Booking.fromJson(response.data['data']);
//       } else {
//         throw Exception(response.data['message'] ?? 'Failed to load booking');
//       }
//     } on DioException catch (e) {
//       throw _handleError(e);
//     }
//   }
//
//   /// Confirm payment for a booking
//   Future<Booking> confirmPayment(
//       String bookingId, {
//         String? paymentMethod,
//         String? paymentId,
//       }) async {
//     try {
//       final response = await _dio.post(
//         '/bookings/$bookingId/payment',
//         data: {
//           if (paymentMethod != null) 'paymentMethod': paymentMethod,
//           if (paymentId != null) 'paymentId': paymentId,
//         },
//       );
//
//       if (response.data['success'] == true) {
//         return Booking.fromJson(response.data['data']);
//       } else {
//         throw Exception(response.data['message'] ?? 'Payment failed');
//       }
//     } on DioException catch (e) {
//       throw _handleError(e);
//     }
//   }
//
//   /// Cancel a booking
//   Future<Booking> cancelBooking(String bookingId) async {
//     try {
//       final response = await _dio.delete('/bookings/$bookingId');
//
//       if (response.data['success'] == true) {
//         return Booking.fromJson(response.data['data']);
//       } else {
//         throw Exception(response.data['message'] ?? 'Failed to cancel booking');
//       }
//     } on DioException catch (e) {
//       throw _handleError(e);
//     }
//   }
//
//   /// Get available seats for a showtime
//   Future<Map<String, dynamic>> getAvailableSeats(
//       String movieId,
//       String showtimeId,
//       ) async {
//     try {
//       final response = await _dio.get('/bookings/seats/$movieId/$showtimeId');
//
//       if (response.data['success'] == true) {
//         return {
//           'availableSeats': response.data['data']['availableSeats'] ?? 0,
//           'bookedSeats': List<String>.from(
//             response.data['data']['bookedSeats'] ?? [],
//           ),
//           'totalSeats': response.data['data']['totalSeats'] ?? 64,
//         };
//       } else {
//         throw Exception(response.data['message'] ?? 'Failed to load seats');
//       }
//     } on DioException catch (e) {
//       throw _handleError(e);
//     }
//   }
//
//   // ==================== ERROR HANDLING ====================
//
//   String _handleError(DioException error) {
//     switch (error.type) {
//       case DioExceptionType.connectionTimeout:
//       case DioExceptionType.sendTimeout:
//       case DioExceptionType.receiveTimeout:
//         return 'Connection timeout. Please check your internet connection.';
//
//       case DioExceptionType.badResponse:
//         final statusCode = error.response?.statusCode;
//         final message = error.response?.data?['message'];
//
//         if (statusCode == 400) {
//           return message ?? 'Bad request. Please check your input.';
//         } else if (statusCode == 404) {
//           return message ?? 'Resource not found.';
//         } else if (statusCode == 409) {
//           return message ?? 'Conflict. Some seats may already be booked.';
//         } else if (statusCode == 500) {
//           return 'Server error. Please try again later.';
//         }
//         return message ?? 'Something went wrong. Please try again.';
//
//       case DioExceptionType.cancel:
//         return 'Request cancelled.';
//
//       case DioExceptionType.unknown:
//         if (error.message?.contains('SocketException') ?? false) {
//           return 'No internet connection. Please check your network.';
//         }
//         return 'An unexpected error occurred. Please try again.';
//
//       default:
//         return 'Something went wrong. Please try again.';
//     }
//   }
//
//   // ==================== MOCK DATA (FOR TESTING) ====================
//
//   /// Use this for testing without backend
//   Future<Map<String, dynamic>> getMockMovies({
//     int page = 1,
//     int limit = 20,
//     String search = '',
//     String genre = '',
//   }) async {
//     // Simulate network delay
//     await Future.delayed(const Duration(milliseconds: 500));
//
//     final mockMovies = [
//       Movie(
//         id: '1',
//         title: 'The Elixir',
//         description: 'A mysterious potion holds the key to eternal life...',
//         genre: ['Horror', 'Mystery'],
//         rating: 5.9,
//         posterUrl: 'https://image.tmdb.org/t/p/w500/xDOMC2tJWNqDNqeN2vXEqN0WF4M.jpg',
//         duration: 102,
//         price: 250,
//         showtimes: _generateMockShowtimes(),
//       ),
//       Movie(
//         id: '2',
//         title: 'Black Phone 2',
//         description: 'The nightmare continues in this chilling sequel...',
//         genre: ['Horror', 'Thriller'],
//         rating: 7.1,
//         posterUrl: 'https://image.tmdb.org/t/p/w500/fTBSoGZt7cWbKfYdXZZvpLAO60z.jpg',
//         duration: 115,
//         price: 250,
//         showtimes: _generateMockShowtimes(),
//       ),
//       Movie(
//         id: '3',
//         title: 'Our Fault',
//         description: 'A passionate love story that defies all odds...',
//         genre: ['Romance', 'Drama'],
//         rating: 7.6,
//         posterUrl: 'https://image.tmdb.org/t/p/w500/w6P8FMxYL8FxMgHV64F0mJwTLLw.jpg',
//         duration: 128,
//         price: 250,
//         showtimes: _generateMockShowtimes(),
//       ),
//       Movie(
//         id: '4',
//         title: 'Inside Furioza',
//         description: 'An undercover cop infiltrates a dangerous gang...',
//         genre: ['Action', 'Crime'],
//         rating: 6.6,
//         posterUrl: 'https://image.tmdb.org/t/p/w500/vEw4xvYFKKZNbvQCRNiyxGwcgsy.jpg',
//         duration: 138,
//         price: 300,
//         showtimes: _generateMockShowtimes(),
//       ),
//       Movie(
//         id: '5',
//         title: 'A House of Dynamite',
//         description: 'Explosive action meets gripping suspense...',
//         genre: ['Thriller', 'Action'],
//         rating: 6.5,
//         posterUrl: 'https://image.tmdb.org/t/p/w500/yFPRvUfSICtETu8EgmH4Sw5z5Sp.jpg',
//         duration: 142,
//         price: 300,
//         showtimes: _generateMockShowtimes(),
//       ),
//     ];
//
//     // Apply filters
//     var filtered = mockMovies;
//
//     if (search.isNotEmpty) {
//       filtered = filtered.where((m) =>
//           m.title.toLowerCase().contains(search.toLowerCase())
//       ).toList();
//     }
//
//     if (genre.isNotEmpty && genre != 'All Genres') {
//       filtered = filtered.where((m) =>
//           m.genre.contains(genre)
//       ).toList();
//     }
//
//     return {
//       'movies': filtered,
//       'totalPages': 1,
//       'currentPage': 1,
//       'total': filtered.length,
//     };
//   }
//
//   List<Showtime> _generateMockShowtimes() {
//     return [
//       Showtime(
//         id: 'st1',
//         time: '10:00 AM',
//         date: DateTime.now(),
//         availableSeats: 45,
//         bookedSeats: ['A1', 'A2', 'B3'],
//       ),
//       Showtime(
//         id: 'st2',
//         time: '2:00 PM',
//         date: DateTime.now(),
//         availableSeats: 32,
//         bookedSeats: ['C1', 'C2'],
//       ),
//       Showtime(
//         id: 'st3',
//         time: '6:00 PM',
//         date: DateTime.now(),
//         availableSeats: 58,
//         bookedSeats: [],
//       ),
//       Showtime(
//         id: 'st4',
//         time: '9:30 PM',
//         date: DateTime.now(),
//         availableSeats: 64,
//         bookedSeats: [],
//       ),
//     ];
//   }
// }