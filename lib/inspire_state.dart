import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'models/coffee_quote.dart';
import 'providers.dart';

class InspireState {
  const InspireState({
    this.allQuotes = const [],
    this.favouriteIds = const {},
    this.showFavouritesOnly = false,
    this.searchQuery = '',
  });

  final List<CoffeeQuote> allQuotes;
  final Set<int> favouriteIds;
  final bool showFavouritesOnly;
  final String searchQuery;

  List<CoffeeQuote> get visibleQuotes {
    final normalizedQuery = searchQuery.trim().toLowerCase();

    return allQuotes.where((quote) {
      if (showFavouritesOnly && !favouriteIds.contains(quote.id)) {
        return false;
      }

      if (normalizedQuery.isEmpty) {
        return true;
      }

      return quote.quote.toLowerCase().contains(normalizedQuery) ||
          quote.author.toLowerCase().contains(normalizedQuery);
    }).toList();
  }

  InspireState copyWith({
    List<CoffeeQuote>? allQuotes,
    Set<int>? favouriteIds,
    bool? showFavouritesOnly,
    String? searchQuery,
  }) {
    return InspireState(
      allQuotes: allQuotes ?? this.allQuotes,
      favouriteIds: favouriteIds ?? this.favouriteIds,
      showFavouritesOnly: showFavouritesOnly ?? this.showFavouritesOnly,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

class InspireNotifier extends AsyncNotifier<InspireState> {
  @override
  Future<InspireState> build() async {
    final username =
        ref.watch(authProvider.select((value) => value.currentUsername)) ?? 'guest';
    final prefs = ref.read(sharedPrefsProvider);
    final stored = prefs.getStringList(_favsKey(username)) ?? const [];
    final quotes = await ref.read(quotesRepositoryProvider).fetchQuotes(limit: 20);
    return InspireState(
      allQuotes: quotes,
      favouriteIds: stored
          .map(int.tryParse)
          .whereType<int>()
          .toSet(),
    );
  }

  void updateSearch(String value) {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncData(current.copyWith(searchQuery: value));
  }

  void toggleFilter() {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncData(
      current.copyWith(showFavouritesOnly: !current.showFavouritesOnly),
    );
  }

  Future<void> toggleFavourite(int id) async {
    final current = state.valueOrNull;
    if (current == null) return;

    final updated = Set<int>.from(current.favouriteIds);
    if (updated.contains(id)) {
      updated.remove(id);
    } else {
      updated.add(id);
    }

    state = AsyncData(current.copyWith(favouriteIds: updated));
    final prefs = ref.read(sharedPrefsProvider);
    final username = ref.read(authProvider).currentUsername ?? 'guest';
    await prefs.setStringList(
      _favsKey(username),
      updated.map((value) => value.toString()).toList(),
    );
  }

  Future<void> refreshQuotes() async {
    final current = state.valueOrNull ?? const InspireState();
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final quotes =
          await ref.read(quotesRepositoryProvider).fetchQuotes(limit: 20);
      return current.copyWith(allQuotes: quotes);
    });
  }

  String _favsKey(String username) {
    final normalizedUsername = username.trim().isEmpty ? 'guest' : username.trim();
    return 'favourite_quote_ids_$normalizedUsername';
  }
}
