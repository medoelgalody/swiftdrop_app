import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:swiftdrop_app/app/providers.dart';
import 'package:swiftdrop_app/core/mock/demo_data.dart';
import 'package:swiftdrop_app/core/mock/mock_backend.dart';
import 'package:swiftdrop_app/core/storage/preferences.dart';
import 'package:swiftdrop_app/features/profile/data/mock_profile_repository.dart';
import 'package:swiftdrop_app/features/profile/data/profile_photo_store.dart';
import 'package:swiftdrop_app/features/profile/data/profile_store.dart';
import 'package:swiftdrop_app/features/profile/data/settings_repository.dart';
import 'package:swiftdrop_app/features/profile/domain/app_settings.dart';
import 'package:swiftdrop_app/features/profile/domain/profile.dart';
import 'package:swiftdrop_app/features/profile/presentation/profile_providers.dart';
import 'package:swiftdrop_app/features/profile/presentation/settings_screen.dart';

void main() {
  test('settings survive a new repository instance', () async {
    final prefs = MemoryPreferencesStore();
    final notifier = SettingsNotifier(SettingsRepository(prefs));

    expect(notifier.state, const AppSettings());

    const changed = AppSettings(
      orderNotifications: false,
      promotionalOffers: true,
      darkMode: true,
      language: AppLanguage.arabic,
    );
    await notifier.save(changed);

    expect(notifier.state, changed);
    expect(SettingsRepository(prefs).load(), changed);

    await notifier.reset();
    expect(SettingsRepository(prefs).load(), const AppSettings());
  });

  test('phone and delivery location survive a repository restart', () async {
    final prefs = MemoryPreferencesStore();
    final repo = MockProfileRepository(
      MockBackend(),
      store: ProfileStore(prefs),
      latency: Duration.zero,
    );

    const updated = UserProfile(
      fullName: 'Demo Customer',
      email: DemoData.demoEmail,
      phone: '01234567890',
      street: '12 Nile Street',
      building: 'Flat 7',
      city: 'Alexandria',
    );
    await repo.updateProfile(updated);

    // A brand-new backend simulates the next app launch.
    final restarted = MockProfileRepository(
      MockBackend(),
      store: ProfileStore(prefs),
      latency: Duration.zero,
    );
    final restored = await restarted.getProfile();
    expect(restored.phone, '01234567890');
    expect(restored.street, '12 Nile Street');
    expect(restored.building, 'Flat 7');
    expect(restored.city, 'Alexandria');
  });

  test('profile photos round-trip per account', () async {
    final store = ProfilePhotoStore(MemoryPreferencesStore());
    final bytes = Uint8List.fromList([1, 2, 3, 4, 5]);

    expect(store.read('demo@swiftdrop.app'), isNull);
    await store.save('Demo@SwiftDrop.app', bytes);

    expect(store.read('demo@swiftdrop.app'), orderedEquals(bytes));
    expect(store.read('other@swiftdrop.app'), isNull);

    await store.clearAll();
    expect(store.read('demo@swiftdrop.app'), isNull);
  });

  testWidgets('settings screen saves the toggled preferences', (tester) async {
    final prefs = MemoryPreferencesStore();
    tester.view.physicalSize = const Size(900, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [preferencesStoreProvider.overrideWithValue(prefs)],
        child: const MaterialApp(home: SettingsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Preferences are saved on this device.'), findsOneWidget);

    await tester.tap(find.text('Order notifications'));
    await tester.pumpAndSettle();
    expect(find.text('You have unsaved changes.'), findsOneWidget);

    await tester.tap(find.text('Save settings'));
    await tester.pumpAndSettle();

    expect(find.text('Settings saved.'), findsOneWidget);
    expect(SettingsRepository(prefs).load().orderNotifications, isFalse);
  });
}
