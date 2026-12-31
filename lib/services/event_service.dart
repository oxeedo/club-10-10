import 'package:http/http.dart' as http;

import 'goep_api_service.dart';

class EventService {
  final GoepApiService _api = GoepApiService();

  Future<http.Response> getEvents() => _api.getMeetings();

  Future<http.Response> getEventDetails(String id) => _api.getMeeting(id);
}
