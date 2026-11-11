import 'package:flutter/material.dart' hide Text;
import '../../app/theme/app_theme.dart';
import '../../features/orders/domain/order.dart';
import '../localization/localized_text.dart';
import '../motion/app_motion.dart';

Color statusColor(OrderStatus s) => switch (s) {
      OrderStatus.placed => AppColors.info,
      OrderStatus.confirmed => AppColors.info,
      OrderStatus.preparing => AppColors.warning,
      OrderStatus.onTheWay => AppColors.brand,
      OrderStatus.delivered => AppColors.success,
      OrderStatus.cancelled => AppColors.danger,
    };

IconData statusIcon(OrderStatus s) => switch (s) {
      OrderStatus.placed => Icons.receipt_long_rounded,
      OrderStatus.confirmed => Icons.thumb_up_alt_rounded,
      OrderStatus.preparing => Icons.restaurant_rounded,
      OrderStatus.onTheWay => Icons.two_wheeler_rounded,
      OrderStatus.delivered => Icons.task_alt_rounded,
      OrderStatus.cancelled => Icons.cancel_rounded,
    };

IconData paymentIcon(PaymentMethod m) => switch (m) {
      PaymentMethod.cashOnDelivery => Icons.payments_outlined,
      PaymentMethod.card => Icons.credit_card_rounded,
      PaymentMethod.wallet => Icons.account_balance_wallet_outlined,
    };

/// Coloured dot + dark label: stays readable for every status colour.
class StatusChip extends StatelessWidget {
  const StatusChip(this.status, {super.key});
  final OrderStatus status;
  @override
  Widget build(BuildContext context) {
    final c = statusColor(status);
    return AnimatedContainer(
      duration: AppMotion.base,
      curve: AppMotion.curve,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
          color: c.withAlpha(30), borderRadius: BorderRadius.circular(20)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Bump(
          value: status,
          beginScale: 1.45,
          child: AnimatedContainer(
            duration: AppMotion.base,
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: c, shape: BoxShape.circle),
          ),
        ),
        const SizedBox(width: 6),
        AnimatedSwitcher(
          duration: AppMotion.fast,
          transitionBuilder: fadeSlideTransition,
          child: Text(
            status.label,
            key: ValueKey(status),
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: context.palette.ink),
          ),
        ),
      ]),
    );
  }
}
