import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/auth_models.dart';

class SecureTokenStorage {
  SecureTokenStorage() : _storage = const FlutterSecureStorage();

  static const _accessTokenKey = 'auth_access_token';
  static const _refreshTokenKey = 'auth_refresh_token';
  static const _userKey = 'auth_user';

  final FlutterSecureStorage _storage;

  Future<StoredAuthSession?> read() async {
    final accessToken = await _storage.read(key: _accessTokenKey);
    final refreshToken = await _storage.read(key: _refreshTokenKey);
    if (accessToken == null && refreshToken == null) return null;

    final userJson = await _storage.read(key: _userKey);
    AuthUser? user;
    if (userJson != null) {
      final decoded = jsonDecode(userJson);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException(
          'The saved account information is invalid.',
        );
      }
      user = AuthUser.fromJson(decoded);
    }

    return StoredAuthSession(
      accessToken: accessToken,
      refreshToken: refreshToken,
      user: user,
    );
  }

  Future<void> save(AuthSession session) async {
    try {
      await _storage.write(key: _accessTokenKey, value: session.accessToken);
      await _storage.write(key: _refreshTokenKey, value: session.refreshToken);
      await _storage.write(
        key: _userKey,
        value: jsonEncode(session.user.toJson()),
      );
    } on Exception {
      await clear();
      rethrow;
    }
  }

  Future<void> clear() async {
    await _storage.delete(key: _accessTokenKey);
    await _storage.delete(key: _refreshTokenKey);
    await _storage.delete(key: _userKey);
  }
}
