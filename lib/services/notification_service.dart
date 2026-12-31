import 'package:http/http.dart' as http;
import 'base_service.dart';

class NotificationService extends BaseService {

  Future<http.Response> getNotifications() => request('GET', '/inbox');

  Future<http.Response> getMessage(String id) =>
      request('GET', '/inbox/${Uri.encodeComponent(id)}');

  Future<http.Response> markAsRead(String id) =>
      request('POST', '/inbox/${Uri.encodeComponent(id)}/read');
}
