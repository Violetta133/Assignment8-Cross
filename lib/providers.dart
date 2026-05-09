import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_state.dart';
import 'bottom_navigation_state.dart';
import 'cart_state.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/cart_repository.dart';
import 'data/repositories/coffee_catalog_repository.dart';
import 'data/local/coffee_journal_database.dart';
import 'data/repositories/coffee_journal_repository.dart';
import 'data/repositories/menu_repository.dart';
import 'data/repositories/coffee_review_repository.dart';
import 'data/repositories/quotes_repository.dart';
import 'explore_state.dart';
import 'firebase/firebase_bootstrap.dart';
import 'inspire_state.dart';
import 'models/coffee_catalog_entry.dart';
import 'models/coffee_journal_entry.dart';
import 'models/coffee_review.dart';
import 'models/menu_item.dart';
import 'services/quotes_service.dart';

final sharedPrefsProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError();
});

class ThemeModeNotifier extends Notifier<bool> {
  static const _prefsKey = 'is_dark_mode';

  @override
  bool build() {
    return ref.read(sharedPrefsProvider).getBool(_prefsKey) ?? false;
  }

  Future<void> updateThemeMode(bool isDarkMode) async {
    state = isDarkMode;
    await ref.read(sharedPrefsProvider).setBool(_prefsKey, isDarkMode);
  }
}

final firebaseBootstrapProvider = Provider<FirebaseBootstrapResult>((ref) {
  throw UnimplementedError();
});

final quotesServiceProvider = Provider<QuotesService>((ref) {
  return QuotesService();
});

final coffeeJournalDatabaseProvider = Provider<CoffeeJournalDatabase>((ref) {
  return CoffeeJournalDatabase();
});

final coffeeJournalRepositoryProvider =
    Provider<CoffeeJournalRepository>((ref) {
  return CoffeeJournalRepository(
    ref.watch(coffeeJournalDatabaseProvider),
    ref.watch(sharedPrefsProvider),
  );
});

final coffeeReviewRepositoryProvider = Provider<CoffeeReviewRepository>((ref) {
  return CoffeeReviewRepository(ref.watch(firebaseBootstrapProvider));
});

final coffeeCatalogRepositoryProvider = Provider<CoffeeCatalogRepository>((ref) {
  return CoffeeCatalogRepository(ref.watch(firebaseBootstrapProvider));
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final prefs = ref.watch(sharedPrefsProvider);
  return LocalAuthRepository(prefs);
});

final cartRepositoryProvider = Provider<CartRepository>((ref) {
  final prefs = ref.watch(sharedPrefsProvider);
  return LocalCartRepository(prefs);
});

final menuRepositoryProvider = Provider<MenuRepository>((ref) {
  return const MockMenuRepository();
});

final quotesRepositoryProvider = Provider<QuotesRepository>((ref) {
  return RemoteQuotesRepository(ref.watch(quotesServiceProvider));
});

final menuProvider = FutureProvider<List<MenuItem>>((ref) {
  return ref.watch(menuRepositoryProvider).findAll();
});

final allCoffeeJournalEntriesProvider =
    FutureProvider<List<CoffeeJournalEntry>>((ref) {
  final username =
      ref.watch(authProvider.select((value) => value.currentUsername)) ?? '';
  return ref.watch(coffeeJournalRepositoryProvider).fetchAllEntries(username);
});

final coffeeJournalEntriesProvider =
    FutureProvider.family<List<CoffeeJournalEntry>, String>((ref, coffeeId) {
  final username =
      ref.watch(authProvider.select((value) => value.currentUsername)) ?? '';
  return ref
      .watch(coffeeJournalRepositoryProvider)
      .fetchEntriesForCoffee(username, coffeeId);
});

final coffeeReviewsProvider =
    StreamProvider.family<List<CoffeeReview>, String>((ref, coffeeId) {
  return ref.watch(coffeeReviewRepositoryProvider).watchReviews(coffeeId);
});

final coffeeCatalogProvider = StreamProvider<List<CoffeeCatalogEntry>>((ref) {
  return ref.watch(coffeeCatalogRepositoryProvider).watchCatalogEntries();
});

final authProvider = NotifierProvider<AuthNotifier, AuthStateData>(
  AuthNotifier.new,
);

final cartProvider = NotifierProvider<CartNotifier, CartStateData>(
  CartNotifier.new,
);

final bottomNavigationProvider =
    NotifierProvider<BottomNavigationNotifier, MainScreenState>(
  BottomNavigationNotifier.new,
);

final exploreProvider = NotifierProvider<ExploreNotifier, ExploreState>(
  ExploreNotifier.new,
);

final inspireProvider = AsyncNotifierProvider<InspireNotifier, InspireState>(
  InspireNotifier.new,
);

final themeModeProvider = NotifierProvider<ThemeModeNotifier, bool>(
  ThemeModeNotifier.new,
);
