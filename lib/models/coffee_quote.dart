class CoffeeQuote {
  final int id;
  final String quote;
  final String author;

  const CoffeeQuote({
    required this.id,
    required this.quote,
    required this.author,
  });

  factory CoffeeQuote.fromJson(Map<String, dynamic> json) {
    return CoffeeQuote(
      id: json['id'] as int,
      quote: json['quote'] as String,
      author: json['author'] as String,
    );
  }

  /// Serialises this instance back to a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'quote': quote,
      'author': author,
    };
  }

  @override
  String toString() => 'CoffeeQuote(id: $id, author: $author)';
}
