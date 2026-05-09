class CoffeeCatalogEntry {
  const CoffeeCatalogEntry({
    required this.coffeeId,
    required this.coffeeName,
    required this.category,
    required this.imagePath,
    required this.favoritesCount,
    required this.favouriteUsernames,
  });

  final String coffeeId;
  final String coffeeName;
  final String category;
  final String imagePath;
  final int favoritesCount;
  final List<String> favouriteUsernames;

  factory CoffeeCatalogEntry.fromMap(Map<String, dynamic> map) {
    final usernames = map['favouriteUsernames'];

    return CoffeeCatalogEntry(
      coffeeId: map['coffeeId'] as String? ?? '',
      coffeeName: map['coffeeName'] as String? ?? '',
      category: map['category'] as String? ?? '',
      imagePath: map['imagePath'] as String? ?? '',
      favoritesCount: map['favoritesCount'] as int? ?? 0,
      favouriteUsernames: usernames is List
          ? usernames.map((item) => item.toString()).toList()
          : const [],
    );
  }

  bool isFavouriteFor(String username) {
    return favouriteUsernames.contains(username.trim());
  }
}
