import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/localized_text.dart';
import '../../../core/motion/app_motion.dart';
import 'cart_notifier.dart';

/// Sticky "View cart" bar shown on store/product screens when the cart has
/// items. It slides up the first time it appears and its totals roll when the
/// cart changes.
class CartBar extends ConsumerWidget {
  const CartBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);
    if (cart.isEmpty) return const SizedBox.shrink();
    final n = cart.itemCount;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppMotion.slow,
      curve: AppMotion.emphasized,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child:
            Transform.translate(offset: Offset(0, 30 * (1 - t)), child: child),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                HapticFeedback.selectionClick();
                context.go('/cart');
              },
              child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    AnimatedSwitcher(
                      duration: AppMotion.fast,
                      transitionBuilder: fadeSlideTransition,
                      child: Text(
                        'View cart · $n ${n == 1 ? 'item' : 'items'}',
                        key: ValueKey(n),
                      ),
                    ),
                    AnimatedMoney(cart.subtotal,
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                  ]),
            ),
          ),
        ),
      ),
    );
  }
}
