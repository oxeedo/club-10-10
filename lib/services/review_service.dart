import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/config.dart';
import 'auth_service.dart';

class ReviewService {
  final AuthService _authService = AuthService();

  Future<http.Response> getReviews({
    int page = 1,
    String rating = 'all',
    String? courseId,
  }) async {
    String urlStr = '${AppConfig.apiBaseUrl}/reviews?page=$page&rating=$rating';
    if (courseId != null && courseId != 'all') {
      urlStr += '&course_id=$courseId';
    }
    
    final url = Uri.parse(urlStr);
    return await http.get(url, headers: await _authService.getHeaders());
  }

  Future<http.Response> postReply(int reviewId, String reply) async {
    final url = Uri.parse('${AppConfig.apiBaseUrl}/reviews/$reviewId/reply');
    return await http.post(
      url,
      headers: await _authService.getHeaders(),
      body: jsonEncode({'reply': reply}),
    );
  }

  Future<http.Response> updateReply(int reviewId, int replyId, String reply) async {
    final url = Uri.parse('${AppConfig.apiBaseUrl}/reviews/$reviewId/reply/$replyId');
    return await http.put(
      url,
      headers: await _authService.getHeaders(),
      body: jsonEncode({'reply': reply}),
    );
  }

  Future<http.Response> deleteReply(int reviewId, int replyId) async {
    final url = Uri.parse('${AppConfig.apiBaseUrl}/reviews/$reviewId/reply/$replyId');
    return await http.delete(url, headers: await _authService.getHeaders());
  }
}
