// This file is a stub so the project compiles after you add FlutterFire config.
// Replace this file with the generated one from:
//   flutterfire configure
//
// ignore_for_file: constant_identifier_names

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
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
        return linux;
      default:
        return android;
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCF1r2U8aBOUshcLhLl_ecU1Ps57HGfdKY',
    appId: '1:403988068294:android:0abc65a8d879e6a270e4c7',
    messagingSenderId: '403988068294',
    projectId: 'baiktra-57516',
    storageBucket: 'baiktra-57516.firebasestorage.app',
  );

  // NOTE: Put your real FirebaseOptions here.

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'REPLACE_ME',
    appId: 'REPLACE_ME',
    messagingSenderId: 'REPLACE_ME',
    projectId: 'REPLACE_ME',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'REPLACE_ME',
    appId: 'REPLACE_ME',
    messagingSenderId: 'REPLACE_ME',
    projectId: 'REPLACE_ME',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyD5jdrXkdWvJLt0_caGZygnm-4kF7a-QnE',
    appId: '1:403988068294:web:d108e1e5d25e3f8270e4c7',
    messagingSenderId: '403988068294',
    projectId: 'baiktra-57516',
    authDomain: 'baiktra-57516.firebaseapp.com',
    storageBucket: 'baiktra-57516.firebasestorage.app',
    measurementId: 'G-53S8B0RHPP',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyD5jdrXkdWvJLt0_caGZygnm-4kF7a-QnE',
    appId: '1:403988068294:web:85e8226341219fec70e4c7',
    messagingSenderId: '403988068294',
    projectId: 'baiktra-57516',
    authDomain: 'baiktra-57516.firebaseapp.com',
    storageBucket: 'baiktra-57516.firebasestorage.app',
    measurementId: 'G-MZF4TWKTLW',
  );

  static const FirebaseOptions linux = FirebaseOptions(
    apiKey: 'REPLACE_ME',
    appId: 'REPLACE_ME',
    messagingSenderId: 'REPLACE_ME',
    projectId: 'REPLACE_ME',
  );
}