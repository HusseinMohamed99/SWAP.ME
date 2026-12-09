// Firebase options for the Baddilha project (baddilha-4073f).
//
// Android and iOS values come from the registered apps' config files
// (android/app/google-services.json, ios/Runner/GoogleService-Info.plist).
// These are client identifiers, not secrets.
//
// Web values come from the registered Web app config in the Firebase
// console (Project settings > Your apps > Baddilha Web).
// ignore_for_file: lines_longer_than_80_chars, avoid_classes_with_only_static_members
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
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAmExhrdn4OJrPpN6iNmlukO41SBLnKIOE',
    appId: '1:27935882785:web:ed583037b9196c4673ed60',
    messagingSenderId: '27935882785',
    projectId: 'baddilha-4073f',
    authDomain: 'baddilha-4073f.firebaseapp.com',
    storageBucket: 'baddilha-4073f.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBlv4XcQH7zUnUXOyg-s1AksDXwcR0zdnI',
    appId: '1:27935882785:android:f8821664f86c44ea73ed60',
    messagingSenderId: '27935882785',
    projectId: 'baddilha-4073f',
    storageBucket: 'baddilha-4073f.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBGGl9BoSzbBvlnK35Zumt19jmfm1_mFqY',
    appId: '1:27935882785:ios:187c8ced9b5bdef373ed60',
    messagingSenderId: '27935882785',
    projectId: 'baddilha-4073f',
    storageBucket: 'baddilha-4073f.firebasestorage.app',
    iosBundleId: 'com.hsmsoftware.baddilha',
  );

  /// No separate macOS app is registered; macOS reuses the iOS app
  /// config, as it did before this migration.
  static const FirebaseOptions macos = ios;
}
