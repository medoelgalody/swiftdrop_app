import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../data/notifications_repository.dart';
import '../domain/app_notification.dart';

final notificationsRepositoryProvider = Provider<NotificationsRepository>(
  (ref) => NotificationsRepository(ref.watch(preferencesStoreProvider)),
);

class NotificationsNotifier extends StateNotifier<List<AppNotification>> {
  NotificationsNotifier(this._repository) : super(_repository.load());

  final NotificationsRepository _repository;
  int _sequence = 0;

  Future<void> add({
    required String title,
    required String body,
    AppNotificationKind kind = AppNotificationKind.system,
  }) async {
    final now = DateTime.now();
    final item = AppNotification(
      id: 'n-${now.microsecondsSinceEpoch}-${_sequence++}',
      title: title,
      body: body,
      createdAt: now,
      kind: kind,
    );
    final next = [item, ...state];
    state = next;
    await _repository.save(next);
  }

  Future<void> addTest() => add(
        title: 'Test notification',
        body: 'This is a sample notification from SwiftDrop.',
      );

  Future<void> markRead(String id) async {
    if (!state.any((n) => n.id == id && !n.read)) return;
    final next = [
      for (final n in state) n.id == id ? n.copyWith(read: true) : n,
    ];
    state = next;
    await _repository.save(next);
  }

  Future<void> markAllRead() async {
    if (!state.any((n) => !n.read)) return;
    final next = [for (final n in state) n.copyWith(read: true)];
    state = next;
    await _repository.save(next);
  }

  Future<void> clear() async {
    state = const [];
    await _repository.save(const []);
  }

  Future<void> reset() async {
    state = const [];
    await _repository.reset();
  }
}

final notificationsProvider =
    StateNotifierProvider<NotificationsNotifier, List<AppNotification>>(
  (ref) => NotificationsNotifier(ref.watch(notificationsRepositoryProvider)),
);

final unreadNotificationsProvider = Provider<int>(
  (ref) => ref
      .watch(notificationsProvider)
      .where((notification) => !notification.read)
      .length,
);
