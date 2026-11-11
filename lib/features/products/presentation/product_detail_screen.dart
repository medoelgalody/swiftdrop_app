import 'package:flutter/material.dart' hide Text;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/format.dart';
import '../../../core/localization/localized_text.dart';
import '../../../core/motion/app_motion.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/art.dart';
import '../../cart/presentation/cart_notifier.dart';
import '../../catalog/domain/catalog_models.dart';
import '../../catalog/presentation/catalog_providers.dart';

class ProductDetailScreen extends ConsumerWidget {
  const ProductDetailScreen({super.key, required this.productId});
  final String productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productAsync = ref.watch(productProvider(productId));
    return Scaffold(
      appBar: AppBar(),
      body: productAsync.view(
        onRetry: () => ref.invalidate(productProvider(productId)),
        data: (product) {
          final storeAsync = ref.watch(storeProvider(product.storeId));
          return storeAsync.view(
            onRetry: () => ref.invalidate(storeProvider(product.storeId)),
            data: (store) => _Content(product: product, store: store),
          );
        },
      ),
    );
  }
}

class _Content extends ConsumerWidget {
  const _Content({required this.product, required this.store});
  final Product product;
  final Store store;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final qty = ref.watch(cartProvider.select((c) => c.quantityOf(product.id)));
    final Color stockColor = !product.inStock
        ? AppColors.danger
        : (product.stock <= 5 ? AppColors.warning : AppColors.success);
    final stockText = !product.inStock
        ? 'Out of stock'
        : (product.stock <= 5 ? 'Only ${product.stock} left' : 'In stock');

    final Widget action;
    final String actionKey;
    if (!store.isOpen) {
      actionKey = 'closed';
      action =
          const FilledButton(onPressed: null, child: Text('Store is closed'));
    } else if (!product.inStock) {
      actionKey = 'out';
      action = const FilledButton(onPressed: null, child: Text('Out of stock'));
    } else if (qty == 0) {
      actionKey = 'add';
      action = FilledButton.icon(
        onPressed: () => addToCart(context, ref, store, product),
        icon: const Icon(Icons.add_shopping_cart_rounded),
        label: Text('Add to cart · ${money(product.price)}'),
      );
    } else {
      actionKey = 'qty';
      action = Row(children: [
        QtyStepper(
          quantity: qty,
          onIncrement: () => incrementItem(context, ref, product),
          onDecrement: () =>
              ref.read(cartProvider.notifier).decrement(product.id),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
            child: FilledButton(
                onPressed: () => context.go('/cart'),
                child: const Text('View cart'))),
      ]);
    }

    return Column(children: [
      Expanded(
        child:
            ListView(padding: const EdgeInsets.all(AppSpacing.md), children: [
          Center(
            child: Hero(
              tag: 'product-emoji-${product.id}',
              transitionOnUserGestures: true,
              child: EmojiTile(
                  emoji: product.emoji, size: 160, color: store.color),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(product.name, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text(money(product.price),
              style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.brand)),
          const SizedBox(height: AppSpacing.sm),
          Row(children: [
            Icon(Icons.circle, size: 10, color: stockColor),
            const SizedBox(width: 6),
            Text(stockText,
                style:
                    TextStyle(color: stockColor, fontWeight: FontWeight.w600)),
          ]),
          const SizedBox(height: AppSpacing.md),
          Text(product.description,
              style: const TextStyle(fontSize: 16, height: 1.4)),
          const SizedBox(height: AppSpacing.lg),
          AppCard(
            onTap: () => context.push('/store/${store.id}'),
            child: Row(children: [
              Icon(store.icon, color: store.color),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Sold by ${store.name}',
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      Text(
                          '${store.eta} · ${money(store.deliveryFee)} delivery',
                          style: TextStyle(
                              color: context.palette.muted, fontSize: 13)),
                    ]),
              ),
              const Icon(Icons.chevron_right_rounded),
            ]),
          ),
        ]),
      ),
      SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.md),
          child: SizedBox(
            width: double.infinity,
            child: AnimatedSwitcher(
              duration: AppMotion.base,
              switchInCurve: AppMotion.curve,
              switchOutCurve: Curves.easeIn,
              transitionBuilder: fadeScaleTransition,
              child: KeyedSubtree(key: ValueKey(actionKey), child: action),
            ),
          ),
        ),
      ),
    ]);
  }
}
