import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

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
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyC7vbSRcifW_j70X6oXi32E2rW2BmrEdBw',
    appId: '1:17733804206:web:77d06ebc02ca361eb30d3f',
    messagingSenderId: '17733804206',
    projectId: 'reading-club-79239',
    authDomain: 'reading-club-79239.firebaseapp.com',
    storageBucket: 'reading-club-79239.firebasestorage.app',
    measurementId: 'G-K41YXVHLK9',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAB3BaA11qN5bb3avFbtJoTrvx9dTzes04',
    appId: '1:17733804206:android:71485150326d2914b30d3f',
    messagingSenderId: '17733804206',
    projectId: 'reading-club-79239',
    storageBucket: 'reading-club-79239.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAS492XLRrW-HA4v4y2OitosWNC-b2r-tI',
    appId: '1:17733804206:ios:c69e3c000a14e154b30d3f',
    messagingSenderId: '17733804206',
    projectId: 'reading-club-79239',
    storageBucket: 'reading-club-79239.firebasestorage.app',
    iosBundleId: 'com.example.readingClub',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyAS492XLRrW-HA4v4y2OitosWNC-b2r-tI',
    appId: '1:17733804206:ios:c69e3c000a14e154b30d3f',
    messagingSenderId: '17733804206',
    projectId: 'reading-club-79239',
    storageBucket: 'reading-club-79239.firebasestorage.app',
    iosBundleId: 'com.example.readingClub',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyC7vbSRcifW_j70X6oXi32E2rW2BmrEdBw',
    appId: '1:17733804206:web:d854e4faca1446a3b30d3f',
    messagingSenderId: '17733804206',
    projectId: 'reading-club-79239',
    authDomain: 'reading-club-79239.firebaseapp.com',
    storageBucket: 'reading-club-79239.firebasestorage.app',
    measurementId: 'G-CT5C8CNL0R',
  );

}