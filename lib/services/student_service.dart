import 'package:http/http.dart' as http;
import 'base_service.dart';

class StudentService extends BaseService {
  Future<http.Response> getStudents({
    int page = 1,
    String? courseId,
    String? search,
    String sort = 'newest',
  }) async {
    String urlStr = '${BaseService.baseUrl}/students?page=$page&sort=$sort';
    if (courseId != null && courseId != 'all') {
      urlStr += '&course=$courseId';
    }
    if (search != null && search.isNotEmpty) {
      urlStr += '&search=${Uri.encodeComponent(search)}';
    }

    final url = Uri.parse(urlStr);
    return await http.get(url, headers: await getHeaders());
  }

  Future<http.Response> getStudentDetails(int id) async {
    final url = Uri.parse('${BaseService.baseUrl}/students/$id');
    return await http.get(url, headers: await getHeaders());
  }
}
