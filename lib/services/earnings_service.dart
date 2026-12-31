import 'package:http/http.dart' as http;
import 'base_service.dart';

class EarningsService extends BaseService {
  Future<http.Response> getEarnings({int page = 1, int perPage = 15}) async {
    return http.Response(
      '{"success":true,"data":{"stats":{},"monthly_chart":[],"transactions":{"data":[],"current_page":1,"last_page":1,"total":0}}}',
      200,
    );
  }

  Future<http.Response> getWithdrawals({int page = 1, int perPage = 15}) async {
    return http.Response(
      '{"success":true,"data":{"available_balance":0,"pending_balance":0,"minimum_withdrawal":0,"currency":"USD","completed_count":0,"pending_count":0,"withdrawals":[]}}',
      200,
    );
  }

  Future<http.Response> submitWithdrawal({
    required String method,
    required double amount,
    String? methodDetails,
    String? notes,
  }) async {
    return http.Response('{"success":true}', 200);
  }
}
