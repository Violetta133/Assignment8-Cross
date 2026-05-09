import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'providers.dart';
import 'utils/app_colors.dart';
import 'screens/account_screen.dart';
import 'screens/advanced_page.dart';
import 'screens/cart_screen.dart';
import 'screens/detail_page.dart';
import 'screens/home_page.dart';
import 'screens/inspire_page.dart';
import 'screens/login_screen.dart';
import 'screens/not_found_screen.dart';
import 'screens/register_screen.dart';
import 'screens/splash_screen.dart';

final goRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      final location = state.matchedLocation;
      if (location == '/splash') {
        return null;
      }

      final isAuthRoute = location == '/login' || location == '/register';

      if (!authState.isLoggedIn && !isAuthRoute) {
        return '/login';
      }

      if (authState.isLoggedIn && isAuthRoute) {
        return '/';
      }

      return null;
    },
    errorBuilder: (context, state) => const NotFoundScreen(),
    routes: [
      GoRoute(
        path: '/splash',
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: '/',
            name: 'home',
            builder: (context, state) => const HomePage(),
          ),
          GoRoute(
            path: '/explore',
            name: 'explore',
            builder: (context, state) => const AdvancedPage(),
          ),
          GoRoute(
            path: '/cart',
            name: 'cart',
            builder: (context, state) => const CartScreen(),
          ),
          GoRoute(
            path: '/inspire',
            name: 'inspire',
            builder: (context, state) => const InspirePage(),
          ),
          GoRoute(
            path: '/account',
            name: 'account',
            builder: (context, state) => const AccountScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/coffee/:id',
        name: 'detail',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          final item = ref.read(menuRepositoryProvider).findById(id);
          if (item == null) return const NotFoundScreen();
          return DetailPage(item: item);
        },
      ),
    ],
  );
});

class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  static const _routes = ['/', '/explore', '/cart', '/inspire', '/account'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncSavedTabWithRoute();
    });
  }

  void _syncSavedTabWithRoute() {
    if (!mounted) return;

    final savedIndex = ref.read(bottomNavigationProvider).selectedIndex;
    final currentLocation = GoRouterState.of(context).matchedLocation;

    if (currentLocation == '/' &&
        savedIndex > 0 &&
        savedIndex < _routes.length) {
      context.go(_routes[savedIndex]);
    }
  }

  int _currentIndexFromRoute() {
    final location = GoRouterState.of(context).matchedLocation;
    return switch (location) {
      '/' => 0,
      '/explore' => 1,
      '/cart' => 2,
      '/inspire' => 3,
      '/account' => 4,
      _ => 0,
    };
  }

  void _onTap(int index) {
    ref.read(bottomNavigationProvider.notifier).updateSelectedIndex(index);
    context.go(_routes[index]);
  }

  @override
  Widget build(BuildContext context) {
    final selectedIndex = _currentIndexFromRoute();
    final storedIndex = ref.watch(bottomNavigationProvider).selectedIndex;

    if (storedIndex != selectedIndex) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref
            .read(bottomNavigationProvider.notifier)
            .updateSelectedIndex(selectedIndex);
      });
    }

    return Scaffold(
      body: Stack(
        children: [
          widget.child,
          Positioned(
            left: 30,
            right: 30,
            bottom: 30,
            child: Container(
              height: 72,
              decoration: BoxDecoration(
                color: isDarkMode(context)
                    ? kDarkSurface.withValues(alpha: 0.95)
                    : Colors.white.withValues(alpha: 0.95),
                borderRadius: BorderRadius.circular(35),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _navItem(Icons.home_filled, 'Home', 0, selectedIndex),
                  _navItem(
                      Icons.grid_view_rounded, 'Explore', 1, selectedIndex),
                  _navItem(
                    Icons.shopping_bag_outlined,
                    'Cart',
                    2,
                    selectedIndex,
                  ),
                  _navItem(
                    Icons.format_quote_rounded,
                    'Inspire',
                    3,
                    selectedIndex,
                  ),
                  _navItem(Icons.person_rounded, 'Account', 4, selectedIndex),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _navItem(
    IconData icon,
    String label,
    int index,
    int selectedIndex,
  ) {
    final active = selectedIndex == index;
    final inactiveColor =
        isDarkMode(context) ? kDarkTextSecondary : Colors.grey.shade400;

    return GestureDetector(
      onTap: () => _onTap(index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: active
              ? const Color(0xFFE8D9C8).withValues(alpha: 0.5)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(25),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: active ? kCaramel : inactiveColor,
              size: 22,
            ),
            if (active) ...[
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  color: kCaramel,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
