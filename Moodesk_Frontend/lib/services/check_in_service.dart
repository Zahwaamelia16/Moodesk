
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_config.dart';
import 'token_storage_service.dart';

class CheckInService {
  // Menyimpan mood dan energy check-in ke backend
  static Future<Map<String, dynamic>> createCheckIn({
    required String mood,
    required String energyLevel,
  }) async {
    final token = await TokenStorageService.getToken();

    if (token == null || token.isEmpty) {
      return {
        'success': false,
        'message': 'Token tidak ditemukan. Silakan login kembali.',
      };
    }

    final url = Uri.parse('${ApiConfig.baseUrl}/check-ins');

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'mood': mood,
          'energy_level': energyLevel,
        }),
      );

      final result = jsonDecode(response.body);

      if ((response.statusCode == 200 ||
        response.statusCode == 201) &&
    result['success'] == true) {
        return {
          'success': true,
          'message': result['message'],
          'data': result['data'],
        };
      }

      return {
        'success': false,
        'message': result['message'] ?? 'Gagal menyimpan check-in.',
      };
    } catch (error) {
      return {
        'success': false,
        'message': 'Tidak dapat terhubung ke server. Periksa koneksi.',
      };
    }
  }

  // Mengambil check-in terakhir dari backend
  static Future<Map<String, dynamic>> getLatestCheckIn() async {
    final token = await TokenStorageService.getToken();

    if (token == null || token.isEmpty) {
      return {
        'success': false,
        'message': 'Token tidak ditemukan. Silakan login kembali.',
      };
    }

    final url = Uri.parse('${ApiConfig.baseUrl}/check-ins');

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
        final List<dynamic> data = result['data'];

        return {
          'success': true,
          'data': data.isNotEmpty ? data.first : null,
        };
      }

      return {
        'success': false,
        'message': result['message'] ?? 'Gagal mengambil riwayat check-in.',
      };
    } catch (error) {
      return {
        'success': false,
        'message': 'Tidak dapat terhubung ke server.',
      };
    }
  }
}
