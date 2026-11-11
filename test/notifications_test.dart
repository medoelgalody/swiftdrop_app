import 'package:flutter_test/flutter_test.dart';
import 'package:swiftdrop_app/core/localization/app_localizations.dart';
import 'package:swiftdrop_app/core/storage/preferences.dart';
import 'package:swiftdrop_app/features/notifications/data/notifications_repository.dart';
import 'package:swiftdrop_app/features/notifications/presentation/notifications_providers.dart';

void main() {
  test('notification center persists items and read state', () async {
    final prefs = MemoryPreferencesStore();
    final notifier = NotificationsNotifier(NotificationsRepository(prefs));

    expect(notifier.state, hasLength(1));
    expect(notifier.state.single.title, 'Welcome to SwiftDrop');

    await notifier.add(
      title: 'Order placed!',
      body: 'Order SD-1001 from Burger Lab',
    );
    expect(notifier.state, hasLength(2));
    expect(notifier.state.first.title, 'Order placed!');

    await notifier.markAllRead();
    expect(notifier.state.every((n) => n.read), isTrue);

    final restored = NotificationsNotifier(NotificationsRepository(prefs));
    expect(restored.state, hasLength(2));
    expect(restored.state.every((n) => n.read), isTrue);

    await restored.clear();
    expect(restored.state, isEmpty);
    expect(NotificationsRepository(prefs).load(), isEmpty);
  });

  test('localization translates static and interpolated UI strings', () {
    expect(AppLocalizations.translate('Settings', arabic: true), 'الإعدادات');
    expect(
      AppLocalizations.translate('EGP 125.00', arabic: true),
      'ج.م 125.00',
    );
    expect(
      AppLocalizations.translate('Arriving in about 20 min', arabic: true),
      'الوصول خلال حوالي 20 دقيقة',
    );
    expect(
      AppLocalizations.translate('English', arabic: true),
      'English',
    );
  });
}
