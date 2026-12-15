import 'package:http/http.dart' as http;
import 'base_service.dart';

class BundleService extends BaseService {
  Future<http.Response> getBundles({int page = 1}) async {
    final url = Uri.parse('${BaseService.baseUrl}/bundles?page=$page');
    final headers = await getHeaders();
    return await http.get(url, headers: headers);
  }

  Future<http.Response> getBundleDetails(int id) async {
    final url = Uri.parse('${BaseService.baseUrl}/bundles/$id');
    final headers = await getHeaders();
    return await http.get(url, headers: headers);
  }
}
