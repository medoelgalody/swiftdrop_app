import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/config/app_config.dart';
import '../../../app/providers.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/format.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/localized_text.dart';
import '../../../core/motion/app_motion.dart';
import '../../../core/validators.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/status_chip.dart';
import '../../cart/domain/cart_state.dart';
import '../../cart/presentation/cart_notifier.dart';
import '../../catalog/domain/catalog_models.dart';
import '../../notifications/domain/app_notification.dart';
import '../../notifications/presentation/notifications_providers.dart';
import '../../orders/domain/order.dart';
import '../../orders/presentation/order_providers.dart';
import '../../profile/presentation/profile_providers.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});
  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _street = TextEditingController();
  final _building = TextEditingController();
  final _city = TextEditingController();
  final _notes = TextEditingController();
  PaymentMethod _payment = PaymentMethod.cashOnDelivery;
  bool _placing = false;
  bool _placed = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _prefill();
  }

  @override
  void dispose() {
    for (final c in [_name, _phone, _street, _building, _city, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Pre-fills the form from the saved profile (user can still edit).
  Future<void> _prefill() async {
    try {
      final p = await ref.read(profileProvider.future);
      if (!mounted) return;
      setState(() {
        if (_name.text.isEmpty) _name.text = p.fullName;
        if (_phone.text.isEmpty) _phone.text = p.phone;
        if (_street.text.isEmpty) _street.text = p.street;
        if (_building.text.isEmpty) _building.text = p.building;
        if (_city.text.isEmpty) _city.text = p.city;
      });
    } catch (_) {
      // Profile unavailable: the user simply fills the form manually.
    }
  }

  Future<void> _place() async {
    if (!_form.currentState!.validate()) return;
    HapticFeedback.lightImpact();
    final cart = ref.read(cartProvider);
    final store = cart.store;
    if (store == null || cart.isEmpty) return;

    setState(() {
      _placing = true;
      _error = null;
    });

    final address = DeliveryAddress(
      fullName: _name.text.trim(),
      phone: _phone.text.trim(),
      street: _street.text.trim(),
      building: _building.text.trim(),
      city: _city.text.trim(),
      notes: _notes.text.trim(),
    );
    final cartNotifier = ref.read(cartProvider.notifier);
    // Demo mode goes through the mock repository (validation + seeded data).
    // Firebase mode deliberately skips the orders/payment API: the order is
    // persisted locally so checkout always reaches tracking.
    final localCheckout = ref.read(localCheckoutProvider);
    try {
      final order = localCheckout
          ? _placeLocally(cart, store, address)
          : await ref.read(orderRepositoryProvider).placeOrder(
                PlaceOrderRequest(
                  storeId: store.id,
                  lines: [
                    for (final item in cart.items)
                      OrderLine(
                        productId: item.product.id,
                        quantity: item.quantity,
                      ),
                  ],
                  paymentMethod: _payment,
                  address: address,
                ),
              );

      if (!mounted) return;
      if (ref.read(settingsProvider).orderNotifications) {
        try {
          await ref.read(notificationsProvider.notifier).add(
                title: 'Order placed!',
                body: 'Order ${order.id} from ${order.storeName}',
                kind: AppNotificationKind.order,
              );
        } catch (_) {
          // A local notification failure must never block the order flow.
        }
      }
      if (!mounted) return;
      setState(() => _placed = true);
      cartNotifier.clear();
      ref.invalidate(ordersProvider);
      if (localCheckout) {
        // No orders/payment API: go straight to live (simulated) tracking.
        context.go('/tracking/${order.id}');
      } else {
        context.go('/order-confirmation/${order.id}');
      }
    } on AppException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted && !_placed) setState(() => _placing = false);
    }
  }

  /// No orders/payment API call: store the order in memory using the cart
  /// snapshot, then let order history and simulated tracking read it back.
  Order _placeLocally(CartState cart, Store store, DeliveryAddress address) {
    final orders = ref.read(orderStoreProvider);
    final now = DateTime.now();
    final order = Order(
      id: orders.nextOrderId(),
      storeId: store.id,
      storeName: store.name,
      items: [
        for (final item in cart.items)
          OrderItem(
            productId: item.product.id,
            name: item.product.name,
            emoji: item.product.emoji,
            unitPrice: item.product.price,
            quantity: item.quantity,
          ),
      ],
      subtotal: cart.subtotal,
      deliveryFee: cart.deliveryFee,
      total: cart.total,
      status: OrderStatus.placed,
      paymentMethod: _payment,
      address: address,
      createdAt: now,
      statusTimes: {OrderStatus.placed: now},
    );
    orders.add(order);
    return order;
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartProvider);
    if (cart.isEmpty && !_placed) {
      return Scaffold(
        appBar: AppBar(title: const Text('Checkout')),
        body: EmptyView(
          icon: Icons.shopping_bag_outlined,
          title: 'Your cart is empty',
          actionLabel: 'Browse stores',
          onAction: () => context.go('/stores'),
        ),
      );
    }
    final label = AppConfig.useMock ? 'Place demo order' : 'Place order';
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.md, 0, AppSpacing.md, AppSpacing.lg),
          children: [
            if (AppConfig.useMock) ...[
              const DemoBanner(),
              const SizedBox(height: AppSpacing.sm)
            ],
            const SectionHeader(title: 'Delivery details'),
            TextFormField(
              key: const Key('co-name'),
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(labelText: context.tr('Full name')),
              validator: Validators.fullName,
            ),
            const SizedBox(height: AppSpacing.sm + 4),
            TextFormField(
              key: const Key('co-phone'),
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration:
                  InputDecoration(labelText: context.tr('Phone number')),
              validator: Validators.phone,
            ),
            const SizedBox(height: AppSpacing.sm + 4),
            TextFormField(
              key: const Key('co-street'),
              controller: _street,
              decoration:
                  InputDecoration(labelText: context.tr('Street address')),
              validator: (v) => Validators.required(v, 'Street address'),
            ),
            const SizedBox(height: AppSpacing.sm + 4),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                child: TextFormField(
                  key: const Key('co-building'),
                  controller: _building,
                  decoration:
                      InputDecoration(labelText: context.tr('Building / apt')),
                  validator: (v) => Validators.required(v, 'Building / apt'),
                ),
              ),
              const SizedBox(width: AppSpacing.sm + 4),
              Expanded(
                child: TextFormField(
                  key: const Key('co-city'),
                  controller: _city,
                  decoration: InputDecoration(labelText: context.tr('City')),
                  validator: (v) => Validators.required(v, 'City'),
                ),
              ),
            ]),
            const SizedBox(height: AppSpacing.sm + 4),
            TextFormField(
              key: const Key('co-notes'),
              controller: _notes,
              maxLines: 2,
              decoration: InputDecoration(
                  labelText: context.tr('Notes for the courier (optional)')),
            ),
            const SectionHeader(title: 'Payment method'),
            for (final m in PaymentMethod.values)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: _PaymentOption(
                  method: m,
                  selected: _payment == m,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _payment = m);
                  },
                ),
              ),
            const SectionHeader(title: 'Order summary'),
            AppCard(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (cart.store != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(cart.store!.name,
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                      ),
                    for (final i in cart.items)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Row(children: [
                          Expanded(
                              child: Text('${i.quantity}× ${i.product.name}')),
                          Text(money(i.lineTotal)),
                        ]),
                      ),
                    const Divider(height: 20),
                    LabeledRow('Subtotal', money(cart.subtotal)),
                    LabeledRow('Delivery fee', money(cart.deliveryFee)),
                    LabeledRow('Total', money(cart.total), bold: true),
                  ]),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'The final total is confirmed when the order is placed.',
              style: TextStyle(color: context.palette.muted, fontSize: 12),
            ),
            AnimatedSize(
              duration: AppMotion.base,
              curve: AppMotion.curve,
              alignment: Alignment.topCenter,
              child: _error == null
                  ? const SizedBox(width: double.infinity)
                  : Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.md),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.danger.withAlpha(24),
                          borderRadius: BorderRadius.circular(AppRadius.field),
                        ),
                        child: Row(children: [
                          const Icon(Icons.error_outline_rounded,
                              color: AppColors.danger),
                          const SizedBox(width: 8),
                          Expanded(child: Text(_error!)),
                        ]),
                      ),
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.md),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _placing ? null : _place,
              child: AnimatedSwitcher(
                duration: AppMotion.fast,
                transitionBuilder: fadeScaleTransition,
                child: _placing
                    ? const SizedBox(
                        key: ValueKey('placing'),
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : Text('$label · ${money(cart.total)}',
                        key: const ValueKey('place-label')),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PaymentOption extends StatelessWidget {
  const _PaymentOption(
      {required this.method, required this.selected, required this.onTap});
  final PaymentMethod method;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: selected,
        label: '${method.label}. ${method.description}',
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.card),
          child: AnimatedContainer(
            duration: AppMotion.base,
            curve: AppMotion.curve,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: selected
                  ? AppColors.brand.withAlpha(8)
                  : context.palette.surface,
              borderRadius: BorderRadius.circular(AppRadius.card),
              border: Border.all(
                  color: selected ? AppColors.brand : context.palette.line,
                  width: selected ? 2 : 1),
            ),
            child: Row(children: [
              AnimatedScale(
                scale: selected ? 1.08 : 1,
                duration: AppMotion.base,
                curve: AppMotion.spring,
                child: Icon(paymentIcon(method),
                    color: selected ? AppColors.brand : context.palette.muted),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(method.label,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      Text(method.description,
                          style: TextStyle(
                              color: context.palette.muted, fontSize: 12)),
                    ]),
              ),
              AnimatedSwitcher(
                duration: AppMotion.base,
                switchInCurve: AppMotion.curve,
                transitionBuilder: fadeScaleTransition,
                child: Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_unchecked_rounded,
                  key: ValueKey(selected),
                  color: selected ? AppColors.brand : context.palette.muted,
                ),
              ),
            ]),
          ),
        ),
      );
}
