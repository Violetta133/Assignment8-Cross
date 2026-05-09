import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../cart_state.dart';
import '../components/theme_button.dart';
import '../data/mock_data.dart';
import '../models/coffee_catalog_entry.dart';
import '../providers.dart';
import '../utils/app_colors.dart';
import '../widgets/category_card.dart';
import '../widgets/menu_card.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  String _selectedCategory = 'All';

  @override
  Widget build(BuildContext context) {
    final isDarkTheme = ref.watch(themeModeProvider);
    final auth = ref.watch(authProvider);
    final cart = ref.watch(cartProvider);
    final cartStream = ref.read(cartProvider.notifier).watchCart();
    final menuAsync = ref.watch(menuProvider);
    final catalogAsync = ref.watch(coffeeCatalogProvider);

    return Scaffold(
      backgroundColor: appBackground(context),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'Vio Coffee',
          style: TextStyle(
            color: appTextPrimary(context),
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        actions: [
          ThemeButton(
            changeThemeMode: (isDarkMode) {
              ref.read(themeModeProvider.notifier).updateThemeMode(isDarkMode);
            },
          ),
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_bag_outlined, color: kCaramel),
                onPressed: () => context.go('/cart'),
              ),
              StreamBuilder<CartStateData>(
                stream: cartStream,
                initialData: cart,
                builder: (context, snapshot) {
                  final cartData = snapshot.data ?? cart;
                  if (cartData.totalCount == 0) {
                    return const SizedBox.shrink();
                  }

                  return Positioned(
                    right: 6,
                    top: 6,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: const BoxDecoration(
                        color: kCaramel,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '${cartData.totalCount}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: menuAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: kCaramel),
        ),
        error: (error, _) => _MenuLoadErrorView(
          message: error.toString(),
          onRetry: () => ref.invalidate(menuProvider),
        ),
        data: (all) {
          final filtered = _selectedCategory == 'All'
              ? all
              : all.where((m) => m.category == _selectedCategory).toList();
          final username = auth.currentUsername ?? '';
          final catalogById = {
            for (final entry in catalogAsync.valueOrNull ?? const <CoffeeCatalogEntry>[])
              entry.coffeeId: entry,
          };
          final featuredItems = [...all]..sort((a, b) {
            final aLikes = catalogById[a.id]?.favoritesCount ?? 0;
            final bLikes = catalogById[b.id]?.favoritesCount ?? 0;
            final likesDiff = bLikes.compareTo(aLikes);
            if (likesDiff != 0) {
              return likesDiff;
            }
            return a.name.compareTo(b.name);
          });

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 110),
            children: [
              Text(
                'Welcome Back!',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: appTextPrimary(context),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                height: 140,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    colors: isDarkTheme
                        ? const [Color(0xFF2D241D), Color(0xFF43352A)]
                        : const [Color(0xFF6F4E37), Color(0xFFA67B5B)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: 20,
                      bottom: 10,
                      child: Icon(
                        Icons.coffee,
                        size: 90,
                        color: isDarkTheme ? Colors.white12 : Colors.white10,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Special Offer',
                            style: TextStyle(
                              color: isDarkTheme
                                  ? kDarkTextSecondary
                                  : Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Buy 2 Get 1 FREE!',
                            style: TextStyle(
                              color: isDarkTheme
                                  ? kDarkTextPrimary
                                  : Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 25),
              Text(
                'The Best',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: appTextPrimary(context),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 214,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount:
                      featuredItems.length < 4 ? featuredItems.length : 4,
                  itemBuilder: (_, i) {
                    final item = featuredItems[i];
                    final entry = catalogById[item.id];
                    final likes = entry?.favoritesCount ?? 0;
                    return MenuCard(
                      item: item,
                      likesCount: likes,
                      isFavourite: entry?.isFavouriteFor(username) ?? false,
                      onTap: () => context.go('/coffee/${item.id}'),
                    );
                  },
                ),
              ),
              const SizedBox(height: 25),
              Text(
                'Categories',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: appTextPrimary(context),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 45,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: kCategories.length,
                  itemBuilder: (_, i) => CategoryCard(
                    label: kCategories[i],
                    selected: _selectedCategory == kCategories[i],
                    onTap: () => setState(() => _selectedCategory = kCategories[i]),
                  ),
                ),
              ),
              const SizedBox(height: 25),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'All Drinks',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: appTextPrimary(context),
                    ),
                  ),
                  Text(
                    '${filtered.length} items',
                    style: TextStyle(
                      color: appTextSecondary(context),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filtered.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, i) {
                  final item = filtered[i];
                  return Container(
                    decoration: BoxDecoration(
                      color: appSurface(context),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: appBorder(context), width: 0.5),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      onTap: () => context.go('/coffee/${item.id}'),
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.asset(
                          item.img,
                          width: 50,
                          height: 50,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              const Icon(Icons.coffee, color: kCaramel),
                        ),
                      ),
                      title: Text(
                        item.name,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: appTextPrimary(context),
                        ),
                      ),
                      subtitle: Text(
                        item.category,
                        style: TextStyle(
                          fontSize: 12,
                          color: appTextSecondary(context),
                        ),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            item.price,
                            style: const TextStyle(
                              color: kCaramel,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 8),
                          InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: () => _toggleFavourite(item, username),
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: Icon(
                                (catalogById[item.id]?.isFavouriteFor(username) ??
                                        false)
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                size: 20,
                                color:
                                    (catalogById[item.id]?.isFavouriteFor(username) ??
                                            false)
                                        ? Colors.redAccent
                                        : appTextSecondary(context),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _toggleFavourite(item, String username) async {
    final message =
        await ref.read(coffeeCatalogRepositoryProvider).toggleFavourite(
              coffee: item,
              username: username,
            );

    if (!mounted || message == null) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
      ),
    );
  }

}

class _MenuLoadErrorView extends StatelessWidget {
  const _MenuLoadErrorView({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: kMilk,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: kSand),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 52,
                color: Colors.redAccent,
              ),
              const SizedBox(height: 14),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: kTextMid),
              ),
              const SizedBox(height: 18),
              ElevatedButton.icon(
                onPressed: onRetry,
                style: ElevatedButton.styleFrom(
                  backgroundColor: kCaramel,
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
