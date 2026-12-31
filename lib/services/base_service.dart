import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/config.dart';

class BaseService {
  static String get baseUrl => AppConfig.apiBaseUrl;

  static const String _tokenKey = 'auth_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _deviceIdKey = 'device_id';
  Future<bool>? _refreshInProgress;

  Future<http.Response> request(
    String method,
    String path, {
    Map<String, String>? queryParameters,
    Map<String, dynamic>? body,
    Map<String, String>? headers,
    bool requiresAuth = true,
    bool retryAfterRefresh = true,
  }) async {
    if (method.toUpperCase() != 'POST' || path != '/auth/login') {
      return http.Response(
        jsonEncode({
          'success': false,
          'message': 'Network access is disabled for UI preview.',
        }),
        501,
        headers: const {'content-type': 'application/json'},
      );
    }

    final uri = Uri.parse(
      '$baseUrl$path',
    ).replace(queryParameters: queryParameters);
    final response = await _send(method, uri, body: body, headers: headers);

    if (response.statusCode != 401 || !requiresAuth || !retryAfterRefresh) {
      return response;
    }

    if (!await _refreshAccessToken()) {
      return response;
    }

    return _send(method, uri, body: body, headers: headers);
  }

  Future<http.Response> _send(
    String method,
    Uri uri, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  }) async {
    final request = http.Request(method, uri)
      ..headers.addAll(await getHeaders())
      ..headers.addAll(headers ?? {});
    if (body != null) request.body = jsonEncode(body);
    final client = http.Client();
    try {
      final streamedResponse = await client.send(request);
      return await http.Response.fromStream(streamedResponse);
    } finally {
      client.close();
    }
  }

  Future<bool> _refreshAccessToken() async {
    final currentRefresh = _refreshInProgress;
    if (currentRefresh != null) return currentRefresh;

    final refresh = _performTokenRefresh();
    _refreshInProgress = refresh;
    try {
      return await refresh;
    } finally {
      _refreshInProgress = null;
    }
  }

  Future<bool> _performTokenRefresh() async {
    final prefs = await SharedPreferences.getInstance();
    final refreshToken = prefs.getString(_refreshTokenKey);
    if (refreshToken == null || refreshToken.isEmpty) return false;

    final response = await http.post(
      Uri.parse('$baseUrl/auth/refresh'),
      headers: const {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'refresh_token': refreshToken,
        'device_id': await getDeviceId(),
      }),
    );

    if (response.statusCode != 200) {
      await clearToken();
      return false;
    }

    final data = jsonDecode(response.body);
    if (data is! Map<String, dynamic> ||
        data['access_token'] is! String ||
        data['refresh_token'] is! String) {
      throw const FormatException('Invalid token refresh response.');
    }

    await saveTokens(
      accessToken: data['access_token'] as String,
      refreshToken: data['refresh_token'] as String,
    );
    return true;
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<String?> getRefreshToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_refreshTokenKey);
  }

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, accessToken);
    await prefs.setString(_refreshTokenKey, refreshToken);
  }

  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_refreshTokenKey);
  }

  Future<String> getDeviceId() async {
    final prefs = await SharedPreferences.getInstance();
    final savedId = prefs.getString(_deviceIdKey);
    if (savedId != null && _isUuid(savedId)) return savedId;

    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0'));
    final id =
        '${hex.elementAt(0)}${hex.elementAt(1)}${hex.elementAt(2)}${hex.elementAt(3)}-'
        '${hex.elementAt(4)}${hex.elementAt(5)}-'
        '${hex.elementAt(6)}${hex.elementAt(7)}-'
        '${hex.elementAt(8)}${hex.elementAt(9)}-'
        '${hex.elementAt(10)}${hex.elementAt(11)}${hex.elementAt(12)}'
        '${hex.elementAt(13)}${hex.elementAt(14)}${hex.elementAt(15)}';
    await prefs.setString(_deviceIdKey, id);
    return id;
  }

  bool _isUuid(String value) {
    return RegExp(
      r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-'
      r'[0-9a-f]{12}$',
      caseSensitive: false,
    ).hasMatch(value);
  }

  Future<Map<String, String>> getHeaders({bool isMultipart = false}) async {
    final token = await getToken();
    return {
      if (!isMultipart) 'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }
}
