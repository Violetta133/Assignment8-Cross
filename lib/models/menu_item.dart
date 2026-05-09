class MenuItem {
  final String id;
  final String name;
  final String price;
  final int priceValue;
  final String img;
  final String category;
  final String description;

  const MenuItem({
    required this.id,
    required this.name,
    required this.price,
    required this.priceValue,
    required this.img,
    required this.category,
    this.description = '',
  });

  /// Creates a [MenuItem] from a JSON map (e.g., parsed from an API response).
  factory MenuItem.fromJson(Map<String, dynamic> json) {
    return MenuItem(
      id: json['id'] as String,
      name: json['name'] as String,
      price: json['price'] as String,
      priceValue: json['priceValue'] as int,
      img: json['img'] as String,
      category: json['category'] as String,
      description: (json['description'] as String?) ?? '',
    );
  }

  /// Converts this [MenuItem] to a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'priceValue': priceValue,
      'img': img,
      'category': category,
      'description': description,
    };
  }
}
