import 'dart:convert';
import 'package:http/http.dart' as http;
import 'base_service.dart';

class EventService extends BaseService {
  Future<http.Response> getEvents({int page = 1}) async {
    final url = Uri.parse('${BaseService.baseUrl}/events?page=$page');
    final headers = await getHeaders();
    return await http.get(url, headers: headers);
  }

  Future<http.Response> getEventDetails(int id, {String? status, String? search}) async {
    String urlStr = '${BaseService.baseUrl}/events/$id?';
    if (status != null && status != 'all') urlStr += 'status=$status&';
    if (search != null && search.isNotEmpty) urlStr += 'search=$search&';
    
    final url = Uri.parse(urlStr);
    final headers = await getHeaders();
    return await http.get(url, headers: headers);
  }

  Future<http.Response> updateBookingStatus(int bookingId, String status) async {
    final url = Uri.parse('${BaseService.baseUrl}/events/bookings/$bookingId/status');
    final headers = await getHeaders();
    return await http.post(
      url,
      headers: headers,
      body: jsonEncode({'status': status}),
    );
  }

  Future<http.Response> sendEmail({
    required int eventId,
    required String subject,
    required String message,
    String? status,
  }) async {
    final url = Uri.parse('${BaseService.baseUrl}/events/$eventId/email');
    final headers = await getHeaders();
    return await http.post(
      url,
      headers: headers,
      body: jsonEncode({
        'subject': subject,
        'message': message,
        'status': status,
      }),
    );
  }

  Future<http.Response> exportBookings(int eventId) async {
    final url = Uri.parse('${BaseService.baseUrl}/events/$eventId/export');
    final headers = await getHeaders();
    return await http.get(url, headers: headers);
  }

  Future<http.Response> verifyTicket(String reference) async {
    final url = Uri.parse('${BaseService.baseUrl}/events/verify');
    final headers = await getHeaders();
    return await http.post(
      url,
      headers: headers,
      body: jsonEncode({'reference': reference}),
    );
  }
}
