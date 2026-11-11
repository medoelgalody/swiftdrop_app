import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/format.dart';
import '../../../core/localization/localized_text.dart';
import '../../../core/motion/app_motion.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/art.dart';
import '../domain/cart_state.dart';
import 'cart_notifier.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);
    final notifier = ref.read(cartProvider.notifier);

    final Widget body;
    if (cart.isEmpty) {
      body = EmptyView(
        icon: Icons.shopping_bag_outlined,
        title: 'Your cart is empty',
        message: 'Browse stores and add something you like.',
        actionLabel: 'Browse stores',
        onAction: () => context.go('/stores'),
      );
    } else {
      body = ListView(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.md, 0, AppSpacing.md, AppSpacing.lg),
        children: [
          if (cart.store != null)
            Reveal(
              child: Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Row(children: [
                  Icon(cart.store!.icon, size: 20, color: cart.store!.color),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text('Ordering from ${cart.store!.name}',
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ]),
              ),
            ),
          for (var i = 0; i < cart.items.length; i++)
            Reveal(
              key: ValueKey(cart.items[i].product.id),
              delay: Duration(milliseconds: (i > 6 ? 6 : i) * 45),
              child: _CartLine(
                item: cart.items[i],
                onIncrement: () =>
                    incrementItem(context, ref, cart.items[i].product),
                onDecrement: () => notifier.decrement(cart.items[i].product.id),
                onRemove: () {
                  HapticFeedback.mediumImpact();
                  notifier.remove(cart.items[i].product.id);
                  showSnack(context,
                      '${cart.items[i].product.name} removed from cart.');
                },
              ),
            ),
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            child: Column(children: [
              LabeledRow('Subtotal', money(cart.subtotal)),
              LabeledRow('Delivery fee', money(cart.deliveryFee)),
              const Divider(height: 20),
              LabeledRow('Total', money(cart.total), bold: true),
            ]),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Prices and stock are confirmed again when you place the order.',
            style: TextStyle(color: context.palette.muted, fontSize: 12),
          ),
          AnimatedSize(
            duration: AppMotion.base,
            curve: AppMotion.curve,
            alignment: Alignment.topCenter,
            child: cart.meetsMinimum
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.md),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.warning.withAlpha(30),
                        borderRadius: BorderRadius.circular(AppRadius.field),
                      ),
                      child: Text(
                        'Add ${money(cart.minOrder - cart.subtotal)} more to reach the minimum order of ${money(cart.minOrder)}.',
                      ),
                    ),
                  ),
          ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cart'),
        actions: [
          if (!cart.isEmpty)
            TextButton(
              onPressed: () async {
                final ok = await confirmDialog(
                  context,
                  title: 'Clear cart?',
                  message: 'All items will be removed from your cart.',
                  confirmLabel: 'Clear',
                  destructive: true,
                );
                if (ok) notifier.clear();
              },
              child: const Text('Clear'),
            ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: AppMotion.base,
        switchInCurve: AppMotion.curve,
        switchOutCurve: Curves.easeIn,
        transitionBuilder: fadeScaleTransition,
        child: KeyedSubtree(
          key: ValueKey(cart.isEmpty ? 'empty' : 'items'),
          child: body,
        ),
      ),
      bottomNavigationBar: cart.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.md),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: cart.meetsMinimum
                        ? () {
                            HapticFeedback.selectionClick();
                            context.push('/checkout');
                          }
                        : null,
                    child: Text('Checkout · ${money(cart.total)}'),
                  ),
                ),
              ),
            ),
    );
  }
}

class _CartLine extends StatelessWidget {
  const _CartLine({
    required this.item,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
  });

  final CartItem item;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: Dismissible(
          key: ValueKey('cart-line-${item.product.id}'),
          direction: DismissDirection.endToStart,
          onDismissed: (_) => onRemove(),
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            decoration: BoxDecoration(
              color: AppColors.danger.withAlpha(28),
              borderRadius: BorderRadius.circular(AppRadius.card),
              border: Border.all(color: AppColors.danger.withAlpha(60)),
            ),
            child: const Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.delete_outline_rounded, color: AppColors.danger),
              SizedBox(width: 6),
              Text('Remove',
                  style: TextStyle(
                      color: AppColors.danger, fontWeight: FontWeight.w700)),
            ]),
          ),
          child: AppCard(
            padding: const EdgeInsets.all(12),
            child: Row(children: [
              EmojiTile(emoji: item.product.emoji, size: 48),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.product.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      Text('${money(item.product.price)} each',
                          style: TextStyle(
                              color: context.palette.muted, fontSize: 13)),
                    ]),
              ),
              const SizedBox(width: 8),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                QtyStepper(
                  quantity: item.quantity,
                  onIncrement: onIncrement,
                  onDecrement: onDecrement,
                ),
                const SizedBox(height: 4),
                AnimatedMoney(item.lineTotal,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
              ]),
            ]),
          ),
        ),
      );
}
