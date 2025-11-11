// // lib/main.dart
//
// import 'package:flutter/material.dart';
// import 'utils/constants.dart';
// import 'screens/movie_browse_screen.dart';
//
// void main() {
//   runApp(const CineBookApp());
// }
//
// class CineBookApp extends StatelessWidget {
//   const CineBookApp({Key? key}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: AppStrings.appName,
//       debugShowCheckedModeBanner: false,
//       theme: AppTheme.darkTheme,
//       home: const MovieBrowseScreen(),
//     );
//   }
// }
// lib/main.dart - UPDATED

import 'package:flutter/material.dart';
import 'utils/constants.dart';
import 'screens/splash_screen.dart';

void main() {
  runApp(const CineBookApp());
}

class CineBookApp extends StatelessWidget {
  const CineBookApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const SplashScreen(), // Start with splash screen
    );
  }
}
// lib/main.dart
// lib/main.dart
//
// import 'package:flutter/material.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'firebase_options.dart';
// import 'utils/constants.dart';
// import 'screens/movie_browse_screen.dart';
//
// Future<void> main() async {
//   // Ensures Flutter engine is initialized before Firebase
//   WidgetsFlutterBinding.ensureInitialized();
//
//   try {
//     // Initialize Firebase using generated configuration
//     await Firebase.initializeApp(
//       options: DefaultFirebaseOptions.currentPlatform,
//     );
//
//     runApp(const CineBookApp());
//   } catch (e, stack) {
//     // In case Firebase initialization fails, log the error
//     debugPrint('🔥 Firebase initialization failed: $e');
//     debugPrintStack(stackTrace: stack);
//   }
// }
//
// class CineBookApp extends StatelessWidget {
//   const CineBookApp({Key? key}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: AppStrings.appName,
//       debugShowCheckedModeBanner: false,
//       theme: AppTheme.darkTheme,
//       home: const MovieBrowseScreen(),
//     );
//   }
// }
