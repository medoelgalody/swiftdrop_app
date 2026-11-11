import 'package:flutter/material.dart' hide Text;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/config/app_config.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/format.dart';
import '../../../core/localization/localized_text.dart';
import '../../../core/motion/app_motion.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/effects.dart';
import '../../orders/presentation/order_providers.dart';

class OrderConfirmationScreen extends ConsumerWidget {
  const OrderConfirmationScreen({super.key, required this.orderId});
  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderAsync = ref.watch(orderProvider(orderId));
    return Scaffold(
      body: SafeArea(
        child: orderAsync.view(
          loadingMessage: 'Confirming your order…',
          onRetry: () => ref.invalidate(orderProvider(orderId)),
          data: (o) => Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: [
                  const SizedBox(height: AppSpacing.sm),
                  const Center(child: SuccessBurst()),
                  const SizedBox(height: AppSpacing.sm),
                  Reveal(
                    delay: const Duration(milliseconds: 140),
                    child: Column(children: [
                      Text('Order placed!',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineMedium),
                      const SizedBox(height: 6),
                      Text('Order ${o.id} from ${o.storeName}',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: context.palette.muted)),
                    ]),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Reveal(
                    delay: const Duration(milliseconds: 210),
                    child: AppCard(
                      child: Column(children: [
                        LabeledRow('Items', '${o.itemCount}'),
                        LabeledRow('Payment', o.paymentMethod.label),
                        LabeledRow('Deliver to', o.address.street),
                        const Divider(height: 20),
                        LabeledRow('Total', money(o.total), bold: true),
                      ]),
                    ),
                  ),
                  if (AppConfig.useMock) ...[
                    const SizedBox(height: AppSpacing.md),
                    const DemoBanner(),
                    const SizedBox(height: 6),
                    Text(
                      'This is a simulated order. No real payment, store or courier is involved.',
                      textAlign: TextAlign.center,
                      style:
                          TextStyle(color: context.palette.muted, fontSize: 12),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  Reveal(
                    delay: const Duration(milliseconds: 280),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          FilledButton.icon(
                            onPressed: () => context.push('/tracking/${o.id}'),
                            icon: const Icon(Icons.my_location_rounded),
                            label: const Text('Track order'),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          OutlinedButton(
                            onPressed: () => context.push('/order/${o.id}'),
                            child: const Text('View order details'),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                TextButton(
                                    onPressed: () => context.go('/orders'),
                                    child: const Text('Order history')),
                                TextButton(
                                    onPressed: () => context.go('/home'),
                                    child: const Text('Back to home')),
                              ]),
                        ]),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
