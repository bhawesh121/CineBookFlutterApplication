import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../models/seat.dart';
import '../utils/constants.dart';
import 'booking_details_screen.dart';
import 'my_bookings_screen.dart';

class SeatSelectionScreen extends StatefulWidget {
  final Movie movie;
  final String showtimeId;
  final String showtime;
  final List<String> bookedSeats;

  const SeatSelectionScreen({
    Key? key,
    required this.movie,
    required this.showtimeId,
    required this.showtime,
    required this.bookedSeats,
  }) : super(key: key);

  @override
  State<SeatSelectionScreen> createState() => _SeatSelectionScreenState();
}

class _SeatSelectionScreenState extends State<SeatSelectionScreen> {
  List<List<Seat>> _seats = [];
  String? _selectedShowtime;

  final List<String> _showtimes = ['10:00 AM', '1:00 PM', '4:00 PM', '7:00 PM', '10:00 PM'];

  @override
  void initState() {
    super.initState();
    _selectedShowtime = _showtimes[0];
    _initializeSeats();
  }

  void _initializeSeats() {
    _seats = SeatLayout.generateSeats(bookedSeats: widget.bookedSeats);
  }

  void _toggleSeat(Seat seat) {
    if (seat.status == SeatStatus.occupied) return;

    setState(() {
      if (seat.status == SeatStatus.selected) {
        seat.status = SeatStatus.available;
      } else {
        final selectedCount = SeatLayout.countSelectedSeats(_seats);
        if (selectedCount >= AppConstants.maxSeatsPerBooking) {
          context.showSnackBar('Maximum ${AppConstants.maxSeatsPerBooking} seats allowed', isError: true);
          return;
        }
        seat.status = SeatStatus.selected;
      }
    });
  }

  void _proceedToBooking() {
    final selectedSeats = SeatLayout.getSelectedSeats(_seats);

    if (selectedSeats.isEmpty) {
      context.showSnackBar('Please select at least one seat', isError: true);
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BookingDetailsScreen(
          movie: widget.movie,
          selectedSeats: selectedSeats,
          showtime: _selectedShowtime ?? _showtimes[0],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedSeats = SeatLayout.getSelectedSeats(_seats);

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
              onPressed: () {
                Navigator.popUntil(context, (route) => route.isFirst);
              },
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
          padding: const EdgeInsets.symmetric(horizontal: 80, vertical: 40),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 250,
                height: 350,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  image: DecorationImage(image: NetworkImage(widget.movie.posterUrl), fit: BoxFit.cover),
                ),
              ),
              const SizedBox(width: 60),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.movie.title, style: const TextStyle(color: AppColors.textPrimary, fontSize: 32, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text('Genre: ${widget.movie.genre.join(', ').toUpperCase()}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 14)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.star, color: AppColors.starYellow, size: 20),
                        const SizedBox(width: 4),
                        Text('${widget.movie.rating}/10', style: const TextStyle(color: AppColors.starYellow, fontSize: 16, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text('Duration: ${widget.movie.duration} minutes', style: const TextStyle(color: AppColors.textSecondary, fontSize: 14)),
                    const SizedBox(height: 32),
                    const Text('Select Showtime', style: TextStyle(color: AppColors.textPrimary, fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: _showtimes.map((time) {
                        final isSelected = _selectedShowtime == time;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedShowtime = time),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                            decoration: BoxDecoration(
                              color: isSelected ? AppColors.primaryRed : Colors.transparent,
                              border: Border.all(color: isSelected ? AppColors.primaryRed : AppColors.textSecondary, width: 2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(time, style: TextStyle(color: isSelected ? Colors.white : AppColors.textPrimary, fontWeight: FontWeight.bold)),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 32),
                    Row(
                      children: [
                        _buildLegendItem(AppColors.seatAvailable, 'Available'),
                        const SizedBox(width: 24),
                        _buildLegendItem(AppColors.primaryRed, 'Selected'),
                        const SizedBox(width: 24),
                        _buildLegendItem(AppColors.seatOccupied, 'Occupied'),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [AppColors.textSecondary.withOpacity(0.3), AppColors.textSecondary.withOpacity(0.1)]),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Center(child: Text('SCREEN', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, letterSpacing: 4))),
                    ),
                    const SizedBox(height: 32),
                    Center(
                      child: Column(
                        children: _seats.asMap().entries.map((entry) {
                          final rowIndex = entry.key;
                          final row = entry.value;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  width: 40,
                                  child: Text(
                                    String.fromCharCode(65 + rowIndex),
                                    style: const TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.bold, fontSize: 18),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                                ...row.map((seat) => _buildSeat(seat)),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 40),
                    if (selectedSeats.isNotEmpty)
                      Center(
                        child: SizedBox(
                          width: 400,
                          child: ElevatedButton(
                            onPressed: _proceedToBooking,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryRed,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: Text('Continue (${selectedSeats.length} ${selectedSeats.length == 1 ? 'seat' : 'seats'})', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 24, height: 24, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4))),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 14)),
      ],
    );
  }

  Widget _buildSeat(Seat seat) {
    Color color;
    switch (seat.status) {
      case SeatStatus.available:
        color = AppColors.seatAvailable;
        break;
      case SeatStatus.selected:
        color = AppColors.primaryRed;
        break;
      case SeatStatus.occupied:
        color = AppColors.seatOccupied;
        break;
    }

    return GestureDetector(
      onTap: () => _toggleSeat(seat),
      child: Container(
        width: 45,
        height: 45,
        margin: const EdgeInsets.all(4),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(6)),
        child: Center(
          child: Text(
            seat.id,
            style: TextStyle(
              color: seat.isOccupied ? Colors.white.withOpacity(0.5) : Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}

