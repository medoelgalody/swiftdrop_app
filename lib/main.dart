import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/providers.dart';
import 'core/firebase/firebase_bootstrap.dart';
import 'core/storage/preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Must finish before any FirebaseAuth / GoogleSignIn call. Failures are
  // contained so the rest of the app can still boot.
  await FirebaseBootstrap.initialize();

  final preferences = MemoryPreferencesStore();

  runApp(
    ProviderScope(
      overrides: [preferencesStoreProvider.overrideWithValue(preferences)],
      child: const SwiftDropApp(),
    ),
  );
}
