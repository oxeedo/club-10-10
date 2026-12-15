import 'dart:convert';
import 'package:http/http.dart' as http;
import 'base_service.dart';
import '../config/config.dart';

class EarningsService extends BaseService {
  Future<http.Response> getEarnings({int page = 1, int perPage = 15}) async {
    final url = Uri.parse(
        '${AppConfig.apiBaseUrl}/earnings?page=$page&per_page=$perPage');
    final headers = await getHeaders();
    return http.get(url, headers: headers);
  }

  Future<http.Response> getWithdrawals({int page = 1, int perPage = 15}) async {
    final url = Uri.parse(
        '${AppConfig.apiBaseUrl}/withdrawals?page=$page&per_page=$perPage');
    final headers = await getHeaders();
    return http.get(url, headers: headers);
  }

  Future<http.Response> submitWithdrawal({
    required String method,
    required double amount,
    String? methodDetails,
    String? notes,
  }) async {
    final url = Uri.parse('${AppConfig.apiBaseUrl}/withdrawals');
    final headers = await getHeaders();
    return http.post(
      url,
      headers: headers,
      body: jsonEncode({
        'method': method,
        'amount': amount,
        if (methodDetails != null && methodDetails.isNotEmpty)
          'method_details': methodDetails,
        if (notes != null && notes.isNotEmpty) 'notes': notes,
      }),
    );
  }
}
