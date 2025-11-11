import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../models/seat.dart';
import '../models/booking.dart';
import '../utils/constants.dart';
import '../services/booking_storage_service.dart';
import 'movie_browse_screen.dart';
import 'my_bookings_screen.dart';

class PaymentScreen extends StatefulWidget {
  final Movie movie;
  final List<Seat> selectedSeats;
  final String showtime;
  final String name;
  final String email;
  final String phone;

  const PaymentScreen({
    Key? key,
    required this.movie,
    required this.selectedSeats,
    required this.showtime,
    required this.name,
    required this.email,
    required this.phone,
  }) : super(key: key);

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final BookingStorageService _storageService = BookingStorageService();
  String _selectedPaymentMethod = 'UPI';
  bool _isProcessing = false;

  final List<Map<String, dynamic>> _paymentMethods = [
    {'id': 'UPI', 'name': 'UPI Payment', 'icon': Icons.phone_android},
    {'id': 'Card', 'name': 'Credit/Debit Card', 'icon': Icons.credit_card},
    {'id': 'Wallet', 'name': 'Wallet', 'icon': Icons.account_balance_wallet},
    {'id': 'NetBanking', 'name': 'Net Banking', 'icon': Icons.account_balance},
  ];

  void _processPayment() async {
    setState(() => _isProcessing = true);

    // Simulate payment processing
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    // Create booking object
    final booking = Booking(
      id: 'BK${DateTime.now().millisecondsSinceEpoch}',
      movieId: widget.movie.id,
      movieTitle: widget.movie.title,
      moviePosterUrl: widget.movie.posterUrl,
      showtimeId: 'st1',
      showtime: widget.showtime,
      userDetails: UserDetails(
        name: widget.name,
        email: widget.email,
        phone: widget.phone,
      ),
      selectedSeats: widget.selectedSeats.map((s) => s.id).toList(),
      totalAmount: widget.selectedSeats.length * widget.movie.price,
      paymentStatus: 'completed',
      transactionId: 'TXN${DateTime.now().millisecondsSinceEpoch}',
      bookingStatus: 'confirmed',
      bookingDate: DateTime.now(),
    );

    // Save booking to local storage
    try {
      await _storageService.saveBooking(booking);
    } catch (e) {
      print('Error saving booking: $e');
    }

    setState(() => _isProcessing = false);

    // Show success dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Column(
          children: [
            Icon(
              Icons.check_circle,
              color: AppColors.successGreen,
              size: 64,
            ),
            SizedBox(height: 16),
            Text(
              'Booking Successful!',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Your tickets have been booked successfully.',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 16,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.searchBackground,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  _buildInfoRow('Movie', widget.movie.title),
                  const SizedBox(height: 8),
                  _buildInfoRow('Showtime', widget.showtime),
                  const SizedBox(height: 8),
                  _buildInfoRow(
                    'Seats',
                    widget.selectedSeats.map((s) => s.id).join(', '),
                  ),
                  const SizedBox(height: 8),
                  _buildInfoRow('Email', widget.email),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Booking confirmation sent to ${widget.email}',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const MovieBrowseScreen()),
                      (route) => false,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryRed,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Back to Home',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 14,
          ),
        ),
        Flexible(
          child: Text(
            value,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalAmount = widget.selectedSeats.length * widget.movie.price;

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        backgroundColor: AppColors.darkBackground,
        elevation: 0,
        title: Row(
          children: [
            const Icon(Icons.movie, color: AppColors.primaryRed, size: 28),
            const SizedBox(width: 8),
            const Text(
              'CineBook',
              style: TextStyle(
                color: AppColors.primaryRed,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Spacer(),
            TextButton(
              onPressed: () {
                Navigator.popUntil(context, (route) => route.isFirst);
              },
              child: const Text(
                'Home',
                style: TextStyle(color: AppColors.textPrimary),
              ),
            ),
            const SizedBox(width: 16),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const MyBookingsScreen(),
                  ),
                );
              },
              child: const Text(
                'My Bookings',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
          ],
        ),
      ),
      body: Center(
        child: Container(
          width: 700,
          padding: const EdgeInsets.all(40),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Payment',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 32),

                // Order summary
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.cardBackground,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Order Summary',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),
                      _buildSummaryRow('Movie', widget.movie.title),
                      const SizedBox(height: 12),
                      _buildSummaryRow('Showtime', widget.showtime),
                      const SizedBox(height: 12),
                      _buildSummaryRow(
                        'Seats',
                        widget.selectedSeats.map((s) => s.id).join(', '),
                      ),
                      const SizedBox(height: 12),
                      _buildSummaryRow(
                        'Number of Tickets',
                        '${widget.selectedSeats.length}',
                      ),
                      const SizedBox(height: 12),
                      _buildSummaryRow(
                        'Price per Ticket',
                        '₹${widget.movie.price.toInt()}',
                      ),
                      const Divider(
                        color: AppColors.searchBackground,
                        height: 32,
                      ),
                      _buildSummaryRow(
                        'Total Amount',
                        '₹${totalAmount.toInt()}',
                        isTotal: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Payment method selection
                const Text(
                  'Select Payment Method',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),

                ..._paymentMethods.map((method) {
                  final isSelected = _selectedPaymentMethod == method['id'];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: InkWell(
                      onTap: () {
                        setState(() => _selectedPaymentMethod = method['id']);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.cardBackground,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.primaryRed
                                : AppColors.searchBackground,
                            width: 2,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              method['icon'],
                              color: isSelected
                                  ? AppColors.primaryRed
                                  : AppColors.textSecondary,
                              size: 28,
                            ),
                            const SizedBox(width: 16),
                            Text(
                              method['name'],
                              style: TextStyle(
                                color: isSelected
                                    ? AppColors.textPrimary
                                    : AppColors.textSecondary,
                                fontSize: 16,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                            const Spacer(),
                            if (isSelected)
                              const Icon(
                                Icons.check_circle,
                                color: AppColors.primaryRed,
                                size: 24,
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),

                const SizedBox(height: 40),

                // Pay button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isProcessing ? null : _processPayment,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryRed,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: _isProcessing
                        ? const SizedBox(
                      height: 24,
                      width: 24,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 3,
                      ),
                    )
                        : Text(
                      'Pay ₹${totalAmount.toInt()}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: isTotal ? AppColors.textPrimary : AppColors.textSecondary,
            fontSize: isTotal ? 18 : 16,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Flexible(
          child: Text(
            value,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: isTotal ? 20 : 16,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }
}