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
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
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
    apiKey: 'AIzaSyCa2b3A05MmsAjTQh9lJM9imat5ipqPyi4',
    appId: '1:245183640143:web:150d1c31c410cd2bdbf03a',
    messagingSenderId: '245183640143',
    projectId: 'cetym-db960',
    authDomain: 'cetym-db960.firebaseapp.com',
    storageBucket: 'cetym-db960.firebasestorage.app',
  );
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDUHgvFip_qSld9OJE5d4-CnUBxaMQPZWE',
    appId: '1:245183640143:android:b3d2492d48abd50edbf03a',
    messagingSenderId: '245183640143',
    projectId: 'cetym-db960',
    storageBucket: 'cetym-db960.firebasestorage.app',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBfAKjwJc8jfU3KYEHfAjgBN0r-pZ4C1gg',
    appId: '1:245183640143:ios:557017fcbc8f1e9edbf03a',
    messagingSenderId: '245183640143',
    projectId: 'cetym-db960',
    storageBucket: 'cetym-db960.firebasestorage.app',
    iosBundleId: 'ar.cetym.app.misiones',
  );
}
