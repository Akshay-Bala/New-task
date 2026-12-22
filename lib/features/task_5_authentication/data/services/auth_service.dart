import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:productcart/core/config/api.dart';

import '../models/auth_models.dart';

enum AuthApiFailure {
  invalidCredentials,
  unauthorized,
  network,
  server,
  invalidResponse,
}

class AuthApiException implements Exception {
  const AuthApiException(this.failure, this.message);

  final AuthApiFailure failure;
  final String message;

  @override
  String toString() => message;
}

class AuthService {
  static const _timeout = Duration(seconds: 15);

  Future<List<DemoLoginUser>> fetchUsers() async {
    final response = await _request(
      () => http.get(ApiEndpoints.dummyJsonUsersUri()),
    );
    if (response.statusCode != 200) {
      throw _serverError(response.statusCode);
    }

    final responseJson = _decodeMap(response.body);
    final usersJson = responseJson['users'];
    if (usersJson is! List<dynamic>) {
      throw const AuthApiException(
        AuthApiFailure.invalidResponse,
        'The user list response was invalid.',
      );
    }

    return usersJson
        .map(
          (userJson) =>
              DemoLoginUser.fromJson(userJson as Map<String, dynamic>),
        )
        .toList();
  }

  Future<AuthSession> login({
    required String username,
    required String password,
  }) async {
    final response = await _request(
      () => http.post(
        ApiEndpoints.dummyJsonAuthLoginUri(),
        headers: const {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'password': password,
          'expiresInMins': 30,
        }),
      ),
    );
    if (response.statusCode == 400 || response.statusCode == 401) {
      throw const AuthApiException(
        AuthApiFailure.invalidCredentials,
        'The username or password is incorrect.',
      );
    }
    if (response.statusCode != 200) {
      throw _serverError(response.statusCode);
    }

    return AuthSession.fromJson(_decodeMap(response.body));
  }

  Future<AuthUser> getCurrentUser(String accessToken) async {
    final response = await _request(
      () => http.get(
        ApiEndpoints.dummyJsonAuthMeUri(),
        headers: {'Authorization': 'Bearer $accessToken'},
      ),
    );
    if (response.statusCode == 401) {
      throw const AuthApiException(
        AuthApiFailure.unauthorized,
        'The saved access token is no longer valid.',
      );
    }
    if (response.statusCode != 200) {
      throw _serverError(response.statusCode);
    }

    return AuthUser.fromJson(_decodeMap(response.body));
  }

  Future<AuthSession> refresh(String refreshToken) async {
    final response = await _request(
      () => http.post(
        ApiEndpoints.dummyJsonAuthRefreshUri(),
        headers: const {'Content-Type': 'application/json'},
        body: jsonEncode({'refreshToken': refreshToken, 'expiresInMins': 30}),
      ),
    );
    if (response.statusCode == 400 || response.statusCode == 401) {
      throw const AuthApiException(
        AuthApiFailure.unauthorized,
        'The saved refresh token has expired.',
      );
    }
    if (response.statusCode != 200) {
      throw _serverError(response.statusCode);
    }

    return AuthSession.fromJson(_decodeMap(response.body));
  }

  Future<http.Response> _request(
    Future<http.Response> Function() request,
  ) async {
    try {
      return await request().timeout(_timeout);
    } on TimeoutException {
      throw const AuthApiException(
        AuthApiFailure.network,
        'The request timed out. Check your connection and try again.',
      );
    } on http.ClientException {
      throw const AuthApiException(
        AuthApiFailure.network,
        'Could not reach the authentication service. Check your connection.',
      );
    }
  }

  Map<String, dynamic> _decodeMap(String body) {
    final decoded = jsonDecode(body);
    if (decoded is! Map<String, dynamic>) {
      throw const AuthApiException(
        AuthApiFailure.invalidResponse,
        'The authentication service returned an invalid response.',
      );
    }
    return decoded;
  }

  AuthApiException _serverError(int statusCode) => AuthApiException(
    AuthApiFailure.server,
    'The authentication service returned an error (HTTP $statusCode).',
  );
}
