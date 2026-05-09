import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:release_ready_flutter_app/data/mock_data.dart';
import 'package:release_ready_flutter_app/data/repositories/menu_repository.dart';
import 'package:release_ready_flutter_app/firebase/firebase_bootstrap.dart';
import 'package:release_ready_flutter_app/models/menu_item.dart';
import 'package:release_ready_flutter_app/providers.dart';
import 'package:release_ready_flutter_app/screens/detail_page.dart';
import 'package:release_ready_flutter_app/screens/home_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _ImmediateMenuRepository implements MenuRepository {
  const _ImmediateMenuRepository();

  @override
  Future<List<MenuItem>> findAll() async => kAllMenu;

  @override
  MenuItem? findById(String id) => findItemById(id);
}

Future<Widget> _buildTestApp() async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const HomePage(),
      ),
      GoRoute(
        path: '/coffee/:id',
        builder: (context, state) {
          final item = findItemById(state.pathParameters['id']!);
          return DetailPage(item: item!);
        },
      ),
    ],
  );

  return ProviderScope(
    overrides: [
      sharedPrefsProvider.overrideWithValue(prefs),
      menuRepositoryProvider
          .overrideWithValue(const _ImmediateMenuRepository()),
      firebaseBootstrapProvider.overrideWithValue(
        const FirebaseBootstrapResult(
          isInitialized: false,
          message: 'Firebase is disabled in widget tests.',
        ),
      ),
    ],
    child: MaterialApp.router(routerConfig: router),
  );
}

void main() {
  group('HomePage', () {
    // Testing list rendering.
    testWidgets('renders the coffee menu list', (tester) async {
      await tester.pumpWidget(await _buildTestApp());
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('All Drinks'),
        300,
        scrollable: find.byType(Scrollable).first,
      );

      expect(find.text('All Drinks'), findsOneWidget);
      expect(find.text('8 items'), findsOneWidget);
      expect(find.text('Latte'), findsWidgets);
      expect(find.text('Cappuccino'), findsWidgets);
    });

    // Scrolling a list.
    testWidgets('scrolls the coffee list until Latte is visible',
        (tester) async {
      await tester.pumpWidget(await _buildTestApp());
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.widgetWithText(ListTile, 'Latte'),
        300,
        scrollable: find.byType(Scrollable).first,
      );

      expect(find.widgetWithText(ListTile, 'Latte'), findsWidgets);
    });

    // Selecting an item.
    testWidgets('selects the Latte coffee item from the menu', (tester) async {
      await tester.pumpWidget(await _buildTestApp());
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.widgetWithText(ListTile, 'Latte'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.widgetWithText(ListTile, 'Latte'));
      await tester.pumpAndSettle();

      expect(find.text('Latte'), findsWidgets);
    });

    // Checking that navigation opens another screen.
    testWidgets('opens the detail page when a coffee item is tapped',
        (tester) async {
      await tester.pumpWidget(await _buildTestApp());
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.widgetWithText(ListTile, 'Latte'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.widgetWithText(ListTile, 'Latte'));
      await tester.pumpAndSettle();

      expect(find.text('About'), findsOneWidget);
      expect(find.text('Size'), findsOneWidget);
      expect(find.text('₸900'), findsOneWidget);
    });

    // Opening a details page.
    testWidgets('verifies that the detail page opened successfully',
        (tester) async {
      await tester.pumpWidget(await _buildTestApp());
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.widgetWithText(ListTile, 'Latte'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.widgetWithText(ListTile, 'Latte'));
      await tester.pumpAndSettle();

      expect(find.byType(DetailPage), findsOneWidget);
    });
  });
}
