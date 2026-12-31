import 'package:http/http.dart' as http;

import 'base_service.dart';

class AuthService extends BaseService {
  static const String redirectUri = 'goep://auth/callback';

  Future<http.Response> login({
    required String login,
    required String password,
    required String deviceId,
    required String appVersion,
  }) => request(
    'POST',
    '/auth/login',
    requiresAuth: false,
    retryAfterRefresh: false,
    body: {
      'login': login,
      'password': password,
      'device_id': deviceId,
      'app_version': appVersion,
    },
  );

  Future<http.Response> startAuthorization({
    required String deviceId,
    required String codeChallenge,
    required String state,
  }) => request(
    'POST',
    '/auth/start',
    requiresAuth: false,
    retryAfterRefresh: false,
    body: {
      'device_id': deviceId,
      'code_challenge': codeChallenge,
      'redirect_uri': redirectUri,
      'state': state,
    },
  );

  Future<http.Response> exchangeAuthorizationCode({
    required String code,
    required String codeVerifier,
    required String deviceId,
  }) => request(
    'POST',
    '/auth/exchange',
    requiresAuth: false,
    retryAfterRefresh: false,
    body: {
      'code': code,
      'code_verifier': codeVerifier,
      'redirect_uri': redirectUri,
      'device_id': deviceId,
    },
  );

  Future<http.Response> requestAccessHelp(String login) => request(
    'POST',
    '/auth/help',
    requiresAuth: false,
    retryAfterRefresh: false,
    body: {'login': login, 'issue': 'cannot_sign_in'},
  );

  Future<http.Response> logout(String token) => request(
    'POST',
    '/auth/logout',
    headers: {'Authorization': 'Bearer $token'},
    retryAfterRefresh: false,
  );

  Future<http.Response> getUser() => request('GET', '/me');

  Future<http.Response> getFieldAccessCapabilities() =>
      request('GET', '/me/capabilities');
}
