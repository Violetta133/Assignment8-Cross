import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class AuthSession {
  const AuthSession({
    this.users = const {},
    this.currentUsername,
  });

  final Map<String, String> users;
  final String? currentUsername;
}

abstract class AuthRepository {
  AuthSession restore();
  Future<void> save(AuthSession session);
}

class LocalAuthRepository implements AuthRepository {
  const LocalAuthRepository(this._prefs);

  static const usersKey = 'auth_registered_users';
  static const currentUserKey = 'auth_current_user';

  final SharedPreferences _prefs;

  @override
  AuthSession restore() {
    Map<String, String> users = const {};
    final rawUsers = _prefs.getString(usersKey);
    final currentUser = _prefs.getString(currentUserKey);

    if (rawUsers != null && rawUsers.isNotEmpty) {
      final decoded = jsonDecode(rawUsers);
      if (decoded is Map<String, dynamic>) {
        users = decoded.map(
          (key, value) => MapEntry(key, value.toString()),
        );
      }
    }

    final restoredUser =
        currentUser != null && users.containsKey(currentUser) ? currentUser : null;

    return AuthSession(
      users: users,
      currentUsername: restoredUser,
    );
  }

  @override
  Future<void> save(AuthSession session) async {
    await _prefs.setString(usersKey, jsonEncode(session.users));

    if (session.currentUsername == null) {
      await _prefs.remove(currentUserKey);
      return;
    }

    await _prefs.setString(currentUserKey, session.currentUsername!);
  }
}
