// File generated for TripBro from Firebase project paisaday-7c6da.
// ignore_for_file: type=lint
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for TripBro (Android / iOS / Web).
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
        return ios;
      default:
        return web;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDizsAZSLHqTmhPnat2bBTWA-TBITq7rHc',
    appId: '1:261124756055:web:174d8b22f2626c75128912',
    messagingSenderId: '261124756055',
    projectId: 'paisaday-7c6da',
    authDomain: 'paisaday-7c6da.firebaseapp.com',
    storageBucket: 'paisaday-7c6da.firebasestorage.app',
    measurementId: 'G-V58CLK1QY8',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyD-mvvClvA4eHSvqu6YCQCii4he7dN6kbE',
    appId: '1:261124756055:android:60ba1f1613b0fcf6128912',
    messagingSenderId: '261124756055',
    projectId: 'paisaday-7c6da',
    storageBucket: 'paisaday-7c6da.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDWMmuZ9_MzKmcWhi9enMg0YtRAebfHVJA',
    appId: '1:261124756055:ios:92ce07d8bca90759128912',
    messagingSenderId: '261124756055',
    projectId: 'paisaday-7c6da',
    storageBucket: 'paisaday-7c6da.firebasestorage.app',
    iosClientId: '261124756055-bne9g7h67rmqnkhvqdsd31430m035161.apps.googleusercontent.com',
    iosBundleId: 'com.tripbro.tripbro',
  );
}
