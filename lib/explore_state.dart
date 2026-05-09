import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers.dart';

class ExploreState {
  const ExploreState({
    this.previousSearches = const [],
    this.searchQuery = '',
  });

  final List<String> previousSearches;
  final String searchQuery;

  ExploreState copyWith({
    List<String>? previousSearches,
    String? searchQuery,
  }) {
    return ExploreState(
      previousSearches: previousSearches ?? this.previousSearches,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

class ExploreNotifier extends Notifier<ExploreState> {
  @override
  ExploreState build() {
    final username =
        ref.watch(authProvider.select((value) => value.currentUsername)) ?? 'guest';
    final prefs = ref.read(sharedPrefsProvider);
    return ExploreState(
      previousSearches: prefs.getStringList(_searchHistoryKey(username)) ?? const [],
    );
  }

  Future<void> startSearch(String rawQuery) async {
    final query = rawQuery.trim();
    if (query.isEmpty) return;

    final updatedSearches = state.previousSearches.contains(query)
        ? state.previousSearches
        : [...state.previousSearches, query];

    state = state.copyWith(
      searchQuery: query,
      previousSearches: updatedSearches,
    );
    await _persist(updatedSearches);
  }

  Future<void> removeSearch(String value) async {
    final updatedSearches =
        state.previousSearches.where((item) => item != value).toList();

    state = state.copyWith(
      previousSearches: updatedSearches,
      searchQuery: state.searchQuery == value ? '' : state.searchQuery,
    );
    await _persist(updatedSearches);
  }

  Future<void> clearHistory() async {
    state = const ExploreState();
    final prefs = ref.read(sharedPrefsProvider);
    final username = ref.read(authProvider).currentUsername ?? 'guest';
    await prefs.remove(_searchHistoryKey(username));
  }

  void clearQuery() {
    state = state.copyWith(searchQuery: '');
  }

  Future<void> _persist(List<String> searches) async {
    final prefs = ref.read(sharedPrefsProvider);
    final username = ref.read(authProvider).currentUsername ?? 'guest';
    final key = _searchHistoryKey(username);
    if (searches.isEmpty) {
      await prefs.remove(key);
      return;
    }
    await prefs.setStringList(key, searches);
  }

  String _searchHistoryKey(String username) {
    final normalizedUsername = username.trim().isEmpty ? 'guest' : username.trim();
    return 'explore_previous_searches_$normalizedUsername';
  }
}
