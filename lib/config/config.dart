class AppConfig {
  const AppConfig._();

  /// Global app title
  static const String appTitle = 'Club 10:10';

  /// App version
  static const String appVersion = '1.0.0';

  /// Support email
  static const String supportEmail = 'support@example.com';

  /// Support phone number
  static const String supportPhone = '+1234567890';

  /// Backend API access.
  static const bool backendApiEnabled = true;
  static const String _configuredBaseUrl = 'https://84.21.171.5';

  static String get baseUrl {
    if (!backendApiEnabled) throw const BackendApiDisabledException();
    return _configuredBaseUrl;
  }

  static String get apiBaseUrl => '$baseUrl/api/goep/v1';

  /// Helper to get full image URL
  static String getImageUrl(String? path) {
    if (path == null) return '';
    if (path.startsWith('http')) {
      final uri = Uri.tryParse(path);
      final backendHost = Uri.parse(_configuredBaseUrl).host;
      if (!backendApiEnabled &&
          uri != null &&
          uri.host.toLowerCase() == backendHost.toLowerCase()) {
        throw const BackendApiDisabledException();
      }
      return path;
    }
    return '$baseUrl/storage/$path';
  }
}

class BackendApiDisabledException implements Exception {
  const BackendApiDisabledException();

  @override
  String toString() => 'The backend API is currently disabled.';
}
