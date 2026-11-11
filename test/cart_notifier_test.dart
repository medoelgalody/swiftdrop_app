import 'package:flutter_test/flutter_test.dart';
import 'package:swiftdrop_app/core/mock/demo_data.dart';
import 'package:swiftdrop_app/features/cart/domain/cart_state.dart';
import 'package:swiftdrop_app/features/cart/presentation/cart_notifier.dart';

void main() {
  final burgerLab = DemoData.stores.firstWhere((s) => s.id == 's2');
  final bakery = DemoData.stores.firstWhere((s) => s.id == 's4');
  final closedStore = DemoData.stores.firstWhere((s) => s.id == 's6');
  final smash = DemoData.products.firstWhere((p) => p.id == 's2-p1'); // 120.00
  final tart = DemoData.products.firstWhere((p) => p.id == 's4-p6'); // stock 2
  final oliveOil =
      DemoData.products.firstWhere((p) => p.id == 's1-p7'); // stock 0
  final avocados = DemoData.products.firstWhere((p) => p.id == 's6-p1');

  test('adding items updates quantity, subtotal, fee and total', () {
    final cart = CartNotifier();
    expect(cart.add(burgerLab, smash), AddResult.added);
    expect(cart.add(burgerLab, smash), AddResult.added);
    expect(cart.state.itemCount, 2);
    expect(cart.state.subtotal, 240);
    expect(cart.state.deliveryFee, 20);
    expect(cart.state.total, 260);
    expect(cart.state.quantityOf(smash.id), 2);
  });

  test('stock limit is enforced', () {
    final cart = CartNotifier();
    expect(cart.add(bakery, tart), AddResult.added);
    expect(cart.add(bakery, tart), AddResult.added);
    expect(cart.add(bakery, tart), AddResult.stockLimit);
    expect(cart.increment(tart.id), isFalse);
    expect(cart.state.quantityOf(tart.id), 2);
  });

  test('out-of-stock products and closed stores are rejected', () {
    final cart = CartNotifier();
    final grocery = DemoData.stores.firstWhere((s) => s.id == 's1');
    expect(cart.add(grocery, oliveOil), AddResult.outOfStock);
    expect(cart.add(closedStore, avocados), AddResult.storeClosed);
    expect(cart.state.isEmpty, isTrue);
  });

  test('one store per cart; replaceWith starts a new cart', () {
    final cart = CartNotifier();
    cart.add(burgerLab, smash);
    final croissant = DemoData.products.firstWhere((p) => p.id == 's4-p1');
    expect(cart.add(bakery, croissant), AddResult.differentStore);
    cart.replaceWith(bakery, croissant);
    expect(cart.state.store?.id, 's4');
    expect(cart.state.itemCount, 1);
  });

  test('decrement removes the item and empties the cart', () {
    final cart = CartNotifier();
    cart.add(burgerLab, smash);
    cart.add(burgerLab, smash);
    cart.decrement(smash.id);
    expect(cart.state.quantityOf(smash.id), 1);
    cart.decrement(smash.id);
    expect(cart.state.isEmpty, isTrue);
    expect(cart.state.store, isNull);
    expect(cart.state.total, 0);
  });

  test('minimum order check', () {
    final cart = CartNotifier();
    final lemonade =
        DemoData.products.firstWhere((p) => p.id == 's2-p6'); // 40, min 80
    cart.add(burgerLab, lemonade);
    expect(cart.state.meetsMinimum, isFalse);
    cart.add(burgerLab, lemonade);
    cart.add(burgerLab, lemonade);
    expect(cart.state.meetsMinimum, isTrue);
  });
}
