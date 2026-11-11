import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/format.dart';
import '../../../core/localization/localized_text.dart';
import '../../../core/motion/app_motion.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/status_chip.dart';
import '../domain/order.dart';
import 'order_providers.dart';

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(ordersProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('My orders')),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(ordersProvider);
          await ref.read(ordersProvider.future);
        },
        child: orders.view(
          scrollable: true,
          loadingMessage: 'Loading your orders…',
          onRetry: () => ref.invalidate(ordersProvider),
          data: (list) {
            if (list.isEmpty) {
              return ScrollFill(
                child: EmptyView(
                  icon: Icons.receipt_long_outlined,
                  title: 'No orders yet',
                  message: 'When you place an order it will show up here.',
                  actionLabel: 'Browse stores',
                  onAction: () => context.go('/stores'),
                ),
              );
            }
            final active = list.where((o) => o.status.isActive).toList();
            final past = list.where((o) => !o.status.isActive).toList();
            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md, 0, AppSpacing.md, AppSpacing.lg),
              children: [
                if (active.isNotEmpty) ...[
                  const SectionHeader(title: 'Active'),
                  for (var i = 0; i < active.length; i++)
                    Reveal(
                      key: ValueKey(active[i].id),
                      delay: Duration(milliseconds: (i > 6 ? 6 : i) * 45),
                      child: _OrderCard(order: active[i]),
                    ),
                ],
                if (past.isNotEmpty) ...[
                  const SectionHeader(title: 'Past orders'),
                  for (var i = 0; i < past.length; i++)
                    Reveal(
                      key: ValueKey(past[i].id),
                      delay: Duration(milliseconds: (i > 6 ? 6 : i) * 45),
                      child: _OrderCard(order: past[i]),
                    ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});
  final Order order;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm + 4),
        child: AppCard(
          onTap: () => context.push('/order/${order.id}'),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                child: Text(order.storeName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium),
              ),
              StatusChip(order.status),
            ]),
            const SizedBox(height: 2),
            Text('${order.id} · ${formatDateTime(order.createdAt)}',
                style: TextStyle(color: context.palette.muted, fontSize: 13)),
            const SizedBox(height: AppSpacing.sm),
            Text(order.itemsSummary,
                maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: AppSpacing.sm),
            Row(children: [
              Text(money(order.total),
                  style: const TextStyle(fontWeight: FontWeight.w800)),
              const Spacer(),
              if (order.status.isActive)
                TextButton.icon(
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    context.push('/tracking/${order.id}');
                  },
                  icon: const Icon(Icons.my_location_rounded, size: 18),
                  label: const Text('Track order'),
                ),
            ]),
          ]),
        ),
      );
}
