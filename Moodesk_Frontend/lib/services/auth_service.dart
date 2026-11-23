
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:http/http.dart' as http;

import 'api_config.dart';
import 'token_storage_service.dart';

class AuthService {
  // =========================================
  // UPLOAD FOTO PROFIL
  // =========================================

  static Future<Map<String, dynamic>> uploadProfilePhoto(
    File photo,
  ) async {
    Directory? tempDirectory;

    try {
      final fileSize = await photo.length();

      if (fileSize > 5 * 1024 * 1024) {
        return {
          'success': false,
          'message': 'Ukuran foto maksimal 5 MB.',
        };
      }

      final bytes = await photo.readAsBytes();

      final isPng = bytes.length >= 8 &&
          bytes[0] == 0x89 &&
          bytes[1] == 0x50 &&
          bytes[2] == 0x4E &&
          bytes[3] == 0x47 &&
          bytes[4] == 0x0D &&
          bytes[5] == 0x0A &&
          bytes[6] == 0x1A &&
          bytes[7] == 0x0A;

      final isJpg = bytes.length >= 3 &&
          bytes[0] == 0xFF &&
          bytes[1] == 0xD8 &&
          bytes[2] == 0xFF;

      if (!isPng && !isJpg) {
        return {
          'success': false,
          'message': 'File harus berupa gambar PNG atau JPG yang valid.',
        };
      }

      final token = await TokenStorageService.getToken();

      if (token == null || token.isEmpty) {
        return {
          'success': false,
          'message': 'Silakan login kembali.',
        };
      }

      tempDirectory = await Directory.systemTemp.createTemp(
        'moodesk_profile_',
      );

      final extension = isPng ? 'png' : 'jpg';

      final uploadFile = File(
        '${tempDirectory.path}/profile.$extension',
      );

      await uploadFile.writeAsBytes(bytes, flush: true);

      final uri = Uri.parse(
        '${ApiConfig.baseUrl}/auth/profile/photo',
      );

      final request = http.MultipartRequest('PUT', uri);

      request.headers['Authorization'] = 'Bearer $token';

      request.files.add(
        await http.MultipartFile.fromPath(
          'photo',
          uploadFile.path,
        ),
      );

      final streamedResponse = await request.send();

      final response = await http.Response.fromStream(
        streamedResponse,
      );

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        return {
          'success': false,
          'message': 'Respons server tidak valid.',
        };
      }

      if (response.statusCode < 200 ||
          response.statusCode >= 300 ||
          decoded['success'] != true) {
        return {
          'success': false,
          'message': decoded['message'] ??
              'Gagal mengunggah foto profil.',
        };
      }

      final data = decoded['data'];
      final user = data is Map ? data['user'] : null;

      if (user is! Map || user['avatar_url'] == null) {
        return {
          'success': false,
          'message': 'Alamat foto tidak ditemukan dari server.',
        };
      }

      return {
        'success': true,
        'message': decoded['message'] ??
            'Foto profil berhasil disimpan.',
        'user': Map<String, dynamic>.from(user),
      };
    } catch (error) {
      debugPrint('Upload foto profil error: $error');

      return {
        'success': false,
        'message': 'Gagal upload foto: $error',
      };
    } finally {
      if (tempDirectory != null) {
        try {
          await tempDirectory.delete(recursive: true);
        } catch (_) {}
      }
    }
  }

  // =========================================
  // REGISTER DEVICE TOKEN
  // =========================================

  static Future<void> registerDeviceToken(String fcmToken) async {
    if (kIsWeb) return;

    final jwt = await TokenStorageService.getToken();

    if (jwt == null || jwt.isEmpty) return;

    final platform = defaultTargetPlatform == TargetPlatform.iOS
        ? 'iOS'
        : 'Android';

    final url = Uri.parse('${ApiConfig.baseUrl}/devices');

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $jwt',
        },
        body: jsonEncode({
          'fcm_token': fcmToken,
          'platform': platform,
        }),
      );

      final result = jsonDecode(response.body);

      if (response.statusCode != 200 ||
          result['success'] != true) {
        debugPrint(
          'Gagal mendaftarkan perangkat: ${result['message']}',
        );
      } else {
        debugPrint('Perangkat berhasil didaftarkan.');
      }
    } catch (error) {
      debugPrint('Register device error: $error');
    }
  }

  // Mengambil token FCM saat pengguna berhasil login
  static Future<void> registerCurrentDevice() async {
    if (kIsWeb) return;

    try {
      final fcmToken = await FirebaseMessaging.instance.getToken();

      if (fcmToken != null && fcmToken.isNotEmpty) {
        await registerDeviceToken(fcmToken);
      }
    } catch (error) {
      debugPrint('Gagal mengambil FCM token: $error');
    }
  }

  // =========================================
  // REGISTER
  // =========================================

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

      if (response.statusCode == 201 &&
          result['success'] == true) {
        final token = result['data']['token']?.toString();

        if (token == null || token.isEmpty) {
          return {
            'success': false,
            'message': 'Token login tidak ditemukan.',
          };
        }

        await TokenStorageService.saveToken(token);
        await registerCurrentDevice();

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

  // =========================================
  // LOGIN
  // =========================================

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

      if (response.statusCode == 200 &&
          result['success'] == true) {
        final token = result['data']['token']?.toString();

        if (token == null || token.isEmpty) {
          return {
            'success': false,
            'message': 'Token login tidak ditemukan.',
          };
        }

        await TokenStorageService.saveToken(token);
        await registerCurrentDevice();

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

  // =========================================
  // GET PROFIL PENGGUNA
  // =========================================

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

      if (response.statusCode == 200 &&
          result['success'] == true) {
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

  // =========================================
  // UPDATE PROFIL
  // =========================================

  static Future<Map<String, dynamic>> updateProfile({
    required String fullName,
    required String email,
  }) async {
    final token = await TokenStorageService.getToken();

    if (token == null || token.isEmpty) {
      return {
        'success': false,
        'message': 'Silakan login kembali.',
      };
    }

    final url = Uri.parse('${ApiConfig.baseUrl}/auth/profile');

    try {
      final response = await http.put(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'full_name': fullName,
          'email': email,
        }),
      );

      final result = jsonDecode(response.body);

      if (response.statusCode == 200 &&
          result['success'] == true) {
        final data = result['data'];
        final newToken = data['token'];

        if (newToken != null) {
          await TokenStorageService.saveToken(
            newToken.toString(),
          );
        }

        return {
          'success': true,
          'message': result['message'],
          'user': data['user'],
        };
      }

      return {
        'success': false,
        'message': result['message'] ?? 'Gagal memperbarui profil.',
      };
    } catch (error) {
      return {
        'success': false,
        'message': 'Tidak dapat terhubung ke server. Periksa koneksi.',
      };
    }
  }

  // =========================================
  // GANTI PASSWORD SAAT SUDAH LOGIN
  // =========================================

  static Future<Map<String, dynamic>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final token = await TokenStorageService.getToken();

    if (token == null || token.isEmpty) {
      return {
        'success': false,
        'message': 'Silakan login kembali.',
      };
    }

    final url = Uri.parse(
      '${ApiConfig.baseUrl}/auth/change-password',
    );

    try {
      final response = await http.put(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'current_password': currentPassword,
          'new_password': newPassword,
        }),
      );

      final result = jsonDecode(response.body);

      return {
        'success': response.statusCode == 200 &&
            result['success'] == true,
        'message': result['message'] ?? 'Gagal mengubah password.',
      };
    } catch (error) {
      return {
        'success': false,
        'message': 'Tidak dapat terhubung ke server. Periksa koneksi.',
      };
    }
  }

  // =========================================
  // FORGOT PASSWORD
  // =========================================

  static Future<Map<String, dynamic>> forgotPassword({
    required String email,
  }) async {
    final url = Uri.parse(
      '${ApiConfig.baseUrl}/auth/forgot-password',
    );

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

  // =========================================
  // RESET PASSWORD
  // =========================================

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
        'message': 'Tidak dapat terhubung ke server. Periksa koneksi.',
      };
    }
  }

  // =========================================
  // LOGOUT
  // =========================================

  static Future<void> logout() async {
    await TokenStorageService.deleteToken();
  }
}
