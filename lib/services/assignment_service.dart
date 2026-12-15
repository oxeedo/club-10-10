import 'dart:convert';
import 'package:http/http.dart' as http;
import 'base_service.dart';

class AssignmentService extends BaseService {
  Future<http.Response> getAssignments({int page = 1, int? courseId}) async {
    String url = '${BaseService.baseUrl}/assignments?page=$page';
    if (courseId != null) url += '&course_id=$courseId';
    final headers = await getHeaders();
    return await http.get(Uri.parse(url), headers: headers);
  }

  Future<http.Response> getAssignment(int id, {String? status}) async {
    String url = '${BaseService.baseUrl}/assignments/$id';
    if (status != null) url += '?status=$status';
    final headers = await getHeaders();
    return await http.get(Uri.parse(url), headers: headers);
  }

  Future<http.Response> getSubmission(int id) async {
    final url = Uri.parse('${BaseService.baseUrl}/assignments/submissions/$id');
    final headers = await getHeaders();
    return await http.get(url, headers: headers);
  }

  Future<http.Response> gradeSubmission(int id, {
    required String status,
    int? grade,
    String? instructorNotes,
  }) async {
    final url = Uri.parse('${BaseService.baseUrl}/assignments/submissions/$id');
    final headers = await getHeaders();
    return await http.put(
      url,
      headers: headers,
      body: jsonEncode({
        'status': status,
        'grade' :? grade,
        'instructor_notes' :? instructorNotes,
      }),
    );
  }
}
