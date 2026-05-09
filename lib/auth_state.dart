import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/repositories/auth_repository.dart';
import 'providers.dart';

class AuthStateData {
  const AuthStateData({
    this.currentUsername,
  });

  final String? currentUsername;

  bool get isLoggedIn => currentUsername != null;

  AuthStateData copyWith({
    String? currentUsername,
    bool clearCurrentUsername = false,
  }) {
    return AuthStateData(
      currentUsername:
          clearCurrentUsername ? null : currentUsername ?? this.currentUsername,
    );
  }
}

class AuthNotifier extends Notifier<AuthStateData> {
  Map<String, String> _users = const {};

  @override
  AuthStateData build() {
    final session = ref.read(authRepositoryProvider).restore();
    _users = session.users;
    return AuthStateData(currentUsername: session.currentUsername);
  }

  Future<String?> register({
    required String username,
    required String password,
  }) async {
    final normalizedUsername = username.trim();

    if (normalizedUsername.isEmpty) {
      return 'Enter a name';
    }

    if (_users.containsKey(normalizedUsername)) {
      return 'This name already exists';
    }

    _users = {
      ..._users,
      normalizedUsername: password,
    };
    state = state.copyWith(currentUsername: normalizedUsername);
    await _persist();
    return null;
  }

  Future<String?> login({
    required String username,
    required String password,
  }) async {
    final normalizedUsername = username.trim();
    final savedPassword = _users[normalizedUsername];

    if (savedPassword == null) {
      return 'Account not found';
    }

    if (savedPassword != password) {
      return 'Wrong password';
    }

    state = state.copyWith(currentUsername: normalizedUsername);
    await _persist();
    return null;
  }

  Future<void> logout() async {
    state = state.copyWith(clearCurrentUsername: true);
    await _persist();
  }

  Future<void> _persist() {
    return ref.read(authRepositoryProvider).save(
          AuthSession(
            users: _users,
            currentUsername: state.currentUsername,
          ),
        );
  }
}
