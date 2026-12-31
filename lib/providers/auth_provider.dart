import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:app_links/app_links.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/config.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/goep_api_service.dart';

class AuthProvider with ChangeNotifier {
  static const String _invalidCredentialsMessage =
      'Sign-in failed. Check your credentials and try again.';

  final AuthService _authService = AuthService();
  final AppLinks _appLinks = AppLinks();

  StreamSubscription<Uri>? _linkSubscription;
  User? _user;
  bool _isLoading = false;
  bool _waitingForCallback = false;
  bool _showFieldAccessSetup = false;
  bool _isFieldAccessLoading = false;
  bool _fieldAccessDenied = false;
  bool _syncPaused = false;
  String? _fieldAccessError;
  Map<String, dynamic>? _fieldAccess;
  String? _authError;
  String? _pendingState;
  String? _pendingVerifier;

  AuthProvider() {
    _linkSubscription = _appLinks.uriLinkStream.listen(
      _handleAuthCallback,
      onError: (Object error, StackTrace stackTrace) {
        _setAuthError('Could not receive the sign-in callback: $error');
        debugPrint('Sign-in link stream error: $error\n$stackTrace');
      },
    );
    unawaited(_handleInitialLink());
  }

  User? get user => _user;
  bool get isLoading => _isLoading || _waitingForCallback;
  String? get authError => _authError;
  bool get isAuthenticated => _user != null;
  bool get showFieldAccessSetup => _showFieldAccessSetup;
  bool get isFieldAccessLoading => _isFieldAccessLoading;
  bool get fieldAccessDenied => _fieldAccessDenied;
  String? get fieldAccessError => _fieldAccessError;
  Map<String, dynamic>? get fieldAccess => _fieldAccess;
  bool get syncPaused => _syncPaused;

  Future<void> _handleInitialLink() async {
    try {
      final initialLink = await _appLinks.getInitialLink();
      if (initialLink != null) await _handleAuthCallback(initialLink);
    } on Object catch (error, stackTrace) {
      _setAuthError('Could not read the sign-in callback: $error');
      debugPrint('Initial sign-in link error: $error\n$stackTrace');
    }
  }

  Future<void> loadUser() async {
    final token = await _authService.getToken();
    if (token == null) return;
    _user = _previewUser();
    _fieldAccess = _previewFieldAccess();
    notifyListeners();
  }

  Future<Map<String, dynamic>> login(String login, String password) async {
    if (_isLoading || _waitingForCallback) {
      return {'success': false, 'message': 'Sign-in is already in progress.'};
    }

    _isLoading = true;
    _authError = null;
    notifyListeners();

    try {
      final response = await _authService.login(
        login: login.trim(),
        password: password,
        deviceId: await _authService.getDeviceId(),
        appVersion: AppConfig.appVersion,
      );
      if (response.statusCode != 200) {
        throw StateError(apiErrorMessage(response));
      }

      final payload = apiPayload(decodeApiObject(response));
      final accessToken = payload['access_token'];
      final refreshToken = payload['refresh_token'];
      if (accessToken is! String ||
          accessToken.isEmpty ||
          refreshToken is! String ||
          refreshToken.isEmpty) {
        throw const FormatException('The sign-in response was invalid.');
      }

      await _authService.saveTokens(
        accessToken: accessToken,
        refreshToken: refreshToken,
      );
      _user = _previewUser(login: login);
      _fieldAccess = _previewFieldAccess();
      _showFieldAccessSetup = true;
      return {'success': true, 'message': 'Signed in successfully.'};
    } on Object catch (error, stackTrace) {
      await _authService.clearToken();
      debugPrint('Could not sign in with credentials: $error\n$stackTrace');
      _authError = _userMessage(error);
      return {'success': false, 'message': _authError};
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> startLogin() async {
    if (_isLoading || _waitingForCallback) {
      return {'success': false, 'message': 'Sign-in is already in progress.'};
    }

    _isLoading = true;
    _authError = null;
    notifyListeners();

    try {
      final deviceId = await _authService.getDeviceId();
      final verifier = _randomUrlSafeValue();
      final state = _randomUrlSafeValue();
      final challenge = base64UrlEncode(
        sha256.convert(utf8.encode(verifier)).bytes,
      ).replaceAll('=', '');

      final response = await _authService.startAuthorization(
        deviceId: deviceId,
        codeChallenge: challenge,
        state: state,
      );
      if (response.statusCode != 200) {
        throw const FormatException(_invalidCredentialsMessage);
      }

      final payload = apiPayload(decodeApiObject(response));
      final authorizeUrl = payload['authorize_url'];
      if (authorizeUrl is! String) {
        throw const FormatException(
          'The authorization response did not include authorize_url.',
        );
      }

      final authorizationUri = Uri.tryParse(authorizeUrl);
      if (authorizationUri == null ||
          authorizationUri.scheme != 'https' ||
          authorizationUri.host.toLowerCase() !=
              Uri.parse(AppConfig.apiBaseUrl).host.toLowerCase() ||
          authorizationUri.userInfo.isNotEmpty) {
        throw const FormatException('Invalid authorization URL.');
      }

      _pendingVerifier = verifier;
      _pendingState = state;
      _waitingForCallback = true;
      if (!await launchUrl(
        authorizationUri,
        mode: LaunchMode.externalApplication,
      )) {
        _clearPendingAuth();
        throw StateError('Could not open the system browser for sign-in.');
      }

      return {
        'success': true,
        'message': 'Complete sign-in in the browser to continue.',
      };
    } on Object catch (error, stackTrace) {
      debugPrint('Could not start sign-in: $error\n$stackTrace');
      _authError = _userMessage(error);
      return {'success': false, 'message': _authError};
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _handleAuthCallback(Uri uri) async {
    final callbackPath = uri.path.endsWith('/')
        ? uri.path.substring(0, uri.path.length - 1)
        : uri.path;
    if (uri.scheme != 'goep' ||
        uri.host != 'auth' ||
        callbackPath != '/callback') {
      return;
    }

    final expectedState = _pendingState;
    final verifier = _pendingVerifier;
    if (!_waitingForCallback || expectedState == null || verifier == null) {
      _setAuthError('This sign-in callback has expired. Please try again.');
      return;
    }

    if (uri.queryParameters['state'] != expectedState) {
      _clearPendingAuth();
      _setAuthError('The sign-in response could not be verified.');
      return;
    }

    final providerError = uri.queryParameters['error'];
    if (providerError != null) {
      _clearPendingAuth();
      _setAuthError(_invalidCredentialsMessage);
      return;
    }

    final code = uri.queryParameters['code'];
    if (code == null || code.isEmpty) {
      _clearPendingAuth();
      _setAuthError(
        'The sign-in response did not contain an authorization code.',
      );
      return;
    }

    _isLoading = true;
    _authError = null;
    notifyListeners();
    try {
      final response = await _authService.exchangeAuthorizationCode(
        code: code,
        codeVerifier: verifier,
        deviceId: await _authService.getDeviceId(),
      );
      if (response.statusCode != 200) {
        throw const FormatException(_invalidCredentialsMessage);
      }

      final payload = apiPayload(decodeApiObject(response));
      final accessToken = payload['access_token'];
      final refreshToken = payload['refresh_token'];
      if (accessToken is! String ||
          accessToken.isEmpty ||
          refreshToken is! String ||
          refreshToken.isEmpty) {
        throw const FormatException('The token exchange response was invalid.');
      }

      await _authService.saveTokens(
        accessToken: accessToken,
        refreshToken: refreshToken,
      );
      await _fetchCurrentUser();
      _showFieldAccessSetup = true;
    } on Object catch (error, stackTrace) {
      await _authService.clearToken();
      _authError = _userMessage(error);
      debugPrint('Could not complete sign-in: $error\n$stackTrace');
    } finally {
      _clearPendingAuth();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _fetchCurrentUser() async {
    _user = _previewUser();
    _fieldAccess = _previewFieldAccess();
  }

  Future<Map<String, dynamic>> requestAccessHelp(String login) async {
    return {
      'success': true,
      'message': 'If the account can be identified, support will follow up.',
    };
  }

  Future<void> loadFieldAccessCapabilities() async {
    if (_isFieldAccessLoading || _fieldAccess != null) return;
    _fieldAccess = _previewFieldAccess();
    notifyListeners();
  }

  bool hasAnyCapability(List<String> aliases) {
    final capabilities = _stringList(_fieldAccess?['capabilities']);
    final scopes = _stringList(_fieldAccess?['scopes']);
    final allowed = {
      ...capabilities,
      ...scopes,
    }.map(_normalizeCapability).toSet();
    return aliases
        .map(_normalizeCapability)
        .any((alias) => allowed.contains(alias));
  }

  void pauseSync() {
    if (_syncPaused) return;
    _syncPaused = true;
    notifyListeners();
  }

  void resumeSync() {
    if (!_syncPaused) return;
    _syncPaused = false;
    notifyListeners();
  }

  Future<void> purgeRevokedAccess() async {
    await _authService.clearToken();
    _user = null;
    _fieldAccess = null;
    _fieldAccessDenied = false;
    _fieldAccessError = null;
    _showFieldAccessSetup = false;
    _syncPaused = true;
    _clearPendingAuth();
    notifyListeners();
  }

  Future<void> logout() async {
    await _authService.clearToken();
    _user = null;
    _showFieldAccessSetup = false;
    _clearPendingAuth();
    notifyListeners();
  }

  void completeFieldAccessSetup() {
    if (!_showFieldAccessSetup) return;
    _showFieldAccessSetup = false;
    notifyListeners();
  }

  User _previewUser({String login = 'demo@club1010.app'}) => User(
    id: 1,
    name: 'Club 10:10 User',
    email: login,
    role: 'Field instructor',
    isApproved: true,
  );

  Map<String, dynamic> _previewFieldAccess() => const {
    'capabilities': [
      'tasks',
      'benefits',
      'election_operations',
      'submissions',
      'outbox',
      'drafts',
      'reports',
      'meetings',
      'applications',
      'earnings',
    ],
    'scopes': <String>[],
  };

  void _clearPendingAuth() {
    _waitingForCallback = false;
    _pendingState = null;
    _pendingVerifier = null;
  }

  void _setAuthError(String message) {
    _authError = message;
    _waitingForCallback = false;
    notifyListeners();
  }

  static String _randomUrlSafeValue() {
    final random = Random.secure();
    return base64UrlEncode(
      List<int>.generate(32, (_) => random.nextInt(256)),
    ).replaceAll('=', '');
  }

  static List<String> _stringList(Object? value) {
    if (value is List) {
      return value.whereType<String>().toList(growable: false);
    }
    if (value is Map) {
      return value.keys.whereType<String>().toList(growable: false);
    }
    return const [];
  }

  static String _normalizeCapability(String value) {
    return value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_');
  }

  static String _userMessage(Object error) {
    if (error is FormatException) {
      return error.message.toString();
    }
    if (error is StateError) {
      return error.message.toString();
    }
    return 'Unable to complete sign-in. Please try again.';
  }

  @override
  void dispose() {
    _linkSubscription?.cancel();
    super.dispose();
  }
}
