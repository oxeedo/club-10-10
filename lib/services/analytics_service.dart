import 'package:http/http.dart' as http;
import 'auth_service.dart';
import '../config/config.dart';

class AnalyticsService {
  final AuthService _authService = AuthService();

  Future<http.Response> getAnalytics() async {
    final url = Uri.parse('${AppConfig.apiBaseUrl}/analytics');
    return await http.get(url, headers: await _authService.getHeaders());
  }
}
