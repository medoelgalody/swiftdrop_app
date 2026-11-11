import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/format.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/localized_text.dart';
import '../../../core/motion/app_motion.dart';
import '../../../core/widgets/app_widgets.dart';
import '../domain/app_notification.dart';
import 'notifications_providers.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(notificationsProvider);
    final unread = ref.watch(unreadNotificationsProvider);
    final notifier = ref.read(notificationsProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (unread > 0)
            IconButton(
              tooltip: context.tr('Mark all as read'),
              onPressed: () {
                HapticFeedback.selectionClick();
                notifier.markAllRead();
              },
              icon: const Icon(Icons.done_all_rounded),
            ),
          if (notifications.isNotEmpty)
            IconButton(
              tooltip: context.tr('Clear all'),
              onPressed: () async {
                final ok = await confirmDialog(
                  context,
                  title: 'Clear notifications?',
                  message: 'All notifications will be removed.',
                  confirmLabel: 'Clear',
                  destructive: true,
                );
                if (ok) {
                  HapticFeedback.mediumImpact();
                  await notifier.clear();
                }
              },
              icon: const Icon(Icons.delete_sweep_outlined),
            ),
        ],
      ),
      body: notifications.isEmpty
          ? EmptyView(
              icon: Icons.notifications_none_rounded,
              title: 'No notifications yet',
              message: 'Order updates and offers will show up here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md, 0, AppSpacing.md, AppSpacing.lg),
              itemCount: notifications.length,
              separatorBuilder: (_, __) =>
                  const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, i) {
                final notification = notifications[i];
                return Reveal(
                  key: ValueKey(notification.id),
                  delay: Duration(milliseconds: (i > 6 ? 6 : i) * 40),
                  child: _NotificationTile(
                    notification: notification,
                    onTap: () => notifier.markRead(notification.id),
                  ),
                );
              },
            ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.notification, required this.onTap});

  final AppNotification notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final (icon, color) = switch (notification.kind) {
      AppNotificationKind.order => (Icons.receipt_long_rounded, AppColors.info),
      AppNotificationKind.offer => (
          Icons.local_offer_outlined,
          AppColors.warning
        ),
      AppNotificationKind.system => (
          Icons.notifications_active_outlined,
          AppColors.brand
        ),
    };
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 42,
          height: 42,
          decoration:
              BoxDecoration(color: color.withAlpha(28), shape: BoxShape.circle),
          child: Icon(icon, color: color, size: 21),
        ),
        const SizedBox(width: 12),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                child: Text(
                  notification.title,
                  style: TextStyle(
                    fontWeight:
                        notification.read ? FontWeight.w600 : FontWeight.w800,
                    color: palette.ink,
                  ),
                ),
              ),
              if (!notification.read)
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                      color: AppColors.brand, shape: BoxShape.circle),
                ),
            ]),
            const SizedBox(height: 3),
            Text(
              notification.body,
              style: TextStyle(color: palette.muted, fontSize: 13),
            ),
            const SizedBox(height: 6),
            Text(
              _relativeTime(notification.createdAt),
              style: TextStyle(color: palette.muted, fontSize: 11),
            ),
          ]),
        ),
      ]),
    );
  }

  String _relativeTime(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours} h ago';
    return formatDateTime(time);
  }
}
