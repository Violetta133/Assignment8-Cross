import '../../models/coffee_quote.dart';
import '../../services/quotes_service.dart';

abstract class QuotesRepository {
  Future<List<CoffeeQuote>> fetchQuotes({int limit = 20});
}

class RemoteQuotesRepository implements QuotesRepository {
  const RemoteQuotesRepository(this._service);

  final QuotesService _service;

  @override
  Future<List<CoffeeQuote>> fetchQuotes({int limit = 20}) {
    return _service.fetchQuotes(limit: limit);
  }
}
