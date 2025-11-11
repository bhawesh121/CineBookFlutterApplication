
import 'package:flutter/material.dart';

class AppColors {
  // Primary Colors
  static const Color primaryRed = Color(0xFFDC2626);
  static const Color darkBackground = Color(0xFF0A0A0A);
  static const Color cardBackground = Color(0xFF1A1A1A);
  static const Color searchBackground = Color(0xFF2A2A2A);

  // Text Colors
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF9CA3AF);
  static const Color textTertiary = Color(0xFF6B7280);

  // Accent Colors
  static const Color starYellow = Color(0xFFFBBF24);
  static const Color successGreen = Color(0xFF10B981);
  static const Color warningOrange = Color(0xFFF59E0B);
  static const Color errorRed = Color(0xFFEF4444);

  // Seat Colors
  static const Color seatAvailable = Color(0xFF374151);
  static const Color seatSelected = Color(0xFF10B981);
  static const Color seatOccupied = Color(0xFF7F1D1D);

  // Gradient Colors
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFFDC2626), Color(0xFF991B1B)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkGradient = LinearGradient(
    colors: [Color(0xFF0A0A0A), Color(0xFF1A1A1A)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}

class AppSizes {
  // Padding & Margins
  static const double paddingXS = 4.0;
  static const double paddingSM = 8.0;
  static const double paddingMD = 16.0;
  static const double paddingLG = 24.0;
  static const double paddingXL = 32.0;

  // Border Radius
  static const double radiusSM = 4.0;
  static const double radiusMD = 8.0;
  static const double radiusLG = 12.0;
  static const double radiusXL = 16.0;

  // Icon Sizes
  static const double iconSM = 16.0;
  static const double iconMD = 24.0;
  static const double iconLG = 32.0;
  static const double iconXL = 48.0;

  // Font Sizes
  static const double fontXS = 12.0;
  static const double fontSM = 14.0;
  static const double fontMD = 16.0;
  static const double fontLG = 18.0;
  static const double fontXL = 20.0;
  static const double font2XL = 24.0;
  static const double font3XL = 32.0;

  // Card Sizes
  static const double movieCardHeight = 280.0;
  static const double movieCardAspectRatio = 0.58;

  // App Bar
  static const double appBarHeight = 80.0;
  static const double searchBarHeight = 48.0;
}

class AppStrings {
  // App Info
  static const String appName = 'CineBook';
  static const String appTagline = 'Book Your Movie Experience';

  // Navigation
  static const String navHome = 'Home';
  static const String navMyBookings = 'My Bookings';
  static const String navProfile = 'Profile';

  // Search & Filter
  static const String searchHint = 'Search for movies...';
  static const String allGenres = 'All Genres';
  static const String filterByGenre = 'Filter by Genre';

  // Movie Details
  static const String synopsis = 'Synopsis';
  static const String selectShowtime = 'Select Showtime';
  static const String duration = 'Duration';
  static const String rating = 'Rating';
  static const String genre = 'Genre';

  // Booking
  static const String selectSeats = 'Select Seats';
  static const String yourDetails = 'Your Details';
  static const String proceedToPay = 'Proceed to Pay';
  static const String confirmPayment = 'Confirm Payment';
  static const String bookingSuccess = 'Booking Successful!';
  static const String paymentSummary = 'Payment Summary';

  // Form Labels
  static const String fullName = 'Full Name';
  static const String email = 'Email';
  static const String phone = 'Phone Number';

  // Validation Messages
  static const String nameRequired = 'Please enter your name';
  static const String emailRequired = 'Please enter your email';
  static const String emailInvalid = 'Please enter a valid email';
  static const String phoneRequired = 'Please enter your phone number';
  static const String phoneInvalid = 'Please enter a valid 10-digit phone number';
  static const String selectSeatsRequired = 'Please select at least one seat';

  // Seat Status
  static const String available = 'Available';
  static const String selected = 'Selected';
  static const String occupied = 'Occupied';
  static const String soldOut = 'Sold Out';
  static const String fillingFast = 'Filling Fast';

  // Messages
  static const String noMoviesFound = 'No movies found';
  static const String noBookingsYet = 'No bookings yet';
  static const String bookFirstMovie = 'Book your first movie to see it here';
  static const String loadingMovies = 'Loading movies...';
  static const String loadingDetails = 'Loading details...';

  // Error Messages
  static const String errorLoadingMovies = 'Failed to load movies';
  static const String errorLoadingDetails = 'Failed to load movie details';
  static const String errorBooking = 'Failed to create booking';
  static const String errorPayment = 'Payment failed';
  static const String errorNetwork = 'No internet connection';
  static const String errorServer = 'Server error. Please try again later';

  // Success Messages
  static const String bookingConfirmed = 'Your booking has been confirmed!';
  static const String paymentSuccessful = 'Payment successful';
  static const String bookingCancelled = 'Booking cancelled successfully';
}

class AppConstants {
  // API Configuration
  static const String apiBaseUrl = 'http://localhost:5000/api';
  static const Duration apiTimeout = Duration(seconds: 10);

  // Pagination
  static const int moviesPerPage = 20;
  static const int maxMoviesPerPage = 50;

  // Seat Configuration
  static const int totalRows = 8;
  static const int seatsPerRow = 8;
  static const int maxSeatsPerBooking = 10;
  static const int minSeatsPerBooking = 1;

  // Timing
  static const Duration seatLockDuration = Duration(minutes: 5);
  static const Duration debounceDelay = Duration(milliseconds: 500);
  static const Duration animationDuration = Duration(milliseconds: 300);

  // Pricing
  static const double defaultTicketPrice = 250.0;
  static const double premiumTicketPrice = 300.0;

  // Image Placeholders
  static const String placeholderImage = 'assets/images/placeholder.png';

  // Date Formats
  static const String dateFormat = 'MMM dd, yyyy';
  static const String timeFormat = 'hh:mm a';
  static const String dateTimeFormat = 'MMM dd, yyyy • hh:mm a';
}

class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      primaryColor: AppColors.primaryRed,
      scaffoldBackgroundColor: AppColors.darkBackground,
      fontFamily: 'Inter',

      colorScheme: const ColorScheme.dark(
        primary: AppColors.primaryRed,
        secondary: AppColors.primaryRed,
        surface: AppColors.cardBackground,
        background: AppColors.darkBackground,
        error: AppColors.errorRed,
      ),

      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.darkBackground,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: AppColors.textPrimary,
          fontSize: AppSizes.font3XL,
          fontWeight: FontWeight.bold,
        ),
      ),

      cardTheme: CardThemeData(
        color: AppColors.cardBackground,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusLG),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.searchBackground,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMD),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMD),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMD),
          borderSide: const BorderSide(color: AppColors.primaryRed, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMD),
          borderSide: const BorderSide(color: AppColors.errorRed, width: 2),
        ),
        hintStyle: const TextStyle(color: AppColors.textSecondary),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSizes.paddingMD,
          vertical: AppSizes.paddingMD,
        ),
      ),

      textTheme: const TextTheme(
        displayLarge: TextStyle(
          color: AppColors.textPrimary,
          fontSize: AppSizes.font3XL,
          fontWeight: FontWeight.bold,
        ),
        displayMedium: TextStyle(
          color: AppColors.textPrimary,
          fontSize: AppSizes.font2XL,
          fontWeight: FontWeight.bold,
        ),
        displaySmall: TextStyle(
          color: AppColors.textPrimary,
          fontSize: AppSizes.fontXL,
          fontWeight: FontWeight.bold,
        ),
        headlineMedium: TextStyle(
          color: AppColors.textPrimary,
          fontSize: AppSizes.fontLG,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: TextStyle(
          color: AppColors.textPrimary,
          fontSize: AppSizes.fontMD,
        ),
        bodyMedium: TextStyle(
          color: AppColors.textSecondary,
          fontSize: AppSizes.fontSM,
        ),
        bodySmall: TextStyle(
          color: AppColors.textTertiary,
          fontSize: AppSizes.fontXS,
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryRed,
          foregroundColor: AppColors.textPrimary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.paddingLG,
            vertical: AppSizes.paddingMD,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusMD),
          ),
          textStyle: const TextStyle(
            fontSize: AppSizes.fontMD,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primaryRed,
          textStyle: const TextStyle(
            fontSize: AppSizes.fontMD,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      chipTheme: ChipThemeData(
        backgroundColor: AppColors.searchBackground,
        selectedColor: AppColors.primaryRed,
        labelStyle: const TextStyle(color: AppColors.textSecondary),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.paddingMD,
          vertical: AppSizes.paddingSM,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMD),
        ),
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.cardBackground,
        contentTextStyle: const TextStyle(color: AppColors.textPrimary),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMD),
        ),
      ),
    );
  }
}

// Extension methods for convenience
extension BuildContextExtensions on BuildContext {
  ThemeData get theme => Theme.of(this);
  TextTheme get textTheme => Theme.of(this).textTheme;
  ColorScheme get colorScheme => Theme.of(this).colorScheme;

  double get screenWidth => MediaQuery.of(this).size.width;
  double get screenHeight => MediaQuery.of(this).size.height;

  bool get isMobile => screenWidth < 600;
  bool get isTablet => screenWidth >= 600 && screenWidth < 1024;
  bool get isDesktop => screenWidth >= 1024;

  void showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.errorRed : AppColors.successGreen,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}