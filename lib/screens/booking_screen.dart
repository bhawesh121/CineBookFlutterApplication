import 'package:flutter/material.dart';
import 'dart:async';
import '../models/seat.dart';
import '../models/movie.dart';

class BookingScreen extends StatefulWidget {
  final Movie movie;
  final String showtimeId;
  final String showtime;
  final List<String> bookedSeats;

  const BookingScreen({
    Key? key,
    required this.movie,
    required this.showtimeId,
    required this.showtime,
    required this.bookedSeats,
  }) : super(key: key);

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();

  List<List<Seat>> _seats = [];
  List<Seat> _selectedSeats = [];
  bool _isProcessing = false;
  Timer? _lockTimer;
  int _lockTimeRemaining = 0;

  @override
  void initState() {
    super.initState();
    _initializeSeats();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _lockTimer?.cancel();
    super.dispose();
  }

  void _initializeSeats() {
    const rows = 8;
    const cols = 8;
    const rowLabels = ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H'];

    _seats = List.generate(rows, (row) {
      return List.generate(cols, (col) {
        final seatId = '${rowLabels[row]}${col + 1}';
        final isOccupied = widget.bookedSeats.contains(seatId);
        return Seat(
          id: seatId,
          row: rowLabels[row],      // ✅ Added row label
          number: col + 1,          // ✅ Added seat number
          status: isOccupied ? SeatStatus.occupied : SeatStatus.available,
        );
      });
    });
  }


  void _toggleSeat(Seat seat) {
    if (seat.status == SeatStatus.occupied) return;

    setState(() {
      if (seat.status == SeatStatus.selected) {
        seat.status = SeatStatus.available;
        _selectedSeats.remove(seat);
      } else {
        if (_selectedSeats.length >= 10) {
          _showError('Maximum 10 seats allowed per booking');
          return;
        }
        seat.status = SeatStatus.selected;
        _selectedSeats.add(seat);
      }
    });

    // Start lock timer when first seat is selected
    if (_selectedSeats.length == 1 && _lockTimer == null) {
      _startLockTimer();
    } else if (_selectedSeats.isEmpty) {
      _cancelLockTimer();
    }
  }

  void _startLockTimer() {
    _lockTimeRemaining = 300; // 5 minutes
    _lockTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _lockTimeRemaining--;
        if (_lockTimeRemaining <= 0) {
          _cancelLockTimer();
          _clearSelection();
          _showError('Seat selection expired. Please select again.');
        }
      });
    });
  }

  void _cancelLockTimer() {
    _lockTimer?.cancel();
    _lockTimer = null;
    _lockTimeRemaining = 0;
  }

  void _clearSelection() {
    setState(() {
      for (var row in _seats) {
        for (var seat in row) {
          if (seat.status == SeatStatus.selected) {
            seat.status = SeatStatus.available;
          }
        }
      }
      _selectedSeats.clear();
    });
    _cancelLockTimer();
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _proceedToPayment() {
    if (_selectedSeats.isEmpty) {
      _showError('Please select at least one seat');
      return;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _PaymentSheet(
        movie: widget.movie,
        selectedSeats: _selectedSeats,
        name: _nameController.text,
        email: _emailController.text,
        phone: _phoneController.text,
        showtimeId: widget.showtimeId,
        showtime: widget.showtime,
      ),
    );
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final totalPrice = _selectedSeats.length * widget.movie.price;

    return Scaffold(
      backgroundColor: const Color(0xFF0F0F0F),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A1A),
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.movie.title, style: const TextStyle(fontSize: 18)),
            Text(
              widget.showtime,
              style: TextStyle(fontSize: 14, color: Colors.grey[400]),
            ),
          ],
        ),
        actions: [
          if (_lockTimeRemaining > 0)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _lockTimeRemaining < 60 ? Colors.red[900] : Colors.orange[900],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _formatTime(_lockTimeRemaining),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Screen indicator
                  Container(
                    margin: const EdgeInsets.only(bottom: 24),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.grey[800]!, Colors.grey[900]!],
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Center(
                      child: Text(
                        'SCREEN',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  // Seat Grid
                  Column(
                    children: _seats.asMap().entries.map((entry) {
                      final rowIndex = entry.key;
                      final row = entry.value;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 30,
                              child: Text(
                                String.fromCharCode(65 + rowIndex),
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            ...row.map((seat) => _SeatWidget(
                              seat: seat,
                              onTap: () => _toggleSeat(seat),
                            )),
                          ],
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 24),

                  // Legend
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _LegendItem(
                        color: Colors.grey[800]!,
                        label: 'Available',
                      ),
                      _LegendItem(
                        color: Colors.green[700]!,
                        label: 'Selected',
                      ),
                      _LegendItem(
                        color: Colors.red[900]!,
                        label: 'Occupied',
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // User Details Form
                  Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Your Details',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _nameController,
                          style: const TextStyle(color: Colors.white),
                          decoration: _inputDecoration('Full Name', Icons.person),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter your name';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _emailController,
                          style: const TextStyle(color: Colors.white),
                          keyboardType: TextInputType.emailAddress,
                          decoration: _inputDecoration('Email', Icons.email),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter your email';
                            }
                            if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                                .hasMatch(value)) {
                              return 'Please enter a valid email';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _phoneController,
                          style: const TextStyle(color: Colors.white),
                          keyboardType: TextInputType.phone,
                          decoration: _inputDecoration('Phone Number', Icons.phone),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter your phone number';
                            }
                            if (!RegExp(r'^[0-9]{10}$').hasMatch(value)) {
                              return 'Please enter a valid 10-digit phone number';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Bottom Bar
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A1A),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${_selectedSeats.length} Seats',
                        style: TextStyle(
                          color: Colors.grey[400],
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        '₹${totalPrice.toInt()}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isProcessing ? null : _proceedToPayment,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red[700],
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isProcessing
                          ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                          : const Text(
                        'Proceed to Pay',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: Colors.grey[600]),
      prefixIcon: Icon(icon, color: Colors.grey[600]),
      filled: true,
      fillColor: const Color(0xFF2A2A2A),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.red[700]!, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red, width: 2),
      ),
    );
  }
}

class _SeatWidget extends StatelessWidget {
  final Seat seat;
  final VoidCallback onTap;

  const _SeatWidget({required this.seat, required this.onTap});

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (seat.status) {
      case SeatStatus.available:
        color = Colors.grey[800]!;
        break;
      case SeatStatus.selected:
        color = Colors.green[700]!;
        break;
      case SeatStatus.occupied:
        color = Colors.red[900]!;
        break;
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        margin: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Center(
          child: Icon(
            Icons.event_seat,
            size: 16,
            color: seat.status == SeatStatus.occupied
                ? Colors.white.withOpacity(0.5)
                : Colors.white,
          ),
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(color: Colors.grey[400], fontSize: 12),
        ),
      ],
    );
  }
}

class _PaymentSheet extends StatelessWidget {
  final Movie movie;
  final List<Seat> selectedSeats;
  final String name;
  final String email;
  final String phone;
  final String showtimeId;
  final String showtime;

  const _PaymentSheet({
    required this.movie,
    required this.selectedSeats,
    required this.name,
    required this.email,
    required this.phone,
    required this.showtimeId,
    required this.showtime,
  });

  @override
  Widget build(BuildContext context) {
    final totalAmount = selectedSeats.length * movie.price;

    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF1A1A1A),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[700],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Payment Summary',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          _SummaryRow('Movie', movie.title),
          _SummaryRow('Showtime', showtime),
          _SummaryRow('Seats', selectedSeats.map((s) => s.id).join(', ')),
          _SummaryRow('Quantity', '${selectedSeats.length} seats'),
          const Divider(color: Colors.grey),
          _SummaryRow(
            'Total Amount',
            '₹${totalAmount.toInt()}',
            isTotal: true,
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                // Simulate payment success
                Navigator.pop(context);
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    backgroundColor: const Color(0xFF1A1A1A),
                    title: const Text(
                      '🎉 Booking Successful!',
                      style: TextStyle(color: Colors.white),
                    ),
                    content: Text(
                      'Your tickets have been booked successfully.\n\nBooking confirmation sent to $email',
                      style: TextStyle(color: Colors.grey[400]),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('OK'),
                      ),
                    ],
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[700],
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Confirm Payment',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isTotal;

  const _SummaryRow(this.label, this.value, {this.isTotal = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: isTotal ? Colors.white : Colors.grey[400],
              fontSize: isTotal ? 18 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: Colors.white,
              fontSize: isTotal ? 20 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}