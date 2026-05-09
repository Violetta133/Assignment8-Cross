import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../explore_state.dart';
import '../providers.dart';
import '../utils/app_colors.dart';

class AdvancedPage extends ConsumerStatefulWidget {
  const AdvancedPage({super.key});

  @override
  ConsumerState<AdvancedPage> createState() => _AdvancedPageState();
}

class _AdvancedPageState extends ConsumerState<AdvancedPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final explore = ref.watch(exploreProvider);
    final cart = ref.watch(cartProvider);
    final menuAsync = ref.watch(menuProvider);
    final width = MediaQuery.of(context).size.width;
    final columns = width > 600 ? 3 : 2;

    if (_searchController.text != explore.searchQuery) {
      _searchController.value = TextEditingValue(
        text: explore.searchQuery,
        selection: TextSelection.collapsed(offset: explore.searchQuery.length),
      );
    }

    return Scaffold(
      backgroundColor: appBackground(context),
      body: menuAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: kCaramel),
        ),
        error: (error, _) => _ExploreLoadErrorView(
          message: error.toString(),
          onRetry: () => ref.invalidate(menuProvider),
        ),
        data: (items) {
          final query = explore.searchQuery.toLowerCase();
          final filteredItems = explore.searchQuery.isEmpty
              ? items
              : items.where((item) {
                  return item.name.toLowerCase().contains(query) ||
                      item.category.toLowerCase().contains(query) ||
                      item.description.toLowerCase().contains(query);
                }).toList();

          return CustomScrollView(
            slivers: [
              const SliverAppBar(
                expandedHeight: 160,
                pinned: true,
                backgroundColor: kEspresso,
                title: Text(
                  'Explore',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  background: ColoredBox(
                    color: kEspresso,
                    child: Center(
                      child: Icon(
                        Icons.grid_view_rounded,
                        color: Colors.white12,
                        size: 100,
                      ),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: _buildSearchPanel(explore),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 110),
                sliver: filteredItems.isEmpty
                    ? SliverToBoxAdapter(
                        child: Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: appSurface(context),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: appBorder(context)),
                          ),
                          child: Column(
                            children: [
                              const Icon(
                                Icons.search_off_rounded,
                                size: 44,
                                color: kTextLight,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'No drinks found for "${explore.searchQuery}".',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: appTextPrimary(context),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Try one of your saved searches or use a broader keyword like Hot or Latte.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: appTextSecondary(context),
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : SliverGrid(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.72,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (context, i) {
                            final item = filteredItems[i];
                            return GestureDetector(
                              onTap: () => context.go('/coffee/${item.id}'),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: appSurface(context),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: appBorder(context)),
                                ),
                                clipBehavior: Clip.hardEdge,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Image.asset(
                                        item.img,
                                        width: double.infinity,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => Container(
                                          color: appBorder(context),
                                          child: const Center(
                                            child: Icon(
                                              Icons.coffee,
                                              color: kCaramel,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(8),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13,
                                              color: appTextPrimary(context),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                item.price,
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  color: kCaramel,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              InkWell(
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                                onTap: () async {
                                                  await ref
                                                      .read(cartProvider.notifier)
                                                      .addToCart(item);

                                                  if (!context.mounted) return;
                                                  ScaffoldMessenger.of(context)
                                                      .showSnackBar(
                                                    SnackBar(
                                                      content:
                                                          Text('${item.name} added!'),
                                                      backgroundColor: kCaramel,
                                                      duration: const Duration(
                                                        seconds: 1,
                                                      ),
                                                    ),
                                                  );
                                                },
                                                child: Container(
                                                  padding: const EdgeInsets.all(4),
                                                  decoration: BoxDecoration(
                                                    color: kCaramel.withValues(
                                                      alpha: 0.15,
                                                    ),
                                                    shape: BoxShape.circle,
                                                  ),
                                                  child: const Icon(
                                                    Icons.add,
                                                    size: 16,
                                                    color: kCaramel,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                          childCount: filteredItems.length,
                        ),
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: cart.totalCount > 0
          ? FloatingActionButton.extended(
              onPressed: () => context.go('/cart'),
              backgroundColor: kEspresso,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.shopping_bag_outlined),
              label: Text('${cart.totalCount}'),
            )
          : null,
    );
  }

  Widget _buildSearchPanel(ExploreState explore) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: appSurface(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: appBorder(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Search Drinks',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: appTextPrimary(context),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (value) =>
                      ref.read(exploreProvider.notifier).startSearch(value),
                  decoration: InputDecoration(
                    hintText: 'Search by drink or category',
                    filled: true,
                    fillColor: appBackground(context),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: kSand),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: kSand),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: kCaramel, width: 1.4),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              IconButton.filled(
                style: IconButton.styleFrom(
                  backgroundColor: kCaramel,
                  foregroundColor: Colors.white,
                ),
                onPressed: () => ref
                    .read(exploreProvider.notifier)
                    .startSearch(_searchController.text),
                icon: const Icon(Icons.search_rounded),
              ),
              const SizedBox(width: 6),
              PopupMenuButton<String>(
                tooltip: 'Previous searches',
                icon: const Icon(
                  Icons.arrow_drop_down_circle_outlined,
                  color: kCaramel,
                ),
                onSelected: (value) =>
                    ref.read(exploreProvider.notifier).startSearch(value),
                itemBuilder: (context) {
                  if (explore.previousSearches.isEmpty) {
                    return const [
                      PopupMenuItem<String>(
                        enabled: false,
                        child: Text('No saved searches yet'),
                      ),
                    ];
                  }
                  return explore.previousSearches
                      .map(
                        (search) => PopupMenuItem<String>(
                          value: search,
                          child: Text(search),
                        ),
                      )
                      .toList();
                },
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SizedBox.shrink(),
              if (explore.previousSearches.isNotEmpty)
                TextButton(
                  onPressed: () => ref.read(exploreProvider.notifier).clearHistory(),
                  child: const Text('Clear history'),
                ),
            ],
          ),
          if (explore.previousSearches.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: explore.previousSearches
                  .map(
                    (search) => InputChip(
                      label: Text(search),
                      onPressed: () => ref
                          .read(exploreProvider.notifier)
                          .startSearch(search),
                      onDeleted: () => ref
                          .read(exploreProvider.notifier)
                          .removeSearch(search),
                      deleteIconColor: kTextMid,
                      backgroundColor: kCream,
                      side: const BorderSide(color: kSand),
                    ),
                  )
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }
}

class _ExploreLoadErrorView extends StatelessWidget {
  const _ExploreLoadErrorView({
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
                Icons.cloud_off_rounded,
                size: 52,
                color: Colors.redAccent,
              ),
              const SizedBox(height: 14),
              const Text(
                'Could not load drinks',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: kTextDark,
                ),
              ),
              const SizedBox(height: 8),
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
                label: const Text('Try Again'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
