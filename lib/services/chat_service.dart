import 'dart:convert';
import 'package:http/http.dart' as http;
import 'base_service.dart';

class ChatService extends BaseService {
  Future<http.Response> getConversations({int page = 1}) async {
    final url = Uri.parse('${BaseService.baseUrl}/chat?page=$page');
    return await http.get(url, headers: await getHeaders());
  }

  Future<http.Response> getRequests({int page = 1}) async {
    final url = Uri.parse('${BaseService.baseUrl}/chat/requests?page=$page');
    return await http.get(url, headers: await getHeaders());
  }

  Future<http.Response> getMessages(int conversationId) async {
    final url = Uri.parse('${BaseService.baseUrl}/chat/$conversationId');
    return await http.get(url, headers: await getHeaders());
  }

  Future<http.Response> sendMessage(int conversationId, String message, {List<String>? filePaths}) async {
    final url = Uri.parse('${BaseService.baseUrl}/chat/$conversationId/send');
    
    if (filePaths != null && filePaths.isNotEmpty) {
      var request = http.MultipartRequest('POST', url);
      request.headers.addAll(await getHeaders(isMultipart: true));
      request.fields['message'] = message;
      for (var path in filePaths) {
        request.files.add(await http.MultipartFile.fromPath('files[]', path));
      }
      var streamedResponse = await request.send();
      return await http.Response.fromStream(streamedResponse);
    } else {
      return await http.post(
        url,
        headers: await getHeaders(),
        body: jsonEncode({'message': message}),
      );
    }
  }

  Future<http.Response> pollMessages(int conversationId, int lastId) async {
    final url = Uri.parse('${BaseService.baseUrl}/chat/$conversationId/poll?last_id=$lastId');
    return await http.get(url, headers: await getHeaders());
  }

  Future<http.Response> acceptRequest(int id) async {
    final url = Uri.parse('${BaseService.baseUrl}/chat/accept/$id');
    return await http.post(url, headers: await getHeaders());
  }

  Future<http.Response> declineRequest(int id) async {
    final url = Uri.parse('${BaseService.baseUrl}/chat/decline/$id');
    return await http.post(url, headers: await getHeaders());
  }

  Future<http.Response> getUnreadCount() async {
    final url = Uri.parse('${BaseService.baseUrl}/chat/unread-count');
    return await http.get(url, headers: await getHeaders());
  }

  Future<http.Response> startConversation(int studentId) async {
    final url = Uri.parse('${BaseService.baseUrl}/chat/start');
    return await http.post(
      url,
      headers: await getHeaders(),
      body: jsonEncode({'student_id': studentId}),
    );
  }
}
