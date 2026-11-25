import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/task.dart';
import 'api_config.dart';
import 'token_storage_service.dart';

class TaskService {
  // Mengambil daftar tugas dari backend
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
          return Task(
            id: item['task_id'].toString(),
            title: item['title'],
            subject: item['subject'],
            description: item['description'] ?? '',
            deadline: DateTime.parse(item['deadline']).toLocal(),
            isImportant: item['is_important'],
            complexity: item['complexity'],
            energyNeeded: item['energy_needed'],
            isDone: item['status'] == 'Selesai',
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

  // Menambahkan tugas baru ke backend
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
          'deadline': deadline.toIso8601String(),
          'is_important': isImportant,
          'complexity': complexity,
          'energy_needed': energyNeeded,
        }),
      );

      final result = jsonDecode(response.body);

      if ((response.statusCode == 201 || response.statusCode == 200) &&
          result['success'] == true) {
        final item = result['data'];

        final task = Task(
          id: item['task_id'].toString(),
          title: item['title'],
          subject: item['subject'],
          description: item['description'] ?? '',
          deadline: DateTime.parse(item['deadline']).toLocal(),
          isImportant: item['is_important'],
          complexity: item['complexity'],
          energyNeeded: item['energy_needed'],
          isDone: item['status'] == 'Selesai',
        );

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

  // Memperbarui tugas yang sudah tersimpan di backend
  static Future<Map<String, dynamic>> updateTask({
    required String id,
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

    final url = Uri.parse('${ApiConfig.baseUrl}/tasks/$id');

    try {
      final response = await http.put(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'title': title,
          'subject': subject,
          'description': description,
          'deadline': deadline.toIso8601String(),
          'is_important': isImportant,
          'complexity': complexity,
          'energy_needed': energyNeeded,
        }),
      );

      final result = jsonDecode(response.body);

      if (response.statusCode == 200 && result['success'] == true) {
        final item = result['data'];

        final task = Task(
          id: item['task_id'].toString(),
          title: item['title'],
          subject: item['subject'],
          description: item['description'] ?? '',
          deadline: DateTime.parse(item['deadline']).toLocal(),
          isImportant: item['is_important'],
          complexity: item['complexity'],
          energyNeeded: item['energy_needed'],
          isDone: item['status'] == 'Selesai',
        );

        return {
          'success': true,
          'message': result['message'],
          'data': task,
        };
      }

      return {
        'success': false,
        'message': result['message'] ?? 'Gagal memperbarui tugas.',
      };
    } catch (_) {
      return {
        'success': false,
        'message': 'Tidak dapat terhubung ke server. Periksa koneksi.',
      };
    }
  }
}
