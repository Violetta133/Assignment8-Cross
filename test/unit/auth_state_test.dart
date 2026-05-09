import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:release_ready_flutter_app/data/repositories/auth_repository.dart';
import 'package:release_ready_flutter_app/providers.dart';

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

void main() {
  group('AuthNotifier', () {
    test('registers a user and then logs in with the same credentials',
        () async {
      final authRepository = _FakeAuthRepository();
      final container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(authRepository),
        ],
      );
      addTearDown(container.dispose);

      final auth = container.read(authProvider.notifier);

      final registerError = await auth.register(
        username: '  Aigerim  ',
        password: 'coffee123',
      );

      expect(registerError, isNull);
      expect(container.read(authProvider).currentUsername, 'Aigerim');
      expect(authRepository.restore().users, {'Aigerim': 'coffee123'});

      await auth.logout();
      expect(container.read(authProvider).isLoggedIn, isFalse);

      final loginError = await auth.login(
        username: 'Aigerim',
        password: 'coffee123',
      );

      expect(loginError, isNull);
      expect(container.read(authProvider).isLoggedIn, isTrue);
      expect(container.read(authProvider).currentUsername, 'Aigerim');
    });

    test('rejects login when the password is wrong', () async {
      final container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(
            _FakeAuthRepository(
              const AuthSession(users: {'Aigerim': 'coffee123'}),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      final loginError = await container.read(authProvider.notifier).login(
            username: 'Aigerim',
            password: 'wrong-password',
          );

      expect(loginError, 'Wrong password');
      expect(container.read(authProvider).isLoggedIn, isFalse);
    });
  });
}
