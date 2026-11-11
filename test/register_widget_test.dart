import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:swiftdrop_app/features/auth/presentation/register_screen.dart';

void main() {
  testWidgets('register shows validation errors on empty submit', (t) async {
    await t.pumpWidget(
        const ProviderScope(child: MaterialApp(home: RegisterScreen())));
    final button = find.widgetWithText(FilledButton, 'Create account');
    await t.ensureVisible(button);
    await t.tap(button);
    await t.pump();
    expect(find.text('Full name is required'), findsOneWidget);
    expect(find.text('Email is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);
    expect(find.text('Please confirm your password'), findsOneWidget);
  });

  testWidgets('register flags mismatching passwords', (t) async {
    await t.pumpWidget(
        const ProviderScope(child: MaterialApp(home: RegisterScreen())));
    await t.enterText(find.byKey(const Key('reg-name')), 'Test User');
    await t.enterText(find.byKey(const Key('reg-email')), 'test@example.com');
    await t.enterText(find.byKey(const Key('reg-password')), 'Passw0rd!');
    await t.enterText(find.byKey(const Key('reg-confirm')), 'Different1');
    final button = find.widgetWithText(FilledButton, 'Create account');
    await t.ensureVisible(button);
    await t.tap(button);
    await t.pump();
    expect(find.text('Passwords do not match'), findsOneWidget);
  });
}
