import 'package:flutter/foundation.dart';

import '../data/mock_tasks.dart';
import '../models/check_in.dart';
import '../models/task.dart';

class MoodeskController extends ChangeNotifier {
  final List<Task> _tasks = createMockTasks();
  CheckIn? _checkIn;

  List<Task> get tasks => List.unmodifiable(_tasks);
  CheckIn? get checkIn => _checkIn;

  int get completedCount => _tasks.where((task) => task.isDone).length;
  int get unfinishedCount => _tasks.where((task) => !task.isDone).length;
  int get overdueCount => _tasks.where((task) => task.isOverdue).length;

  void saveCheckIn({required String mood, required String energy}) {
    _checkIn = CheckIn(mood: mood, energy: energy, createdAt: DateTime.now());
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
    _tasks[index] = _tasks[index].copyWith(isDone: !_tasks[index].isDone);
    notifyListeners();
  }

  void deleteTask(String id) {
    _tasks.removeWhere((task) => task.id == id);
    notifyListeners();
  }

  void resetDemoData() {
    _tasks
      ..clear()
      ..addAll(createMockTasks());
    _checkIn = null;
    notifyListeners();
  }
}
