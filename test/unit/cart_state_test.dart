import 'package:flutter_test/flutter_test.dart';
import 'package:release_ready_flutter_app/cart_state.dart';
import 'package:release_ready_flutter_app/models/menu_item.dart';

void main() {
  group('CartStateData', () {
    test('calculates total count and price from cart items', () {
      const latte = MenuItem(
        id: 'latte',
        name: 'Latte',
        price: '₸900',
        priceValue: 900,
        img: 'assets/images/latte.jpg',
        category: 'Hot',
      );
      const cappuccino = MenuItem(
        id: 'cappuccino',
        name: 'Cappuccino',
        price: '₸800',
        priceValue: 800,
        img: 'assets/images/cappuccino.jpg',
        category: 'Hot',
      );

      const cart = CartStateData(
        items: [
          CartItemData(item: latte, quantity: 2),
          CartItemData(item: cappuccino, quantity: 1),
        ],
      );

      expect(cart.totalCount, 3);
      expect(cart.totalPrice, 2600);
    });
  });
}
