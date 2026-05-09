import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../cart_state.dart';

abstract class CartRepository {
  List<CartItemData> restore(String username);
  Future<void> save(String username, List<CartItemData> items);
}

class LocalCartRepository implements CartRepository {
  const LocalCartRepository(this._prefs);

  final SharedPreferences _prefs;

  @override
  List<CartItemData> restore(String username) {
    final raw = _prefs.getString(_cartItemsKey(username));
    if (raw == null || raw.isEmpty) {
      return const [];
    }

    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((item) => CartItemData.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<void> save(String username, List<CartItemData> items) async {
    final key = _cartItemsKey(username);
    if (items.isEmpty) {
      await _prefs.remove(key);
      return;
    }

    final payload = jsonEncode(items.map((item) => item.toJson()).toList());
    await _prefs.setString(key, payload);
  }

  String _cartItemsKey(String username) {
    final normalizedUsername = username.trim().isEmpty ? 'guest' : username.trim();
    return 'cart_items_$normalizedUsername';
  }
}
