
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:file_picker/file_picker.dart';

import '../models/check_in.dart';
import '../models/task.dart';
import '../services/task_service.dart';
import '../services/auth_service.dart';
import '../services/check_in_service.dart';
import '../services/settings_service.dart';
import '../services/priority_service.dart';

class MoodeskController extends ChangeNotifier {
  final List<Task> _tasks = [];

  CheckIn? _checkIn;

  String? _avatarUrl;
  String? _fullName;
  String? _email;

  bool _isLoadingProfile = false;
  bool _isLoadingTasks = false;

  String? _taskError;

  // PRIORITY DATA
  bool _isLoadingPriorities = false;
  String? _priorityError;
  Map<String, dynamic>? _priorityData;

  // Mencegah respons prioritas lama menimpa respons terbaru.
  int _priorityRequestId = 0;

  // =========================================
  // REMINDER SETTINGS
  // =========================================

  bool _reminderEnabled = true;
  int _reminderBeforeMinutes = 15;

  // =========================================
  // GETTERS
  // =========================================

  List<Task> get tasks => List.unmodifiable(_tasks);

  CheckIn? get checkIn => _checkIn;

  String get fullName => _fullName ?? 'Mahasiswa';

  String get email => _email ?? '';

  String? get avatarUrl => _avatarUrl;

  bool get reminderEnabled => _reminderEnabled;

  int get reminderBeforeMinutes => _reminderBeforeMinutes;

  bool get isLoadingProfile => _isLoadingProfile;

  bool get isLoadingTasks => _isLoadingTasks;

  String? get taskError => _taskError;

  bool get isLoadingPriorities => _isLoadingPriorities;

  String? get priorityError => _priorityError;

  Map<String, dynamic>? get priorityData => _priorityData;

  int get completedCount =>
      _tasks.where((task) => task.isDone).length;

  int get unfinishedCount =>
      _tasks.where((task) => !task.isDone).length;

  int get overdueCount =>
      _tasks.where((task) => task.isOverdue && !task.isDone).length;

  // =========================================
  // SORT TASKS BY DEADLINE
  // =========================================

  void _sortTasksByDeadline() {
    _tasks.sort((a, b) {
      if (a.isDone != b.isDone) {
        return a.isDone ? 1 : -1;
      }

      return a.deadline.compareTo(b.deadline);
    });
  }

  // =========================================
  // LOAD TASKS
  // =========================================

  Future<void> loadTasks() async {
    if (_isLoadingTasks) return;

    _isLoadingTasks = true;
    _taskError = null;
    notifyListeners();

    try {
      final result = await TaskService.getTasks();

      if (result['success'] == true) {
        _tasks
          ..clear()
          ..addAll(result['data'] as List<Task>);

        _sortTasksByDeadline();
        _taskError = null;
      } else {
        _taskError = result['message']?.toString();
      }
    } catch (error) {
      _taskError = error.toString();
      debugPrint('Gagal mengambil tugas: $error');
    } finally {
      _isLoadingTasks = false;
      notifyListeners();
    }
  }

  // =========================================
  // LOAD PRIORITIES
  // =========================================

  Future<void> loadPriorities() async {
    final requestId = ++_priorityRequestId;

    _isLoadingPriorities = true;
    _priorityError = null;
    notifyListeners();

    try {
      final result = await PriorityService.getPriorities();

      // Abaikan respons lama jika ada permintaan terbaru.
      if (requestId != _priorityRequestId) return;

      if (result['success'] == true && result['data'] is Map) {
        _priorityData = Map<String, dynamic>.from(
          result['data'] as Map,
        );

        _priorityError = null;
      } else {
        _priorityError = result['message']?.toString() ??
            'Gagal mengambil rekomendasi prioritas.';
      }
    } catch (error) {
      if (requestId == _priorityRequestId) {
        _priorityError = 'Tidak dapat mengambil rekomendasi prioritas.';
        debugPrint('Gagal mengambil prioritas: $error');
      }
    } finally {
      if (requestId == _priorityRequestId) {
        _isLoadingPriorities = false;
        notifyListeners();
      }
    }
  }

  // =========================================
  // CREATE TASK
  // =========================================

  Future<Map<String, dynamic>> createTask({
    required String title,
    required String subject,
    required String description,
    required DateTime deadline,
    required bool isImportant,
    required String complexity,
    required String energyNeeded,
  }) async {
    final result = await TaskService.createTask(
      title: title,
      subject: subject,
      description: description,
      deadline: deadline,
      isImportant: isImportant,
      complexity: complexity,
      energyNeeded: energyNeeded,
    );

    if (result['success'] == true) {
      final task = result['data'] as Task;

      _tasks.add(task);
      _sortTasksByDeadline();

      _taskError = null;
      notifyListeners();

      // Perbarui rekomendasi setelah tugas berhasil dibuat.
      await loadPriorities();
    }

    return result;
  }

  // =========================================
  // UPLOAD TASK ATTACHMENTS
  // =========================================

  Future<Map<String, dynamic>> uploadTaskAttachments({
    required String taskId,
    required List<PlatformFile> files,
  }) {
    return TaskService.uploadAttachments(
      taskId: taskId,
      files: files,
    );
  }

  // =========================================
  // GET TASK ATTACHMENTS
  // =========================================

  Future<Map<String, dynamic>> getTaskAttachments({
    required String taskId,
  }) {
    return TaskService.getAttachments(
      taskId: taskId,
    );
  }

  // =========================================
  // DOWNLOAD TASK ATTACHMENT
  // =========================================

  Future<Map<String, dynamic>> downloadTaskAttachment({
    required String taskId,
    required String attachmentId,
  }) {
    return TaskService.downloadAttachment(
      taskId: taskId,
      attachmentId: attachmentId,
    );
  }

  // =========================================
  // DELETE TASK ATTACHMENT
  // =========================================

  Future<Map<String, dynamic>> deleteTaskAttachment({
    required String taskId,
    required String attachmentId,
  }) {
    return TaskService.deleteAttachment(
      taskId: taskId,
      attachmentId: attachmentId,
    );
  }

  // =========================================
  // LOAD PROFILE
  // =========================================

  Future<void> loadProfile() async {
    if (_isLoadingProfile) return;

    _isLoadingProfile = true;
    notifyListeners();

    try {
      final result = await AuthService.getMe();

      if (result['success'] == true) {
        final user = result['user'];

        if (user is Map) {
          _fullName = user['full_name']?.toString();
          _email = user['email']?.toString();
          _avatarUrl = user['avatar_url']?.toString();
        }
      }
    } catch (error) {
      debugPrint('Gagal mengambil profil: $error');
    } finally {
      _isLoadingProfile = false;
      notifyListeners();
    }
  }

  // =========================================
  // UPDATE PROFILE
  // =========================================

  Future<Map<String, dynamic>> updateProfile({
    required String fullName,
    required String email,
  }) async {
    try {
      final result = await AuthService.updateProfile(
        fullName: fullName,
        email: email,
      );

      if (result['success'] == true) {
        final user = result['user'];

        if (user is Map) {
          _fullName = user['full_name']?.toString();
          _email = user['email']?.toString();

          // Pertahankan foto lama jika respons tidak menyertakannya.
          if (user.containsKey('avatar_url')) {
            _avatarUrl = user['avatar_url']?.toString();
          }
        }

        notifyListeners();
      }

      return result;
    } catch (error) {
      debugPrint('Gagal memperbarui profil: $error');

      return {
        'success': false,
        'message': 'Gagal memperbarui profil.',
      };
    }
  }

  // =========================================
  // UPLOAD PROFILE PHOTO
  // =========================================

  Future<void> uploadProfilePhoto(File photo) async {
    try {
      final result = await AuthService.uploadProfilePhoto(photo);

      if (result['success'] != true) {
        throw Exception(
          result['message'] ?? 'Gagal mengunggah foto profil.',
        );
      }

      final user = result['user'];

      if (user is! Map || user['avatar_url'] == null) {
        throw Exception(
          'Alamat foto tidak ditemukan pada respons server.',
        );
      }

      _avatarUrl = user['avatar_url'].toString();

      notifyListeners();
    } catch (error) {
      debugPrint('Gagal upload foto profil: $error');
      rethrow;
    }
  }

  // =========================================
  // LOAD REMINDER SETTINGS
  // =========================================

  Future<void> loadSettings() async {
    try {
      final result = await SettingsService.getSettings();

      if (result['success'] == true) {
        final data = result['data'];

        if (data is Map) {
          _reminderEnabled =
              data['reminder_enabled'] == true;

          final minutes = data['reminder_before_minutes'];

          _reminderBeforeMinutes = minutes is num
              ? minutes.toInt()
              : int.tryParse(minutes?.toString() ?? '') ?? 15;
        }
      } else {
        debugPrint(
          'Gagal mengambil pengaturan: ${result['message']}',
        );
      }
    } catch (error) {
      debugPrint('Gagal mengambil pengaturan reminder: $error');
    }

    notifyListeners();
  }

  // =========================================
  // UPDATE REMINDER SETTINGS
  // =========================================

  Future<Map<String, dynamic>> updateReminderSettings({
    bool? reminderEnabled,
    int? reminderBeforeMinutes,
  }) async {
    try {
      final result = await SettingsService.updateSettings(
        reminderEnabled: reminderEnabled,
        reminderBeforeMinutes: reminderBeforeMinutes,
      );

      if (result['success'] == true) {
        final data = result['data'];

        if (data is Map) {
          _reminderEnabled =
              data['reminder_enabled'] == true;

          final minutes = data['reminder_before_minutes'];

          _reminderBeforeMinutes = minutes is num
              ? minutes.toInt()
              : int.tryParse(minutes?.toString() ?? '') ?? 15;
        }

        notifyListeners();
      }

      return result;
    } catch (error) {
      debugPrint('Gagal memperbarui reminder: $error');

      return {
        'success': false,
        'message': 'Gagal menyimpan pengaturan pengingat.',
      };
    }
  }

  // =========================================
  // LOAD LATEST CHECK-IN
  // =========================================

  Future<void> loadLatestCheckIn() async {
    try {
      final result = await CheckInService.getLatestCheckIn();

      if (result['success'] == true) {
        final data = result['data'];

        if (data is Map) {
          final createdAt = DateTime.tryParse(
            data['checkin_at']?.toString() ?? '',
          );

          if (createdAt != null) {
            _checkIn = CheckIn(
              mood: data['mood']?.toString() ?? '',
              energy: data['energy_level']?.toString() ?? '',
              createdAt: createdAt.toLocal(),
            );
          }
        }

        notifyListeners();
      }
    } catch (error) {
      debugPrint('Gagal mengambil check-in: $error');
    }
  }

  // =========================================
  // SAVE CHECK-IN
  // Memperbarui data lokal setelah backend berhasil.
  // =========================================

  void saveCheckIn({
    required String mood,
    required String energy,
  }) {
    _checkIn = CheckIn(
      mood: mood,
      energy: energy,
      createdAt: DateTime.now(),
    );

    notifyListeners();
  }

  // =========================================
  // TASK MANAGEMENT
  // =========================================

  void addTask(Task task) {
    _tasks.add(task);
    _sortTasksByDeadline();
    notifyListeners();
  }

  // =========================================
  // UPDATE TASK
  // =========================================

  Future<Map<String, dynamic>> updateTask(Task updatedTask) async {
    final result = await TaskService.updateTask(
      taskId: updatedTask.id,
      title: updatedTask.title,
      subject: updatedTask.subject,
      description: updatedTask.description,
      deadline: updatedTask.deadline,
      isImportant: updatedTask.isImportant,
      complexity: updatedTask.complexity,
      energyNeeded: updatedTask.energyNeeded,
    );

    if (result['success'] == true) {
      final savedTask = result['data'] is Task
          ? result['data'] as Task
          : updatedTask;

      final index = _tasks.indexWhere(
        (task) => task.id == updatedTask.id,
      );

      if (index != -1) {
        _tasks[index] = savedTask;
      } else {
        _tasks.add(savedTask);
      }

      _sortTasksByDeadline();
      _taskError = null;

      notifyListeners();

      // Sinkronkan rekomendasi setelah perubahan tugas.
      await loadPriorities();
    } else {
      _taskError =
          result['message'] ?? 'Gagal memperbarui tugas.';

      notifyListeners();
    }

    return result;
  }

  // =========================================
  // TOGGLE TASK STATUS
  // =========================================

  Future<Map<String, dynamic>> toggleTask(String id) async {
    final index = _tasks.indexWhere(
      (task) => task.id == id,
    );

    if (index == -1) {
      return {
        'success': false,
        'message': 'Tugas tidak ditemukan.',
      };
    }

    final currentTask = _tasks[index];
    final newStatus = !currentTask.isDone;

    // Simpan perubahan status ke backend terlebih dahulu.
    final result = await TaskService.updateTaskStatus(
      taskId: id,
      isDone: newStatus,
    );

    if (result['success'] == true) {
      final updatedTask = currentTask.copyWith(
        isDone: newStatus,
      );

      _tasks[index] = updatedTask;

      _sortTasksByDeadline();
      _taskError = null;

      notifyListeners();

      // Sinkronkan prioritas setelah status berubah.
      await loadPriorities();
    } else {
      _taskError =
          result['message'] ?? 'Gagal mengubah status tugas.';

      notifyListeners();
    }

    return result;
  }

  // =========================================
  // DELETE TASK
  // =========================================

  Future<Map<String, dynamic>> deleteTask(String id) async {
    final result = await TaskService.deleteTask(
      taskId: id,
    );

    if (result['success'] == true) {
      _tasks.removeWhere((task) => task.id == id);

      _sortTasksByDeadline();
      _taskError = null;

      notifyListeners();

      // Sinkronkan prioritas setelah tugas dihapus.
      await loadPriorities();
    } else {
      _taskError =
          result['message'] ?? 'Gagal menghapus tugas.';

      notifyListeners();
    }

    return result;
  }

  // =========================================
  // CLEAR SESSION DATA WHEN LOGOUT
  // =========================================

  void clearSessionData() {
    // Batalkan respons prioritas yang masih berjalan.
    _priorityRequestId++;

    _tasks.clear();
    _checkIn = null;

    _fullName = null;
    _email = null;
    _avatarUrl = null;

    _priorityData = null;
    _priorityError = null;
    _isLoadingPriorities = false;

    _reminderEnabled = true;
    _reminderBeforeMinutes = 15;

    _taskError = null;

    _isLoadingProfile = false;
    _isLoadingTasks = false;

    notifyListeners();
  }

  // =========================================
  // RESET DEMO DATA
  // =========================================

  void resetDemoData() {
    _tasks.clear();
    _checkIn = null;
    _priorityData = null;
    _priorityError = null;

    _sortTasksByDeadline();
    notifyListeners();
  }
}
