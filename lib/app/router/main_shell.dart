import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/localization/localized_text.dart';
import '../../core/motion/app_motion.dart';
import '../../features/cart/presentation/cart_notifier.dart';

/// Bottom-navigation shell for the five main tabs. Each tab keeps its own state.
class MainShell extends ConsumerWidget {
  const MainShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartCount = ref.watch(cartProvider.select((c) => c.itemCount));
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720), child: shell),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) {
          HapticFeedback.selectionClick();
          shell.goBranch(i, initialLocation: i == shell.currentIndex);
        },
        destinations: [
          NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home_rounded),
              label: context.tr('Home')),
          NavigationDestination(
              icon: const Icon(Icons.storefront_outlined),
              selectedIcon: const Icon(Icons.storefront_rounded),
              label: context.tr('Stores')),
          NavigationDestination(
            icon: _CartNavIcon(
                count: cartCount, icon: Icons.shopping_bag_outlined),
            selectedIcon: _CartNavIcon(
                count: cartCount, icon: Icons.shopping_bag_rounded),
            label: context.tr('Cart'),
          ),
          NavigationDestination(
              icon: const Icon(Icons.receipt_long_outlined),
              selectedIcon: const Icon(Icons.receipt_long_rounded),
              label: context.tr('Orders')),
          NavigationDestination(
              icon: const Icon(Icons.person_outline_rounded),
              selectedIcon: const Icon(Icons.person_rounded),
              label: context.tr('Profile')),
        ],
      ),
    );
  }
}

class _CartNavIcon extends StatelessWidget {
  const _CartNavIcon({required this.count, required this.icon});

  final int count;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Bump(
        value: count,
        beginScale: count > 0 ? 1.35 : 1.0,
        child: Badge(
          isLabelVisible: count > 0,
          label: Text('$count'),
          child: Icon(icon),
        ),
      );
}
