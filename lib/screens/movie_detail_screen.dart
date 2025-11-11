
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/movie.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';
import 'seat_selection_screen.dart';
import 'my_bookings_screen.dart';

class MovieDetailScreen extends StatefulWidget {
  final String movieId;

  const MovieDetailScreen({Key? key, required this.movieId}) : super(key: key);

  @override
  State<MovieDetailScreen> createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends State<MovieDetailScreen> {
  final ApiService _apiService = ApiService();
  Movie? _movie;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadMovieDetails();
  }

  Future<void> _loadMovieDetails() async {
    try {
      setState(() => _isLoading = true);

      final result = await _apiService.getMovies();
      final movies = result['movies'] as List<Movie>;
      final movie = movies.firstWhere((m) => m.id == widget.movieId, orElse: () => movies.first);

      setState(() {
        _movie = movie;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  void _navigateToSeatSelection(String showtimeId, String showtime, List<String> bookedSeats) {
    if (_movie == null) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SeatSelectionScreen(
          movie: _movie!,
          showtimeId: showtimeId,
          showtime: showtime,
          bookedSeats: bookedSeats,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: AppColors.darkBackground,
        appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
        body: const Center(child: CircularProgressIndicator(color: AppColors.primaryRed)),
      );
    }

    if (_error != null || _movie == null) {
      return Scaffold(
        backgroundColor: AppColors.darkBackground,
        appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: AppColors.errorRed, size: 64),
              const SizedBox(height: AppSizes.paddingMD),
              Text(AppStrings.errorLoadingDetails, style: TextStyle(color: AppColors.textSecondary.withOpacity(0.7))),
              const SizedBox(height: AppSizes.paddingMD),
              ElevatedButton(onPressed: _loadMovieDetails, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        backgroundColor: AppColors.darkBackground,
        elevation: 0,
        title: Row(
          children: [
            const Icon(Icons.movie, color: AppColors.primaryRed, size: 28),
            const SizedBox(width: 8),
            const Text('CineBook', style: TextStyle(color: AppColors.primaryRed, fontSize: 24, fontWeight: FontWeight.bold)),
            const Spacer(),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Home', style: TextStyle(color: AppColors.textPrimary)),
            ),
            const SizedBox(width: 16),
            TextButton(
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const MyBookingsScreen()));
              },
              child: const Text('My Bookings', style: TextStyle(color: AppColors.textSecondary)),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.paddingLG),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_movie!.title, style: const TextStyle(color: AppColors.textPrimary, fontSize: 32, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(color: AppColors.starYellow, borderRadius: BorderRadius.circular(6)),
                    child: Row(
                      children: [
                        const Icon(Icons.star, size: 18, color: Colors.black),
                        const SizedBox(width: 4),
                        Text(_movie!.rating.toStringAsFixed(1), style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 15)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text('${_movie!.duration} mins', style: const TextStyle(color: AppColors.textSecondary, fontSize: 15)),
                  const SizedBox(width: 16),
                  Text(_movie!.genresFormatted, style: const TextStyle(color: AppColors.textSecondary, fontSize: 15)),
                ],
              ),
              const SizedBox(height: 24),
              const Text('Synopsis', style: TextStyle(color: AppColors.textPrimary, fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Text(_movie!.description, style: const TextStyle(color: AppColors.textSecondary, fontSize: 15, height: 1.6)),
              const SizedBox(height: 32),
              const Text('Select Showtime', style: TextStyle(color: AppColors.textPrimary, fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              ..._movie!.showtimes.map((showtime) => _buildShowtimeCard(showtime)).toList(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShowtimeCard(var showtime) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.searchBackground),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primaryRed.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.access_time, color: AppColors.primaryRed, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(showtime.time, style: const TextStyle(color: AppColors.textPrimary, fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.event_seat, size: 14, color: AppColors.successGreen),
                    const SizedBox(width: 4),
                    Text('${showtime.availableSeats} seats available', style: const TextStyle(color: AppColors.successGreen, fontSize: 14)),
                  ],
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('₹${_movie!.price.toInt()}', style: const TextStyle(color: AppColors.textPrimary, fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: showtime.isAvailable
                    ? () => _navigateToSeatSelection(
                  showtime.id,
                  '${DateFormat('MMM dd').format(showtime.date)} • ${showtime.time}',
                  showtime.bookedSeats,
                )
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryRed,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                child: const Text('Book', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}