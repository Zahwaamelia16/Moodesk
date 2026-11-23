
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'api_config.dart';
import 'token_storage_service.dart';

class SettingsService {
  // =========================================
  // GET SETTINGS
  // =========================================

  static Future<Map<String, dynamic>> getSettings() async {
    try {
      final token = await TokenStorageService.getToken();

      if (token == null || token.isEmpty) {
        return {
          'success': false,
          'message': 'Silakan login kembali.',
        };
      }

      final url = Uri.parse('${ApiConfig.baseUrl}/settings');

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final result = jsonDecode(response.body);

      if (response.statusCode == 200 &&
          result['success'] == true) {
        return {
          'success': true,
          'message': result['message'],
          'data': result['data'],
        };
      }

      return {
        'success': false,
        'message': result['message'] ??
            'Gagal mengambil pengaturan.',
      };
    } catch (error) {
      debugPrint('Get settings error: $error');

      return {
        'success': false,
        'message': 'Tidak dapat mengambil pengaturan: $error',
      };
    }
  }

  // =========================================
  // UPDATE SETTINGS
  // =========================================

  static Future<Map<String, dynamic>> updateSettings({
    bool? reminderEnabled,
    int? reminderBeforeMinutes,
    String? themeMode,
  }) async {
    try {
      final token = await TokenStorageService.getToken();

      if (token == null || token.isEmpty) {
        return {
          'success': false,
          'message': 'Silakan login kembali.',
        };
      }

      final url = Uri.parse('${ApiConfig.baseUrl}/settings');

      // Semua pengaturan dimasukkan ke body jika dipilih.
      final body = <String, dynamic>{};

      if (reminderEnabled != null) {
        body['reminder_enabled'] = reminderEnabled;
      }

      if (reminderBeforeMinutes != null) {
        body['reminder_before_minutes'] =
            reminderBeforeMinutes;
      }

      if (themeMode != null) {
        body['theme_mode'] = themeMode;
      }

      if (body.isEmpty) {
        return {
          'success': false,
          'message': 'Tidak ada pengaturan yang dikirim.',
        };
      }

      debugPrint('PENGATURAN DIKIRIM: $body');

      final response = await http.put(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(body),
      );

      final result = jsonDecode(response.body);

      if (response.statusCode == 200 &&
          result['success'] == true) {
        return {
          'success': true,
          'message': result['message'],
          'data': result['data'],
        };
      }

      return {
        'success': false,
        'message': result['message'] ??
            'Gagal memperbarui pengaturan.',
      };
    } catch (error) {
      debugPrint('Update settings error: $error');

      return {
        'success': false,
        'message': 'Tidak dapat memperbarui pengaturan: $error',
      };
    }
  }
}
