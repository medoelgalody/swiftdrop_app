import 'package:flutter/material.dart' hide Text;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/format.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/localized_text.dart';
import '../../../core/motion/app_motion.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/art.dart';
import '../../../core/widgets/cards.dart';
import '../../cart/presentation/cart_bar.dart';
import '../../cart/presentation/cart_notifier.dart';
import '../../catalog/domain/catalog_models.dart';
import '../../catalog/presentation/catalog_providers.dart';

class StoreDetailScreen extends ConsumerStatefulWidget {
  const StoreDetailScreen({super.key, required this.storeId});
  final String storeId;
  @override
  ConsumerState<StoreDetailScreen> createState() => _StoreDetailScreenState();
}

class _StoreDetailScreenState extends ConsumerState<StoreDetailScreen> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final storeAsync = ref.watch(storeProvider(widget.storeId));
    return Scaffold(
      appBar: AppBar(title: Text(storeAsync.valueOrNull?.name ?? 'Store')),
      body: storeAsync.view(
        loadingMessage: 'Loading store…',
        onRetry: () => ref.invalidate(storeProvider(widget.storeId)),
        data: _buildBody,
      ),
      bottomNavigationBar: const CartBar(),
    );
  }

  Widget _buildBody(Store store) {
    final products = ref.watch(storeProductsProvider((store.id, _query)));
    final cart = ref.watch(cartProvider);
    return ListView(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.md, 0, AppSpacing.md, AppSpacing.lg),
      children: [
        Reveal(
            child:
                StoreBanner(store: store, height: 140, radius: AppRadius.card)),
        const SizedBox(height: AppSpacing.md),
        Reveal(
          delay: const Duration(milliseconds: 55),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(store.name, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 2),
            Text(store.tagline, style: TextStyle(color: context.palette.muted)),
            const SizedBox(height: AppSpacing.sm),
            Wrap(spacing: 14, runSpacing: 4, children: [
              MetaChip(Icons.star_rounded,
                  '${store.rating.toStringAsFixed(1)} (${store.reviewCount})',
                  color: const Color(0xFFE5A100)),
              MetaChip(Icons.schedule_rounded, store.eta),
              MetaChip(Icons.delivery_dining_rounded, money(store.deliveryFee)),
              if (store.minOrder > 0)
                MetaChip(Icons.shopping_basket_outlined,
                    'Min ${money(store.minOrder)}'),
            ]),
          ]),
        ),
        if (!store.isOpen) ...[
          const SizedBox(height: AppSpacing.md),
          Reveal(
            delay: const Duration(milliseconds: 90),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.danger.withAlpha(24),
                borderRadius: BorderRadius.circular(AppRadius.field),
              ),
              child: const Row(children: [
                Icon(Icons.lock_clock_outlined, color: AppColors.danger),
                SizedBox(width: 8),
                Expanded(
                    child: Text(
                        'Closed right now. You can browse, but ordering is unavailable.')),
              ]),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        Reveal(
          delay: const Duration(milliseconds: 110),
          child: TextField(
            key: const Key('store-search'),
            controller: _search,
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              hintText: context.tr('Search in ${store.name}'),
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: AnimatedSwitcher(
                duration: AppMotion.fast,
                transitionBuilder: fadeScaleTransition,
                child: _query.isEmpty
                    ? const SizedBox.shrink(key: ValueKey('no-clear'))
                    : IconButton(
                        key: const ValueKey('clear'),
                        tooltip: context.tr('Clear search'),
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _search.clear();
                          setState(() => _query = '');
                        },
                      ),
              ),
            ),
          ),
        ),
        products.view(
          loadingMessage: 'Loading products…',
          onRetry: () =>
              ref.invalidate(storeProductsProvider((store.id, _query))),
          data: (items) {
            if (items.isEmpty) {
              return const EmptyView(
                icon: Icons.search_off_rounded,
                title: 'No products found',
                message: 'Try a different search.',
              );
            }
            final sections = <String, List<Product>>{};
            for (final p in items) {
              sections.putIfAbsent(p.section, () => []).add(p);
            }
            return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final entry in sections.entries) ...[
                    SectionHeader(title: entry.key),
                    for (final p in entry.value)
                      Reveal(
                        key: ValueKey(p.id),
                        delay: Duration(
                            milliseconds:
                                (items.indexOf(p) > 8 ? 8 : items.indexOf(p)) *
                                    35),
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: ProductTile(
                            product: p,
                            quantity: cart.quantityOf(p.id),
                            canAdd: store.isOpen,
                            onTap: () => context.push('/product/${p.id}'),
                            onAdd: () => addToCart(context, ref, store, p),
                            onIncrement: () => incrementItem(context, ref, p),
                            onDecrement: () =>
                                ref.read(cartProvider.notifier).decrement(p.id),
                          ),
                        ),
                      ),
                  ],
                ]);
          },
        ),
      ],
    );
  }
}
