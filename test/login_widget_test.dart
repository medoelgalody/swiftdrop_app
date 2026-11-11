import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:swiftdrop_app/features/auth/presentation/login_screen.dart';

void main() {
  testWidgets('login shows validation errors on empty submit', (t) async {
    await t.pumpWidget(
        const ProviderScope(child: MaterialApp(home: LoginScreen())));
    await t.ensureVisible(find.text('Log in'));
    await t.tap(find.text('Log in'));
    await t.pump();
    expect(find.text('Email is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);
  });

  testWidgets('login rejects a malformed email', (t) async {
    await t.pumpWidget(
        const ProviderScope(child: MaterialApp(home: LoginScreen())));
    await t.enterText(find.byKey(const Key('email')), 'not-an-email');
    await t.enterText(find.byKey(const Key('password')), 'longenough');
    await t.ensureVisible(find.text('Log in'));
    await t.tap(find.text('Log in'));
    await t.pump();
    expect(find.text('Enter a valid email'), findsOneWidget);
  });

  testWidgets('demo button is hidden when mock mode is off', (t) async {
    await t.pumpWidget(
        const ProviderScope(child: MaterialApp(home: LoginScreen())));
    expect(find.text('Continue as Demo User'), findsNothing);
  });
}
