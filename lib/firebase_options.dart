import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:io' show Platform;

/// Generated Firebase options.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    if (Platform.isAndroid) return android;
    if (Platform.isIOS) return ios;
    if (Platform.isMacOS) return macos;
    if (Platform.isWindows) return windows;
    if (Platform.isLinux) return linux;
    throw UnsupportedError(
        'DefaultFirebaseOptions are not supported for this platform.');
  }

  // --- Web ---
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyD3pHkMDKWqEqUeCrG3dSt_w_vGSXv6pA8',
    appId: '1:231138537690:web:YOUR_WEB_APP_ID',
    messagingSenderId: '231138537690',
    projectId: 'colocapp-43b73',
    authDomain: 'colocapp-43b73.firebaseapp.com',
    databaseURL: 'https://colocapp-43b73.firebaseio.com',
    storageBucket: 'colocapp-43b73.firebasestorage.app',
    measurementId: 'YOUR_MEASUREMENT_ID',
  );

  // --- Android ---
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyD3pHkMDKWqEqUeCrG3dSt_w_vGSXv6pA8',
    appId: '1:231138537690:android:8fb130c79d1a00c578b5e3',
    messagingSenderId: '231138537690',
    projectId: 'colocapp-43b73',
    databaseURL: 'https://colocapp-43b73.firebaseio.com',
    storageBucket: 'colocapp-43b73.firebasestorage.app',
  );

  // --- iOS ---
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'YOUR_IOS_API_KEY',
    appId: 'YOUR_IOS_APP_ID',
    messagingSenderId: '231138537690',
    projectId: 'colocapp-43b73',
    databaseURL: 'https://colocapp-43b73.firebaseio.com',
    storageBucket: 'colocapp-43b73.firebasestorage.app',
    iosBundleId: 'com.example.coloc_app',
  );

  // --- macOS ---
  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'YOUR_MACOS_API_KEY',
    appId: 'YOUR_MACOS_APP_ID',
    messagingSenderId: '231138537690',
    projectId: 'colocapp-43b73',
    databaseURL: 'https://colocapp-43b73.firebaseio.com',
    storageBucket: 'colocapp-43b73.firebasestorage.app',
    iosBundleId: 'com.example.coloc_app',
  );

  // --- Windows ---
  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'YOUR_WINDOWS_API_KEY',
    appId: 'YOUR_WINDOWS_APP_ID',
    messagingSenderId: '231138537690',
    projectId: 'colocapp-43b73',
    authDomain: 'colocapp-43b73.firebaseapp.com',
    databaseURL: 'https://colocapp-43b73.firebaseio.com',
    storageBucket: 'colocapp-43b73.firebasestorage.app',
  );

  // --- Linux ---
  static const FirebaseOptions linux = FirebaseOptions(
    apiKey: 'YOUR_LINUX_API_KEY',
    appId: 'YOUR_LINUX_APP_ID',
    messagingSenderId: '231138537690',
    projectId: 'colocapp-43b73',
    databaseURL: 'https://colocapp-43b73.firebaseio.com',
    storageBucket: 'colocapp-43b73.firebasestorage.app',
  );
}
