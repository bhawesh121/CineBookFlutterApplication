// lib/firebase_options.dart

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for your Firebase project.
/// Replace the placeholder values with your real Firebase config.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'YOUR_WEB_API_KEY',
    appId: 'YOUR_WEB_APP_ID',
    messagingSenderId: 'YOUR_SENDER_ID',
    projectId: 'moviebooking-f620e',
    authDomain: 'YOUR_AUTH_DOMAIN.firebaseapp.com',
    storageBucket: 'moviebooking-f620e.appspot.com',
    measurementId: 'YOUR_MEASUREMENT_ID',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'YOUR_ANDROID_API_KEY',
    appId: 'YOUR_ANDROID_APP_ID',
    messagingSenderId: 'YOUR_SENDER_ID',
    projectId: 'moviebooking-f620e',
    storageBucket: 'moviebooking-f620e.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'YOUR_IOS_API_KEY',
    appId: 'YOUR_IOS_APP_ID',
    messagingSenderId: 'YOUR_SENDER_ID',
    projectId: 'moviebooking-f620e',
    storageBucket: 'moviebooking-f620e.appspot.com',
    iosBundleId: 'com.example.moviebooking',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'YOUR_MAC_API_KEY',
    appId: 'YOUR_MAC_APP_ID',
    messagingSenderId: 'YOUR_SENDER_ID',
    projectId: 'moviebooking-f620e',
    storageBucket: 'moviebooking-f620e.appspot.com',
    iosBundleId: 'com.example.moviebooking',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'YOUR_WINDOWS_API_KEY',
    appId: 'YOUR_WINDOWS_APP_ID',
    messagingSenderId: 'YOUR_SENDER_ID',
    projectId: 'moviebooking-f620e',
    storageBucket: 'moviebooking-f620e.appspot.com',
  );
}
// TODO Implement this library.