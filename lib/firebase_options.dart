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
    apiKey: 'AIzaSyCxLz79UjdHkGPo0__RxNIM5IQZeNTbTxc',
    appId: '1:48967514594:web:4476ddc073d5281e0821bb',
    messagingSenderId: '48967514594',
    projectId: 'myarena2025',
    authDomain: 'myarena2025.firebaseapp.com',
    storageBucket: 'myarena2025.firebasestorage.app',
    measurementId: 'G-TLJVNSL7JC',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDluD6_ChqFIfRT-Fj6m-NiI8eHgpzYfoQ',
    appId: '1:48967514594:android:62b0d434ba0233870821bb',
    messagingSenderId: '48967514594',
    projectId: 'myarena2025',
    storageBucket: 'myarena2025.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDT57z0JYGXwXk9LIKLRhE_xz5mkM0X0LM',
    appId: '1:48967514594:ios:f0285050cf1918e90821bb',
    messagingSenderId: '48967514594',
    projectId: 'myarena2025',
    storageBucket: 'myarena2025.firebasestorage.app',
    iosBundleId: 'com.example.provaDart',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyDT57z0JYGXwXk9LIKLRhE_xz5mkM0X0LM',
    appId: '1:48967514594:ios:f0285050cf1918e90821bb',
    messagingSenderId: '48967514594',
    projectId: 'myarena2025',
    storageBucket: 'myarena2025.firebasestorage.app',
    iosBundleId: 'com.example.provaDart',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyCxLz79UjdHkGPo0__RxNIM5IQZeNTbTxc',
    appId: '1:48967514594:web:4476ddc073d5281e0821bb',
    messagingSenderId: '48967514594',
    projectId: 'myarena2025',
    authDomain: 'myarena2025.firebaseapp.com',
    storageBucket: 'myarena2025.firebasestorage.app',
    measurementId: 'G-TLJVNSL7JC',
  );
}
