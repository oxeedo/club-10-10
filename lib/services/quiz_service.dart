import 'package:http/http.dart' as http;
import 'base_service.dart';

class QuizService extends BaseService {
  Future<http.Response> getQuizzes({int page = 1, int? courseId}) async {
    String url = '${BaseService.baseUrl}/quizzes?page=$page';
    if (courseId != null) url += '&course_id=$courseId';
    final headers = await getHeaders();
    return await http.get(Uri.parse(url), headers: headers);
  }

  Future<http.Response> getQuiz(int id, {String? status}) async {
    String url = '${BaseService.baseUrl}/quizzes/$id';
    if (status != null) url += '?status=$status';
    final headers = await getHeaders();
    return await http.get(Uri.parse(url), headers: headers);
  }
}
