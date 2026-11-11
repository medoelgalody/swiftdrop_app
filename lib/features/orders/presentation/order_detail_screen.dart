import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/config/app_config.dart';
import '../../../app/providers.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/format.dart';
import '../../../core/localization/localized_text.dart';
import '../../../core/motion/app_motion.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/art.dart';
import '../../../core/widgets/status_chip.dart';
import '../../notifications/domain/app_notification.dart';
import '../../notifications/presentation/notifications_providers.dart';
import '../../profile/presentation/profile_providers.dart';
import '../domain/order.dart';
import 'order_providers.dart';
import 'order_timeline.dart';

class OrderDetailScreen extends ConsumerWidget {
  const OrderDetailScreen({super.key, required this.orderId});
  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderAsync = ref.watch(orderProvider(orderId));
    return Scaffold(
      appBar: AppBar(title: Text('Order $orderId')),
      body: orderAsync.view(
        loadingMessage: 'Loading order…',
        onRetry: () => ref.invalidate(orderProvider(orderId)),
        data: (order) => _OrderBody(order: order),
      ),
    );
  }
}

class _OrderBody extends ConsumerStatefulWidget {
  const _OrderBody({required this.order});
  final Order order;
  @override
  ConsumerState<_OrderBody> createState() => _OrderBodyState();
}

class _OrderBodyState extends ConsumerState<_OrderBody> {
  bool _busy = false;

  Future<void> _cancel() async {
    final ok = await confirmDialog(
      context,
      title: 'Cancel this order?',
      message: 'This cannot be undone.',
      confirmLabel: 'Cancel order',
      destructive: true,
    );
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref.read(orderRepositoryProvider).cancelOrder(widget.order.id);
      ref.invalidate(orderProvider(widget.order.id));
      ref.invalidate(ordersProvider);
      if (ref.read(settingsProvider).orderNotifications) {
        try {
          await ref.read(notificationsProvider.notifier).add(
                title: 'Order cancelled',
                body: 'Order ${widget.order.id}',
                kind: AppNotificationKind.order,
              );
        } catch (_) {
          // Notifications are best-effort and never block the order action.
        }
      }
      if (mounted) {
        HapticFeedback.mediumImpact();
        showSnack(context, 'Order cancelled.');
      }
    } on AppException catch (e) {
      if (mounted) showSnack(context, e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final o = widget.order;
    final courier = o.courier;
    final simulatedPayment =
        AppConfig.useMock && o.paymentMethod != PaymentMethod.cashOnDelivery;
    return ListView(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.md, 0, AppSpacing.md, AppSpacing.lg),
      children: [
        if (AppConfig.useMock) ...[
          const DemoBanner(),
          const SizedBox(height: AppSpacing.md)
        ],
        Reveal(
          child: AppCard(
            child: Row(children: [
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(o.storeName,
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 2),
                      Text('Placed ${formatDateTime(o.createdAt)}',
                          style: TextStyle(
                              color: context.palette.muted, fontSize: 13)),
                    ]),
              ),
              StatusChip(o.status),
            ]),
          ),
        ),
        const SectionHeader(title: 'Order status'),
        Reveal(
          delay: const Duration(milliseconds: 60),
          child: AppCard(
              child: OrderTimeline(status: o.status, times: o.statusTimes)),
        ),
        if (courier != null && o.status.isActive) ...[
          const SectionHeader(title: 'Your courier'),
          AppCard(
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
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      Text(
                          '${courier.vehicle} · ${courier.plate} · ★ ${courier.rating.toStringAsFixed(1)}',
                          style: TextStyle(
                              color: context.palette.muted, fontSize: 13)),
                    ]),
              ),
            ]),
          ),
        ],
        const SectionHeader(title: 'Items'),
        AppCard(
          child: Column(children: [
            for (final i in o.items)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(children: [
                  EmojiTile(emoji: i.emoji, size: 40),
                  const SizedBox(width: 12),
                  Expanded(child: Text('${i.quantity}× ${i.name}')),
                  Text(money(i.lineTotal),
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                ]),
              ),
            const Divider(height: 20),
            LabeledRow('Subtotal', money(o.subtotal)),
            LabeledRow('Delivery fee', money(o.deliveryFee)),
            LabeledRow('Total', money(o.total), bold: true),
          ]),
        ),
        const SectionHeader(title: 'Delivery & payment'),
        AppCard(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(Icons.location_on_outlined,
                  size: 20, color: context.palette.muted),
              const SizedBox(width: 8),
              Expanded(
                  child: Text(
                      '${o.address.fullName}\n${o.address.oneLine}\n${o.address.phone}')),
            ]),
            const SizedBox(height: AppSpacing.sm + 4),
            Row(children: [
              Icon(paymentIcon(o.paymentMethod),
                  size: 20, color: context.palette.muted),
              const SizedBox(width: 8),
              Expanded(child: Text(o.paymentMethod.label)),
            ]),
            if (simulatedPayment)
              Padding(
                padding: const EdgeInsets.only(top: 6, left: 28),
                child: Text('Simulated payment. Nothing was charged.',
                    style:
                        TextStyle(color: context.palette.muted, fontSize: 12)),
              ),
          ]),
        ),
        const SizedBox(height: AppSpacing.lg),
        if (o.status.isActive)
          FilledButton.icon(
            onPressed: () {
              HapticFeedback.selectionClick();
              context.push('/tracking/${o.id}');
            },
            icon: const Icon(Icons.my_location_rounded),
            label: const Text('Track order'),
          ),
        if (o.canCancel) ...[
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton(
            onPressed: _busy ? null : _cancel,
            child: AnimatedSwitcher(
              duration: AppMotion.fast,
              transitionBuilder: fadeScaleTransition,
              child: _busy
                  ? const SizedBox(
                      key: ValueKey('cancelling'),
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Cancel order', key: ValueKey('cancel-label')),
            ),
          ),
        ],
      ],
    );
  }
}
