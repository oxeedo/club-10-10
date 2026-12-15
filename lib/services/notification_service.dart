import 'dart:convert'; // ignore: unused_import
import 'package:http/http.dart' as http;
import '../config/config.dart';
import '../services/auth_service.dart';

const String _notifBase = '${AppConfig.baseUrl}/api/notifications';

class NotificationService {
  final AuthService _authService = AuthService();

  Future<http.Response> getNotifications({int page = 1}) async {
    final token = await _authService.getToken();
    return http.get(
      Uri.parse('$_notifBase?page=$page'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );
  }

  Future<http.Response> markAsRead(String id) async {
    final token = await _authService.getToken();
    return http.post(
      Uri.parse('$_notifBase/$id/read'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );
  }

  Future<http.Response> markAllRead() async {
    final token = await _authService.getToken();
    return http.post(
      Uri.parse('$_notifBase/read-all'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );
  }

  Future<http.Response> deleteNotification(String id) async {
    final token = await _authService.getToken();
    return http.delete(
      Uri.parse('$_notifBase/$id'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );
  }
}
