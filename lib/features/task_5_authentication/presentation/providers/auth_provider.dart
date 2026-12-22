import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../data/models/auth_models.dart';
import '../../data/services/auth_service.dart';
import '../../data/services/secure_token_storage.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._authService, this._tokenStorage);

  final AuthService _authService;
  final SecureTokenStorage _tokenStorage;

  AuthUser? user;
  List<DemoLoginUser> loginUsers = [];
  String? loginError;
  String? userListError;
  String? sessionError;
  String? logoutError;
  bool isCheckingSession = true;
  bool isAuthenticated = false;
  bool isSubmitting = false;
  bool isLoadingUsers = false;
  bool isLoggingOut = false;

  bool _loginUsersLoaded = false;
  bool _isInitializing = false;

  Future<void> initialize() async {
    if (_isInitializing) return;

    _isInitializing = true;
    isCheckingSession = true;
    sessionError = null;
    notifyListeners();

    try {
      final savedSession = await _tokenStorage.read();
      if (savedSession == null) return;

      final accessToken = savedSession.accessToken;
      if (accessToken == null || accessToken.isEmpty) {
        await _refreshSavedSession(savedSession);
        return;
      }

      if (_isTokenExpired(accessToken)) {
        await _refreshSavedSession(savedSession);
        return;
      }

      try {
        user = await _authService.getCurrentUser(accessToken);
        isAuthenticated = true;
      } on AuthApiException catch (error) {
        if (error.failure == AuthApiFailure.unauthorized) {
          await _refreshSavedSession(savedSession);
        } else if (error.failure == AuthApiFailure.network &&
            savedSession.user != null) {
          user = savedSession.user;
          isAuthenticated = true;
          sessionError =
              'Could not verify the session online. Continuing with the '
              'unexpired saved session.';
        } else {
          sessionError = error.message;
        }
      }
    } on Exception catch (error) {
      sessionError = 'Could not restore the saved session: $error';
    } finally {
      _isInitializing = false;
      isCheckingSession = false;
      notifyListeners();
    }
  }

  Future<void> loadLoginUsers() async {
    if (isLoadingUsers || _loginUsersLoaded) return;

    isLoadingUsers = true;
    userListError = null;
    notifyListeners();
    try {
      loginUsers = await _authService.fetchUsers();
      _loginUsersLoaded = true;
    } on AuthApiException catch (error) {
      userListError = error.message;
    } on Exception catch (error) {
      userListError = 'Could not load the demo user list: $error';
    } finally {
      isLoadingUsers = false;
      notifyListeners();
    }
  }

  Future<void> retryLoadingUsers() async {
    _loginUsersLoaded = false;
    await loadLoginUsers();
  }

  void clearLoginError() {
    if (loginError == null) return;
    loginError = null;
    notifyListeners();
  }

  Future<void> login({
    required String username,
    required String password,
  }) async {
    if (isSubmitting) return;

    isSubmitting = true;
    loginError = null;
    notifyListeners();
    try {
      final session = await _authService.login(
        username: username,
        password: password,
      );
      await _tokenStorage.save(session);
      user = session.user;
      isAuthenticated = true;
      sessionError = null;
    } on AuthApiException catch (error) {
      loginError = error.message;
    } on Exception catch (error) {
      loginError = 'Could not complete sign in: $error';
    } finally {
      isSubmitting = false;
      notifyListeners();
    }
  }

  Future<bool> logout() async {
    if (isLoggingOut) return false;

    isLoggingOut = true;
    logoutError = null;
    notifyListeners();
    try {
      await _tokenStorage.clear();
      user = null;
      isAuthenticated = false;
      sessionError = null;
      loginError = null;
      return true;
    } on Exception catch (error) {
      logoutError = 'Could not securely clear the saved session: $error';
      return false;
    } finally {
      isLoggingOut = false;
      notifyListeners();
    }
  }

  void continueToLogin() {
    user = null;
    isAuthenticated = false;
    sessionError = null;
    notifyListeners();
  }

  Future<void> _refreshSavedSession(StoredAuthSession savedSession) async {
    final refreshToken = savedSession.refreshToken;
    if (refreshToken == null || refreshToken.isEmpty) {
      await _tokenStorage.clear();
      isAuthenticated = false;
      user = null;
      loginError = 'Your session expired. Please sign in again.';
      return;
    }

    try {
      final session = await _authService.refresh(refreshToken);
      await _tokenStorage.save(session);
      user = session.user;
      isAuthenticated = true;
      loginError = null;
    } on AuthApiException catch (error) {
      if (error.failure == AuthApiFailure.unauthorized) {
        await _tokenStorage.clear();
        user = null;
        isAuthenticated = false;
        loginError = 'Your session expired. Please sign in again.';
      } else {
        sessionError = error.message;
      }
    }
  }

  bool _isTokenExpired(String token) {
    final parts = token.split('.');
    if (parts.length != 3) return true;

    try {
      final payloadJson = utf8.decode(
        base64Url.decode(base64Url.normalize(parts[1])),
      );
      final payload = jsonDecode(payloadJson);
      if (payload is! Map<String, dynamic> || payload['exp'] is! num) {
        return true;
      }
      final expiresAt = DateTime.fromMillisecondsSinceEpoch(
        (payload['exp'] as num).toInt() * 1000,
      );
      return !expiresAt.isAfter(
        DateTime.now().add(const Duration(seconds: 30)),
      );
    } on FormatException {
      return true;
    }
  }
}
