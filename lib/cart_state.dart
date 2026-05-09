import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'models/menu_item.dart';
import 'providers.dart';

class CartItemData {
  const CartItemData({
    required this.item,
    this.quantity = 1,
  });

  final MenuItem item;
  final int quantity;

  CartItemData copyWith({
    MenuItem? item,
    int? quantity,
  }) {
    return CartItemData(
      item: item ?? this.item,
      quantity: quantity ?? this.quantity,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'item': item.toJson(),
      'quantity': quantity,
    };
  }

  factory CartItemData.fromJson(Map<String, dynamic> json) {
    return CartItemData(
      item: MenuItem.fromJson(json['item'] as Map<String, dynamic>),
      quantity: json['quantity'] as int? ?? 1,
    );
  }
}

class CartStateData {
  const CartStateData({
    this.items = const [],
    this.message = 'Your cart is empty',
  });

  final List<CartItemData> items;
  final String message;

  int get totalCount => items.fold(0, (sum, e) => sum + e.quantity);
  int get totalPrice =>
      items.fold(0, (sum, e) => sum + e.item.priceValue * e.quantity);

  CartStateData copyWith({
    List<CartItemData>? items,
    String? message,
  }) {
    return CartStateData(
      items: items ?? this.items,
      message: message ?? this.message,
    );
  }
}

class CartNotifier extends Notifier<CartStateData> {
  final StreamController<CartStateData> _cartStreamController =
      StreamController<CartStateData>.broadcast();

  @override
  CartStateData build() {
    ref.onDispose(() {
      _cartStreamController.close();
    });

    final username =
        ref.watch(authProvider.select((value) => value.currentUsername)) ?? 'guest';
    final items = ref.read(cartRepositoryProvider).restore(username);
    return CartStateData(
      items: items,
      message: items.isEmpty ? 'Your cart is empty' : 'Cart restored',
    );
  }

  Stream<CartStateData> watchCart() {
    return _cartStreamController.stream;
  }

  Future<void> addToCart(MenuItem item) async {
    final items = [...state.items];
    final index = items.indexWhere((entry) => entry.item.id == item.id);

    if (index >= 0) {
      final current = items[index];
      items[index] = current.copyWith(quantity: current.quantity + 1);
    } else {
      items.add(CartItemData(item: item));
    }

    await _update(items, '${item.name} added to cart');
  }

  Future<void> removeFromCart(String id) async {
    CartItemData? removed;
    for (final entry in state.items) {
      if (entry.item.id == id) {
        removed = entry;
        break;
      }
    }
    final items = state.items.where((entry) => entry.item.id != id).toList();
    await _update(
      items,
      removed == null ? 'Cart updated' : '${removed.item.name} removed from cart',
    );
  }

  Future<void> increment(String id) async {
    final items = [...state.items];
    final index = items.indexWhere((entry) => entry.item.id == id);
    if (index < 0) return;

    final current = items[index];
    items[index] = current.copyWith(quantity: current.quantity + 1);
    await _update(items, '${current.item.name} quantity increased');
  }

  Future<void> decrement(String id) async {
    final items = [...state.items];
    final index = items.indexWhere((entry) => entry.item.id == id);
    if (index < 0) return;

    final current = items[index];
    if (current.quantity > 1) {
      items[index] = current.copyWith(quantity: current.quantity - 1);
      await _update(items, '${current.item.name} quantity decreased');
      return;
    }

    items.removeAt(index);
    await _update(items, '${current.item.name} removed from cart');
  }

  Future<void> clear() async {
    await _update(const [], 'Cart cleared');
  }

  Future<void> _update(List<CartItemData> items, String message) async {
    state = CartStateData(items: items, message: message);
    if (!_cartStreamController.isClosed) {
      _cartStreamController.add(state);
    }
    final username =
        ref.read(authProvider).currentUsername ?? 'guest';
    await ref.read(cartRepositoryProvider).save(username, items);
  }
}
