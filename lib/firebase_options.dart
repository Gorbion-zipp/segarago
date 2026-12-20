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
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions belum dikonfigurasi untuk platform ini.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyC8GIHP8uzObYibO-xzeXDjnlOTSKsjPI8',
    appId: '1:651807707975:web:1d175188e0bcde98af7262',
    messagingSenderId: '651807707975',
    projectId: 'segarago',
    authDomain: 'segarago.firebaseapp.com',
    storageBucket: 'segarago.firebasestorage.app',
    measurementId: 'G-JPDR0Z8B28',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDT_xRRzGcrekTz_C6hfJpBtaYxBFLxZxU',
    appId: '1:651807707975:android:5bfe10074145c8d3af7262',
    messagingSenderId: '651807707975',
    projectId: 'segarago',
    storageBucket: 'segarago.firebasestorage.app',
  );
}
