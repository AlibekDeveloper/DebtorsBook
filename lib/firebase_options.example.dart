// Placeholder Firebase configuration.
//
// Copy this file to `lib/firebase_options.dart` (prod) and
// `lib/firebase_options_demo.dart` (demo) so the project compiles,
// or (recommended) generate the real one with:
//   dart pub global activate flutterfire_cli
//   flutterfire configure
// Both copies are gitignored.
// ignore_for_file: type=lint
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
        return ios;
      default:
        return android;
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'REPLACE_ME',
    appId: '1:000000000000:android:0000000000000000000000',
    messagingSenderId: '000000000000',
    projectId: 'replace-me',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'REPLACE_ME',
    appId: '1:000000000000:ios:0000000000000000000000',
    messagingSenderId: '000000000000',
    projectId: 'replace-me',
    iosBundleId: 'uz.qarzdorlar.app',
  );
}
