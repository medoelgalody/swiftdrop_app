import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:swiftdrop_app/core/widgets/app_widgets.dart';

void main() {
  testWidgets('EmptyView shows its message and runs the action', (t) async {
    var tapped = 0;
    await t.pumpWidget(MaterialApp(
      home: Scaffold(
        body: EmptyView(
          icon: Icons.shopping_bag_outlined,
          title: 'Your cart is empty',
          message: 'Browse stores.',
          actionLabel: 'Browse stores',
          onAction: () => tapped++,
        ),
      ),
    ));
    expect(find.text('Your cart is empty'), findsOneWidget);
    await t.tap(find.text('Browse stores').last);
    expect(tapped, 1);
  });

  testWidgets('ErrorView offers retry', (t) async {
    var retried = 0;
    await t.pumpWidget(MaterialApp(
      home:
          Scaffold(body: ErrorView(message: 'Boom', onRetry: () => retried++)),
    ));
    expect(find.text('Boom'), findsOneWidget);
    await t.tap(find.text('Try again'));
    expect(retried, 1);
  });

  testWidgets('LoadingView shows a progress indicator', (t) async {
    await t.pumpWidget(const MaterialApp(
        home: Scaffold(body: LoadingView(message: 'Loading…'))));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Loading…'), findsOneWidget);
  });
}
