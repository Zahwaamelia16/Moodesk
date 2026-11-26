import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:file_picker/file_picker.dart';
import 'package:http_parser/http_parser.dart';

import '../models/task.dart';
import 'api_config.dart';
import 'token_storage_service.dart';

class TaskService {
  // =========================================
  // HELPER: DEADLINE
  // Mengubah waktu lokal menjadi UTC sebelum
  // dikirim ke backend.
  // =========================================

  static String _deadlineToUtc(DateTime deadline) {
    return deadline.toUtc().toIso8601String();
  }

  // =========================================
  // HELPER: TASK FROM JSON
  // Mengubah data JSON menjadi objek Task.
  // =========================================

  static Task _taskFromJson(Map<String, dynamic> item) {
    return Task(
      id: item['task_id'].toString(),
      title: item['title'],
      subject: item['subject'],
      description: item['description'] ?? '',
      deadline: DateTime.parse(item['deadline'].toString()).toLocal(),
      isImportant: item['is_important'],
      complexity: item['complexity'],
      energyNeeded: item['energy_needed'],
      isDone: item['status'] == 'Selesai',
    );
  }

  // =========================================
  // GET TASKS
  // Mengambil daftar tugas dari backend
  // =========================================

  static Future<Map<String, dynamic>> getTasks() async {
    final token = await TokenStorageService.getToken();

    if (token == null || token.isEmpty) {
      return {
        'success': false,
        'message': 'Token tidak ditemukan. Silakan login kembali.',
      };
    }

    final url = Uri.parse('${ApiConfig.baseUrl}/tasks');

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

        final tasks = data.map((item) {
          return _taskFromJson(
            Map<String, dynamic>.from(item),
          );
        }).toList();

        return {
          'success': true,
          'message': result['message'],
          'data': tasks,
        };
      }

      return {
        'success': false,
        'message': result['message'] ?? 'Gagal mengambil data tugas.',
      };
    } catch (_) {
      return {
        'success': false,
        'message': 'Tidak dapat terhubung ke server. Periksa koneksi.',
      };
    }
  }

  // =========================================
  // CREATE TASK
  // Menambahkan tugas baru ke backend
  // =========================================

  static Future<Map<String, dynamic>> createTask({
    required String title,
    required String subject,
    required String description,
    required DateTime deadline,
    required bool isImportant,
    required String complexity,
    required String energyNeeded,
  }) async {
    final token = await TokenStorageService.getToken();

    if (token == null || token.isEmpty) {
      return {
        'success': false,
        'message': 'Token tidak ditemukan. Silakan login kembali.',
      };
    }

    final url = Uri.parse('${ApiConfig.baseUrl}/tasks');

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'title': title,
          'subject': subject,
          'description': description,
          'deadline': _deadlineToUtc(deadline),
          'is_important': isImportant,
          'complexity': complexity,
          'energy_needed': energyNeeded,
        }),
      );

      final result = jsonDecode(response.body);

      if ((response.statusCode == 201 || response.statusCode == 200) &&
          result['success'] == true) {
        final item = Map<String, dynamic>.from(result['data']);

        final task = _taskFromJson(item);

        return {
          'success': true,
          'message': result['message'],
          'data': task,
        };
      }

      return {
        'success': false,
        'message': result['message'] ?? 'Gagal menambahkan tugas.',
      };
    } catch (_) {
      return {
        'success': false,
        'message': 'Tidak dapat terhubung ke server. Periksa koneksi.',
      };
    }
  }

  // =========================================
  // UPDATE TASK
  // Memperbarui seluruh data tugas di backend
  // =========================================

  static Future<Map<String, dynamic>> updateTask({
    required String taskId,
    required String title,
    required String subject,
    required String description,
    required DateTime deadline,
    required bool isImportant,
    required String complexity,
    required String energyNeeded,
  }) async {
    final token = await TokenStorageService.getToken();

    if (token == null || token.isEmpty) {
      return {
        'success': false,
        'message': 'Token tidak ditemukan. Silakan login kembali.',
      };
    }

    try {
      final response = await http.put(
        Uri.parse('${ApiConfig.baseUrl}/tasks/$taskId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'title': title,
          'subject': subject,
          'description': description,
          'deadline': _deadlineToUtc(deadline),
          'is_important': isImportant,
          'complexity': complexity,
          'energy_needed': energyNeeded,
        }),
      );

      final result = jsonDecode(response.body);

      if (response.statusCode == 200 &&
          result['success'] == true) {
        final item = Map<String, dynamic>.from(result['data']);

        final task = _taskFromJson(item);

        return {
          'success': true,
          'message': result['message'] ?? 'Tugas berhasil diperbarui.',
          'data': task,
        };
      }

      return {
        'success': false,
        'message': result['message'] ?? 'Gagal memperbarui tugas.',
      };
    } catch (error) {
      return {
        'success': false,
        'message': 'Tidak dapat memperbarui tugas. Periksa koneksi.',
      };
    }
  }

  // =========================================
  // UPLOAD ATTACHMENTS
  // Mengunggah lampiran tugas ke backend
  // =========================================

  static Future<Map<String, dynamic>> uploadAttachments({
    required String taskId,
    required List<PlatformFile> files,
  }) async {
    final token = await TokenStorageService.getToken();

    if (token == null || token.isEmpty) {
      return {
        'success': false,
        'message': 'Token tidak ditemukan. Silakan login kembali.',
      };
    }

    if (files.isEmpty) {
      return {
        'success': true,
        'message': 'Tidak ada lampiran yang dipilih.',
      };
    }

    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('${ApiConfig.baseUrl}/tasks/$taskId/attachments'),
      );

      request.headers['Authorization'] = 'Bearer $token';

      for (final file in files) {
        final bytes = file.bytes;

        if (bytes == null) {
          return {
            'success': false,
            'message': 'File ${file.name} tidak dapat dibaca.',
          };
        }

        final extension = (file.extension ?? '').toLowerCase();

        final mimeType = switch (extension) {
          'pdf' => MediaType('application', 'pdf'),
          'png' => MediaType('image', 'png'),
          'jpg' || 'jpeg' => MediaType('image', 'jpeg'),
          _ => null,
        };

        if (mimeType == null) {
          return {
            'success': false,
            'message': 'Format ${file.name} tidak didukung.',
          };
        }

        request.files.add(
          http.MultipartFile.fromBytes(
            'attachments',
            bytes,
            filename: file.name,
            contentType: mimeType,
          ),
        );
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      final result = jsonDecode(response.body);

      if ((response.statusCode == 200 ||
              response.statusCode == 201) &&
          result['success'] == true) {
        return {
          'success': true,
          'message': result['message'] ?? 'Lampiran berhasil diunggah.',
          'data': result['data'],
        };
      }

      return {
        'success': false,
        'message': result['message'] ?? 'Gagal mengunggah lampiran.',
      };
    } catch (error) {
      return {
        'success': false,
        'message': 'Tidak dapat mengunggah lampiran. Periksa koneksi.',
      };
    }
  }

  // =========================================
  // GET TASK ATTACHMENTS
  // Mengambil daftar lampiran suatu tugas
  // =========================================

  static Future<Map<String, dynamic>> getAttachments({
    required String taskId,
  }) async {
    final token = await TokenStorageService.getToken();

    if (token == null || token.isEmpty) {
      return {
        'success': false,
        'message': 'Token tidak ditemukan. Silakan login kembali.',
      };
    }

    try {
      final response = await http.get(
        Uri.parse(
          '${ApiConfig.baseUrl}/tasks/$taskId/attachments',
        ),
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
        'message': result['message'] ?? 'Gagal mengambil lampiran.',
      };
    } catch (error) {
      return {
        'success': false,
        'message': 'Tidak dapat mengambil lampiran. Periksa koneksi.',
      };
    }
  }

  // =========================================
  // DOWNLOAD TASK ATTACHMENT
  // Mengambil isi file dari backend
  // =========================================

  static Future<Map<String, dynamic>> downloadAttachment({
    required String taskId,
    required String attachmentId,
  }) async {
    final token = await TokenStorageService.getToken();

    if (token == null || token.isEmpty) {
      return {
        'success': false,
        'message': 'Token tidak ditemukan. Silakan login kembali.',
      };
    }

    try {
      final response = await http.get(
        Uri.parse(
          '${ApiConfig.baseUrl}/tasks/$taskId/attachments/$attachmentId/download',
        ),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': response.bodyBytes,
          'contentType': response.headers['content-type'],
        };
      }

      var message = 'Gagal mengunduh lampiran.';

      try {
        final result = jsonDecode(response.body);
        message = result['message'] ?? message;
      } catch (_) {}

      return {
        'success': false,
        'message': message,
      };
    } catch (error) {
      return {
        'success': false,
        'message': 'Tidak dapat mengunduh lampiran. Periksa koneksi.',
      };
    }
  }

  // =========================================
  // DELETE TASK ATTACHMENT
  // Menghapus lampiran dari backend
  // =========================================

  static Future<Map<String, dynamic>> deleteAttachment({
    required String taskId,
    required String attachmentId,
  }) async {
    final token = await TokenStorageService.getToken();

    if (token == null || token.isEmpty) {
      return {
        'success': false,
        'message': 'Token tidak ditemukan. Silakan login kembali.',
      };
    }

    try {
      final response = await http.delete(
        Uri.parse(
          '${ApiConfig.baseUrl}/tasks/$taskId/attachments/$attachmentId',
        ),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      final result = jsonDecode(response.body);

      if (response.statusCode == 200 &&
          result['success'] == true) {
        return {
          'success': true,
          'message': result['message'] ?? 'Lampiran berhasil dihapus.',
        };
      }

      return {
        'success': false,
        'message': result['message'] ?? 'Gagal menghapus lampiran.',
      };
    } catch (error) {
      return {
        'success': false,
        'message': 'Tidak dapat menghapus lampiran. Periksa koneksi.',
      };
    }
  }

    // =========================================
    // DELETE TASK
    // Menghapus tugas dari backend dan database
    // =========================================

    static Future<Map<String, dynamic>> deleteTask({
      required String taskId,
    }) async {
      final token = await TokenStorageService.getToken();

      if (token == null || token.isEmpty) {
        return {
          'success': false,
          'message': 'Token tidak ditemukan. Silakan login kembali.',
        };
      }

      try {
        final response = await http.delete(
          Uri.parse('${ApiConfig.baseUrl}/tasks/$taskId'),
          headers: {
            'Authorization': 'Bearer $token',
          },
        );

        if (response.statusCode == 204) {
          return {
            'success': true,
            'message': 'Tugas berhasil dihapus.',
          };
        }

        final result = jsonDecode(response.body);

        if (response.statusCode == 200 &&
            result['success'] == true) {
          return {
            'success': true,
            'message': result['message'] ?? 'Tugas berhasil dihapus.',
          };
        }

        return {
          'success': false,
          'message': result['message'] ?? 'Gagal menghapus tugas.',
        };
      } catch (error) {
        return {
          'success': false,
          'message': 'Tidak dapat menghapus tugas. Periksa koneksi.',
        };
      }
    }

  // =========================================
  // UPDATE TASK STATUS
  // Mengubah status selesai/belum selesai
  // =========================================

  static Future<Map<String, dynamic>> updateTaskStatus({
    required String taskId,
    required bool isDone,
  }) async {
    final token = await TokenStorageService.getToken();

    if (token == null || token.isEmpty) {
      return {
        'success': false,
        'message': 'Token tidak ditemukan. Silakan login kembali.',
      };
    }

    try {
      final response = await http.patch(
        Uri.parse('${ApiConfig.baseUrl}/tasks/$taskId/complete'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'status': isDone ? 'Selesai' : 'Belum Selesai',
        }),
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
        'message': result['message'] ?? 'Gagal mengubah status tugas.',
      };
    } catch (error) {
      return {
        'success': false,
        'message': 'Tidak dapat mengubah status tugas. Periksa koneksi.',
      };
    }
  }
}
