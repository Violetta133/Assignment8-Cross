import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/coffee_quote.dart';
import '../providers.dart';
import '../utils/app_colors.dart';

class InspirePage extends ConsumerStatefulWidget {
  const InspirePage({super.key});

  @override
  ConsumerState<InspirePage> createState() => _InspirePageState();
}

class _InspirePageState extends ConsumerState<InspirePage> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final inspireAsync = ref.watch(inspireProvider);

    return Scaffold(
      backgroundColor: appBackground(context),
      body: inspireAsync.when(
        loading: () => const _LoadingView(),
        error: (error, _) => _ErrorView(
          message: error.toString(),
          onRetry: () async {
            await ref.read(inspireProvider.notifier).refreshQuotes();
          },
        ),
        data: (inspire) {
          if (_searchController.text != inspire.searchQuery) {
            _searchController.value = TextEditingValue(
              text: inspire.searchQuery,
              selection: TextSelection.collapsed(
                offset: inspire.searchQuery.length,
              ),
            );
          }

          return _QuoteListView(
            quotes: inspire.visibleQuotes,
            allCount: inspire.allQuotes.length,
            favouriteIds: inspire.favouriteIds,
            showFavouritesOnly: inspire.showFavouritesOnly,
            searchController: _searchController,
            searchQuery: inspire.searchQuery,
            onSearchChanged: (value) =>
                ref.read(inspireProvider.notifier).updateSearch(value),
            onToggleFilter: () =>
                ref.read(inspireProvider.notifier).toggleFilter(),
            onToggleFavourite: (id) =>
                ref.read(inspireProvider.notifier).toggleFavourite(id),
            onRefresh: () => ref.read(inspireProvider.notifier).refreshQuotes(),
          );
        },
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        _inspireAppBar(),
        const SliverFillRemaining(
          child: Center(
            child: CircularProgressIndicator(color: kCaramel),
          ),
        ),
      ],
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        _inspireAppBar(),
        SliverFillRemaining(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.wifi_off_rounded, size: 60, color: kCaramel),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: appTextSecondary(context),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 28),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kCaramel,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 28,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Try Again'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _QuoteListView extends StatelessWidget {
  const _QuoteListView({
    required this.quotes,
    required this.allCount,
    required this.favouriteIds,
    required this.showFavouritesOnly,
    required this.searchController,
    required this.searchQuery,
    required this.onSearchChanged,
    required this.onToggleFilter,
    required this.onToggleFavourite,
    required this.onRefresh,
  });

  final List<CoffeeQuote> quotes;
  final int allCount;
  final Set<int> favouriteIds;
  final bool showFavouritesOnly;
  final TextEditingController searchController;
  final String searchQuery;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onToggleFilter;
  final Future<void> Function(int id) onToggleFavourite;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        _inspireAppBar(),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: appSurface(context),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: appBorder(context)),
              ),
              child: TextField(
                controller: searchController,
                onChanged: onSearchChanged,
                decoration: InputDecoration(
                  icon: const Icon(Icons.search_rounded, color: kCaramel),
                  hintText: 'Search quotes or authors',
                  hintStyle: TextStyle(color: appTextSecondary(context)),
                  border: InputBorder.none,
                  suffixIcon: searchQuery.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () {
                            searchController.clear();
                            onSearchChanged('');
                          },
                          icon: const Icon(
                            Icons.close_rounded,
                            color: kTextMid,
                          ),
                        ),
                ),
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(
              children: [
                _FilterChip(
                  label: 'All  $allCount',
                  selected: !showFavouritesOnly,
                  onTap: showFavouritesOnly ? onToggleFilter : null,
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Favourites  ${favouriteIds.length}',
                  selected: showFavouritesOnly,
                  onTap: showFavouritesOnly ? null : onToggleFilter,
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: onRefresh,
                  icon: const Icon(
                    Icons.refresh_rounded,
                    size: 15,
                    color: kCaramel,
                  ),
                  label: const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ),
        if (showFavouritesOnly && quotes.isEmpty)
          const SliverFillRemaining(
            child: Center(
              child: Icon(
                Icons.favorite_border_rounded,
                size: 48,
                color: kCaramel,
              ),
            ),
          ),
        if (!showFavouritesOnly && searchQuery.isNotEmpty && quotes.isEmpty)
          const SliverFillRemaining(
            child: Center(
              child: Icon(
                Icons.search_off_rounded,
                size: 48,
                color: kCaramel,
              ),
            ),
          ),
        if (quotes.isNotEmpty)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, i) => _QuoteCard(
                  quote: quotes[i],
                  isFavourite: favouriteIds.contains(quotes[i].id),
                  onToggleFavourite: () => onToggleFavourite(quotes[i].id),
                ),
                childCount: quotes.length,
              ),
            ),
          ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? kCaramel : appSurface(context),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? kCaramel : appBorder(context)),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : appTextSecondary(context),
          ),
        ),
      ),
    );
  }
}

class _QuoteCard extends StatelessWidget {
  const _QuoteCard({
    required this.quote,
    required this.isFavourite,
    required this.onToggleFavourite,
  });

  final CoffeeQuote quote;
  final bool isFavourite;
  final VoidCallback onToggleFavourite;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: appSurface(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isFavourite
              ? kCaramel.withValues(alpha: 0.5)
              : appBorder(context),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: kCaramel.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '${quote.id}',
                    style: const TextStyle(
                      color: kCaramel,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.format_quote_rounded, color: kCaramel, size: 20),
              const Spacer(),
              IconButton(
                onPressed: onToggleFavourite,
                tooltip: isFavourite
                    ? 'Remove from favourites'
                    : 'Save to favourites',
                splashRadius: 20,
                visualDensity: VisualDensity.compact,
                icon: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  transitionBuilder: (child, animation) => ScaleTransition(
                    scale: animation,
                    child: child,
                  ),
                  child: Icon(
                    isFavourite
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    key: ValueKey(isFavourite),
                    color: isFavourite ? Colors.redAccent : kTextMid,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            quote.quote,
            style: TextStyle(
              color: appTextPrimary(context),
              fontSize: 14,
              height: 1.5,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '— ${quote.author}',
            style: TextStyle(
              color: appTextSecondary(context),
              fontSize: 13,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}

SliverAppBar _inspireAppBar() {
  return const SliverAppBar(
    expandedHeight: 160,
    pinned: true,
    backgroundColor: kEspresso,
    title: Text(
      'Inspire',
      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
    ),
    flexibleSpace: FlexibleSpaceBar(
      background: ColoredBox(
        color: kEspresso,
        child: Center(
          child: Icon(
            Icons.format_quote_rounded,
            color: Colors.white12,
            size: 100,
          ),
        ),
      ),
    ),
  );
}
