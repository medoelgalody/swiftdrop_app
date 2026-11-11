import 'dart:async';

import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/config/app_config.dart';
import '../../../app/providers.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/format.dart';
import '../../../core/localization/localized_text.dart';
import '../../../core/motion/app_motion.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/cards.dart';
import '../../../core/widgets/status_chip.dart';
import '../../notifications/domain/app_notification.dart';
import '../../notifications/presentation/notifications_providers.dart';
import '../../orders/domain/order.dart';
import '../../orders/presentation/order_providers.dart';
import '../../orders/presentation/order_timeline.dart';
import '../../profile/presentation/profile_providers.dart';
import '../domain/tracking.dart';
import 'route_map_view.dart';

final trackingProvider =
    StreamProvider.autoDispose.family<TrackingUpdate, String>(
  (ref, orderId) => ref.watch(trackingRepositoryProvider).watch(orderId),
);

String _headline(OrderStatus s) => switch (s) {
      OrderStatus.placed => 'Order received',
      OrderStatus.confirmed => 'The store confirmed your order',
      OrderStatus.preparing => 'Your order is being prepared',
      OrderStatus.onTheWay => 'Your courier is on the way',
      OrderStatus.delivered => 'Delivered. Enjoy!',
      OrderStatus.cancelled => 'Order cancelled',
    };

class TrackingScreen extends ConsumerWidget {
  const TrackingScreen({super.key, required this.orderId});
  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Keep order history/details in sync when the status changes.
    ref.listen<AsyncValue<TrackingUpdate>>(trackingProvider(orderId),
        (prev, next) {
      final previous = prev?.valueOrNull?.status;
      final s = next.valueOrNull?.status;
      if (s != null && s != previous) {
        HapticFeedback.selectionClick();
        ref.invalidate(ordersProvider);
        ref.invalidate(orderProvider(orderId));
        if (previous != null && ref.read(settingsProvider).orderNotifications) {
          unawaited(ref.read(notificationsProvider.notifier).add(
                title: _headline(s),
                body: 'Order $orderId',
                kind: AppNotificationKind.order,
              ));
        }
      }
    });
    final tracking = ref.watch(trackingProvider(orderId));
    return Scaffold(
      appBar: AppBar(title: Text('Track $orderId')),
      body: tracking.when(
        loading: () =>
            const LoadingView(message: 'Connecting to live tracking…'),
        error: (e, _) => ErrorView(
          message: 'Connection lost. ${errorText(e)}',
          onRetry: () => ref.invalidate(trackingProvider(orderId)),
        ),
        data: (u) => _TrackingBody(update: u),
      ),
    );
  }
}

class _TrackingBody extends StatelessWidget {
  const _TrackingBody({required this.update});
  final TrackingUpdate update;

  @override
  Widget build(BuildContext context) {
    final u = update;
    final c = statusColor(u.status);
    final courier = u.courier;
    return ListView(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.md, 0, AppSpacing.md, AppSpacing.lg),
      children: [
        Reveal(
          child: AppCard(
            child: AnimatedSwitcher(
              duration: AppMotion.base,
              switchInCurve: AppMotion.curve,
              switchOutCurve: Curves.easeIn,
              transitionBuilder: fadeSlideTransition,
              child: Row(
                key: ValueKey(u.status),
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                        color: c.withAlpha(30), shape: BoxShape.circle),
                    child: Icon(statusIcon(u.status), color: c),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_headline(u.status),
                              style: Theme.of(context).textTheme.titleMedium),
                          if (u.etaMinutes != null)
                            Text('Arriving in about ${u.etaMinutes} min',
                                style: TextStyle(
                                    color: context.palette.muted,
                                    fontSize: 13)),
                        ]),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Reveal(
          delay: const Duration(milliseconds: 70),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.card),
            child: SizedBox(
              height: 280,
              child: RouteMapView(
                store: u.storeLocation,
                destination: u.destination,
                courier: u.courierLocation,
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(children: [
          Icon(Icons.update_rounded, size: 16, color: context.palette.muted),
          const SizedBox(width: 4),
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: AnimatedSwitcher(
                duration: AppMotion.fast,
                transitionBuilder: fadeSlideTransition,
                child: Text(
                  'Last updated ${formatSeconds(u.updatedAt)}',
                  key: ValueKey(formatSeconds(u.updatedAt)),
                  style: TextStyle(color: context.palette.muted, fontSize: 13),
                ),
              ),
            ),
          ),
          if (AppConfig.useMock)
            const MetaChip(Icons.science_outlined, 'Simulated',
                color: AppColors.info),
        ]),
        if (courier != null) ...[
          const SectionHeader(title: 'Your courier'),
          Reveal(
            delay: const Duration(milliseconds: 40),
            child: AppCard(
              child: Row(children: [
                CircleAvatar(
                  backgroundColor: AppColors.brand.withAlpha(30),
                  child: const Icon(Icons.two_wheeler_rounded,
                      color: AppColors.brand),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(courier.name,
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                        Text('${courier.vehicle} · ${courier.plate}',
                            style: TextStyle(
                                color: context.palette.muted, fontSize: 13)),
                      ]),
                ),
                MetaChip(Icons.star_rounded, courier.rating.toStringAsFixed(1),
                    color: const Color(0xFFE5A100)),
              ]),
            ),
          ),
        ],
        const SectionHeader(title: 'Progress'),
        Reveal(
          delay: const Duration(milliseconds: 60),
          child: AppCard(child: OrderTimeline(status: u.status)),
        ),
        if (AppConfig.useMock) ...[
          const SizedBox(height: AppSpacing.md),
          Text(
            'Demo feature: tracking is simulated locally. No real courier or location data is used.',
            style: TextStyle(color: context.palette.muted, fontSize: 12),
          ),
        ],
        if (!u.status.isActive) ...[
          const SizedBox(height: AppSpacing.lg),
          FilledButton(
              onPressed: () => context.go('/orders'),
              child: const Text('Back to order history')),
        ],
      ],
    );
  }
}
