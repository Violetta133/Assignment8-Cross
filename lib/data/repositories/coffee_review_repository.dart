import 'package:cloud_firestore/cloud_firestore.dart';

import '../../firebase/firebase_bootstrap.dart';
import '../../models/coffee_review.dart';
import '../../models/menu_item.dart';

class CoffeeReviewRepository {
  CoffeeReviewRepository(this._bootstrap);

  final FirebaseBootstrapResult _bootstrap;

  bool get isEnabled => _bootstrap.isInitialized;
  String get statusMessage => _bootstrap.message;

  CollectionReference<Map<String, dynamic>> _catalogCollection() {
    return FirebaseFirestore.instance.collection('coffee_catalog');
  }

  Stream<List<CoffeeReview>> watchReviews(String coffeeId) {
    if (!isEnabled) {
      return Stream.value(const <CoffeeReview>[]);
    }

    return _catalogCollection()
        .doc(coffeeId)
        .collection('reviews')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map(CoffeeReview.fromSnapshot).toList();
    });
  }

  Future<String?> addReview({
    required MenuItem coffee,
    required String authorName,
    required String text,
    required int rating,
  }) async {
    if (!isEnabled) {
      return statusMessage;
    }

    final normalizedText = text.trim();
    if (normalizedText.isEmpty) {
      return 'Write a short review before posting.';
    }

    try {
      final doc = _catalogCollection().doc(coffee.id);
      await doc.set({
        'coffeeId': coffee.id,
        'coffeeName': coffee.name,
        'category': coffee.category,
        'imagePath': coffee.img,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      }, SetOptions(merge: true));

      final review = CoffeeReview(
        coffeeId: coffee.id,
        coffeeName: coffee.name,
        authorName: authorName,
        text: normalizedText,
        rating: rating,
        createdAt: DateTime.now(),
      );

      await doc.collection('reviews').add(review.toJson());
      return null;
    } catch (_) {
      return 'Failed to send review to Cloud Firestore.';
    }
  }
}
