
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_config.dart';
import 'token_storage_service.dart';

class PriorityService {
  // Mengambil rekomendasi prioritas dari Backend
  static Future<Map<String, dynamic>> getPriorities() async {
    final token = await TokenStorageService.getToken();

    if (token == null || token.isEmpty) {
      return {
        'success': false,
        'message': 'Token tidak ditemukan. Silakan login kembali.',
      };
    }

    final url = Uri.parse('${ApiConfig.baseUrl}/priorities');

    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        return {
          'success': false,
          'message': 'Format response dari server tidak valid.',
        };
      }

      if (response.statusCode == 200 &&
          decoded['success'] == true) {
        return {
          'success': true,
          'message': decoded['message'],
          'data': decoded['data'],
        };
      }

      return {
        'success': false,
        'message': decoded['message'] ??
            'Gagal mengambil rekomendasi prioritas.',
      };
    } catch (error) {
      return {
        'success': false,
        'message': 'Tidak dapat terhubung ke server. Periksa koneksi.',
      };
    }
  }
}
