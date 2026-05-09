import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:release_ready_flutter_app/data/repositories/auth_repository.dart';
import 'package:release_ready_flutter_app/providers.dart';
import 'package:release_ready_flutter_app/screens/login_screen.dart';

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository([AuthSession? initialSession])
      : _session = initialSession ?? const AuthSession();

  AuthSession _session;

  @override
  AuthSession restore() => _session;

  @override
  Future<void> save(AuthSession session) async {
    _session = session;
  }
}

Widget _buildLoginTestApp(_FakeAuthRepository authRepository) {
  final router = GoRouter(
    initialLocation: '/login',
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/',
        builder: (context, state) => const Scaffold(
          body: Center(child: Text('Home opened')),
        ),
      ),
    ],
  );

  return ProviderScope(
    overrides: [
      authRepositoryProvider.overrideWithValue(authRepository),
    ],
    child: MaterialApp.router(routerConfig: router),
  );
}

void main() {
  group('Login screen', () {
    testWidgets('registers a new user and opens home screen', (tester) async {
      await tester.pumpWidget(_buildLoginTestApp(_FakeAuthRepository()));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).at(0), 'Aigerim');
      await tester.enterText(find.byType(TextFormField).at(1), 'coffee123');
      await tester.tap(find.text('Sign Up'));
      await tester.pumpAndSettle();

      expect(find.text('Home opened'), findsOneWidget);
      expect(find.text('Login'), findsNothing);
    });

    testWidgets('shows an error when login account does not exist',
        (tester) async {
      await tester.pumpWidget(_buildLoginTestApp(_FakeAuthRepository()));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).at(0), 'Unknown');
      await tester.enterText(find.byType(TextFormField).at(1), 'coffee123');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
      await tester.pump();

      expect(find.text('Account not found'), findsOneWidget);
      expect(find.text('Login'), findsWidgets);
    });
  });
}
