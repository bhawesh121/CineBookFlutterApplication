import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/booking.dart';

class BookingStorageService {
  static const _key = 'user_bookings';

  Future<List<Booking>> getAllBookings() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getStringList(_key) ?? [];
    return data.map((e) => Booking.fromJson(jsonDecode(e))).toList();
  }

  Future<void> saveBooking(Booking booking) async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getStringList(_key) ?? [];
    data.add(jsonEncode(booking.toJson()));
    await prefs.setStringList(_key, data);
  }

  Future<void> deleteBooking(String bookingId) async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getStringList(_key) ?? [];
    data.removeWhere((e) {
      final b = Booking.fromJson(jsonDecode(e));
      return b.id == bookingId;
    });
    await prefs.setStringList(_key, data);
  }

  Future<Booking?> getBookingById(String bookingId) async {
    final bookings = await getAllBookings();
    try {
      return bookings.firstWhere((b) => b.id == bookingId);
    } catch (_) {
      return null;
    }
  }

  Future<void> clearAllBookings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
