import 'package:cloud_firestore/cloud_firestore.dart';

import '../../firebase/firebase_bootstrap.dart';
import '../../models/coffee_catalog_entry.dart';
import '../../models/menu_item.dart';

class CoffeeCatalogRepository {
  CoffeeCatalogRepository(this._bootstrap);

  final FirebaseBootstrapResult _bootstrap;

  bool get isEnabled => _bootstrap.isInitialized;
  String get statusMessage => _bootstrap.message;

  CollectionReference<Map<String, dynamic>> _catalogCollection() {
    return FirebaseFirestore.instance.collection('coffee_catalog');
  }

  Stream<List<CoffeeCatalogEntry>> watchCatalogEntries() {
    if (!isEnabled) {
      return Stream.value(const <CoffeeCatalogEntry>[]);
    }

    return _catalogCollection().snapshots().map((snapshot) {
      final entries = snapshot.docs
          .map((doc) => CoffeeCatalogEntry.fromMap(doc.data()))
          .where((entry) => entry.coffeeId.isNotEmpty)
          .toList();

      entries.sort((a, b) {
        final countDiff = b.favoritesCount.compareTo(a.favoritesCount);
        if (countDiff != 0) {
          return countDiff;
        }

        return a.coffeeName.compareTo(b.coffeeName);
      });
      return entries;
    });
  }

  Future<String?> toggleFavourite({
    required MenuItem coffee,
    required String username,
  }) async {
    if (!isEnabled) {
      return statusMessage;
    }

    final normalizedUsername = username.trim();
    if (normalizedUsername.isEmpty) {
      return 'Log in before saving favourites.';
    }

    final docRef = _catalogCollection().doc(coffee.id);

    try {
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final snapshot = await transaction.get(docRef);
        final data = snapshot.data() ?? <String, dynamic>{};
        final existing = data['favouriteUsernames'];
        final usernames = existing is List
            ? existing.map((item) => item.toString()).toList()
            : <String>[];

        if (usernames.contains(normalizedUsername)) {
          usernames.remove(normalizedUsername);
        } else {
          usernames.add(normalizedUsername);
        }

        transaction.set(docRef, {
          'coffeeId': coffee.id,
          'coffeeName': coffee.name,
          'category': coffee.category,
          'imagePath': coffee.img,
          'favoritesCount': usernames.length,
          'favouriteUsernames': usernames,
          'updatedAt': Timestamp.fromDate(DateTime.now()),
        }, SetOptions(merge: true));
      });

      return null;
    } catch (_) {
      return 'Could not update favourites.';
    }
  }
}
