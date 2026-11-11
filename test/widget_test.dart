// Full customer journey driven through the real router and screens, using the
// mock repositories (no network). NOT EXECUTED by the author: the Flutter SDK
// was unavailable when this was written. Run it with `flutter test`.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:swiftdrop_app/app/app.dart';
import 'package:swiftdrop_app/core/mock/demo_data.dart';

import 'helpers/test_overrides.dart';

void main() {
  testWidgets(
      'demo journey: onboarding → login → store → cart → checkout → confirmation → history → tracking',
      (tester) async {
    tester.view.physicalSize = const Size(900, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
        ProviderScope(overrides: demoOverrides(), child: const SwiftDropApp()));
    await tester.pumpAndSettle();

    // Onboarding → login
    expect(find.text('Skip'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);

    // Log in with the demo account
    await tester.enterText(find.byKey(const Key('email')), DemoData.demoEmail);
    await tester.enterText(
        find.byKey(const Key('password')), DemoData.demoPassword);
    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();
    expect(find.text('Featured stores'), findsOneWidget);

    // Stores tab → Burger Lab
    await tester.tap(find.text('Stores'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Burger Lab'));
    await tester.pumpAndSettle();

    // Add a product, open the cart
    await tester.tap(find.byTooltip('Add Classic Smash to cart'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('View cart'));
    await tester.pumpAndSettle();
    expect(find.text('Ordering from Burger Lab'), findsOneWidget);

    // Checkout (form is pre-filled from the demo profile)
    await tester.tap(find.textContaining('Checkout'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Place order'));
    await tester.pumpAndSettle();

    // Confirmation
    expect(find.text('Order placed!'), findsOneWidget);

    // Order history shows the new order
    await tester.tap(find.text('Order history'));
    await tester.pumpAndSettle();
    expect(find.textContaining('SD-1001'), findsOneWidget);

    // Tracking runs to completion (mock timers are short in tests)
    await tester.tap(find.text('Track order'));
    await tester.pump();
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.textContaining('Delivered'), findsWidgets);
  });
}
