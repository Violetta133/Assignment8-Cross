import 'package:cloud_firestore/cloud_firestore.dart';

class CoffeeReview {
  CoffeeReview({
    this.id,
    required this.coffeeId,
    required this.coffeeName,
    required this.authorName,
    required this.text,
    required this.rating,
    required this.createdAt,
  });

  final String? id;
  final String coffeeId;
  final String coffeeName;
  final String authorName;
  final String text;
  final int rating;
  final DateTime createdAt;

  factory CoffeeReview.fromSnapshot(
      DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    final timestamp = data['createdAt'];

    return CoffeeReview(
      id: doc.id,
      coffeeId: data['coffeeId'] as String? ?? '',
      coffeeName: data['coffeeName'] as String? ?? '',
      authorName: data['authorName'] as String? ?? 'Anonymous',
      text: data['text'] as String? ?? '',
      rating: data['rating'] as int? ?? 0,
      createdAt: timestamp is Timestamp
          ? timestamp.toDate()
          : DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'coffeeId': coffeeId,
      'coffeeName': coffeeName,
      'authorName': authorName,
      'text': text,
      'rating': rating,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
