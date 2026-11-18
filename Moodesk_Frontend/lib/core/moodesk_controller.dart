
import 'package:flutter/foundation.dart';

import '../models/check_in.dart';
import '../models/task.dart';
import '../services/task_service.dart';
import '../services/auth_service.dart';
import '../services/check_in_service.dart';

class MoodeskController extends ChangeNotifier {
  final List<Task> _tasks = [];
  CheckIn? _checkIn;

  String? _fullName;
  String? _email;
  bool _isLoadingProfile = false;

  bool _isLoadingTasks = false;
  String? _taskError;

  List<Task> get tasks => List.unmodifiable(_tasks);
  CheckIn? get checkIn => _checkIn;

  String get fullName => _fullName ?? 'Mahasiswa';
  String get email => _email ?? '';

  bool get isLoadingProfile => _isLoadingProfile;
  bool get isLoadingTasks => _isLoadingTasks;
  String? get taskError => _taskError;

  int get completedCount => _tasks.where((task) => task.isDone).length;
  int get unfinishedCount => _tasks.where((task) => !task.isDone).length;
  int get overdueCount => _tasks.where((task) => task.isOverdue).length;

  // Mengambil data tugas
  Future<void> loadTasks() async {
    if (_isLoadingTasks) return;

    _isLoadingTasks = true;
    _taskError = null;
    notifyListeners();

    final result = await TaskService.getTasks();

    if (result['success'] == true) {
      _tasks
        ..clear()
        ..addAll(result['data'] as List<Task>);
    } else {
      _taskError = result['message'];
    }

    _isLoadingTasks = false;
    notifyListeners();
  }

  // Mengambil profil pengguna
  Future<void> loadProfile() async {
    if (_isLoadingProfile) return;

    _isLoadingProfile = true;
    notifyListeners();

    final result = await AuthService.getMe();

    if (result['success'] == true) {
      final user = result['user'];

      _fullName = user['full_name'];
      _email = user['email'];
    }

    _isLoadingProfile = false;
    notifyListeners();
  }

  // Mengambil check-in terakhir dari database
  Future<void> loadLatestCheckIn() async {
    final result = await CheckInService.getLatestCheckIn();

    if (result['success'] == true && result['data'] != null) {
      final data = result['data'];

      _checkIn = CheckIn(
        mood: data['mood'],
        energy: data['energy_level'],
        createdAt: DateTime.parse(data['checkin_at']).toLocal(),
      );

      notifyListeners();
    }
  }

  // Menyimpan check-in ke controller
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

  void addTask(Task task) {
    _tasks.insert(0, task);
    notifyListeners();
  }

  void updateTask(Task updatedTask) {
    final index = _tasks.indexWhere((task) => task.id == updatedTask.id);
    if (index == -1) return;

    _tasks[index] = updatedTask;
    notifyListeners();
  }

  void toggleTask(String id) {
    final index = _tasks.indexWhere((task) => task.id == id);
    if (index == -1) return;

    _tasks[index] = _tasks[index].copyWith(
      isDone: !_tasks[index].isDone,
    );
    notifyListeners();
  }

  void deleteTask(String id) {
    _tasks.removeWhere((task) => task.id == id);
    notifyListeners();
  }

  void resetDemoData() {
    _tasks.clear();
    _checkIn = null;
    _taskError = null;
    notifyListeners();
  }
}
