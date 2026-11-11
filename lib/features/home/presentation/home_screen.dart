import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/config/app_config.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/localized_text.dart';
import '../../../core/motion/app_motion.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/cards.dart';
import '../../catalog/domain/catalog_models.dart';
import '../../catalog/presentation/catalog_providers.dart';
import '../../notifications/presentation/notifications_providers.dart';
import '../../profile/presentation/profile_providers.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});
  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _openStores({String? query, String? categoryId}) {
    ref.read(storeQueryProvider.notifier).state = query ?? '';
    ref.read(storeCategoryProvider.notifier).state = categoryId;
    context.go('/stores');
  }

  Future<void> _refresh() async {
    ref.invalidate(allStoresProvider);
    ref.invalidate(categoriesProvider);
    ref.invalidate(profileProvider);
    await ref.read(allStoresProvider.future);
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider).valueOrNull;
    final stores = ref.watch(allStoresProvider);
    final categories = ref.watch(categoriesProvider);
    final unread = ref.watch(unreadNotificationsProvider);
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good morning'
        : (hour < 18 ? 'Good afternoon' : 'Good evening');

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.lg),
            children: [
              Reveal(
                child: Row(children: [
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                              profile == null
                                  ? greeting
                                  : '$greeting, ${profile.firstName}',
                              style: Theme.of(context).textTheme.headlineSmall),
                          const SizedBox(height: 2),
                          Row(children: [
                            Icon(Icons.location_on_outlined,
                                size: 16, color: context.palette.muted),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                profile == null
                                    ? 'Delivering to your address'
                                    : 'Delivering to ${profile.addressLine}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    color: context.palette.muted, fontSize: 13),
                              ),
                            ),
                          ]),
                        ]),
                  ),
                  IconButton(
                    tooltip: context.tr('Notifications'),
                    onPressed: () => context.push('/notifications'),
                    icon: Badge(
                      isLabelVisible: unread > 0,
                      label: Text('$unread'),
                      child: const Icon(Icons.notifications_none_rounded),
                    ),
                  ),
                  if (profile != null)
                    CircleAvatar(
                      backgroundColor: AppColors.brand,
                      child: Text(profile.initials,
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700)),
                    ),
                ]),
              ),
              if (AppConfig.useMock) ...[
                const SizedBox(height: AppSpacing.md),
                const Reveal(
                    delay: Duration(milliseconds: 45), child: DemoBanner()),
              ],
              const SizedBox(height: AppSpacing.md),
              Reveal(
                delay: const Duration(milliseconds: 90),
                child: TextField(
                  key: const Key('home-search'),
                  controller: _search,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (v) => _openStores(query: v.trim()),
                  decoration: InputDecoration(
                    hintText: context.tr('Search stores or products'),
                    prefixIcon: const Icon(Icons.search_rounded),
                  ),
                ),
              ),
              const Reveal(
                delay: Duration(milliseconds: 130),
                child: SectionHeader(title: 'Categories'),
              ),
              Reveal(
                delay: const Duration(milliseconds: 170),
                child: SizedBox(
                  height: 92,
                  // Compact loading/error states: the shared views are too tall for this strip.
                  child: categories.when(
                    skipLoadingOnReload: true,
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (e, _) => Center(
                      child: TextButton(
                        onPressed: () => ref.invalidate(categoriesProvider),
                        child: const Text(
                            'Could not load categories. Tap to retry'),
                      ),
                    ),
                    data: (list) => ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: list.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, i) => PressableScale(
                        child: _CategoryItem(
                          category: list[i],
                          onTap: () {
                            HapticFeedback.selectionClick();
                            _openStores(categoryId: list[i].id);
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              stores.view(
                onRetry: () => ref.invalidate(allStoresProvider),
                loadingMessage: 'Loading stores…',
                data: (list) {
                  if (list.isEmpty) {
                    return const EmptyView(
                        icon: Icons.storefront_outlined,
                        title: 'No stores available yet');
                  }
                  final featured = list.where((s) => s.featured).toList();
                  final nearby = list.toList()
                    ..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
                  final near = nearby.take(4).toList();
                  return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Reveal(
                          child: SectionHeader(
                              title: 'Featured stores',
                              actionLabel: 'See all',
                              onAction: () => _openStores()),
                        ),
                        SizedBox(
                          height: 196,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: featured.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 12),
                            itemBuilder: (context, i) => Reveal(
                              delay: Duration(milliseconds: i * 55),
                              child: SizedBox(
                                width: 250,
                                child: StoreCard(
                                  store: featured[i],
                                  compact: true,
                                  onTap: () =>
                                      context.push('/store/${featured[i].id}'),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const Reveal(
                          delay: Duration(milliseconds: 70),
                          child: SectionHeader(title: 'Near you'),
                        ),
                        for (var i = 0; i < near.length; i++)
                          Reveal(
                            delay: Duration(milliseconds: 110 + i * 55),
                            child: Padding(
                              padding:
                                  const EdgeInsets.only(bottom: AppSpacing.md),
                              child: StoreCard(
                                  store: near[i],
                                  onTap: () =>
                                      context.push('/store/${near[i].id}')),
                            ),
                          ),
                      ]);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryItem extends StatelessWidget {
  const _CategoryItem({required this.category, required this.onTap});
  final StoreCategory category;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: SizedBox(
          width: 76,
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: context.palette.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: context.palette.line),
              ),
              child: Icon(category.icon, color: AppColors.brand),
            ),
            const SizedBox(height: 6),
            Text(category.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12)),
          ]),
        ),
      );
}
