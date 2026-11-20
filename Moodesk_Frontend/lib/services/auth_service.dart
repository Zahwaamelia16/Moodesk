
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

  // GET PROFIL PENGGUNA
  static Future<Map<String, dynamic>> getMe() async {
    final token = await TokenStorageService.getToken();

    if (token == null || token.isEmpty) {
      return {
        'success': false,
        'message': 'Token tidak ditemukan. Silakan login kembali.',
      };
    }

    final url = Uri.parse('${ApiConfig.baseUrl}/auth/me');

    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final result = jsonDecode(response.body);

      if (response.statusCode == 200 && result['success'] == true) {
        return {
          'success': true,
          'message': result['message'],
          'user': result['data'],
        };
      }

      return {
        'success': false,
        'message': result['message'] ?? 'Gagal mengambil profil pengguna.',
      };
    } catch (error) {
      return {
        'success': false,
        'message': 'Tidak dapat terhubung ke server. Periksa koneksi.',
      };
    }
  }


  // FORGOT PASSWORD
  static Future<Map<String, dynamic>> forgotPassword({
    required String email,
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/auth/forgot-password');

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'email': email.trim().toLowerCase(),
        }),
      );

      final result = jsonDecode(response.body);

      if (response.statusCode == 200 &&
          result['success'] == true) {
        return {
          'success': true,
          'message': result['message'] ??
              'Jika email terdaftar, link reset password akan dikirim.',
        };
      }

      return {
        'success': false,
        'message': result['message'] ??
            'Gagal mengirim link reset password.',
      };
    } catch (error) {
      return {
        'success': false,
        'message': 'Tidak dapat terhubung ke server. Periksa koneksi.',
      };
    }
  }


  // RESET PASSWORD
  static Future<Map<String, dynamic>> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    final url = Uri.parse(
      '${ApiConfig.baseUrl}/auth/reset-password',
    );

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'token': token,
          'newPassword': newPassword,
        }),
      );

      final result = jsonDecode(response.body);

      if (response.statusCode == 200 &&
          result['success'] == true) {
        return {
          'success': true,
          'message': result['message'] ??
              'Password berhasil diperbarui.',
        };
      }

      return {
        'success': false,
        'message': result['message'] ??
            'Gagal memperbarui password.',
      };
    } catch (error) {
      return {
        'success': false,
        'message':
            'Tidak dapat terhubung ke server. Periksa koneksi.',
      };
    }
  }

  // LOGOUT
  static Future<void> logout() async {
    await TokenStorageService.deleteToken();
  }
}
