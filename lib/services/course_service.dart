import 'package:http/http.dart' as http;
import 'base_service.dart';

class CourseService extends BaseService {
  Future<http.Response> getCourses({int page = 1}) async {
    final url = Uri.parse('${BaseService.baseUrl}/courses?page=$page');
    return await http.get(
      url,
      headers: await getHeaders(),
    );
  }

  Future<http.Response> getCourseDetails(int id) async {
    final url = Uri.parse('${BaseService.baseUrl}/courses/$id');
    return await http.get(
      url,
      headers: await getHeaders(),
    );
  }
}
