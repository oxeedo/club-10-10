import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import 'base_service.dart';

class GoepApiService extends BaseService {
  static String newOpaqueId() {
    final random = Random.secure();
    return base64UrlEncode(
      List<int>.generate(24, (_) => random.nextInt(256)),
    ).replaceAll('=', '');
  }

  Future<http.Response> getToday() => request('GET', '/today');

  Future<http.Response> getInbox() => request('GET', '/inbox');

  Future<http.Response> getInboxMessage(String id) =>
      request('GET', '/inbox/${Uri.encodeComponent(id)}');

  Future<http.Response> markInboxMessageRead(String id) =>
      request('POST', '/inbox/${Uri.encodeComponent(id)}/read');

  Future<http.Response> getMeetings() => request('GET', '/meetings');

  Future<http.Response> getMeeting(String id) =>
      request('GET', '/meetings/${Uri.encodeComponent(id)}');

  Future<http.Response> getTasks() => request('GET', '/tasks');

  Future<http.Response> getTask(String id) =>
      request('GET', '/tasks/${Uri.encodeComponent(id)}');

  Future<http.Response> getApplicationConsent() =>
      request('GET', '/applications/consent');

  Future<http.Response> getApplications() => request('GET', '/applications');

  Future<http.Response> getBenefits() => request('GET', '/benefits');

  Future<http.Response> getBenefit(String id) =>
      request('GET', '/benefits/${Uri.encodeComponent(id)}');

  Future<http.Response> getSupportCategories() =>
      request('GET', '/support/categories');

  Future<http.Response> getPollingAssignments() =>
      request('GET', '/polling/assignments');

  Future<http.Response> getPollingAssignment(String id) =>
      request('GET', '/polling/assignments/${Uri.encodeComponent(id)}');

  Future<http.Response> getAssignmentContests(String id) => request(
    'GET',
    '/polling/assignments/${Uri.encodeComponent(id)}/contests',
  );

  Future<http.Response> getSubmissions() => request('GET', '/submissions');

  Future<http.Response> getSubmission(String id) =>
      request('GET', '/submissions/${Uri.encodeComponent(id)}');

  Future<http.Response> findSubmission(String clientSubmissionId) => request(
    'GET',
    '/submissions/by-client/${Uri.encodeComponent(clientSubmissionId)}',
  );

  Future<http.Response> getEvidence(String id) =>
      request('GET', '/evidence/${Uri.encodeComponent(id)}');

  Future<http.Response> submitAttendance({
    required Map<String, dynamic> body,
    required String idempotencyKey,
  }) => request(
    'POST',
    '/checkins',
    body: body,
    headers: {'Idempotency-Key': idempotencyKey},
  );

  Future<http.Response> submitMeetingReport({
    required Map<String, dynamic> body,
    required String idempotencyKey,
  }) => request(
    'POST',
    '/meeting-reports',
    body: body,
    headers: {'Idempotency-Key': idempotencyKey},
  );

  Future<http.Response> submitTaskUpdate({
    required Map<String, dynamic> body,
    required String idempotencyKey,
  }) => request(
    'POST',
    '/task-updates',
    body: body,
    headers: {'Idempotency-Key': idempotencyKey},
  );

  Future<http.Response> submitVolunteerApplication({
    required Map<String, dynamic> body,
    required String idempotencyKey,
  }) => request(
    'POST',
    '/applications',
    body: body,
    headers: {'Idempotency-Key': idempotencyKey},
  );

  Future<http.Response> submitBenefitReceipt({
    required Map<String, dynamic> body,
    required String idempotencyKey,
  }) => request(
    'POST',
    '/benefit-receipts',
    body: body,
    headers: {'Idempotency-Key': idempotencyKey},
  );

  Future<http.Response> submitSupportRequest({
    required Map<String, dynamic> body,
    required String idempotencyKey,
  }) => request(
    'POST',
    '/support-requests',
    body: body,
    headers: {'Idempotency-Key': idempotencyKey},
  );

  Future<http.Response> submitFieldReport({
    required Map<String, dynamic> body,
    required String idempotencyKey,
  }) => request(
    'POST',
    '/field-reports',
    body: body,
    headers: {'Idempotency-Key': idempotencyKey},
  );

  Future<http.Response> submitIncident({
    required Map<String, dynamic> body,
    required String idempotencyKey,
  }) => request(
    'POST',
    '/incidents',
    body: body,
    headers: {'Idempotency-Key': idempotencyKey},
  );

  Future<http.Response> submitPollingObservation({
    required Map<String, dynamic> body,
    required String idempotencyKey,
  }) => request(
    'POST',
    '/polling/observations',
    body: body,
    headers: {'Idempotency-Key': idempotencyKey},
  );

  Future<http.Response> submitByType({
    required String type,
    required Map<String, dynamic> body,
    required String idempotencyKey,
  }) {
    switch (type) {
      case 'polling-observation':
        return submitPollingObservation(
          body: body,
          idempotencyKey: idempotencyKey,
        );
      case 'result-record':
        return submitResultRecord(body: body, idempotencyKey: idempotencyKey);
      case 'field-report':
        return submitFieldReport(body: body, idempotencyKey: idempotencyKey);
      case 'incident':
        return submitIncident(body: body, idempotencyKey: idempotencyKey);
      default:
        throw ArgumentError.value(type, 'type', 'Unsupported submission type');
    }
  }

  Future<http.Response> submitResultRecord({
    required Map<String, dynamic> body,
    required String idempotencyKey,
  }) => request(
    'POST',
    '/polling/result-records',
    body: body,
    headers: {'Idempotency-Key': idempotencyKey},
  );

  Future<http.Response> amendSubmission({
    required String id,
    required Map<String, dynamic> body,
    required String idempotencyKey,
  }) => request(
    'POST',
    '/submissions/${Uri.encodeComponent(id)}/amend',
    body: body,
    headers: {'Idempotency-Key': idempotencyKey},
  );

  Future<http.Response> createEvidence({
    required Map<String, dynamic> body,
    required String idempotencyKey,
  }) => request(
    'POST',
    '/evidence',
    body: body,
    headers: {'Idempotency-Key': idempotencyKey},
  );

  Future<http.Response> uploadEvidence({
    required String id,
    required Uint8List bytes,
    required String contentType,
  }) async {
    return http.Response(
      '{"success":false,"message":"Network access is disabled for UI preview."}',
      501,
    );
  }
}

Map<String, dynamic> decodeApiObject(http.Response response) {
  final decoded = jsonDecode(response.body);
  if (decoded is! Map<String, dynamic>) {
    throw const FormatException('Expected an API object response.');
  }
  return decoded;
}

Map<String, dynamic> apiPayload(Map<String, dynamic> response) {
  final data = response['data'];
  return data is Map<String, dynamic> ? data : response;
}

List<Map<String, dynamic>> apiItems(Map<String, dynamic> response) {
  dynamic data = response['data'] ?? response;
  if (data is Map<String, dynamic>) {
    for (final key in const [
      'data',
      'items',
      'results',
      'meetings',
      'tasks',
      'assignments',
      'applications',
      'benefits',
      'categories',
      'support_categories',
      'submissions',
      'messages',
      'inbox',
    ]) {
      if (data[key] is List) {
        data = data[key];
        break;
      }
    }
  }
  if (data is! List) return const [];
  return data.whereType<Map<String, dynamic>>().toList(growable: false);
}

String apiErrorMessage(http.Response response) {
  try {
    final decoded = decodeApiObject(response);
    final message = decoded['message'] ?? decoded['error'];
    if (message is String && message.isNotEmpty) return message;
  } on FormatException {
    // Non-JSON error bodies still report their HTTP status below.
  }
  return 'Request failed (${response.statusCode}).';
}

Object apiIdValue(String id) => int.tryParse(id) ?? id;
