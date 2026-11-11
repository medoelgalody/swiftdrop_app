import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:swiftdrop_app/app/app.dart';
import 'package:swiftdrop_app/app/providers.dart';
import 'package:swiftdrop_app/core/storage/preferences.dart';

import 'helpers/test_overrides.dart';

void main() {
  testWidgets('Continue as guest opens the store catalog without an account',
      (tester) async {
    tester.view.physicalSize = const Size(900, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
        ProviderScope(overrides: demoOverrides(), child: const SwiftDropApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('Continue as guest'), findsOneWidget);

    await tester.tap(find.byKey(const Key('guest-login')));
    await tester.pumpAndSettle();

    expect(find.text('Featured stores'), findsOneWidget);
  });

  testWidgets('a saved guest session is restored on launch', (tester) async {
    tester.view.physicalSize = const Size(900, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final prefs = MemoryPreferencesStore({'session.guest': true});

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...demoOverrides(),
          preferencesStoreProvider.overrideWithValue(prefs),
        ],
        child: const SwiftDropApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Featured stores'), findsOneWidget);
  });
}
