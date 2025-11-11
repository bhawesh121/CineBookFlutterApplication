import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/booking.dart';
import '../services/booking_storage_service.dart';
import '../utils/constants.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({Key? key}) : super(key: key);

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  final BookingStorageService _storageService = BookingStorageService();
  List<Booking> _bookings = [];
  List<Booking> _filteredBookings = [];
  bool _isLoading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();

    _loadBookings();  
  }

  Future<void> _loadBookings() async {
    setState(() => _isLoading = true);
    try {
      final bookings = await _storageService.getAllBookings();
      setState(() {
        _bookings = bookings;
        _filteredBookings = bookings;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        context.showSnackBar('Failed to load bookings', isError: true);
      }
    }
  }

  void _filterBookings(String query) {
    setState(() {
      _searchQuery = query.trim().toLowerCase();
      _filteredBookings = _bookings.where((b) {
        return b.userDetails.email.toLowerCase().contains(_searchQuery) ||
            b.movieTitle.toLowerCase().contains(_searchQuery);
      }).toList();
    });
  }

  void _cancelBooking(Booking booking) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        title: const Text("Cancel Booking?", style: TextStyle(color: AppColors.textPrimary)),
        content: const Text(
          "Are you sure you want to cancel this booking?",
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("No", style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Yes, Cancel", style: TextStyle(color: AppColors.primaryRed)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _storageService.deleteBooking(booking.id);
      _loadBookings();
      if (mounted) {
        context.showSnackBar('Booking cancelled successfully!');
      }
    }
  }

  void _showBookingDetails(Booking booking) {
    showDialog(
      context: context,
      builder: (context) => BookingDetailsDialog(booking: booking),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        backgroundColor: AppColors.darkBackground,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'My Bookings',
          style: TextStyle(
            color: AppColors.primaryRed,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primaryRed))
          : Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // 🔍 Search Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: AppColors.searchBackground,
                borderRadius: BorderRadius.circular(8),
              ),
              child: TextField(
                onChanged: _filterBookings,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: const InputDecoration(
                  hintText: 'Search by email or movie title...',
                  hintStyle: TextStyle(color: AppColors.textSecondary),
                  border: InputBorder.none,
                  icon: Icon(Icons.search, color: AppColors.textSecondary),
                ),
              ),
            ),
            const SizedBox(height: 16),

            _filteredBookings.isEmpty
                ? Expanded(child: _buildEmptyState())
                : Expanded(
              child: ListView.builder(
                itemCount: _filteredBookings.length,
                itemBuilder: (context, index) {
                  return _buildBookingCard(_filteredBookings[index]);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.event_busy, size: 70, color: AppColors.textSecondary.withOpacity(0.6)),
          const SizedBox(height: 12),
          Text(
            'No bookings found',
            style: TextStyle(
              color: AppColors.textSecondary.withOpacity(0.8),
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookingCard(Booking booking) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.searchBackground),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 4, offset: const Offset(0, 2))
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.network(
            booking.moviePosterUrl ?? '',
            width: 60,
            height: 90,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stack) => const Icon(Icons.movie, color: AppColors.textSecondary, size: 40),
          ),
        ),
        title: Text(
          booking.movieTitle,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Time: ${booking.showtime}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              Text('Seats: ${booking.seatsFormatted}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              Text('Email: ${booking.userDetails.email}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
            ],
          ),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '₹${booking.totalAmount.toInt()}',
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            TextButton(
              onPressed: () => _cancelBooking(booking),
              style: TextButton.styleFrom(
                backgroundColor: AppColors.primaryRed.withOpacity(0.1),
                foregroundColor: AppColors.primaryRed,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text(
                'Cancel',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        onTap: () => _showBookingDetails(booking),
      ),
    );
  }
}

class BookingDetailsDialog extends StatelessWidget {
  final Booking booking;

  const BookingDetailsDialog({Key? key, required this.booking}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.cardBackground,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Column(
                children: [
                  const Icon(Icons.check_circle, color: AppColors.successGreen, size: 60),
                  const SizedBox(height: 8),
                  Text(
                    booking.movieTitle,
                    style: const TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Booking Successful!',
                    style: TextStyle(color: AppColors.textSecondary.withOpacity(0.8), fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _buildDetailRow('Showtime', booking.showtime),
            _buildDetailRow('Seats', booking.seatsFormatted),
            _buildDetailRow('Email', booking.userDetails.email),
            _buildDetailRow('Total', '₹${booking.totalAmount.toInt()}'),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.center,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryRed,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                ),
                child: const Text('Close', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
          Text(value, style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

// import 'package:flutter/material.dart';
// import '../models/booking.dart';
// import '../utils/constants.dart';
// import '../services/booking_storage_service.dart';
// import 'package:intl/intl.dart';
//
// class MyBookingsScreen extends StatefulWidget {
//   const MyBookingsScreen({Key? key}) : super(key: key);
//
//   @override
//   State<MyBookingsScreen> createState() => _MyBookingsScreenState();
// }
//
// class _MyBookingsScreenState extends State<MyBookingsScreen> {
//   final BookingStorageService _storageService = BookingStorageService();
//   List<Booking> _bookings = [];
//   bool _isLoading = true;
//
//   @override
//   void initState() {
//     super.initState();
//     _loadBookings();
//   }
//
//   Future<void> _loadBookings() async {
//     setState(() => _isLoading = true);
//
//     try {
//       final bookings = await _storageService.getAllBookings();
//       setState(() {
//         _bookings = bookings;
//         _isLoading = false;
//       });
//     } catch (e) {
//       setState(() => _isLoading = false);
//       if (mounted) {
//         context.showSnackBar('Failed to load bookings', isError: true);
//       }
//     }
//   }
//
//   void _showBookingDetails(Booking booking) {
//     showDialog(
//       context: context,
//       builder: (context) => BookingDetailsDialog(booking: booking),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.darkBackground,
//       appBar: AppBar(
//         backgroundColor: AppColors.darkBackground,
//         elevation: 0,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
//           onPressed: () => Navigator.pop(context),
//         ),
//         title: Row(
//           children: [
//             const Icon(Icons.movie, color: AppColors.primaryRed, size: 28),
//             const SizedBox(width: 8),
//             const Text(
//               'CineBook',
//               style: TextStyle(
//                 color: AppColors.primaryRed,
//                 fontSize: 24,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//             const Spacer(),
//             TextButton(
//               onPressed: () => Navigator.pop(context),
//               child: const Text(
//                 'Home',
//                 style: TextStyle(color: AppColors.textSecondary),
//               ),
//             ),
//             const SizedBox(width: 16),
//             Container(
//               padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
//               decoration: BoxDecoration(
//                 color: AppColors.primaryRed,
//                 borderRadius: BorderRadius.circular(8),
//               ),
//               child: const Text(
//                 'My Bookings',
//                 style: TextStyle(
//                   color: Colors.white,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//       body: _isLoading
//           ? const Center(
//         child: CircularProgressIndicator(color: AppColors.primaryRed),
//       )
//           : _bookings.isEmpty
//           ? _buildEmptyState()
//           : _buildBookingsList(),
//     );
//   }
//
//   Widget _buildEmptyState() {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Icon(
//             Icons.confirmation_number_outlined,
//             size: 80,
//             color: AppColors.textSecondary.withOpacity(0.5),
//           ),
//           const SizedBox(height: 16),
//           Text(
//             'No bookings yet',
//             style: TextStyle(
//               color: AppColors.textSecondary.withOpacity(0.7),
//               fontSize: 20,
//             ),
//           ),
//           const SizedBox(height: 8),
//           Text(
//             'Book your first movie to see it here',
//             style: TextStyle(
//               color: AppColors.textSecondary.withOpacity(0.5),
//               fontSize: 14,
//             ),
//           ),
//           const SizedBox(height: 32),
//           ElevatedButton(
//             onPressed: () => Navigator.pop(context),
//             style: ElevatedButton.styleFrom(
//               backgroundColor: AppColors.primaryRed,
//               padding: const EdgeInsets.symmetric(
//                 horizontal: 32,
//                 vertical: 16,
//               ),
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(8),
//               ),
//             ),
//             child: const Text(
//               'Browse Movies',
//               style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildBookingsList() {
//     return SingleChildScrollView(
//       padding: const EdgeInsets.all(24),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             'My Bookings (${_bookings.length})',
//             style: const TextStyle(
//               color: AppColors.textPrimary,
//               fontSize: 28,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//           const SizedBox(height: 24),
//           ListView.builder(
//             shrinkWrap: true,
//             physics: const NeverScrollableScrollPhysics(),
//             itemCount: _bookings.length,
//             itemBuilder: (context, index) {
//               final booking = _bookings[index];
//               return _buildBookingCard(booking);
//             },
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildBookingCard(Booking booking) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 16),
//       decoration: BoxDecoration(
//         color: AppColors.cardBackground,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: AppColors.searchBackground),
//       ),
//       child: Material(
//         color: Colors.transparent,
//         child: InkWell(
//           onTap: () => _showBookingDetails(booking),
//           borderRadius: BorderRadius.circular(12),
//           child: Padding(
//             padding: const EdgeInsets.all(20),
//             child: Row(
//               children: [
//                 // Movie poster
//                 Container(
//                   width: 80,
//                   height: 120,
//                   decoration: BoxDecoration(
//                     borderRadius: BorderRadius.circular(8),
//                     color: AppColors.searchBackground,
//                   ),
//                   child: booking.moviePosterUrl != null
//                       ? ClipRRect(
//                     borderRadius: BorderRadius.circular(8),
//                     child: Image.network(
//                       booking.moviePosterUrl!,
//                       fit: BoxFit.cover,
//                       errorBuilder: (context, error, stackTrace) {
//                         return const Icon(
//                           Icons.movie,
//                           color: AppColors.textSecondary,
//                           size: 40,
//                         );
//                       },
//                     ),
//                   )
//                       : const Icon(
//                     Icons.movie,
//                     color: AppColors.textSecondary,
//                     size: 40,
//                   ),
//                 ),
//                 const SizedBox(width: 20),
//
//                 // Booking info
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         booking.movieTitle,
//                         style: const TextStyle(
//                           color: AppColors.textPrimary,
//                           fontSize: 20,
//                           fontWeight: FontWeight.bold,
//                         ),
//                         maxLines: 1,
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                       const SizedBox(height: 8),
//                       Row(
//                         children: [
//                           const Icon(
//                             Icons.access_time,
//                             color: AppColors.textSecondary,
//                             size: 16,
//                           ),
//                           const SizedBox(width: 4),
//                           Text(
//                             booking.showtime,
//                             style: const TextStyle(
//                               color: AppColors.textSecondary,
//                               fontSize: 14,
//                             ),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 4),
//                       Row(
//                         children: [
//                           const Icon(
//                             Icons.event_seat,
//                             color: AppColors.textSecondary,
//                             size: 16,
//                           ),
//                           const SizedBox(width: 4),
//                           Text(
//                             'Seats: ${booking.seatsFormatted}',
//                             style: const TextStyle(
//                               color: AppColors.textSecondary,
//                               fontSize: 14,
//                             ),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 4),
//                       Row(
//                         children: [
//                           const Icon(
//                             Icons.confirmation_number,
//                             color: AppColors.textSecondary,
//                             size: 16,
//                           ),
//                           const SizedBox(width: 4),
//                           Text(
//                             'Booking ID: ${booking.id.substring(0, 8)}',
//                             style: const TextStyle(
//                               color: AppColors.textSecondary,
//                               fontSize: 12,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
//
//                 // Status and amount
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.end,
//                   children: [
//                     Container(
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 12,
//                         vertical: 6,
//                       ),
//                       decoration: BoxDecoration(
//                         color: booking.isPaid
//                             ? AppColors.successGreen.withOpacity(0.2)
//                             : AppColors.warningOrange.withOpacity(0.2),
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       child: Text(
//                         booking.statusText,
//                         style: TextStyle(
//                           color: booking.isPaid
//                               ? AppColors.successGreen
//                               : AppColors.warningOrange,
//                           fontSize: 12,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ),
//                     const SizedBox(height: 8),
//                     Text(
//                       '₹${booking.totalAmount.toInt()}',
//                       style: const TextStyle(
//                         color: AppColors.textPrimary,
//                         fontSize: 22,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                     const SizedBox(height: 4),
//                     Text(
//                       DateFormat('MMM dd, yyyy').format(booking.bookingDate),
//                       style: const TextStyle(
//                         color: AppColors.textSecondary,
//                         fontSize: 12,
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class BookingDetailsDialog extends StatelessWidget {
//   final Booking booking;
//
//   const BookingDetailsDialog({Key? key, required this.booking})
//       : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return Dialog(
//       backgroundColor: Colors.transparent,
//       child: Container(
//         width: 500,
//         decoration: BoxDecoration(
//           color: AppColors.cardBackground,
//           borderRadius: BorderRadius.circular(16),
//         ),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             // Success icon
//             Container(
//               padding: const EdgeInsets.all(24),
//               child: const Column(
//                 children: [
//                   Icon(
//                     Icons.check_circle,
//                     color: AppColors.successGreen,
//                     size: 64,
//                   ),
//                   SizedBox(height: 16),
//                   Text(
//                     'Booking Successful!',
//                     style: TextStyle(
//                       color: AppColors.textPrimary,
//                       fontSize: 24,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                   SizedBox(height: 8),
//                   Text(
//                     'Your tickets have been booked successfully.',
//                     style: TextStyle(
//                       color: AppColors.textSecondary,
//                       fontSize: 14,
//                     ),
//                     textAlign: TextAlign.center,
//                   ),
//                 ],
//               ),
//             ),
//
//             // Booking details
//             Container(
//               padding: const EdgeInsets.all(24),
//               decoration: BoxDecoration(
//                 color: AppColors.searchBackground,
//                 borderRadius: BorderRadius.circular(8),
//               ),
//               margin: const EdgeInsets.symmetric(horizontal: 24),
//               child: Column(
//                 children: [
//                   _buildDetailRow('Movie', booking.movieTitle),
//                   const SizedBox(height: 12),
//                   _buildDetailRow('Showtime', booking.showtime),
//                   const SizedBox(height: 12),
//                   _buildDetailRow('Seats', booking.seatsFormatted),
//                   const SizedBox(height: 12),
//                   _buildDetailRow('Email', booking.userDetails.email),
//                   const SizedBox(height: 12),
//                   _buildDetailRow(
//                     'Booking ID',
//                     booking.id.substring(0, 12),
//                   ),
//                   const Divider(
//                     color: AppColors.textSecondary,
//                     height: 24,
//                   ),
//                   _buildDetailRow(
//                     'Total Amount',
//                     '₹${booking.totalAmount.toInt()}',
//                     isTotal: true,
//                   ),
//                 ],
//               ),
//             ),
//
//             const SizedBox(height: 16),
//
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 24),
//               child: Text(
//                 'Booking confirmation sent to ${booking.userDetails.email}',
//                 style: const TextStyle(
//                   color: AppColors.textSecondary,
//                   fontSize: 12,
//                 ),
//                 textAlign: TextAlign.center,
//               ),
//             ),
//
//             const SizedBox(height: 24),
//
//             // Back button
//             Padding(
//               padding: const EdgeInsets.all(24),
//               child: SizedBox(
//                 width: double.infinity,
//                 child: ElevatedButton(
//                   onPressed: () => Navigator.pop(context),
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: AppColors.primaryRed,
//                     padding: const EdgeInsets.symmetric(vertical: 14),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                   ),
//                   child: const Text(
//                     'Close',
//                     style: TextStyle(
//                       fontSize: 16,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildDetailRow(String label, String value, {bool isTotal = false}) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Text(
//           label,
//           style: TextStyle(
//             color: isTotal ? AppColors.textPrimary : AppColors.textSecondary,
//             fontSize: isTotal ? 16 : 14,
//             fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
//           ),
//         ),
//         Flexible(
//           child: Text(
//             value,
//             style: TextStyle(
//               color: AppColors.textPrimary,
//               fontSize: isTotal ? 18 : 14,
//               fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
//             ),
//             textAlign: TextAlign.right,
//           ),
//         ),
//       ],
//     );
//   }
// }