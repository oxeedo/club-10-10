import 'dart:convert';
import 'package:http/http.dart' as http;
import 'base_service.dart';

class AuthService extends BaseService {
  Future<http.Response> login(String email, String password) async {
    final url = Uri.parse('${BaseService.baseUrl}/auth/login');
    return await http.post(
      url,
      headers: await getHeaders(),
      body: jsonEncode({'email': email, 'password': password}),
    );
  }

  Future<http.Response> verifyOtp(String email, String code) async {
    final url = Uri.parse('${BaseService.baseUrl}/auth/login/otp/verify');
    return await http.post(
      url,
      headers: await getHeaders(),
      body: jsonEncode({'email': email, 'code': code}),
    );
  }

  Future<http.Response> resendOtp(String email) async {
    final url = Uri.parse('${BaseService.baseUrl}/auth/login/otp/resend');
    return await http.post(
      url,
      headers: await getHeaders(),
      body: jsonEncode({'email': email}),
    );
  }

  Future<http.Response> forgotPassword(String email) async {
    final url = Uri.parse('${BaseService.baseUrl}/auth/forgot-password');
    return await http.post(
      url,
      headers: await getHeaders(),
      body: jsonEncode({'email': email}),
    );
  }

  Future<http.StreamedResponse> register(Map<String, String> fields, {String? profilePhotoPath, String? resumePath}) async {
    final url = Uri.parse('${BaseService.baseUrl}/auth/register');
    var request = http.MultipartRequest('POST', url);
    request.headers.addAll(await getHeaders(isMultipart: true));

    // Add text fields
    fields.forEach((key, value) {
      request.fields[key] = value;
    });

    // Add files
    if (profilePhotoPath != null && profilePhotoPath.isNotEmpty) {
      request.files.add(await http.MultipartFile.fromPath('profile_photo', profilePhotoPath));
    }
    
    if (resumePath != null && resumePath.isNotEmpty) {
      request.files.add(await http.MultipartFile.fromPath('resume', resumePath));
    }

    return await request.send();
  }

  Future<http.Response> logout() async {
    final url = Uri.parse('${BaseService.baseUrl}/logout');
    return await http.post(url, headers: await getHeaders());
  }

  Future<http.Response> getUser() async {
    final url = Uri.parse('${BaseService.baseUrl}/user');
    return await http.get(url, headers: await getHeaders());
  }
}
