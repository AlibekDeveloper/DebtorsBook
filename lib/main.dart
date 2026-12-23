import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart' show appFlavor;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/app_environment.dart';
import 'firebase_options.dart' as prod;
import 'firebase_options_demo.dart' as demo;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: switch (environmentFor(appFlavor)) {
      AppEnvironment.prod => prod.DefaultFirebaseOptions.currentPlatform,
      AppEnvironment.demo => demo.DefaultFirebaseOptions.currentPlatform,
    },
  );
  // Keep working without internet; writes sync when the network returns.
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );
  runApp(const ProviderScope(child: QarzdorlarApp()));
}
