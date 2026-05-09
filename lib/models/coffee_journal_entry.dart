class CoffeeJournalEntry {
  const CoffeeJournalEntry({
    this.id,
    required this.ownerUsername,
    required this.coffeeId,
    required this.coffeeName,
    required this.title,
    required this.note,
    required this.rating,
    required this.createdAt,
    required this.updatedAt,
  });

  final int? id;
  final String ownerUsername;
  final String coffeeId;
  final String coffeeName;
  final String title;
  final String note;
  final int rating;
  final DateTime createdAt;
  final DateTime updatedAt;

  CoffeeJournalEntry copyWith({
    int? id,
    String? ownerUsername,
    String? coffeeId,
    String? coffeeName,
    String? title,
    String? note,
    int? rating,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CoffeeJournalEntry(
      id: id ?? this.id,
      ownerUsername: ownerUsername ?? this.ownerUsername,
      coffeeId: coffeeId ?? this.coffeeId,
      coffeeName: coffeeName ?? this.coffeeName,
      title: title ?? this.title,
      note: note ?? this.note,
      rating: rating ?? this.rating,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory CoffeeJournalEntry.fromMap(Map<String, Object?> map) {
    return CoffeeJournalEntry(
      id: map['id'] as int?,
      ownerUsername: map['owner_username'] as String? ?? '',
      coffeeId: map['coffee_id'] as String? ?? '',
      coffeeName: map['coffee_name'] as String? ?? '',
      title: map['title'] as String? ?? '',
      note: map['note'] as String? ?? '',
      rating: map['rating'] as int? ?? 0,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        map['created_at'] as int? ?? 0,
      ),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        map['updated_at'] as int? ?? 0,
      ),
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'owner_username': ownerUsername,
      'coffee_id': coffeeId,
      'coffee_name': coffeeName,
      'title': title,
      'note': note,
      'rating': rating,
      'created_at': createdAt.millisecondsSinceEpoch,
      'updated_at': updatedAt.millisecondsSinceEpoch,
    };
  }
}
