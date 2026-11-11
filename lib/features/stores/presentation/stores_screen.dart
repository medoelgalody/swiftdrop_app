import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/localized_text.dart';
import '../../../core/motion/app_motion.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/cards.dart';
import '../../catalog/presentation/catalog_providers.dart';

class StoresScreen extends ConsumerStatefulWidget {
  const StoresScreen({super.key});
  @override
  ConsumerState<StoresScreen> createState() => _StoresScreenState();
}

class _StoresScreenState extends ConsumerState<StoresScreen> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: ref.read(storeQueryProvider));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    ref.invalidate(storesProvider);
    await ref.read(storesProvider.future);
  }

  void _clearFilters() {
    ref.read(storeQueryProvider.notifier).state = '';
    ref.read(storeCategoryProvider.notifier).state = null;
  }

  @override
  Widget build(BuildContext context) {
    // Keep the field in sync when Home sets the query before switching tabs.
    ref.listen<String>(storeQueryProvider, (_, next) {
      if (_controller.text != next) _controller.text = next;
    });
    final query = ref.watch(storeQueryProvider);
    final selected = ref.watch(storeCategoryProvider);
    final categories = ref.watch(categoriesProvider).valueOrNull ?? const [];
    final stores = ref.watch(storesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Stores')),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: TextField(
            key: const Key('stores-search'),
            controller: _controller,
            textInputAction: TextInputAction.search,
            onChanged: (v) => ref.read(storeQueryProvider.notifier).state = v,
            decoration: InputDecoration(
              hintText: context.tr('Search stores or products'),
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: AnimatedSwitcher(
                duration: AppMotion.fast,
                transitionBuilder: fadeScaleTransition,
                child: query.isEmpty
                    ? const SizedBox.shrink(key: ValueKey('no-clear'))
                    : IconButton(
                        key: const ValueKey('clear'),
                        tooltip: context.tr('Clear search'),
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          HapticFeedback.selectionClick();
                          ref.read(storeQueryProvider.notifier).state = '';
                        },
                      ),
              ),
            ),
          ),
        ),
        SizedBox(
          height: 56,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md, vertical: 10),
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: const Text('All'),
                  showCheckmark: false,
                  selected: selected == null,
                  onSelected: (_) {
                    HapticFeedback.selectionClick();
                    ref.read(storeCategoryProvider.notifier).state = null;
                  },
                ),
              ),
              for (final c in categories)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    avatar: Icon(c.icon, size: 18),
                    label: Text(c.name),
                    showCheckmark: false,
                    selected: selected == c.id,
                    onSelected: (_) {
                      HapticFeedback.selectionClick();
                      ref.read(storeCategoryProvider.notifier).state = c.id;
                    },
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _refresh,
            child: stores.view(
              scrollable: true,
              loadingMessage: 'Finding stores…',
              onRetry: () => ref.invalidate(storesProvider),
              data: (list) {
                if (list.isEmpty) {
                  return ScrollFill(
                    child: EmptyView(
                      icon: Icons.search_off_rounded,
                      title: 'No stores found',
                      message: 'Try a different search or category.',
                      actionLabel: 'Clear filters',
                      onAction: _clearFilters,
                    ),
                  );
                }
                return ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(AppSpacing.md,
                      AppSpacing.sm, AppSpacing.md, AppSpacing.lg),
                  itemCount: list.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: AppSpacing.md),
                  itemBuilder: (context, i) => Reveal(
                    key: ValueKey(list[i].id),
                    delay: Duration(milliseconds: (i > 8 ? 8 : i) * 45),
                    child: StoreCard(
                        store: list[i],
                        onTap: () => context.push('/store/${list[i].id}')),
                  ),
                );
              },
            ),
          ),
        ),
      ]),
    );
  }
}
