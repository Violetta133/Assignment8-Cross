import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/coffee_quote.dart';

class QuotesService {
  static const String _baseUrl = 'https://dummyjson.com';


  Future<List<CoffeeQuote>> fetchQuotes({int limit = 20}) async {
    final uri = Uri.parse('$_baseUrl/quotes?limit=$limit');

    try {
      final response = await http.get(uri).timeout(
        const Duration(seconds: 10),
      );

      if (response.statusCode != 200) {
        throw QuotesServiceException(
          'Server error: ${response.statusCode}',
        );
      }

      final Map<String, dynamic> body =
          jsonDecode(response.body) as Map<String, dynamic>;

      final List<dynamic> raw = body['quotes'] as List<dynamic>;

      return raw
          .map((item) => CoffeeQuote.fromJson(item as Map<String, dynamic>))
          .toList();
    } on QuotesServiceException {
      rethrow; 
    } catch (e) {
      throw QuotesServiceException('Network error: $e');
    }
  }
}

class QuotesServiceException implements Exception {
  final String message;
  const QuotesServiceException(this.message);

  @override
  String toString() => message;
}
