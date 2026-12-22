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
          'DefaultFirebaseOptions non configuré pour cette plateforme.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCV6ZePYKfJfoV4Kp9mG1XMK-NWnhG5Jpw',
    appId: '1:987483449571:android:b40faf511dc29b6f183dd6',
    messagingSenderId: '987483449571',
    projectId: 'csfm-library-58e5d',
    storageBucket: 'csfm-library-58e5d.firebasestorage.app',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCV6ZePYKfJfoV4Kp9mG1XMK-NWnhG5Jpw',
    appId: '1:987483449571:web:5d4feb8c76f8b625183dd6',
    messagingSenderId: '987483449571',
    projectId: 'csfm-library-58e5d',
    authDomain: 'csfm-library-58e5d.firebaseapp.com',
    storageBucket: 'csfm-library-58e5d.firebasestorage.app',
  );
}
