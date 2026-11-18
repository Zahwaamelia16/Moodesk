
import 'dart:convert';
import 'package:http/http.dart' as http;

import 'api_config.dart';
import 'token_storage_service.dart';

class AuthService {
  // REGISTER
  static Future<Map<String, dynamic>> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/auth/register');

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'full_name': fullName,
          'email': email,
          'password': password,
        }),
      );

      final result = jsonDecode(response.body);

      if (response.statusCode == 201 && result['success'] == true) {
        final token = result['data']['token'];

        await TokenStorageService.saveToken(token);

        return {
          'success': true,
          'message': result['message'],
          'user': result['data']['user'],
        };
      }

      return {
        'success': false,
        'message': result['message'] ?? 'Registrasi gagal.',
      };
    } catch (error) {
      return {
        'success': false,
        'message': 'Tidak dapat terhubung ke server. Periksa koneksi.',
      };
    }
  }

  // LOGIN
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/auth/login');

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      final result = jsonDecode(response.body);

      if (response.statusCode == 200 && result['success'] == true) {
        final token = result['data']['token'];

        await TokenStorageService.saveToken(token);

        return {
          'success': true,
          'message': result['message'],
          'user': result['data']['user'],
        };
      }

      return {
        'success': false,
        'message': result['message'] ?? 'Login gagal.',
      };
    } catch (error) {
      return {
        'success': false,
        'message': 'Tidak dapat terhubung ke server. Periksa koneksi.',
      };
    }
  }

  // LOGOUT
  static Future<void> logout() async {
    await TokenStorageService.deleteToken();
  }
}
