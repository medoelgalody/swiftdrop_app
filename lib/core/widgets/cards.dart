import 'package:flutter/material.dart' hide Text;
import '../../app/theme/app_theme.dart';
import '../../features/catalog/domain/catalog_models.dart';
import '../format.dart';
import '../localization/app_localizations.dart';
import '../localization/localized_text.dart';
import '../motion/app_motion.dart';
import 'app_widgets.dart';
import 'art.dart';

class MetaChip extends StatelessWidget {
  const MetaChip(this.icon, this.text, {super.key, this.color});
  final IconData icon;
  final String text;
  final Color? color;
  @override
  Widget build(BuildContext context) =>
      Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 16, color: color ?? context.palette.muted),
        const SizedBox(width: 4),
        Text(text,
            style: TextStyle(fontSize: 13, color: context.palette.muted)),
      ]);
}

class StoreCard extends StatelessWidget {
  const StoreCard(
      {super.key,
      required this.store,
      required this.onTap,
      this.compact = false});
  final Store store;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    const star = Color(0xFFE5A100);
    final fee = store.deliveryFee == 0
        ? 'Free delivery'
        : '${money(store.deliveryFee)} delivery';
    return AppCard(
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            StoreBanner(store: store, height: compact ? 84 : 104),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(store.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(store.tagline,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            color: context.palette.muted, fontSize: 13)),
                    const SizedBox(height: 8),
                    if (compact)
                      Row(children: [
                        MetaChip(
                            Icons.star_rounded, store.rating.toStringAsFixed(1),
                            color: star),
                        const SizedBox(width: 12),
                        MetaChip(Icons.schedule_rounded, store.eta),
                      ])
                    else
                      Wrap(spacing: 12, runSpacing: 4, children: [
                        MetaChip(Icons.star_rounded,
                            '${store.rating.toStringAsFixed(1)} (${store.reviewCount})',
                            color: star),
                        MetaChip(Icons.schedule_rounded, store.eta),
                        MetaChip(Icons.delivery_dining_rounded, fee),
                        MetaChip(Icons.place_outlined,
                            '${store.distanceKm.toStringAsFixed(1)} km'),
                      ]),
                  ]),
            ),
          ]),
    );
  }
}

class ProductTile extends StatelessWidget {
  const ProductTile({
    super.key,
    required this.product,
    required this.quantity,
    required this.canAdd,
    required this.onTap,
    required this.onAdd,
    required this.onIncrement,
    required this.onDecrement,
  });
  final Product product;
  final int quantity;
  final bool canAdd;
  final VoidCallback onTap;
  final VoidCallback onAdd;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  @override
  Widget build(BuildContext context) {
    final Widget trailing;
    final String trailingKey;
    if (!product.inStock) {
      trailingKey = 'sold';
      trailing = const Text('Sold out',
          style: TextStyle(
              color: AppColors.danger,
              fontWeight: FontWeight.w700,
              fontSize: 13));
    } else if (quantity == 0) {
      trailingKey = 'add';
      trailing = IconButton.filled(
        tooltip: context.tr('Add ${product.name} to cart'),
        onPressed: canAdd ? onAdd : null,
        icon: const Icon(Icons.add_rounded),
      );
    } else {
      trailingKey = 'qty';
      trailing = QtyStepper(
          quantity: quantity,
          onIncrement: onIncrement,
          onDecrement: onDecrement);
    }
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(12),
      child: Row(children: [
        Hero(
          tag: 'product-emoji-${product.id}',
          transitionOnUserGestures: true,
          child: EmojiTile(emoji: product.emoji, size: 56),
        ),
        const SizedBox(width: 12),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(product.name,
                style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text(product.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: context.palette.muted, fontSize: 13)),
            const SizedBox(height: 6),
            Text(money(product.price),
                style: const TextStyle(fontWeight: FontWeight.w700)),
            if (product.inStock && product.stock <= 5)
              Text('Only ${product.stock} left',
                  style: const TextStyle(
                      color: AppColors.warning,
                      fontSize: 12,
                      fontWeight: FontWeight.w600)),
          ]),
        ),
        const SizedBox(width: 8),
        AnimatedSwitcher(
          duration: AppMotion.base,
          switchInCurve: AppMotion.curve,
          switchOutCurve: Curves.easeIn,
          transitionBuilder: fadeScaleTransition,
          child: KeyedSubtree(key: ValueKey(trailingKey), child: trailing),
        ),
      ]),
    );
  }
}
